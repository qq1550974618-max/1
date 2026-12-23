'use strict'
// Run with node glen.cjs [peak|weir|copse|walk|border|lip|screen].
// Reuse the plate dimensions, world origin and leaf coverage pass from paint3.
const fs=require('fs'),path=require('path')
const tools=['paint','nature'].map(n=>fs.readFileSync(path.join(__dirname,n+'.cjs'),'utf8')).join('\n;\n')
const pages=['highland','watergarden','autumn','lastlight','memorial','yard_pier','court_depth'].map(n=>fs.readFileSync(path.join(__dirname,n+'.cjs'),'utf8')).join('\n;\n')
Function('require','folder','fs','path','args',tools+'\n;\n'+pages)(require,__dirname,fs,path,process.argv.slice(2))
