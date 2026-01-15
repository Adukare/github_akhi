import os,re
f='recorded-account-creation.js'
if os.path.exists(f):
 c=open(f,'r',encoding='utf-8').read()
 c=re.sub(r'ravi\.vazhenkhat@accelins\.com\.qa','${SF_USERNAME}',c)
 c=re.sub(r'RaviSF@123','${SF_PASSWORD}',c)
 c=re.sub(r'497520','${SF_VERIFICATION_CODE}',c)
 open(f,'w',encoding='utf-8').write(c)

