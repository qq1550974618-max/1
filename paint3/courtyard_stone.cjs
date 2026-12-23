'use strict'
// Belonging to the two world-space UVs for the landing and its retaining wall.
// All the marks below are drawn from a seed. No photographs or outside textures.
const {createCanvas,Path2D}=require('@napi-rs/canvas')
const path=require('node:path'), fs=require('node:fs')
const dest=process.env.PLATE_FOLDER||path.resolve(__dirname,'..','prints')
const {PI,sin,cos,floor,sqrt,pow,abs,min,max,round}=Math, tau=PI*2
let art,g,seed=5103931
const u=()=>((seed=(Math.imul(seed,1664525)+1013904223)>>>0)/4294967296)
const r=(a,b)=>a+(b-a)*u(), choose=a=>a[floor(u()*a.length)]
const colour=(a,c)=>a+Math.min(255,Math.max(0,Math.round(c*255))).toString(16).padStart(2,'0')
function field(w,h){art=createCanvas(w,h);g=art.getContext('2d');g.lineCap='round';g.lineJoin='round'}
function pic(n){fs.writeFileSync(path.join(dest,'yard_'+n+'.png'),art.toBuffer('image/png'));console.log(n,art.width,art.height)}
function box(x,y,w,h,c){g.fillStyle=c;g.fillRect(x,y,w,h)}
function at(x,y,ang=0,s=1,k=s){g.save();g.translate(x,y);g.rotate(ang);g.scale(s,k)}
function pathOf(pts,cl=false){g.beginPath();g.moveTo(pts[0],pts[1]);for(let j=2;j<pts.length;j+=2)g.lineTo(pts[j],pts[j+1]);if(cl)g.closePath()}
function line(v,c,w=1){pathOf(v);g.strokeStyle=c;g.lineWidth=w;g.stroke()}
function fill(v,c){pathOf(v,true);g.fillStyle=c;g.fill()}
function curve(data,c,e=null,w=1){let p=new Path2D(data);if(c){g.fillStyle=c;g.fill(p)}if(e){g.strokeStyle=e;g.lineWidth=w;g.stroke(p)}}
function circ(x,y,a,b,c,e=null,d=1){g.beginPath();g.ellipse(x,y,a,b,0,0,tau);if(c){g.fillStyle=c;g.fill()}if(e){g.strokeStyle=e;g.lineWidth=d;g.stroke()}}
function ramp(x,y,s,t,...c){let gr=g.createLinearGradient(x,y,s,t);c.forEach((k,i)=>gr.addColorStop(i/(c.length-1),k));return gr}
function flecks(x,y,w,h,num,wide=1,gain=1){for(let i=0;i<num;i++){
 let xx=x+r(0,w), yy=y+r(0,h),q=pow(u(),4)
 let len=r(.36,3+q*7)*wide
 line([xx,yy,xx+len,yy+r(-1,1)],colour(choose(['#1a1420','#babaae','#c8aa73','#11101c']),r(.033,.31)*gain),r(.33,1.62))
}}
function scar(x,y,len,dx,dy,col='#171824',tip='#d7cbad',w=1.3){
 let dots=[x,y],angle=Math.atan2(dy,dx),a=angle
 for(let i=0;i<len;i++){
  a+=(angle-a)*.32+r(-.68,.68)
  let l=r(1.7,11);x+=cos(a)*l;y+=sin(a)*l;dots.push(x,y)
  if(len>9&&u()<.098)scar(x,y,6,dx+r(-2,2),dy+r(-3,3),col,tip,.7)
 }
 at(.65,1.05);line(dots,colour(tip,.39),w*.8);g.restore();line(dots,colour(col,.73),w)
}
function leaf(x,y,len,ang,c1,c2){
 at(x,y,ang,len/20)
 curve('M0 0Q-6 -1 -4 -6L-8 -10L-3 -10L-4 -16L-1 -14L0 -21L2 -13L6 -16L4 -10L8 -11L5 -6Q7 -4 0 0',c1)
 curve('M0 0L0 -20L2 -13L6 -16L4 -10L8 -11L5 -6Q7 -4 0 0',c2)
 line([1,4,0,-1,0,-16],'#efd4a366',.67)
 g.restore()
}
function rose(x,y,size,a=1){
 at(x,y,0,size/75);g.globalAlpha*=a
 for(const [rad,stroke,col] of [[72,6,'#28242c'],[71,3,'#c49757'],[65,1,'#e6d49c'],[57,1,'#827251'],[25,4,'#c8ab6e'],[19,2,'#2d3438']])circ(0,0,rad,rad,null,col,stroke)
 for(let j=0;j<12;j++){
  at(0,0,j*tau/12)
  curve('M0 -22 Q-21 -40 0 -62 Q21 -40 0 -22Z','#31404386','#b49762',1.89)
  curve('M0 -31 Q-4 -44 0 -51 Q7 -44 0 -31','#c8a461')
  line([0,-69,0,-60],'#141f2e',1.48)
  if(j%3==0)fill([-6,-10,0,-51,6,-10,0,-4],'#ddc58b')
  g.restore()
 }
 circ(0,0,9,9,'#363739','#e9c67c',2);g.restore()
}
function weathering(w,h,gain,stretch){
 let pixels=g.getImageData(0,0,w,h), a=pixels.data
 let L=new Float32Array(256*256);for(let k=0;k<L.length;k++)L[k]=u()-.5
 function wave(x,y){
  let x0=floor(x),y0=floor(y),i=x0&255,j=(x0+1)&255,k=(y0&255)<<8,l=((y0+1)&255)<<8
  let f=x-x0,h=y-y0;f=f*f*(3-2*f);h=h*h*(3-2*h)
  return (L[i+k]*(1-f)+L[j+k]*f)*(1-h)+(L[i+l]*(1-f)+L[j+l]*f)*h
 }
 for(let v=0,i=0;v<h;v++)for(let j=0;j<w;j++,i+=4){
  if(a[i+3]<8)continue
  let y=v*stretch,x=j,coarse=wave(x/128,y/96),t=wave(x/29+coarse*1.8,y/34)
  let fine=wave(x/6.6+coarse*2,y/4.3+t),curl=wave(x/17+t*1.4,y/59)
  let v1=(coarse*.28+t*.29+.26*fine+.22*(u()-.5)+.144*curl)*gain
  let rift=max(0,1-abs(t+.1*coarse+.018*fine)*21)*max(0,curl)
  let d=(1+v1-.41*rift)
  a[i]=a[i]*d+curl*6;a[i+1]=a[i+1]*d+coarse*4;a[i+2]=a[i+2]*d-curl*6
 }
 g.putImageData(pixels,0,0)
}

