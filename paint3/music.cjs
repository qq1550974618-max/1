const fs=require('fs'),sr=32000,tau=Math.PI*2,sec=sr*48;
let seed=819;function rand(){seed=seed*16807%2147483647;return seed/1073741824-1}
const sin=Math.sin,exp=Math.exp,pow=Math.pow,freq=n=>440*2**((n-69)/12);
function track(name,seconds,make,loop=false){
 const n=Math.round(seconds*sr),l=new Float32Array(n),r=new Float32Array(n);
 function add(at,len,pan,fn){let idx=Math.round(at*sr),g1=Math.sqrt(1-pan),g2=Math.sqrt(1+pan);
 for(let j=0;j<len*sr;j++){let k=(idx+j)%n,amp=fn(j/sr,j/(len*sr));l[k]+=amp*g1;r[k]+=amp*g2}}
 make(add);
 for(let k=0;k<4;k++){const d=[3471,5223,8117,13209][k]; for(let j=d;j<n;j++){l[j]+=r[j-d]*.135;r[j]+=l[j-d]*.141}}
 let buf=Buffer.alloc(n*4+44);buf.write('RIFF');buf.writeUInt32LE(n*4+36,4);buf.write('WAVEfmt ',8);buf.writeUInt32LE(16,16);buf.writeUInt16LE(1,20);buf.writeUInt16LE(2,22);buf.writeUInt32LE(sr,24);buf.writeUInt32LE(sr*4,28);buf.writeUInt16LE(4,32);buf.writeUInt16LE(16,34);buf.write('data',36);buf.writeUInt32LE(n*4,40);
 for(let i=0;i<n;i++){let amp=loop?1:Math.min(1,i/55,(n-i)/(sr*.04));for(let k=0;k<2;k++)buf.writeInt16LE(Math.round(32750*Math.tanh((k?r:l)[i]*amp)),44+i*4+k*2)}
 fs.writeFileSync(require('path').join(__dirname,'..','audio',name+'.wav'),buf)}
module.exports={track,rand,freq}
if(require.main===module){
let seq=[[38,50,57,65,69,76],[34,50,53,62,69,74],[41,48,57,60,67,72],[36,48,55,64,67,74],[31,46,53,62,67,69],[34,41,53,62,65,72],[33,45,52,62,64,69],[33,45,52,61,64,70]];
track('vesper',48,add=>{
 function key(t,n,g,pan){let f=tau*freq(n); add(t,4.6,pan,(u,q)=>g*(1-exp(-u*390))*(1-q)**2*exp(-u*.9)*(sin(f*u+.6*exp(-u*25)*sin(f*1.999*u))+.34*sin(f*2.002*u)+.24*exp(-u*2.5)*sin(f*3.01*u)+.067*exp(-u*4)*sin(f*6.142*u)))}
 for(let j=0;j<16;j++){let h=seq[j%8],t=j*3;
  h.forEach((n,k)=>{let f=freq(n)*tau; for(let f2 of [f*.998,f*1.002])add(t,4.86,rand()*.53,(u,q)=>(k<2?.044:.023)*Math.sin(Math.PI*q)**1.38*(sin(f2*u+.053*sin(33*u))+.18*sin(f2*2*u)+.11*sin(f2*3*u)))});
  for(let i=0;i<8;i++){let n=h[[0,2,3,4,2,5,3,4][i]];key(t+i*.375,n,(i%3?.046:.087)*(.84+.18*rand()),rand()*.62)}
  if(j>1){let n=[81,76,77,74,70,74,81,76,77,79,81,84,82,81,76,73][j];key(t+.006,n,.104,.29);key(t+1.46,n-(j%2?2:5),.064,-.37)}
  if(j>=4){for(let i of [0,1.5,2.625])add(t+i,.32,0,u=>.132*sin(tau*(51*u-1.5*exp(-44*u)))*exp(-u*10))}
 }},true);
track('rain',9,add=>{for(let pan of [-.74,.74]){let a=0,b=0;add(0,9,pan,(t,q)=>{let s=rand();a=.93*a+.07*s;b=.991*b+.009*s;return (.16*a+.48*b+.014*s)*(.74+.25*sin(q*tau*2+pan))})}
 for(let j=0;j<680;j++){let f=tau*(500+rand()*370);add((rand()+1)*4.5,.115,rand(),(t,q)=>.013*exp(-55*t)*(rand()+sin(f*t*(2.5+q))))}},true)
for(let n of ['cut','rise','spin','dash','jump','cast','hit','crash','counter','bell','step','hurt']){
 track(n,n=='bell'?3.4:n=='crash'?1.7:.93,add=>{
 const impact=['hit','crash','hurt','step'].includes(n),teeth=n=='step'?65:n=='crash'?5:15;
 if(impact){add(0,n=='crash'?1.24:.52,0,(t,q)=>exp(-t*teeth)*(.73*sin(tau*(59*t-2*exp(-52*t)))+.32*rand()+.3*sin(tau*(113*t-3.2*exp(-61*t)))));
 for(let j=0;j<16;j++){let f=tau*(460+rand()*401)*(1+j*.15);add((rand()+1)*.08,.19,rand(),t=>.074*exp(-29*t)*(rand()+sin(f*t)*.68))}}
 if(['bell','counter','cast','crash','hit'].includes(n)){
 let f=tau*(n=='hit'?734:n=='crash'?146.83:587.33);for(let [i,ratio] of [1,1.501,2.002,2.993,4.02,5.16].entries())add(.022+.009*i,n=='bell'?3.1:.74,rand()*.71,(t,q)=>.158*(1-q)**2*exp(-t*(1.55+i*.82))*sin(t*f*ratio)/(1+i*.29))}
 if(!impact&&n!='bell'){let low=0,high=0,L=n=='spin'?.44:.279,rate=n=='jump'?357:n=='rise'?206:n=='dash'?71:125;
 add(0,L,0,(t,q)=>{let z=rand();low+=.13*(z-low);high+=.52*(z-high);return sin(Math.PI*q)**2*(.84*low+.22*high+.23*sin(t*tau*rate*(1.82-.93*q))+.076*sin(t*tau*rate*(2.3+q)))})}
 })}

}
