// Sample the V2 motion study at its authored 60 Hz. X travel and leap height
// live in the controller. All other joints are local to the real Lise rig.
const fs=require('fs'),path=require('path')
const Rig=require('./tide_v2.cjs'), r=Rig()
const output=path.resolve(__dirname,'..','scripts','tide.bin')
const data=[], sides=['L','R']
const coord=(m,p)=>[1,2,3].map(i=>r.dot(m[i],p))
function relative(a,b){
 return [coord(a,r.sub(b[0],a[0])),...b.slice(1).map(v=>coord(a,v))]
}
function mat(m){data.push(...m.flat())}
const minMax=[[],[],[]], offset=[0,210,455], end=[210,245,415]
for(let i=0;i<3;i++)for(let t=0;t<=end[i];t++){
 const s=r.core(offset[i]+Math.min(t,end[i]-.00001))
 const m=s.m,p=s.pelvis,b=m.chest,h=m.head;
 const c0=Math.min(s.boots[0][0][1],s.boots[1][0][1])
 const height=i===2?Math.max(0,p[0][1]-451)*r.win(t,51,80,305,336):0
 const vals=[s.hip[0]*.002,height*.002,s.flare,s.wind,s.spin,s.flutter,s.blink,s.fly]
 data.push(...vals)
 const collar=r.q(b,0,209,-5)
 // Infer the orientation at the base of the neck using the original moving
 // throat and the head origin. Head stays articulated relative to that joint.
 const neckUp=r.unit(r.sub(h[0],collar)),neckZ=r.unit(r.cross(h[1],neckUp))
 const n=[collar,r.unit(r.cross(neckUp,neckZ)),neckUp,neckZ]
 mat([[0,p[0][1]-height,p[0][2]],...p.slice(1)])
 mat(relative(p,b));mat(relative(b,n));mat(relative(n,h))
 for(let j=0;j<3;j++)mat(relative(h,m['bob'+j]))
 for(let tag of sides){
  mat(relative(h,m['ear'+tag]));mat(relative(h,m['strand'+tag]))
  mat(relative(b,m['ribbon'+tag]))
  for(let k of ['brachium','sleeve','palm'])mat(relative(p,m[k+tag]))
  for(let k of ['finger0','finger1','finger2','finger3','thumb'])mat(relative(m['palm'+tag],m[k+tag]))
  for(let k of ['thigh','leg','shoe'])mat(relative(p,m[k+tag]))
 }
 if(t===0||t===end[i]||t%75===0)minMax[i].push([t,Math.round(s.hip[0]),Math.round(height),Math.round(c0)])
 if(!data.slice(-428).every(Number.isFinite))throw Error('invalid matrix at '+i+' / '+t)
}
if(data.length!==873*428)throw Error('bad tracks')
fs.writeFileSync(output,Buffer.from(new Float32Array(data).buffer))
console.log(data.length,'floats',JSON.stringify(minMax))
