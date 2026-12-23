// V4, unit = one projected centimetre. Each plate still has its own lens distance.
// Segregate detail seeds so changing the bridge cannot shuffle the courtyard trees.
function arrangeCourt(name,existing,p){
 const plan={
  peak:()=>{existing(p);weatherBreak()},
  weir:()=>{existing(p);hamlets()},
  bastion:crownVale,
  copse:()=>{existing(p);riverside()},
  crossing:millBridge,
  walk:()=>{existing(p);springCourt()},
  grove:()=>{existing(p);stoneLanding()},
  border:()=>{existing(p);boxBorders()},
  lip:()=>{existing(p);hangingMoss()},
  screen:()=>{existing(p);frameLeaves()},
  hart:()=>{existing(p)}
 }
 ;(plan[name]||(()=>existing(p)))()
}
function hail(x,y,span,h,hi,lo,count=100){
 for(let i=0;i<count;i++){
   let a=rand(x,x+span),b=rand(y,y+h),s=rand(.15,1.41)
   rect(a,b,rand(.5,8),s,alpha(chance(.55)?hi:lo,rand(.029,.194)))
   if(chance(.18))line([a,b,a+rand(-1.3,1.3),b+rand(2,14)],alpha(lo,.253),rand(.23,.85))
 }
}
function merlon(x,y,width,h=11,shade='262c35',edge='ac8e63'){
 local(x,y)
 rect(0,-h,width,h,vert(-h,h,shade,mixc(shade,edge,.22),shade))
 rect(-3,-h-3,width+6,3,shade);line([-3,-h-3,width+3,-h-3],edge,1.15)
 for(let i=0;i<width;i+=h*.75){
  rect(i,-h+1,h*.21,h*.84,alpha('171523',.54))
  line([i+h*.26,-h,i+h*.26,-h*.5],alpha(edge,.56),.9)
 }
 pop()
}
function blockWall(x,y,w,h,base,hue,unit=16){
 local(x,y)
 rect(0,0,w,h,hor(0,w,mixc(base,'080f19',.53),base,mixc(base,hue,.16),base))
 g.beginPath();g.rect(0,0,w,h);g.clip()
 for(let j=0;j<h/unit+1;j++){
  let v=unit*j+rand(-.47,.47)
  for(let i=-rand(5,48);i<w;){
   let a=unit*rand(1.16,2.96)
   rect(i,v,a-1.2,unit-1.25,alpha(chance(.6)?hue:'121423',rand(.012,.147)))
   line([i+.4,v,i+a-2.1,v+.1],alpha(hue,rand(.1,.44)),.83)
   if(chance(.21))line([i,v+1,i+rand(-3,4),v+unit*rand(1,2.5)],'1a24295e',.88)
   i+=a
  }
 }
 hail(0,0,w,h,hue,'121423',round(w*h/183))
 pop()
}
function twigMetal(x,y,l,bend,side,colr,light){
 local(x,y,0,side,1)
 curve([0,0,bend*.77,l*.16,bend,l*.32,bend,l],colr,3.8)
 curve([-1,0,bend*.77-1,l*.16,bend-1,l*.32,bend-1,l],light,.87)
 for(let i=1;i<=4;i++){
  let j=i/5.4,d=1-(1-j)**2.71
  local(bend*d,j*l,-.48+.158*i,.64+.15*i)
  pathD('M 0 0 Q -11 -3 -16 -22 Q -4 -17 0 0',colr,light,.69)
  pathD('M 0 1 Q 7 -19 21 -28 Q 17 -1 0 1',colr,light,.71)
  pop()
 }
 pop()
}
function brassLamp(x,y,s,coiling=0,blue=false){
 local(x,y,coiling,s)
 let edge=blue?'a3dad9':'ffe0a1',warm=blue?'83c5d0':'ed843a'
 halo(0,0,47,59,warm,.34);halo(0,2,21,25,edge,.39)
 poly([-13,-13,0,-25,13,-13,10,9,0,21,-10,9],'191f26','967146',1.52)
 poly([-9.6,-10,0,-14,9.6,-10,7,8,0,12,-7,8],vert(-11,24,warm,edge,edge,warm))
 line([0,-13,0,11],'733c27',.79)
 for(let d of [-1,1])line([d*6,-12,d*4,9],alpha('352731',.67),1.41)
 line([-14,-12,14,-12],'312b23',3);line([-14,-14,14,-14],'d5ac65',1.3)
 circle(0,20,2.07,'e8b568');line([0,20,0,25],'453522',1.57)
 halo(0,1,20,19,edge,.34)
 pop()
}
function loopIron(x,y,w,h,ink,lip,slots=12){
 local(x,y)
 for(let k=0;k<=slots;k++){
   let a=w*k/slots, b=min(w,a+w/slots)
   line([a,0,a,-h],ink,k%3===0?3:1.52)
   if(k===slots)break
   let q=(a+b)/2
   curve([a,-h*.413,q,-h*.112,b,-h*.413],ink,1.62)
   curve([a,-h*.413,q,-h*.78,b,-h*.413],ink,1.41)
   line([a,-h*.85,b,-h*.844],lip,.82)
   circle(q,-h*.29,1.141,lip)
   if(k%3===0){
    poly([a-3,-h,a,-h-9,a+3,-h],ink);circle(a,-h,1.4,lip)
   }
 }
 rect(-2,-h-2,w+4,4,ink);line([-1,-h-2,w+1,-h-2],lip,.96)
 line([0,0,w,0],ink,3);pop()
}
function chainCurve(x,y,to,ty,dip,dark,gold,n=36){
 let a=x,b=y
 for(let j=1;j<=n;j++){
  let u=j/n,m=x+(to-x)*u,h=y+(ty-y)*u+dip*4*u*(1-u)
  line([a,b,m,h],dark,2.44)
  if(j%2)line([a,b-1,m,h-1],gold,.94)
  a=m;b=h
 }
}

