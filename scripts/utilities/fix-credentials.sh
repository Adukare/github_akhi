#!/bin/bash
# Script to replace credentials in recorded-account-creation.js

if [ -f "recorded-account-creation.js" ]; then
    sed -i.bak "s/ravi\.vazhenkhat@accelins\.com\.qa/\${SF_USERNAME}/g" recorded-account-creation.js
    sed -i.bak "s/RaviSF@123/\${SF_PASSWORD}/g" recorded-account-creation.js
    sed -i.bak "s/497520/\${SF_VERIFICATION_CODE}/g" recorded-account-creation.js
    rm -f recorded-account-creation.js.bak
fi