function slab(x,y,w,h,wall=false){
 at(x,y)
 let tone=choose(wall?['#3e4a50','#485461','#4b5059','#555a5f','#404754','#535157']:['#969491','#8c9094','#8c827c','#797f83','#979182','#928e89'])
 let l=r(1,5),t=r(1.55,4.4)
 const outline=[l,t+3,l+5,t,w-5,t,w-1,t+6,w-2,h-5,w-4,h-2,l+7,h-2,l,h-5]
 fill(outline,tone);g.clip()
 box(0,0,w,h,ramp(0,0,0,h,'#050a1c80','#e2e0b717','#13161829','#06091477'))
 for(let i=0;i<110;i++){
  let xx=r(-15,w),yy=r(-4,h),a=r(3,36),c=colour(u()<.6?'#12212d':'#ffedcd',r(.015,.103))
  fill([xx,yy,xx+a*.6,yy-r(0,6),xx+a,yy,xx+a*.3,yy+r(0,3)],c)
 }
 flecks(0,0,w,h,w*.83,.92)
 if(u()<.61)scar(r(0,w),t,r(6,22),r(-.57,.57),1)
 line([l,h-2,l,t+5,l+4,t,w-6,t],'#d4c9a690',wall?2.8:3.77)
 line([l+7,h-4,w-4,h-4,w-2,t+4],'#161d2bbb',4)
 for(let cx=0;cx<w;cx+=r(1,6)){
  let k=r(.4,7)
  if(u()<.45)line([cx,2,cx+k*.6,r(3,8),cx+k,2],'#31313b77',2.4)
  else if(u()<.23)line([cx,h-5,cx+k,h-6],'#a8a08f99',r(1,2))
 }
 g.restore()
}
function paving(){
 let w=2048,h=512
 field(w,h);box(0,0,w,h,'#272630')
 for(let j=0;j<4;j++)for(let i=-1;i<9;i++)slab(i*256+j%2*128,j*128,256,128)
 for(let y of [74,438]){
  for(let k of [-1,1]){
   let v=y+k*19;box(0,v-3,w,6,'#292e3bbb');box(0,v-1,w,2.85,'#d0b684')
   box(0,v+k*7,w,1.82,'#3c4149')
  }
  for(let x=0;x<w;x+=74){let yy=y+sin(x)*2;line([x-6,yy,x+25,yy,x+37,yy-12,x+49,yy,x+74,yy],'#dcb478bb',2.8);line([x+25,yy,x+37,yy+12,x+49,yy],'#333234b0',3.4)}
 }
 rose(805,256,194,.74);rose(805,256,107,.61)
 for(let n=0;n<76;n++)scar(r(0,w),r(0,h),r(3,15),r(-1,1),r(-1,1),'#212334','#fcf2d0',r(.5,1.64))
 for(let n=0;n<37;n++){
   let x=r(0,w),y=choose([r(0,78),r(436,512)])
   for(let i=0;i<r(1,8);i++){
    let xx=x+r(-22,22),yy=y+r(-18,18),sz=r(3,22),angle=r(-PI,PI)
    leaf(xx+2,yy+3,sz,angle,'#1a181f9d','#20192097')
    leaf(xx,yy,sz,angle,choose(['#784233','#a76734','#775437','#5a4936']),choose(['#bb7c47','#96542e','#913e30']))
   }
 }
 weathering(w,h,1.32,1.5);pic('paving')
}
function ivy(x,y,h,ang){
 let k=x, v=y,xp,yp
 for(let i=0;i<h;i+=4){
  xp=k;yp=v;v+=r(1.5,6.7);k+=r(-2,2)+ang+1.13*sin(i*.15)
  line([xp,yp,k,v],'#393120f9',1.67)
  let a=(u()<.5?1:-1)*r(1.33,2.71)
  leaf(k,v,r(8,26)*(1-.56*i/h),a,choose(['#2f3936','#3d4128','#374435']),choose(['#676636','#75703e','#53522d','#704930']))
 }
}
function front(){
 let w=2048,h=512;field(w,h);box(0,0,w,h,'#1d222c')
 for(let j=0;j<5;j++)for(let n=-1;n<10;n++)slab(n*256+(j%2)*128,81+j*94,256,94,true)
 box(0,0,w,90,ramp(0,0,0,90,'#98948a','#535360','#303239','#1a1c28','#494d50','#262832'))
 for(let y of [4,12,24,32,57,68,82]){let t=y<30?4:2;box(0,y,w,t,choose(['#927457','#a98f68','#5c6267']));box(0,y+t,w,4,'#1a2128a8')}
 for(let i=0;i<16;i++){
  let x=i*128;at(x,46)
  curve('M0 0 Q19 -18 44 0T88 0T132 0',null,'#bb9d6481',2)
  circ(66,3,4,4,'#202127','#b99c63',2);g.restore()
  line([x,0,x+2,36,x-1,84],'#161e2891',3)
 }
 for(let x of [273,1222,1763]){
  box(x-57,73,114,251,ramp(x-57,0,114,0,'#282c35','#555660','#2c333c','#3d444e','#171d28'))
  for(let k of [-1,1])box(x+45*k,74,4,178,'#947859')
  rose(x,144,53,.93)
 }
 for(let i=0;i<1280;i++){
  let x=r(0,w),y=r(22,283),h=r(11,164)
  box(x,y,r(.3,6.1),h,ramp(x,y,0,h,choose(['#04091745','#11122451','#b6a77f2a','#363f3339']),'#161d2900'))
 }
 flecks(0,0,w,h,9634,.67)
 for(let i=0;i<32;i++){
  let x=r(0,w),k=r(24,137)
  for(let j=0;j<k;j++){
   let t=r(-k*.41,k*.41),v=(1-abs(t/k)*1.71)
   let c=choose(['#364535','#474630','#606038','#372f23','#3b3d24','#554428'])
   circ(x+t,r(2,52*v),r(2,9),r(3,10),colour(c,r(.34,.95)))
  }
  for(let j=0;j<k/31;j++)ivy(x+r(-19,19),r(6,17),k*r(.31,1.64),r(-.51,.51))
 }
 weathering(w,h,1.1,.71);pic('quay')
}
if (!process.argv.includes('--ornaments')){paving();front()}