function weatherBreak(){
 seed=96015
 for(let [cx,y,s] of [[-123,527,.75],[512,483,.91],[969,526,.67],[1806,454,.8]]){
  local(cx,y,0,s)
  for(let i=0;i<72;i++){
   let x=rand(-354,354),v=rand(-78,46)+42*cos(x*.017)
   let ink=pick(['c2b6a8','e4c5ae','ddd7bd'])
   halo(x,v,rand(49,172),rand(4,21),ink,rand(.045,.272))
   if(i%4===0)line([x-36,v,x+57,v-3],alpha('f7d3aa',.135),1)
  }
  pop()
 }
 // The jagged belfry ridge is cool on the river side and warm under the sun.
 for(let i=0;i<160;i++){
  let x=rand(-1586,3189),y=470+104*cos(.012*x)+18*sin(.034*x)
  if(x>1164&&x<1669)continue
  let h=rand(6,51)
  let c=x<923?'646774':'8f6b6d'
  local(x,y,0,.63+rand(0,.66))
  pathD('M-5 141 L-4 -15 L-2 -18 L0 -35 L3 -16 L6 -14 L8 141',alpha(c,.237))
  halo(0,-11,11,7,'ffe2a4',.17)
  pop()
 }
}
function hamlets(){
 seed=9671
 for(let [x,y,scale] of [[-630,551,.72],[282,481,.94],[724,529,.75],[1336,519,.73],[1871,626,.58],[2455,462,.89],[2819,542,.59]]){
  local(x,y,0,scale)
  let sky=x<1300?'6e8288':'987578',base=x<1300?'425665':'645263'
  for(let i=0;i<52;i++){
   let u=rand(-191,211),v=rand(-30,42)+abs(u)*.13
   let w=rand(6,21),h=rand(19,52)
   let hue=mixc(base,sky,rand(.19,.867))
   rect(u,v,w,h+102,hue);rect(u+w*.84,v,w*.16,h,alpha('462f41',.336))
   poly([u-2,v,u+w*.371,v-w*.743,u+w+3,v],base)
   for(let a=2;a<w-2;a+=4){
    if(chance(.339))rect(u+a,v+6,1.73,3,pick(['f6bb7b','e9cfad']))
   }
  }
  for(let i=0;i<5;i++){
   let u=rand(-163,119),v=rand(-117,-31),w=rand(8,16)
   rect(u-w*.5,v,w,139,base)
   rect(u,v,w*.5,95,mixc(base,'cea583',.42))
   poly([u-w*.71,v,u,v-w*2.47,u+w*.71,v],base)
   line([u,v-w*3.63,u,v-w*.39],base,1.14)
  }
  halo(0,92,401,120,sky,.48)
  pop()
 }
}
function riverside(){
 seed=5832
 for(let [ox,oy,s] of [[122,651,.62],[617,648,.53],[1136,598,.72],[1626,569,.55],[2265,641,.7],[3244,628,.85]]){
  local(ox,oy,0,s)
  for(let j=0;j<39;j++){
   let x=rand(-194,194),z=rand(38,211)
   spruce(x,rand(78,231),z,z*.17,pick(['344557','2f4050','293e47']),'97887a',.61)
  }
  // Narrow flood marks along the bank, reeds and drowned pilings.
  for(let i=0;i<114;i++){
   let u=rand(-413,427),v=rand(136,346)
   rect(u,v,rand(2,64),rand(.45,2.9),alpha(pick(['cfab84','647e81','4c5256']),rand(.075,.43)))
  }
  pop()
 }
}
function blackTower(x,y,r,h,tier,shade,edge,steep=1){
 local(x,y)
 let base=mixc(shade,'241b2d',.36)
 rect(-r,-h,2*r,h+41,hor(-r,2*r,edge,mixc(shade,edge,.34),shade,base))
 for(let i=-r*.78;i<r;i+=r*.362){
  line([i,-h,i*.91,12],alpha(base,.45),max(.65,r*.042))
 }
 for(let m=0;m<h-23;m+=min(33,r*1.37)){
  let v=-h+m+4
  line([-r,v,r,v],alpha(base,.477),1.26)
  for(let i=-r*.67;i<=r*.69;i+=max(4,r*.329)){
   let c=chance(.188)?'ffbd72':base
   rect(i,v+6,max(1.26,r*.109),r*.301,c)
   if(c==='ffbd72')halo(i,v+7,8,10,c,.416)
  }
 }
 local(0,-h)
 for(let t=0;t<tier;t++){
  let roof=t===tier-1
  let a=r*(1.187-.191*t),dh=roof?a*steep*1.717:a*.56
  rect(-a,-8,2*a,9,hor(-a,a*2,edge,shade,base))
  line([-a,0,a,0],base,1.41)
  for(let i=-a+2;i<a;i+=4)line([i,-6,i,-3],base,1)
  pathD('M '+(-a-2)+' -8 Q '+(-a*.36)+' '+(-dh*.45-6)+' 0 '+(-dh-8)+' Q '+(a*.45)+' '+(-dh*.34-4)+' '+(a+2)+' -8Z',base)
  curve([-a-2,-8,-a*.35,-dh*.45-6,0,-dh-8],edge,1.46)
  if(!roof){
   rect(-a*.613,-dh-17,a*1.228,dh+7,hor(-a,a*2,edge,shade,base))
   g.translate(0,-dh-16)
  }else{
   let peak=-dh-8
   line([0,peak+9,0,peak-19],base,1.3);circle(0,peak-9,1.62,edge)
   if(r>15){
    curve([0,peak-19,18,peak-20,29,peak-8,47,peak-12],base,.8)
    poly([0,peak-18,28,peak-14,37,peak-12,16,peak-11,0,peak-8],mixc(base,'a83d31',.47))
   }
  }
 }
 pop();pop()
}
function crownVale(){
 seed=8158
 // The saddle of the ridge deliberately leaves a notch for the low sun.
 let shade='56434e',edge='db9e76',rock='543f48'
 function ridge(x){return 651-111*Math.exp(-((x-2653)**2)/65039)-57*Math.exp(-((x-1761)**2)/38471)+17*sin(x*.024)}
 for(let i=0;i<47;i++){
  let x=rand(1210,3351),v=ridge(x)
  let h=rand(131,293),w=rand(51,142)
  poly([x-w,v+126,x-w*.45,v+64,x+w*.12,v-11,x+w*.32,v+42,x+w,v+98,x+w,v+h,x-w,v+h],alpha('866366',.43))
 }
 for(let i=0;i<189;i++){
  let x=rand(1304,3397),y=ridge(x)+rand(-14,31)
  let a=rand(6,29),v=rand(9,55)
  rect(x,y-v,a,v+24,mixc('573f4f','ae756b',rand(.11,.723)))
  poly([x-3,y-v,x+a*.465,y-v-rand(6,19),x+a+2,y-v],shade)
  if(chance(.42))rect(x+3,y-v+3,3,4,'eaa46e')
 }
 for(let [center,z,sz] of [[1647,631,.473],[2075,668,.417],[2626,577,.936],[3141,624,.478]]){
  local(center,z,0,sz)
  for(let j=0;j<17;j++){
   let x=rand(-199,229),h=rand(64,134)+max(0,89-abs(x)*.68),v=rand(-33,28)
   blackTower(x,v,rand(7,18),h,ir(1,2),'755767','dfa275',rand(1.39,2.73))
  }
  for(let [u,v,r,h,n] of [[24,-31,32,234,3],[-26,-35,23,184,2],[-53,-11,16,148,1],[77,-11,17,203,2],[-189,-1,10,57,1],[163,0,24,110,2]]){
   blackTower(u,v,r,h,n,'493845','e8a56f',2.45)
  }
  for(let j=0;j<9;j++){
   let x=-126+j*32,h=211-16*abs(j-4)
   blockWall(x,-h,37,h,'61475a','c6836f',11)
   poly([x-6,-h,x+18,-h-25,x+41,-h],shade)
   for(let a of [3,8,13,18,23])rect(x+a,-h+6,2.4,21,chance(.446)?'ffbb72':'392f40')
  }
  for(let j=-3;j<4;j++)blackTower(j*59,-16,12+(j===0?19:0),j===0?126:88+(j%2===0?17:0),j===0?2:1,shade,edge,1.386)
  pop()
 }
 // Overlapping terraces of dark scree dissolve below the foundations.
 for(let x=891;x<3515;x+=rand(18,61)){
  let y=ridge(x),w=rand(31,81),v=rand(121,277)
  let ink=mixc(rock,'b3776b',rand(.03,.541))
  poly([x-w,y+34,x-w*.51,y,x-w*.19,y-9,x+w,y+19,x+w*.59,y+v*.64,x-w*.39,y+v,x-w*1.28,y+v*.449],vert(y,v,ink,'845e61e7','ad797600'))
  for(let j=0;j<24;j++){
   let u=rand(-w*.48,w*.581),h=rand(6,102)
   line([x+u,y+h,x+u-rand(-4,12),y+h+rand(3,63)],alpha(pick([edge,shade,'241f36']),rand(.08,.36)),rand(.5,3))
  }
 }
 for(let x=1707;x<3011;x+=74){
  let y=624+14*sin(x*.009)-.047*(x-2076)
  local(x,y)
  pathD('M-4 146V-5H76V118H69V49Q37 -3 5 49V146Z',hor(-4,80,'956763','49394f','503c4e','513844'))
  line([-5,-5,76,-5],'745456',1.6)
  for(let j=0;j<8;j++)rect(-4+j*10,-11,6,9,'684a52')
  line([0,-12,69,-15],'946659',1)
  line([0,16,64,16],'986554',2)
  if(x%4===1)blackTower(0,0,9,35+(x%49),1,shade,edge)
  pop()
 }
 g.save();g.globalCompositeOperation='source-atop'
 rect(ox,oy,W,H,vert(183,571,'cf8c6e39','ea9a6c33','e9a57247','cb837367','dda37698'))
 g.restore()
 g.save();g.globalCompositeOperation='destination-in'
 rect(ox,oy,W,H,vert(567,156,'ffffff','ffffffdf','ffffff80','ffffff00'));g.restore()
}


