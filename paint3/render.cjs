'use strict'
const fs = require('fs'), path = require('path')
const sections = ['paint','terrain','glass','masonry','nature','city','apse','colonnade','garden','dial','stage','fringe','export']
const compiled = sections.filter(n=>fs.existsSync(path.join(__dirname,n+'.cjs'))).map(n => fs.readFileSync(path.join(__dirname,n+'.cjs'),'utf8')).join('\n;\n')
Function('require','folder','fs','path','args',compiled)(require,__dirname,fs,path,process.argv.slice(2))
