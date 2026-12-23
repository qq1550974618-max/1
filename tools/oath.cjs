// node tools/oath.cjs ../Blacksteel
// Cache position and orientation controls authored in the two reference studies.
// Each row is 21 little endian vec3 controls, time base 60 Hz.
const fs = require('fs'), path = require('path');
const base=path.resolve(process.argv[2]);
const dest=path.resolve(__dirname,'../scripts/oath.bin');
const v2=require(path.join(base,'V2rig.js'))();
const v3=require(path.join(base,'V3rig.js'))();
const out=Buffer.alloc((480+930+117)*21*12);
let offset=0;
function append(rig,a,b) {
  for(let i=a;i<=b;i++) {
    const p=rig.pose(i);
    const row=[p.hip,p.H,p.D,p.hd,p.hu,p.PX,p.g,p.u,p.v];
    for(const limb of p.limbs) row.push(limb.boot,limb.footF,limb.footY,limb.knee,limb.hand,limb.elbow);
    if(row.length!==21)throw new Error('control count');
    for(const vec of row)for(const v of vec) {
      if(!Number.isFinite(v))throw new Error('invalid frame '+i);
      offset=out.writeFloatLE(v,offset);
    }
  }
}
append(v2,0,479);
append(v3,-300,629);
v3.choose(93);
append(v3,513,629);
if(offset!==out.length)throw new Error('unexpected data');
fs.writeFileSync(dest,out);
console.log(offset+' bytes, '+offset/(21*12)+' keys');