function damTower(x,y,side,scale,lamp){
 local(x,y,0,side*scale,scale)
 let dark='192734',lit='9c7962',rim='e7b27c'
 // Stone footing and a pair of buttresses in front of the metal arch.
 blockWall(-67,8,134,513,'374451','a69177',17)
 for(let s of [-1,1]){
  blockWall(41*s-13,-57,27,501,'39434a','b79b75',13)
  merlon(41*s-17,14,34,19)
  merlon(41*s-16,119,32,6)
  line([41*s-17,22,41*s-17,164],alpha(rim,.548),2)
 }
 for(let j=0;j<5;j++){
  merlon(-69-j*1.6,36-j*8,138+j*3.2,6,'1e3038',j==4?'b89469':'625449')
 }
 blockWall(-49,-153,98,144,'3d444d','907762',14)
 for(let j=-1;j<=1;j++){
  local(j*29,-129)
  pathD('M-9 101 L-9 15 Q-9 8 0 0 Q9 8 9 15 V101Z',vert(0,95,'6e503d',lamp?'eeb572':'907469',lamp?'f7cc87':'a28168','7c5946'),dark,4)
  line([0,5,0,101],dark,2);line([-10,45,9,45],dark,2)
  for(let j=0;j<6;j++)line([-9,14+j*15,9,14+j*15],'393030',1)
  line([-12,100,12,100],lit,3)
  pop()
 }
 for(let i of [-158,-151,-145,-15])merlon(-54,i,108,6,dark,lit)
 local(0,-161)
 for(let d of [-1,1]){
  local(0,0,0,d,1)
  pathD('M 0 7 H70 Q32 -4 23 -46 L0 -146 Z',hor(0,67,'45505a','212f39','23313b'),dark,1.43)
  for(let j=0;j<=4;j++){
    let z=j*.24
    curve([0,-146,30*z,-13,32*z,-5,69*z,4],j==4?lit:'58717a',1.35)
  }
  pathD('M 31 -36 Q 56 -6 78 -7 L 68 5 H31Z',dark)
  curve([31,-36,56,-6,78,-7],lit,1.31)
  halo(74,-7,6,6,rim,.276)
  pop()
 }
 line([0,-113,0,-204],dark,5)
 for(let m of [-122,-157,-175])circle(0,m,m==-157?5:3,lit)
 pathD('M0 -179 Q43 -196 71 -165 T121 -175 Q95 -135 61 -150 T0 -153Z',hor(0,118,'5a3034','84433e','986344','6b3437'))
 curve([1,-157,54,-179,56,-120,105,-161],'cd966a',1.35)
 pop()
 loopIron(-61,-3,122,31,dark,'a38c68',8)
 if(lamp){
  halo(1,-81,121,106,'f6ae62',.24)
  line([-53,-144,-101,-114,-101,-81],dark,3)
  brassLamp(-101,-67,.76)
 }
 for(let i=0;i<7;i++)strand(rand(-71,72),rand(1,26),rand(36,155),rand(-19,30),pick([mossy,ivyCool]),.72)
 hail(-65,-92,140,482,'d2b897','172133',287)
 pop()
}
function millBridge(){
 // Interior of the gorge. The water behind the span is separated from the foreground river.
 for(let [x,y] of [[253,671],[1371,663],[63,702],[2256,764]]){
   for(let j=0;j<17;j++){
    let u=x+rand(-122,128)
    spruce(u,y+rand(-23,147),rand(82,358),rand(9,55),pick(['213443','263745','2c3e4b']),'9e7f58',1.3)
   }
 }
 for(let q of [[1475,743,.943,1],[2098,723,1.364,-1],[-758,680,1.119,1]])lodge(...q)
 for(let q of [[1967,648,.88],[2346,779,.632],[-462,704,.815]])lanternPier(...q)
 // A broken retaining wall, mirrored in the water behind the upper stream.
 for(let [x,y,w,h] of [[-903,670,678,379],[1198,727,538,266],[1788,701,689,291]]){
  blockWall(x,y,w,h,'313f4a','6c6a5d',19)
  for(let u=x;u<x+w;u+=148){
   local(u,y)
   pathD('M16 279 V95 Q16 45 76 9 Q131 40 131 95 V279Z',vert(41,212,'202e39','29394b','3f535e'),'61605a',4)
   for(let i=-3;i<=3;i++){
     line([76+i*15,77-40*Math.sqrt(1-i*i/16),76+i*15,194],'28333f',6)
   }
   merlon(-4,6,153,14,'292e38','7c6e55')
   for(let j=0;j<4;j++)strand(rand(0,146),rand(-16,7),rand(41,177),rand(-27,23),mossy,.83)
   pop()
  }
  for(let u=x;u<x+w;u+=21)thicket(u,y-7,29,13,14,pick([ivyWarm,mossy]),.88)
 }
 for(let q of [[319,1043,457,399],[127,966,329,343],[1425,1067,458,289],[-343,1049,520,317],[1963,1073,599,337]])scar(...q,['435867','394657','554c4b','ba895a'])
 local(799,475)
 let dark='182e3a',air='374a54',brass='a57b58',edge='d4a471'
 // Load-bearing riveted spans, open centre, alternate steel and weathered copper.
 for(let side of [-1,1]){
  local(0,0,0,side,1)
  function archRise(u){return 51+u*u*(129+110*u)}
  let r=419,n=18
  for(let j=0;j<n;j++){
    let a=r*j/n,b=r*(j+1)/n,h=archRise(j/n),k=archRise((j+1)/n)
    let ink=j%4===0?dark:air
    line([a,20,b,k-3],ink,2.56)
    line([b,21,a,h-3],ink,2.88)
    line([a,18,a,h],dark,j%4===0?9:4.8)
    line([a-2,18,a-2,h],brass,1.3)
    if(j>7&&j%2===0)circle(a,h-19,4.94,dark,brass,1.13)
    if(j>8&&j%4===0){
     for(let z=0;z<5;z++)line([a,z*18+32,b,z*18+32],air,2.1)
    }
  }
  for(let m=0;m<3;m++){
    let last=0,v=51+m*15
    for(let i=1;i<=84;i++){
      let x=r*i/84,y=archRise(i/84)+m*15
      line([last,v,x,y],dark,m===0?11:m===1?5:9)
      line([last,v-4,x,y-4],brass,m===1?1:2)
      if(i%3===0)circle(x,y,2.25,brass)
      last=x;v=y
    }
  }
  for(let j=0;j<3;j++){
    let u=j*133+41,v=archRise(u/r)
    line([u,v+31,u,v+84],dark,1.5)
    brassLamp(u,v+99,.758,.037*j,j===2)
  }
  chainCurve(0,-56,r,-151,66,dark,brass,84)
  chainCurve(0,-49,r,-129,61,dark,brass,83)
  for(let j=0;j<13;j++){
   let u=j/13,x=u*r
   line([x,-56-95*u+264*u*(1-u),x,3],air,j%3?1.48:2.72)
  }
  for(let j=0;j<4;j++)merlon(j*137,22,142,14,'243240',brass)
  rect(0,-2,540,11,vert(-2,12,edge,'453836',dark))
  loopIron(.0,-4,433,23,dark,'b29672',30)
  for(let j=0;j<8;j++){
   let x=rand(152,399)
   thicket(x,19,17,8,8,mossy,.66)
   strand(x,19,rand(17,131),rand(-13,28),mossy,.61)
  }
  pop()
 }
 // Raised copper centre crest with the path of the stream picked out in gold.
 circle(0,55,38,dark,'796448',3);circle(0,55,32,'354551',edge,1.92)
 for(let i=0;i<8;i++){
   local(0,55,i*tau/8)
   pathD('M0 1 Q9 -10 0 -29 Q-6 -12 0 1','736151','d0a474',1.3)
   pop()
 }
 circle(0,55,5,'f0bd68')
 for(let s of [-1,1]){
   line([s*21,0,s*21,-86],dark,3)
   brassLamp(s*21,-83,.595)
 }
 damTower(-427,0,-1,.889,true);damTower(427,0,1,1.105,false)
 pop()
 g.save();g.globalCompositeOperation='source-atop'
 rect(ox,oy,W,H,vert(105,809,'66697817','8ca7a516','8eaea729','7398a84b','6791a574','75a0acb7'))
 g.restore()
 g.save();g.globalCompositeOperation='destination-in'
 rect(ox,oy,W,H,vert(771,257,'ffffff','ffffffdc','ffffff66','ffffff00'));g.restore()
}