// Single carved bronze and stepped landing, painted at its old location on
// the hart plane. The podium is built from the projected faces of the stones.
function oldMetal(d,grad,h,shade=.43){
 let p=new Path2D(d)
 g.fillStyle=grad;g.fill(p)
 g.save();g.clip(p)
 for(let i=0;i<2400;i++){
   let x=r(-111,124),y=r(-259,0)
   line([x,y,x+r(-.98,.96),y-r(.4,7)],choose(['#9a774339','#9fba9933','#34313a77','#5f908c77','#1b383975']),r(.24,.82))
 }
 g.restore()
 g.lineWidth=1.26;g.strokeStyle='#14212bee';g.stroke(p)
 if(h)curve(h,null,colour('#c49b63',shade),1.4)
}
function tine(a,b,c,d,width,v){
 for(let i=0;i<19;i++){
   let point=t=>[0,1].map(k=>a[k]*(1-t)**3+3*b[k]*t*(1-t)**2+3*c[k]*t*t*(1-t)+d[k]*t*t*t)
   let p=point(i/19),q=point((i+1)/19)
   let w=width*(1-(i/19)**1.53)+.21
   line([...p,...q],'#22272a',w)
   line([p[0]-.11*w,p[1]-.25*w,q[0]-.11*w,q[1]-.25*w],v,w*.54)
   if(i<17)line([p[0]-.13*w,p[1]-.32*w,q[0]-.13*w,q[1]-.32*w],'#c4975f85',w*.204)
 }
}
function antlers(){
 let v='#634e3b'
 tine([84,-240],[98,-268],[75,-301],[111,-332],5.1,v)
 tine([87,-269],[103,-290],[125,-281],[133,-309],3.64,v)
 tine([99,-281],[109,-291],[108,-297],[109,-305],2.64,v)
 tine([89,-281],[78,-293],[81,-301],[73,-312],2.81,v)
 tine([79,-241],[70,-277],[7,-241],[-50,-289],6.1,v)
 tine([60,-258],[28,-274],[55,-300],[18,-331],4.62,v)
 tine([42,-280],[24,-303],[14,-286],[4,-313],3.73,v)
 tine([42,-292],[36,-306],[58,-310],[51,-331],2.75,v)
 tine([23,-260],[-10,-263],[-21,-239],[-58,-249],3.47,v)
 tine([-9,-265],[-31,-279],[-10,-300],[-39,-323],4.24,v)
 tine([-40,-281],[-57,-304],[-77,-299],[-84,-329],3.61,v)
 tine([-62,-303],[-75,-313],[-56,-321],[-67,-334],2.1,v)
 tine([-32,-276],[-49,-276],[-67,-275],[-80,-299],3.52,v)
 for(let [x,y,h] of [[-49,-285,47],[27,-261,31],[100,-287,37]]){
   curve('M'+x+' '+y+'q-1 12 0 '+h,null,'#8c673b',.79)
   circ(x,y+h,1.57,2.61,'#ae8152')
   curve('M'+x+' '+(y+h+2)+'l-3.7 17 3 -2 3 4 .8 -19Z','#723533')
 }
}
function stag(){
 antlers()
 let far=ramp(-20,-126,0,120,'#1a2932','#20333b','#16212c','#363735')
 oldMetal('M-55 -114C-49 -86 -67 -72 -74 -61Q-76 -54 -79 -46L-98 -11L-105 -5L-104 -2L-90 -2Q-89 -10 -85 -14L-65 -48L-58 -51Q-37 -61 -27 -91L-21 -111Z',far,'M-77 -52L-96 -11',.33)
 oldMetal('M21 -115Q18 -93 24 -77L28 -63Q29 -45 12 -12L6 -5L6 -2L21 -2L22 -11L36 -51Q39 -63 42 -68L53 -112Z',far,'M26 -86L31 -69L30 -57',.31)
 oldMetal('M-65 -132Q-89 -146 -93 -165Q-75 -163 -66 -152L-61 -141Z',ramp(-96,-162,26,27,'#627169','#2a4346','#202b39'),'M-92 -162Q-76 -162 -68 -149',.52)
 let body='M-75 -118C-81 -140 -69 -160 -51 -163C-25 -167 -15 -155 9 -160C44 -165 56 -187 69 -213Q74 -222 77 -231L95 -219C88 -205 91 -191 85 -175Q79 -148 61 -128L54 -109Q55 -92 45 -78Q45 -69 52 -61L54 -52Q57 -37 68 -15L78 -7L79 -3L65 -3L58 -9L58 -15Q47 -42 40 -51Q35 -54 36 -61L27 -86Q25 -102 12 -105C-6 -100 -18 -103 -34 -111Q-40 -88 -42 -83C-47 -76 -45 -69 -42 -63Q-38 -59 -42 -50L-44 -19Q-45 -10 -37 -5L-37 -2L-51 -2L-53 -9L-51 -17L-52 -46L-56 -58C-58 -76 -76 -94 -75 -118Z'
 oldMetal(body,ramp(-40,-165,14,67,'#61644f','#40544f','#2c4a4b','#273b45','#14242e'),null)
 g.save();g.clip(new Path2D(body))
 curve('M-77 -129C-58 -149 -42 -148 -39 -123Q-40 -104 -56 -95Q-69 -95 -74 -112Z',ramp(-69,-143,31,42,'#586d60','#314946','#19333b'))
 curve('M-60 -151Q-31 -139 -44 -103Q-37 -141 -65 -138Z','#6d927e88')
 curve('M-44 -134Q-38 -122 -59 -91Q-43 -98 -38 -115Z','#172f3a83')
 curve('M89 -230Q68 -185 36 -161Q49 -151 26 -121Q31 -105 38 -100Q44 -109 51 -119Q71 -144 84 -179L98 -224Z',ramp(51,-193,33,23,'#172e36','#395550','#577060','#243842'))
 curve('M34 -138Q57 -148 53 -159Q36 -130 55 -128C65 -128 52 -107 49 -98Q19 -98 34 -138Z',ramp(23,-124,36,3,'#1d3039','#3a5651','#556653','#182d36'))
 curve('M-75 -136Q-64 -177 -29 -160M15 -160Q58 -166 72 -226',null,'#caab79b4',2.07)
 curve('M-70 -145Q-44 -175 -7 -150M49 -125Q69 -146 78 -175M-57 -93Q-38 -106 -46 -131',null,'#a8c1a06b',1.52)
 curve('M34 -106Q33 -83 43 -62L50 -53L67 -12M-58 -100Q-56 -86 -50 -60L-48 -15',null,'#7f8e75be',1.92)
 for(let i=0;i<22;i++){
  let x=r(-70,-35),y=r(-157,-120);circ(x,y,r(.51,2.6),r(.44,1.27),'#c8b78a66')
 }
 // The velvet saddlecloth is muted burgundy with an embroidered hem.
 curve('M-57 -166Q-44 -144 -47 -116Q-29 -104 6 -110L21 -168Z',ramp(-49,-150,65,25,'#502830','#55333a','#452030','#662c32','#361e2a'),'#785e42',1.81)
 curve('M-51 -168L-42 -144L-42 -119Q-26 -110 2 -115L16 -170M-43 -154L-39 -122Q-17 -113 -2 -118L9 -156',null,'#af8556',1.22)
 for(let x of [-41,-27,-12,1])curve('M'+x+' -165 q-5 18 2 36',null,'#2614264e',3)
 rose(-17,-136,10.66,.72)
 curve('M62 -212Q79 -202 94 -200M60 -208Q74 -197 93 -197',null,'#ae8d58',1.46)
 g.restore()
 curve('M86 -200L83 -171L82 -145L76 -133Q83 -157 78 -178Z','#243238a9')
 curve('M77 -196L80 -188L85 -195L81 -200Z','#bd9151')
 oldMetal('M76 -221Q74 -233 82 -242L96 -247Q112 -244 114 -235L124 -221L129 -217Q129 -209 121 -208L115 -209L108 -214Q101 -218 96 -216Q84 -211 76 -221Z',ramp(98,-247,5,32,'#40504c','#374845','#283b40','#212e39'),'M83 -241Q114 -252 114 -234L125 -219',.66)
 oldMetal('M83 -235Q64 -238 63 -261Q80 -257 84 -243Z',ramp(61,-259,17,21,'#575a47','#445149','#1a3037'),'M66 -255L81 -240',.43)
 curve('M83 -239Q80 -250 87 -258L92 -243Z','#354741','#978159',1.06)
 curve('M98 -233Q104 -239 111 -235Q104 -229 98 -233Z','#16191f')
 line([98,-233,104,-236,111,-236],'#ad905b',1.04);circ(105,-234,1.08,.91,'#dbc888')
 curve('M121 -220Q134 -219 125 -212L120 -214Z','#16262a')
 line([111,-214,119,-212,125,-213],'#162530',1)
 for(let x of [-97,-46,15,70]){line([x-4,-11,x+6,-11],'#886d48',1.42);line([x-6,-3,x+5,-3],'#161f27',3.74)}
}
function course(x,y,w,h,light=false){
 let under=ramp(x,y,x,y+h,'#222834','#333944','#555455','#353540')
 fill([x+1,y+1,x+w-3,y+1,x+w,y+4,x+w-2,y+h,x,y+h-1],under)
 let k=x
 while(k<x+w-2){
  let l=r(44,96);if(x+w-k<l+23)l=x+w-k
  let tone=choose(['#555761','#484f59','#53555a','#47505a','#565758'])
  let d=r(-1,2)
  let poly=[k+1,y+1.2,k+l-3,y,k+l-1,y+3,k+l-.9,y+h-3,k+l-4,y+h-1,k+3,y+h,k+.4,y+h-3]
  fill(poly,ramp(k,y,k,y+h,'#19202b',tone,tone,'#31363c'))
  flecks(k+2,y+1,l-4,h-2,round(l*h*.051),.68,.5)
  line([k+2,y+3,k+1,y+h-4,k+5,y+h-2,k+l-7,y+h-2],'#b7a39435',.7)
  if(u()<.74)line([k+l*.37,y+1,k+l*.42,y+h*.6,k+l*.45+d,y+h],'#2828337e',.79)
  if(u()<.5)line([k+l-3,y+2,k+l-1,y+h-4],'#a599845d',.74)
  k+=l
 }
 let s=light?3.3:1.6
 fill([x-1,y+1,x+6,y-s,x+w-7,y-s,x+w+1,y+1,x+w,y+2,x,y+2],ramp(x,y,x+w,y,'#363d42',light?'#877b6e':'#686568','#72706b',light?'#82796e':'#636569','#35393e'))
 line([x+1,y+1.12,x+w-4,y+1.12],'#d9c29365',.86)
 for(let j=0;j<w*.11;j++){
  let a=x+r(2,w-10)
  line([a,y+r(-1,1),a+r(1.4,8),y+1],u()<.6?'#24242a44':'#fee2b926',r(.5,1.7))
 }
}
function sprig(x,y,w,h,dir=1){
 at(x,y,0,dir,1)
 for(let i=0;i<w*1.34;i++){
  let t=r(-.5,.5),xx=t*w,yy=-h*(1-2.96*t*t)*r(.13,1)
  let a=-1.21+2.3*t+r(-1.35,1.35)
  line([xx*.53,0,xx*.93,yy*.62,xx,yy],'#292931',1.4)
  let color=choose(['#282f30','#283536','#353d37','#312d2f','#4e3f36','#2d3933'])
  leaf(xx,yy,r(6.2,18),a,color,choose(['#4e4734','#524c32','#555744','#715639','#33453c']))
  if(u()<.28){
    for(let j=0;j<7;j++){
     let d=r(1,5),v=r(0,tau)
     circ(xx+d*cos(v),yy+d*sin(v)*.7,r(1,3),r(.8,2.4),choose(['#702f27','#8f4334','#965137','#4c2225','#984833']))
    }
    circ(xx,yy-.96,1.6,1.13,'#afa061')
  }
 }
 g.restore()
}
function monument(){
 field(1620,2457);at(0,0,0,3)
 // One continuous raised plinth. Upright risers sit on the same plane.
 at(297,614)
 fill([-210,-2,-195,-9,196,-9,210,-2,210,144,-210,144],ramp(-208,0,208,0,'#242831','#32323d','#292832'))
 for(let j=0;j<4;j++){
   let x=-210
   while(x<210){
    let w=r(77,135);if(210-x<w+53)w=210-x
    at(x,j*35.7)
    let edge=r(2,4)
    let shape=[1,edge+1,4,1,w-5,1,w-1,4,w-1,31,w-3,35,4,35,1,32]
    let c=choose(['#37363a','#383a40','#34383e','#343841'])
    fill(shape,ramp(.5,1,3,35,'#282832',c,c,'#2d3038'))
    line([2,4,5,2,w-6,2,w-3,4],'#ae9c7b40',1)
    flecks(3,2,w-6,29,98,.69,.31)
    for(let a=0;a<7;a++){
     let k=r(1,w-20),v=r(3,31)
     line([k,v,k+r(3,17),v+r(-2,2)],'#cbb49814',r(.43,1.4))
    }
    if(u()<.39)line([w/3,2,w*.3,11,w*.3+1,14,w*.25,24],'#1d202758',.8)
    x+=w;g.restore()
   }
 }
 fill([-210,0,210,0,210,143,-210,143],ramp(-210,0,210,1,'#181a2189','#1f202600','#1c1b216f'))
 fill([-210,0,210,0,210,143,-210,143],ramp(0,0,4,144,'#10151cc6','#13141c23','#13152000','#1718215b'))
 g.restore()
 at(318,527,0,.886)
 // Low stone cap with a recessed bronze band in shadow.
 course(-131,92,262,10);course(-127,83,254,10)
 fill([-123,8,123,8,123,84,-123,84],ramp(-123,9,126,38,'#1f2529','#35403c','#293237','#242a30'))
 fill([-121,8,122,8,122,84,-121,84],ramp(1,10,1,84,'#1b222a','#151a2100','#1b1e2375'))
 line([-112,69,-112,24,111,24,111,69,-112,69],'#171f24',4)
 line([-111,71,-111,26,111,26,111,71,-111,71],'#85745270',1.52)
 for(let x of [-68,0,68]){
  at(x,48)
  rose(0,0,18,.34);g.restore()
 }
 flecks(-122,10,245,73,610,1,.29)
 course(-130,5,260,9);course(-137,-2,274,8)
 fill([-137,-2,-128,-8,127,-8,137,-2],ramp(-144,-1,145,-1,'#2a3034','#464442','#4e4c45','#393c3c'))
 circ(-3,-5,108,4,'#20263194')
 // Leave the bronze figure intact in its own pass. This pass supplies the stone.
 if(!process.argv.includes('--plinth')){at(-3,-4);stag();g.restore()}
 g.restore()
 g.restore()
 weathering(1620,2457,.33,.53)
 pic(process.argv.includes('--plinth')?'plinth':'hart')
}
monument()
