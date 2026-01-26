/**
 * Migration Mapping Loader
 * Loads field mappings from AccountMigrationMappingDocument.xlsx
 * Reads from "M party -> accounts" sheet
 */

import * as ExcelJS from 'exceljs';
import * as path from 'path';
import * as fs from 'fs';
import { FieldMapping } from './migration-field-mapper';
import { logger } from './logger';

const EXCEL_FILE_NAME = 'data/excel/AccountMigrationMappingDocument.xlsx';
const MAPPING_SHEET_NAME = 'M party -> accounts';

export interface ExcelMappingRow {
  sourceField: string;
  targetField: string;
  sourceFieldType: string;
  targetFieldType: string;
  transformationLogic: string;
  required: boolean;
  includeInMigration: boolean;
  validationRule: string;
  comments: string;
}

/**
 * Load field mappings from Excel file
 */
export async function loadMappingsFromExcel(
  excelPath?: string
): Promise<FieldMapping[]> {
  const filePath = excelPath || path.join(process.cwd(), EXCEL_FILE_NAME);

  if (!fs.existsSync(filePath)) {
    throw new Error(
      `Excel mapping file not found: ${filePath}. ` +
      `Please ensure AccountMigrationMappingDocument.xlsx is in data/excel/ folder.`
    );
  }

  logger.info(`📖 Loading field mappings from: ${filePath}`);

  try {
    const workbook = new ExcelJS.Workbook();
    await workbook.xlsx.readFile(filePath);

    const worksheet = workbook.getWorksheet(MAPPING_SHEET_NAME);
    if (!worksheet) {
      throw new Error(`Sheet "${MAPPING_SHEET_NAME}" not found in Excel file`);
    }

    const mappings: FieldMapping[] = [];
    const headers: string[] = [];

    // Read headers from first row
    worksheet.getRow(1).eachCell({ includeEmpty: true }, (cell, colNumber) => {
      const value = getCellValueAsString(cell);
      headers[colNumber - 1] = value;
    });

    logger.debug(`Headers found: ${headers.join(', ')}`);

    // Find column indices
    const sourceFieldCol = findColumnIndex(headers, ['Source Field Name', 'SourceField', 'Source Field']);
    const targetFieldCol = findColumnIndex(headers, ['Target Field Name', 'TargetField', 'Target Field']);
    const sourceTypeCol = findColumnIndex(headers, ['Source Field Type', 'SourceFieldType']);
    const targetTypeCol = findColumnIndex(headers, ['Target Field Type & Length', 'Target Field Type', 'TargetFieldType']);
    const transformationCol = findColumnIndex(headers, ['Transformation Logic', 'Transformation']);
    const requiredCol = findColumnIndex(headers, ['Required in Target? (Y/N)', 'Required', 'Required?']);
    const includeCol = findColumnIndex(headers, ['Include in Migration? (Y/N)', 'Include in Migration', 'Include']);
    const validationCol = findColumnIndex(headers, ['Validation / Business Rule', 'Validation', 'Business Rule']);
    const commentsCol = findColumnIndex(headers, ['Comments / Notes', 'Comments', 'Notes']);

    if (sourceFieldCol === -1 || targetFieldCol === -1) {
      throw new Error('Required columns "Source Field Name" and "Target Field Name" not found in Excel file');
    }

    // Read data rows (starting from row 2)
    let rowCount = 0;
    worksheet.eachRow((row, rowNumber) => {
      if (rowNumber === 1) return; // Skip header

      const sourceField = getCellValueAsString(row.getCell(sourceFieldCol + 1));
      const targetField = getCellValueAsString(row.getCell(targetFieldCol + 1));

      // Skip empty rows or rows with invalid field names
      const invalidFieldNames = ['N/A', 'None', 'NONE', 'n/a', 'none', '', ' '];
      if (!sourceField || !targetField || invalidFieldNames.includes(targetField.trim())) {
        if (sourceField && invalidFieldNames.includes(targetField.trim())) {
          logger.debug(`Skipping ${sourceField} -> ${targetField} (invalid target field name)`);
        }
        return;
      }

      // Check if this field should be included in migration
      const includeValue = getCellValueAsString(row.getCell(includeCol + 1)).toUpperCase();
      if (includeCol !== -1 && (includeValue === 'N' || includeValue === 'NO')) {
        logger.debug(`Skipping ${sourceField} -> ${targetField} (Include in Migration = N)`);
        return;
      }

      const sourceType = getCellValueAsString(row.getCell(sourceTypeCol + 1));
      const targetType = getCellValueAsString(row.getCell(targetTypeCol + 1));
      const transformation = getCellValueAsString(row.getCell(transformationCol + 1));
      const requiredValue = getCellValueAsString(row.getCell(requiredCol + 1));
      const validation = getCellValueAsString(row.getCell(validationCol + 1));
      const comments = getCellValueAsString(row.getCell(commentsCol + 1));

      // Determine field type from target type
      const fieldType = inferFieldType(targetType, sourceType);

      // Determine if critical (required fields are critical)
      const isCritical = parseBoolean(requiredValue);

      // Determine tolerance based on field type and transformation
      const tolerance = inferTolerance(fieldType, transformation, validation);

      mappings.push({
        dynamicsField: sourceField.trim(),
        salesforceField: targetField.trim(),
        fieldType,
        isCritical,
        tolerance,
        transformation: transformation && transformation !== 'None' && transformation !== 'N/A' 
          ? createTransformationFunction(transformation) 
          : undefined
      });

      rowCount++;
    });

    logger.info(`✅ Loaded ${mappings.length} field mappings from Excel (${rowCount} rows processed)`);
    return mappings;
  } catch (error: any) {
    logger.error(`❌ Error loading field mappings from Excel: ${error.message}`);
    throw error;
  }
}