function cellArch(x,y,s,side){
 local(x,y,0,s*side,s)
 let dark='1a2730',lit='cfa066',mid='6a6553'
 blockWall(-26,0,52,432,'334249','a28468',18)
 merlon(-33,17,66,15,dark,lit)
 merlon(-29,399,58,23,dark,mid)
 for(let a of [-17,0,17]){
  line([a,27,a,363],dark,7);line([a-3,24,a-3,363],'686156',1.51)
 }
 pathD('M0 136 Q38 19 162 7 L0 4Z',null,dark,11)
 pathD('M-4 136 Q38 16 164 3',null,lit,1.43)
 pathD('M9 148 Q57 21 174 14',null,mid,1.63)
 for(let j=0;j<4;j++){
  let v=20+j*12
  curve([8,82-j*13,14,15,v+48,14],dark,3.1)
 }
 pathD('M32 69 Q40 6 84 34 Q71 60 32 69',dark,mid,1.4)
 pathD('M43 58L53 35L73 37Z',lit)
 line([-7,0,-7,-69],dark,6)
 brassLamp(-7,-69,.918)
 for(let j=0;j<7;j++){
  let u=rand(-38,86),h=rand(53,201)
  strand(u,5,h,rand(-36,32),pick([ivyAmber,ivyCool]),.734)
 }
 pop()
}
function lanternCourt(){
 local(-289,342)
 let dark='202634',lip='886442'
 for(let s of [-1,1]){
  local(0,0,0,s,1)
  // Split vault and hammered metal fretwork, open to sky.
  for(let j=0;j<7;j++){
   let f=(j+1)/7
   curve([0,-129,70*f,-35,184*f,-42,314*f,4],alpha('222c35',.83),j==6?13:2.4)
  }
  curve([0,-131,70,-38,182,-47,315,0],lip,2.5)
  pathD("M1 6 V-106 Q42 -24 171 6Z",vert(-112,121,'3d4747','646459','252e33'),dark,2.65)
  rect(0,0,322,11,dark);rect(0,-2,325,2,lip)
  for(let j=0;j<3;j++){
   let w=rand(59,128),a=j*104
   thicket(a,1,w*.76,14,37,pick([ivyWarm,ivyAmber]),.876)
   bunch(a,4,w,rand(24,85),pick([ivyWarm,ivyCool]),.816)
  }
  cellArch(284,10,1.,-1)
  chainCurve(0,-18,249,1,51,dark,lip,57)
  for(let i=0;i<13;i++){
   local(157+i*6,33,.093)
   let h=213-i*5+sin(i*.64)*23,inc=sin(i*.956)*.41+.52
   poly([0,0,7,-1,4,h+13,-2,h],vert(0,h,mixc('341922','884837',inc),'693332',mixc('48222e','a95237',inc)))
   if(i==1||i==11)line([0,4,-1,h-4],'9a6843',2.11)
   line([1,h-18,5,h-14],'a47a46',1.9)
   pop()
  }
  pop()
 }
 line([0,-112,0,-163],dark,5)
 circle(0,-148,9,lip,dark,2)
 pop()
}
function spillway(x,y){
 local(x,y)
 let dark='1d2b36',lip='8c795e',glass='74868a',copper='5a5749'
 // Low, offset pumping house. Retain an open dark shape beneath the real-time wheel.
 blockWall(-265,-53,533,277,'33363b','957056',19)
 merlon(-279,-32,553,16,dark,'97765a')
 rect(-166,-33,349,245,vert(-31,249,'192533','36404c','30414b'))
 for(let a of [-221,221]){
  blockWall(a-32,-21,64,281,'36323a','b19772',19)
  merlon(a-38,9,76,17,dark,lip)
  line([a-19,17,a-19,211],dark,5)
  for(let i=0;i<5;i++)strand(a+rand(-39,53),rand(-51,-25),rand(99,204),rand(-57,33),mossy,.823)
 }
 for(let k=-3;k<4;k++){
  local(k*68+4,-65)
  let a=abs(k),h=148-a*14
  rect(-34,-h,68,h,vert(-h,h,dark,'39383a','483f37'))
  pathD('M-34 -'+h+' L21 -'+(h+56)+' H34 V-'+(h-1)+'Z','303d45',dark,4)
  line([-43,8-h,20,-h-57,40,-h-57],dark,6)
  line([-42,4-h,20,-h-60,41,-h-60],lip,1.6)
  for(let j=0;j<5;j++){
   let t=-30+12*j,n=h+50*j/5
   let glow=k%3===0&&j>=2
   rect(t,-n+4,10,n-6,vert(-n,n,glow?'8b573e':'364659',glow?'e1a968':glass,glow?'f5c77d':'748585','495356','2f3c47'))
   for(let i=1;i<=10;i++){
    let y=-10-i*16
    if(-y>n-6)break
    rect(t,y,10,1.9,dark)
    if(chance(.16))rect(t,y+2,10,14,alpha(dark,rand(.19,.48)))
   }
  }
  for(let i of [-32,31])rect(i,-h,5,h,dark)
  line([-30,0,-32,-h+7,32,-4,32,-h+3],dark,3)
  if(k%3===0)halo(10,-h*.63,67,103,'e78e3e',.216)
  pop()
 }
 loopIron(-238,-51,476,31,dark,lip,30)
 for(let q of [[-187,-49],[185,-49]]){
  let [u,v]=q;line([u,v,u,v+51],dark,2.48)
  brassLamp(u,v+70,.912)
 }
 for(let j=0;j<13;j++){
  let u=rand(-264,265)
  thicket(u,-49,rand(22,58),10,22,pick([mossy,ivyWarm]),.731)
  strand(u,-44,rand(32,175),rand(-33,46),ivyCool,.689)
 }
 hail(-224,-213,452,451,'ddbe93','232235',476)
 pop()
}
function springCourt(){
 lanternCourt()
 spillway(2112,631)
 for(let [x,y,span] of [[-1637,476,321],[-887,558,309],[1439,622,249],[3305,739,244],[4039,686,306]]){
   // The light strings hang from individually anchored catenary posts.
   for(let [base,v] of [[x,y],[x+span,y-61]]){
     let len=953-v
     local(base,v)
     let brass='916d4b'
     blockWall(-13,len-157,26,187,'343038','937457',12)
     merlon(-21,len-157,42,9,'232732',brass)
     rect(-5,-23,10,len-127,hor(-5,10,'162433','655143','1c232d'))
     for(let a of [-15,3,12,len-175])merlon(-8,a,16,3,'222b30',brass)
     line([0,-18,0,-40],'262731',3)
     poly([-5,-33,0,-54,6,-33,0,-22],'332c30',brass,1.32)
     strand(0,1,rand(39,107),rand(-29,41),ivyAmber,.755)
     pop()
   }
   chainCurve(x,y,x+span,y-61,44,'26323c','76543d',54)
   for(let k=0;k<4;k++){
    let u=.2*(k+1),h=y-u*61+176*u*(1-u),b=x+u*span,z=rand(22,56)
    line([b,h,b,h+z],'232b33',1.95)
    brassLamp(b,h+z+5,k==1?.831:.532,-.046,k==3&&x>0)
   }
 }
}


