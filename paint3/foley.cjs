// V6 foley. Generate dry material contacts, cloth and air as separate
// deterministic layers. No oscillating pitch sweep in jump or lift.
const fs=require("fs"),path=require("path"),rate=48000,tau=2*Math.PI
let seed=7821209
function rnd(){seed=(Math.imul(seed,1664525)+1013904223)>>>0;return seed/2147483648-1}
const env=(t,a,r)=>t<0?0:(1-Math.exp(-t/a))*Math.exp(-t/r)
function band(lo,hi) {
 let b=0,d=0
 let x=1-Math.exp(-tau*lo/rate),y=1-Math.exp(-tau*hi/rate)
 return ()=>{let n=rnd();b+=y*(n-b);d+=x*(b-d);return b-d}
}
function grain(t,width,attack,bottom,top,gain){
 let noise=band(bottom,top)
 return x=>noise()*gain*env(x-t,attack,width)
}
function mode(t,hz,decay,level,attack=.001){
 const p=rnd()*3.14
 return s=>Math.sin((s-t)*tau*hz+p)*env(s-t,attack,decay)*level
}
function noiseBed(t,size,strength){
 let threads=[]
 for(let j=0;j<43;j++){
  const u=rnd()*.5+.5
  threads.push(grain(t+size*u,.003+.016*(rnd()*.5+.5),.0004,1400+rnd()*737,6000+rnd()*1234,strength*(.1+.36*Math.sin(u*Math.PI))*(.7+rnd()*.28)))
 }
 return threads
}
function write(name,len,layers,level=.68,room=.16){
 let n=Math.round(len*rate),a=new Float32Array(n),peak=.0
 for(let i=0;i<n;i++){
  let t=i/rate,y=.0
  for(let fn of layers)y+=fn(t)
  for(let [d,w] of [[1029,.63],[1873,-.47],[3097,.31],[4767,.25],[7031,-.19]])if(i>=d)y+=a[i-d]*w*room
  y*=Math.min(1,(n-i)/2061)*Math.min(1,i/26)
  a[i]=y;peak=Math.max(peak,Math.abs(y))
 }
 let b=Buffer.alloc(n*2+44)
 b.write("RIFF");b.writeUInt32LE(b.length-8,4);b.write("WAVEfmt ",8)
 b.writeUInt32LE(16,16);b.writeUInt16LE(1,20);b.writeUInt16LE(1,22);b.writeUInt32LE(rate,24);b.writeUInt32LE(rate*2,28);b.writeUInt16LE(2,32);b.writeUInt16LE(16,34);b.write("data",36);b.writeUInt32LE(n*2,40)
 for(let i=0;i<n;i++)b.writeInt16LE(Math.round(Math.tanh(a[i]/peak*1.73)*level*32767),44+i*2)
 fs.writeFileSync(path.join(__dirname,"../audio/"+name+".wav"),b)
}
// Sole pressing on damp stone, two uneven contacts, leather, skirt, wake.
write("jump",.534,[
 grain(.0,.026,.00037,116,658,.92),grain(.0013,.013,.0001,1071,5023,.29),
 mode(.002,151,.024,.092),mode(.005,317,.016,.046),
 grain(.024,.031,.001,83,390,.63),grain(.026,.023,.0005,621,3012,.162),
 mode(.024,112,.046,.073),mode(.028,204,.028,.031),
 ...noiseBed(.011,.08,.075), ...noiseBed(.059,.13,.042),
 grain(.024,.085,.021,280,1380,.283),grain(.018,.073,.044,480,4170,.149),
 grain(.057,.071,.021,183,939,.377),grain(.158,.087,.036,336,2162,.083)
],.791,.21)
write("lift",.434,[grain(.001,.033,.001,215,962,.69), grain(.004,.051,.013,550,3290,.239),...noiseBed(.002,.083,.082),grain(.03,.076,.037,159,727,.593),grain(.083,.081,.017,446,1431,.327), ...noiseBed(.078,.141,.039)],.745)
write("breath",.327,[grain(0,.049,.009,140,1189,.382),grain(.013,.094,.028,610,2898,.147),...noiseBed(0,.103,.039),grain(.012,.052,.018,425,892,.47)],.702)
write("pleat",.28,[...noiseBed(.004,.086,.069),grain(0,.047,.008,260,1080,.44),grain(.009,.044,.012,368,3975,.136),mode(.025,1324,.078,.011),mode(.043,2656,.091,.0037)],.653)
write("frost",.428,[grain(.0,.012,.0007,720,6789,.231),mode(.009,1726,.102,.032),mode(.018,2567,.093,.026),mode(.024,3462,.114,.014),grain(.004,.057,.013,114,757,.432),...noiseBed(.014,.072,.057),grain(.016,.036,.018,670,6123,.139),grain(.037,.094,.021,227,967,.328)],.717,.236)
write("thread",.356,[grain(.0,.034,.002,620,2375,.429), ...noiseBed(.0,.112,.048),grain(.021,.059,.016,206,719,.661),mode(.018,2480,.059,.013),mode(.026,4349,.114,.004),grain(.04,.062,.013,2143,6393,.069)],.632,.224)
let splinters=[]
for(let i=0;i<12;i++)splinters.push(mode(.013+.166*(.5+.5*rnd()),1671+2952*(.5+.5*rnd()),.045+.033*rnd(),.017))
write("glass",.504,[grain(0,.041,.001,561,4758,.184),grain(.0,.023,.003,152,467,.92),...splinters,grain(.054,.055,.001,982,6562,.253),grain(.067,.074,.029,66,942,.862),mode(.079,2213,.151,.026)],.766,.297)