/**
 * Get cell value as string, handling various cell types
 */
function getCellValueAsString(cell: ExcelJS.Cell | null | undefined): string {
  if (!cell || cell.value === null || cell.value === undefined) {
    return '';
  }

  // Handle merged cells
  if (cell.isMerged && cell.master) {
    return getCellValueAsString(cell.master);
  }

  // Handle different value types
  if (typeof cell.value === 'string') {
    return cell.value.trim();
  }
  if (typeof cell.value === 'number') {
    return cell.value.toString();
  }
  if (cell.value instanceof Date) {
    return cell.value.toISOString().split('T')[0];
  }
  if (typeof cell.value === 'boolean') {
    return cell.value ? 'Yes' : 'No';
  }
  if (typeof cell.value === 'object') {
    // Handle rich text or formula results
    if ('richText' in cell.value) {
      return (cell.value as any).richText.map((rt: any) => rt.text).join('');
    }
    if ('result' in cell.value) {
      return String(cell.value.result);
    }
    return String(cell.value);
  }

  return String(cell.value).trim();
}

/**
 * Find column index by header name (case-insensitive, partial match)
 */
function findColumnIndex(headers: string[], possibleNames: string[]): number {
  for (let i = 0; i < headers.length; i++) {
    const header = headers[i].toLowerCase().trim();
    for (const name of possibleNames) {
      if (header === name.toLowerCase() || header.includes(name.toLowerCase())) {
        return i;
      }
    }
  }
  return -1;
}

/**
 * Infer field type from type string
 */
function inferFieldType(targetType: string, sourceType: string): FieldMapping['fieldType'] {
  const typeStr = (targetType || sourceType || '').toLowerCase();

  if (typeStr.includes('lookup') || typeStr.includes('reference')) {
    return 'lookup';
  }
  if (typeStr.includes('picklist') || typeStr.includes('choice')) {
    return 'picklist';
  }
  if (typeStr.includes('date') || typeStr.includes('datetime')) {
    return 'date';
  }
  if (typeStr.includes('number') || typeStr.includes('int') || typeStr.includes('decimal')) {
    return 'number';
  }
  if (typeStr.includes('boolean') || typeStr.includes('bit')) {
    return 'boolean';
  }
  if (typeStr.includes('uniqueidentifier') || typeStr.includes('guid') || typeStr.includes('id')) {
    return 'external-id';
  }

  return 'text'; // Default
}

/**
 * Infer tolerance from field type and transformation logic
 */
function inferTolerance(
  fieldType: FieldMapping['fieldType'],
  transformation: string,
  validation: string
): FieldMapping['tolerance'] {
  const transLower = (transformation || '').toLowerCase();
  const validLower = (validation || '').toLowerCase();

  // If transformation mentions case-insensitive
  if (transLower.includes('case') || transLower.includes('lower') || transLower.includes('upper')) {
    return 'case-insensitive';
  }

  // If validation mentions unique or exact match
  if (validLower.includes('unique') || validLower.includes('exact')) {
    return 'exact';
  }

  // For text fields, default to trimmed
  if (fieldType === 'text') {
    return 'trimmed';
  }

  // For external-id, must be exact
  if (fieldType === 'external-id') {
    return 'exact';
  }

  // Default to exact
  return 'exact';
}

/**
 * Create transformation function from transformation logic string
 */
function createTransformationFunction(transformation: string): ((value: any) => any) | undefined {
  const transLower = transformation.toLowerCase();

  // Handle common transformations
  if (transLower.includes('trim')) {
    return (value: any) => value ? String(value).trim() : value;
  }
  if (transLower.includes('lowercase') || transLower.includes('lower')) {
    return (value: any) => value ? String(value).toLowerCase() : value;
  }
  if (transLower.includes('uppercase') || transLower.includes('upper')) {
    return (value: any) => value ? String(value).toUpperCase() : value;
  }

  // For complex transformations, return undefined and handle in comparison logic
  return undefined;
}

/**
 * Parse boolean from various formats
 */
function parseBoolean(value: string): boolean {
  const normalized = value.toString().toLowerCase().trim();
  return normalized === 'yes' || normalized === 'true' || normalized === '1' || normalized === 'y';
}