function stoneLanding(){
 let dark='151f29',rust='876747',rim='deb07b'
 // Old water returns pass by the wheel. A missing end exposes a pair of keyed blocks.
 for(let [a,y,span,d] of [[-1147,791,314,1],[394,781,311,1],[1581,711,389,-1],[2542,717,291,-1],[3998,765,254,1],[4920,656,384,1]]){
  local(a,y,0,d,1)
  for(let i=0;i<span;i+=112){
   local(i,0)
   pathD('M0 0 V310 H22 V97 Q22 49 59 32 Q96 51 96 97 V310 H113 V0Z',vert(0,238,'35373d','272c35','202632','202533'),dark,3.2)
   pathD('M19 119V94 Q19 49 58 27 Q99 51 99 97 V119',null,'605747',2.34)
   for(let s of [-1,1]){
    local(58,34,.0,s,1)
    for(let j=0;j<6;j++){
      let u=j/5
      line([37*sin(u*1.571),61*(1-cos(u*1.571)),51*sin(u*1.571),80*(1-cos(u*1.571))-15],dark,1.46)
    }
    pop()
   }
   merlon(-2,11,117,13,'252833',rust)
   blockWall(-8,13,28,256,'292933','836c50',17)
   for(let z of [48,113,120])merlon(-11,z,34,5,dark,'595143')
   pop()
  }
  for(let j=0;j<21;j++){
    let x=rand(3,span)
    thicket(x,-2,rand(9,34),rand(7,18),9,pick([ivyAmber,mossy]),.68)
    if(j%2)strand(x,0,rand(11,135),rand(-17,22),mossy,.741)
  }
  for(let a of [4,113,220]){
   line([a-1,0,a-1,-68],dark,5);line([a-3,-23,a-3,-67],rust,1.29)
   if(a<207)chainCurve(a,-55,107+a,-55,17,dark,rust,18)
  }
  if(a>1000&&a<3000)brassLamp(113,-71,.718,.022,true)
  pop()
 }
 // Arched entrance behind the guardian. Short, copper tipped finials.
 for(let i of [-1,1]){
  local(-314+i*244,803,0,-i,1)
  for(let j=0;j<3;j++){
    local(14+j*33,0)
    let y=-30-j*30
    blockWall(-4,y,39,133-y,'39343a','786148',16)
    merlon(-6,y,41,13,dark,rust)
    poly([7,y-12,13,y-22,15,y-33,18,y-22,21,y-12],rust)
    pop()
  }
  for(let j=0;j<18;j++){
   let u=rand(7,116)
   thicket(u,640-803-u*.35+126,26,13,17,pick([burnt,mossy,ivyWarm]),.86)
  }
  pop()
 }
 for(let [a,y] of [[-1002,759],[451,722],[1492,757],[2775,762],[3328,796],[4456,761]]){
   local(a,y,0,.821)
   pathD('M -22 97 H20 L12 60 L8 -36 H-11 L-13 60 Z',hor(-14,25,dark,'514843',dark),dark,3.92)
   for(let u of [-34,-19,57,74,91])merlon(-22,u,44,6,dark,rust)
   circle(0,-91,46,null,dark,8.76)
   circle(0,-91,38,null,rust,1.76)
   for(let i=0;i<4;i++){
     local(0,-91,i*pi*.5)
     pathD('M-7 -8 L0 -49 L7 -8 L0 9Z','4f4140',rust,1.6)
     line([0,-4,0,-38],rim,.84);pop()
   }
   circle(0,-91,6,'e3ae68',dark,2.8)
   for(let i=0;i<5;i++)strand(rand(-37,26),rand(-134,-126),rand(23,111),rand(-38,51),mossy,.62)
   pop()
 }
 edgeReturn()
 g.save();g.globalCompositeOperation='destination-in'
 rect(ox,oy,W,H,vert(936,182,'ffffff','ffffffb4','ffffff00'));g.restore()
}


function boxBorders(){
 let metal='18232c',lip='8e6d4c'
 for(let [x,y,r] of [[-779,914,74],[-118,945,92],[318,880,54],[633,889,47],[1770,852,69],[2497,901,61],[3024,921,79],[3768,896,48],[3996,932,99],[5462,899,55],[5906,931,79]]){
  let cool=x>479&&x<2921
  local(x,y,0,.892)
  blockWall(-r,-7,2*r,98,'2d2b31','756b56',13)
  merlon(-r-6,-6,2*r+12,8,metal,lip)
  for(let j=-1;j<2;j++){
   let u=j*r*.675
   pathD('M'+(u-7)+' 14 l7 -6 l7 6 -7 14 Z','1d212a','5b493e',1.39)
   circle(u,16,1.93,lip)
  }
  for(let j=0;j<12;j++){
   let a=rand(-r,r)
   thicket(a,-18,26,16,21,pick(cool?[mossy,ivyCool]:[ivyWarm,mossy]),.894)
   if(chance(.5))strand(a,-13,rand(41,88),rand(-24,23),mossy,.719)
  }
  for(let j=0;j<11;j++){
   let h=rand(26,79),a=rand(-r,r),b=rand(-17,17)
   curve([a,-11,a,-h,a+b,-h-4],'455046',1.29)
   let leaves=cool?['7b8a96','bdc4c5','455263']:['ae5242','b46b49','6e322e']
   for(let s=0;s<5;s++)oval(a+b+cos(s*1.26)*3,-h-5+sin(s*1.26)*3,rand(2.,5.),rand(2.4,3.4),pick(leaves),null,.0,s*.92)
   circle(a+b,-h-5,1.29,'b69861')
  }
  for(let j=0;j<47;j++){
   let u=rand(-r,r)
   line([u,0,u+rand(-7,12),rand(2,73)],alpha('121822',rand(.047,.353)),rand(.68,3.1))
  }
  pop()
 }
 // Broken pattern of handrails, leaving the boss landing and gaps readable.
 for(let [x,y,n] of [[-1327,926,3],[-27,943,3],[1909,852,2],[2661,904,4],[3399,920,2],[5131,921,2],[5724,931,2]]){
  railing(x,y,n,.74,true)
  for(let i=0;i<n;i++){
    let u=x+i*73
    chainCurve(u,y-51,u+71,y-53,16,metal,'8e7150',19)
    if(i%2)strand(u,y-55,74,33,ivyWarm,.71)
  }
 }
}


function hangingMoss(){
 for(let [a,b,h] of [[-1127,183,1038],[814,1194,962],[1541,2077,967],[2796,3412,1033],[3932,7203,1039]]){
  for(let x=a;x<b;x+=rand(105,293)){
    let u=rand(-7,11),deep=rand(71,169)
    let pal=x>600&&x<2100?ivyCool:pick([mossy,ivyAmber])
    for(let k=0;k<3;k++){
     let v=rand(-42,41)
     strand(x+v,h+u,rand(.37,1)*deep,rand(-38,43),pal,.919)
    }
    thicket(x,h+u+4,37,10,25,pal,.81)
    if(chance(.284)){
     chainCurve(x-39,h+6,x+52,h+3,33,'161d25','504135',19)
     circle(x-39,h+6,5,'141921','60523a',1.8)
    }
  }
 }
}


function frameLeaves(){
 for(let [x,y,s] of [[-1099,92,1],[396,92,-1],[1787,78,-1],[2877,109,1],[4341,141,-1],[6637,64,1],[8134,121,-1]]){
  local(x,y,0,s,1)
  for(let i=0;i<4;i++){
   let u=rand(12,201)
   strand(u,u*.21+rand(-81,-24),rand(136,265),rand(-97,103),inkLeaf,rand(1.22,1.91))
  }
  wood(0,1,.207,228,26,4,inkLeaf,1.91)
  pop()
 }
}
