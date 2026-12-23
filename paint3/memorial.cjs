// Independent vistas at four more depths. Coordinates are projected cm.
// The structures are composed for their own sight lines, not tiled panels.
Object.assign(tiers,{
 bastion:[2.285,693,23,2900,986,1.41,912423,'coast'],
 crossing:[1.68,-903,97,3880,982,1.34,456173,'galleries'],
 hart:[1.173,-645,244,540,819,1.74,78474,'garden'],
 grove:[1.313,-1518,154,6640,968,1.18,394020,'garden']
})
function tatter(x,y,len,width,tip,swatch){
 local(x,y,0,len/100,width/20)
 pathD('M0 0 Q15 7 45 1 T100 -3 Q90 1 86 5 L97 5 Q73 9 58 17 Q41 21 16 15 L0 15 Z',swatch)
 pathD('M0 0 Q15 7 45 1 T100 -3',null,tip,1.15)
 pathD('M2 3 L9 5 L7 13 L2 13 Z',alpha(tip,.32))
 pop()
}
function keep(x,y,s,tiers,sky,rose){
 local(x,y,0,s)
 let hi='ffcc92',mid=mixc(sky,'f99c6e',.28),sh=mixc(sky,'2d2435',.32)
 let w=rand(26,36)
 for(let j=0;j<tiers;j++){
  let base=-j*48
  let half=w-j*2.6
  let top=base-54
  rect(-half,top,2*half,j===0?181:54,hor(-half,2*half,sky,sh,sky,mid))
  rect(half*.623,top,half*.343,52,alpha('ffb369',.205))
  for(let p=-half+2;p<half-8;p+=9){
   rect(p,top+11,3.2,12,alpha('191626',.543))
   if(chance(.226))rect(p,top+14,3,8,alpha(hi,.64))
  }
  for(let i=0;i<24;i++){
   let u=rand(-half,half-4)
   rect(u,top+rand(6,42),rand(1,6),rand(.41,2.3),alpha(pick([hi,sh]),.15))
  }
  rect(-half-4,top,2*half+8,6,sh)
  rect(-half-2,top+2,half*2+2,1.1,alpha(hi,.37))
  for(let i=-half;i<half;i+=6)rect(i,top+5,3.8,4,sh)
  let ridge=j==tiers-1?half*rand(1.84,2.73):18
  g.beginPath();g.moveTo(-half-8,top)
  g.quadraticCurveTo(-half*.47,top-7,-3,top-ridge)
  g.lineTo(3,top-ridge);g.quadraticCurveTo(half*.49,top-7,half+8,top)
  g.closePath();paint(sh)
  curve([2,top-ridge,half*.49,top-7,half+8,top],alpha(hi,.72),1.26)
  line([-half-7,top,half+8,top],alpha(hi,.49),.87)
  if(j===tiers-1){
   line([0,top-ridge+3,0,top-ridge-39],sky,2.4);circle(0,top-ridge-8,3.6,sh)
   tatter(1,top-ridge-36,rand(37,66),14,'ffd9a9',rose)
  }
 }
 pop()
}
function bastion(){
 // A receding mountain stronghold, broken into stepped silhouettes.
 let blue='423945',terra='704449',light='edac75'
 for(let row=0;row<2;row++){
  let col=row===0?'97655b':'654450',cx=2043-row*177
  for(let j=0;j<112;j++){
   let x=cx+rand(-602,489)
   let d=(x-cx)/370
   let y=593+min(131,d*d*152)+rand(-36,7)+row*38
   let w=rand(12,29),hi=rand(11,44)
   let wall=mixc(col,'efad79',rand(.04,.292))
   rect(x,y-hi,w,hi+198,wall)
   poly([x-2,y-hi,x+w*.44,y-hi-15,x+w,y-hi-8,x+w+3,y-hi],col)
   line([x+w*.44,y-hi-15,x+w+3,y-hi],alpha('ffdc99',.56),.87)
   for(let u=x+2;u<x+w-3;u+=6)if(chance(.47))rect(u,y-hi+5,1.82,4,alpha('ffd782',.689))
  }
  for(let j=0;j<14;j++){
   let u=rand(-417,381)
   keep(cx+u,616+u*u*.000588+row*38,rand(.163,.464),ir(1,3),col,'893b36')
  }
 }
 // The two tallest towers do not compete with the sun or the sword on the islet.
 let top=x=>714-185*exp(-(((x-1878)/306)**2))-23*noise(.029*x,41.62)
 for(let j=0;j<4;j++){
  let x=[1746,1809,1936,2063][j]
  keep(x,top(x)-69,[.68,1.023,.644,.613][j],[2,3,2,2][j],'724650','903833')
 }
 for(let i=0;i<67;i++){
  let x=rand(1323,2439),y=top(x)-rand(9,49),h=rand(9,31)
  poly([x,y+6,x+6,y-h,x+rand(14,32),y-h-3,x+55,y+7],blue)
  rect(x+9,y-h+4,39,h+66,terra)
  line([x+6,y-h,x+21,y-h-3],light,.8)
 }
 for(let x=1233;x<2680;x+=rand(10,23)){
  let y=top(x)
  let w=rand(31,84)
  let c=mixc('3b3446','ac6654',rand(.173,.826))
  poly([x,y,x+w*.78,y-8,x+w,y+46,x+w*.45,y+218,x-15,y+298,x-5,y+72],vert(y,243,c,'58404e','494052'))
  for(let j=0;j<4;j++)line([x+rand(1,w*.71),y+8,x+rand(0,w*.5),y+rand(37,133)],alpha('ffb574',.22),rand(.49,2.5))
  if(chance(.437))spruce(x,y+15,rand(14,68),rand(6,15),blue)
 }
 for(let i=0;i<17;i++){
  let x=1530+i*48,y=top(x)
  let h=ir(12,47)
  let wall=mixc('422e43','985d51',rand(.23,.872))
  rect(x,y-h,49,h+21,vert(y-h,h+21,wall,alpha('584155',0)))
  poly([x-2,y-h,x+16,y-h-13,x+42,y-h-12,x+49,y-h],blue)
  line([x+16,y-h-13,x+42,y-h-12,x+49,y-h],alpha('f8b965',.53),1)
  for(let j=0;j<3;j++)for(let u=2;u<46;u+=6)rect(x+u,y-h+6+j*6,2,3,chance(.31)?'f8bb78':'4f3443')
  if(i%4===0)keep(x+49,y-h+18,rand(.245,.377),1,wall,'8d3831')
 }
 for(let p of [[2103,538,6],[2163,596,3.5],[1741,554,3.1]]){
  let [x,y,w]=p
  for(let i=0;i<23;i++)curve([x+rand(-w,w),y+rand(0,34),x+rand(-8,6),y+100,x-7,y+192],alpha('ffddbb',rand(.08,.19)),rand(.45,1.16))
 }
 // A thin stone viaduct dissolving into the gold below the distant fortress.
 for(let i=0;i<8;i++){
  let x=2134+i*76,y=587+i*1.64
  rect(x,y,8,225,'755059')
  pathD('M'+x+' '+y+'h79v99q-6 -67 -39 -77q-29 5 -40 77Z','755059')
  line([x,y,x+79,y+1.64],light,2)
  if(i%3===2)keep(x+4,y+1,.223,1,'714757','873932')
 }
 g.save();g.globalCompositeOperation='source-atop'
 rect(ox,oy,W,H,vert(202,599,'e7b9932d','dc90752e','dd9b7e56','d08b727a','fdb2848d'));g.restore()
}


// An unbroken true arch visible through a gap in the trees. Fitted voussoirs,
// blue wet spandrel, staggered warm windows, receding caps over each support.
function aqueduct(x,y,R,s,wooden){
 local(x,y,0,s)
 let H=R*.589,stone='29313b',low='182333',warm='98816a',rim='a09277'
 function pos(i,h){return [R*cos(i),h-H*sin(i)]}
 function at(i,d){return [(R+d)*cos(i),-(H+d)*sin(i)]}
 function arc(d,c,w){
   let p=[]
   for(let j=0;j<=112;j++)p.push(...at(pi*j/112,d))
   line(p,c,w)
 }
 for(let j=0;j<57;j++){
  let a=pi*j/57,b=a+pi/57+.0016
  let p=[...at(a,-9),...at(a,44),...at(b,44),...at(b,-9)]
  poly(p,mixc(stone,'636366',rand(.07,.67)),stone,.88)
  let t=rand(.17,.732)
  line([...at(a,-1),...at(a+t*pi/57,1)],alpha(rim,rand(.28,.79)),rand(.9,2.37))
  poly([...at(a,-9),...at(b,-9),...pos(b,10),...pos(a,10)],low)
  for(let k=0;k<3;k++){
    let a1=rand(a,b),d=rand(8,38)
    line([...at(a1,d),...at(a1+.006,d-4)],alpha(stone,.421),1.9)
  }
 }
 arc(-1,rim,1.9);arc(3,'161e2c',3.9);arc(38,'151c27',6);arc(35,'796958',1.7)
 for(let side of [-1,1]){
  local(0,0,0,side,1)
  let w=R+128
  rect(R-8,-8,w-R+24,369,hor(R-11,w-R+18,'1a2430','3d4147','28333e'))
  for(let i=0;i<11;i++){
   rect(R-5,i*19,w-R+14,2,'192336')
   for(let k=0;k<4;k++)rect(R+14+i%2*12+28*k,i*19,1.1,19,low)
  }
  for(let j=0;j<=3;j++)rect(R-.3*j,-8-j*5,124-j*6,5,j%2===0?low:'605955')
  let p=[]
  for(let i=0;i<=74;i++){
   let u=pi/2*i/74
   p.push(...at(u,39))
  }
  poly([...p,0,-H-57,w,-H-17,w,31,R+39,27],vert(-H-48,211,stone,'41484b',low))
  for(let j=0;j<8;j++){
    let d=R*(.389+j*.114)
    let h=H+49-(d/R)*29
    let end=d<R+44?-(H+43)*sqrt(max(0,1-((d-9)/(R+44))**2)):49
    let ht=h+end-9
    if(ht>19){
     let w0=d<R+44?17:23
     pathD('M'+(d-w0*.5)+' '+(end-3)+'v-'+(ht-w0*.5)+'q'+(w0*.5)+' -'+w0+' '+w0+' 0V'+(end-3)+'Z',low)
     line([d+w0*.49,end-5,d+w0*.49,-h+w0],alpha(rim,.554),1.34)
    }
  }
  for(let i=0;i<256;i++){
    let d=rand(.23*R,w),b=-H-44+(d/R)*29
    let end=d<R+44?-(H+48)*sqrt(max(0,1-(d/(R+44))**2)):0
    if(end>b+7)rect(d,rand(b,end),rand(1,8),rand(.75,2),alpha(pick([rim,low]),.257))
  }
  line([-1,-H-50,w,-H-14],low,9);line([0,-H-55,w,-H-19],warm,2.2)
  line([0,-H-68,w,-H-32],low,4.7);line([0,-H-71,w,-H-35],rim,1.6)
  for(let u=13;u<w;u+=13){
   let v=-H-54+36*u/w
   rect(u,v-16,3.31,18,low)
   if((u-13)%52===0){rect(u-2,v-25,7.55,28,stone);rect(u-3,v-26,9.55,4,low);circle(u+1.5,v-29,3,stone)}
  }
  for(let i=0;i<31;i++){
   let u=rand(R*.29,w),v=-H-39+36*u/w
   thicket(u,v,rand(8,29),rand(4,14),10,pick([shade,mossy]),.614)
   if(i%2===0)strand(u,v,rand(17,117),rand(-23,14),mossy,.5)
  }
  if(wooden)lanternPier(R+32,-H-23,side>0?1.071:.841)
  pop()
 }
 for(let u of [-177,117]){
   let v=-H-81+abs(u)/R*28
   rect(u-1,v-81,3,92,stone)
   tatter(u,v-82,38,30,'ffc678','7e403a')
   let a=rand(12,26)
   curve([u,v-56,u+a,v-26,u+a*1.38,v+2],stone,1.48)
 }
 pop()
}
function lanternPier(x,y,s){
 local(x,y,0,s)
 const wood='2a2830',gold='b27a47'
 rect(-48,-34,96,33,'362f31')
 rect(-38,-127,76,124,hor(-38,76,'2c2c35','54403a','362d35'))
 for(let j=0;j<4;j++){
   let u=-34+18*j
   rect(u,-113,12,52,vert(-113,52,'c87a42','efbf75','b66d39'))
   for(let a=0;a<5;a++)line([u,-104+a*9,u+12,-104+a*9],wood,1.24)
   rect(u+5,-114,1.3,53,wood)
 }
 for(let v of [-131,-47,-32,-11]){
   rect(-46,v,92,6,wood);rect(-44,v,91,1.4,gold)
 }
 for(let k=0;k<2;k++){
   let v=-121-k*48,sz=k===0?68:44
   if(k===0)rect(-25,-179,50,55,wood)
   pathD('M-'+sz+' '+(v-12)+'Q-28 '+(v-11)+' -9 '+(v-48)+'L9 '+(v-48)+'Q28 '+(v-11)+' '+sz+' '+(v-12)+'L35 '+(v+1)+'H-35Z','1e2431',wood,1.4)
   curve([-sz,v-12,-12,v-23,-8,v-48],gold,2)
   curve([sz,v-12,12,v-23,8,v-48],gold,2)
   line([-sz,v-13,0,v-6,sz,v-13],alpha('eaaf6d',.57),1)
   for(let j=0;j<8;j++)rect(-31+9*j,v+1,4,6,wood)
 }
 line([0,-212,0,-244],wood,4);circle(0,-226,7,wood);circle(0,-233,5,gold)
 halo(1,-85,117,83,'ff9b40',.28)
 for(let u of [-56,55]){
  line([u,-127,u,-107],wood,1.7)
  oval(u,-101,4.5,7,'ffb753');rect(u-2,-92,4,12,'984630')
 }
 pop()
}
function crossing(){
 aqueduct(826,805,444,.907,true)
 // Shades cover the lowest arches, openings above water remain clear.
 for(let [x,y] of [[263,681],[1321,633],[99,612],[2207,582]]){
   for(let j=0;j<18;j++){
    let u=x+rand(-122,128)
    spruce(u,y+rand(-23,147),rand(82,358),rand(9,55),pick(['213443','263745','2c3e4b']),'9e7f58',1.3)
   }
 }
 // Main timber lodge built off axis behind the waterwheel.
 for(let q of [[1478,740,1.13,1],[2046,604,1.315,-1],[-738,751,1.211,1]])lodge(...q)
 for(let q of [[1934,643,.78],[2318,650,.651],[-425,687,.89]])lanternPier(...q)
 g.save();g.globalCompositeOperation='source-atop'
 rect(ox,oy,W,H,vert(204,687,'89969a12','84abb029','65899b27','65869a61'))
 g.restore()
}


// A verdigris garden guardian. Its silhouette and antler forks are drawn
// from smooth contours; small accents are lit only from the clearing.
function guardian(x,y,s){
 local(x,y,0,s)
 let dark='18202c',base='324148',edge='c58d4d',leafG='85907c'
 for(let j=0;j<7;j++){
   let n=[258,207,201,199,203,223,261][j],v=j*23
   rect(-n*.5,v,n,24,hor(-n*.5,n,'282c37','53443c','252c37','404849'))
   rect(-n*.5,v,n,3,alpha(leafG,.525));rect(-n*.5,v+19,n,4,dark)
 }
 for(let j of [-1,1]){
   rect(j*62-7,9,14,123,dark);line([j*62+6,15,j*62+6,116],'a17a53',1.4)
   let p=j*64
   pathD('M'+p+' 30l-10 35 10 31 10 -31Z','554e49',dark,2)
   }
 for(let j=0;j<22;j++)rect(rand(-43,48),rand(16,72),rand(1,2),rand(6,19),alpha(edge,.19))
 // A bronze curb supports all four hooves.
 for(let i=0;i<2;i++){
   let a=119-i*8,y0=-3-i*5
   rect(-a,y0,a*2,5,hor(-a,a*2,'584637','96764f','47504c','917049'))
   rect(-a,y0,a*2,1.7,alpha('efd69b',.69))
 }
 for(let a of [-67,0,67]){
   circle(a,43,21,'222632','9e7449',2)
   for(let i=0;i<8;i++){
     local(a,43,i*tau/8)
     pathD('M0 -4Q-6 -10 0 -17Q6 -10 0 -4Z',alpha(i%2?'9b6d47':'beb07d',.92))
     pop()
   }
   circle(a,43,4.6,edge,dark,1)
 }
 local(-3,-4)
 // Back pair of hooves and tail.
 pathD('M-64 -139 L-70 -81 -84 -53 -101 -5 -87 -5 -68 -45 -41 -65 -16 -114Z M20 -131 L24 -71 11 -8 4 -4 22 -4 38 -58 51 -87 42 -126Z',dark)
 pathD('M-61 -112 Q-87 -141 -98 -171 Q-75 -165 -54 -147Z',base,dark,2)
 let body='M-74 -136 Q-59 -174 -19 -162 C31 -152 46 -169 63 -206 Q73 -230 65 -257 Q85 -254 89 -246 L104 -250 Q120 -238 128 -216 L119 -208 Q109 -209 99 -217 L93 -211 C85 -181 95 -159 63 -121 L54 -96 Q48 -76 59 -56 L69 -16 79 -4 60 -4 44 -45 27 -81 16 -104 Q-9 -99 -31 -108 L-44 -85 -39 -62 -42 -14 -34 -4 -53 -5 -53 -46 -72 -86 Q-83 -112 -74 -136Z'
 let mold=pathD(body,lin(-64,-192,96,-91,'202532','485656','293742','566259','34313a'),dark,2)
 pathD('M-66 -133 Q-54 -160 -18 -157 Q43 -146 61 -191 Q41 -139 -14 -139 Q-43 -146 -66 -133Z','617369')
 pathD('M88 -214 Q75 -171 42 -127 L52 -143 48 -111 Q83 -161 88 -214Z','6a7460')
 pathD('M36 -142 Q22 -122 43 -89 L51 -72 47 -94 51 -100 41 -102 45 -126Z',dark)
 pathD('M84 -244 L99 -248 110 -237 95 -239Z',leafG)
 pathD('M98 -241 L89 -261 109 -255Z',dark)
 circle(105,-235,2.82,dark);circle(106,-236,1.45,edge)
 line([63,-189,72,-181,88,-178],edge,3)
 pathD('M89 -177l-7 16 5 8 6 -12Z',edge)
 line([118,-224,127,-218,123,-214],edge,1.5)
 // Patina mottling, worn highlights and a votive cloth.
 g.save()
 g.clip(mold)
 for(let i=0;i<3600;i++){
   let w=rand(-82,137),h=rand(-250,-6)
   rect(w,h,rand(.3,1.7),rand(.6,7),alpha(pick(['98a28c','48827d','b89256','181e27']),rand(.05,.295)))
 }
 for(let i=0;i<3;i++)curve([-80+i*2,-141,-33,-185+i*5,24,-121+i*3,62+i*5,-203],alpha('e3b568',.87-i*.24),2-i*.38)
 pathD('M-60 -167Q-47 -138 -47 -116Q-19 -103 10 -110L27 -176Z',lin(-34,-163,0,-107,'8a4736','57282a','331e2d'),'d7a164',2)
 pathD('M-49 -166L-42 -124L-14 -114L6 -118L17 -164Z',null,'b58850',1.8)
 for(let i=0;i<5;i++){
   local(-15,-137,-.48+i*.29)
   pathD('M0 -3L-3 -9L0 -16L3 -9Z','d4a064')
   pop()
 }
 line([-30,-122,-22,-134,-7,-133,3,-144],edge,1.32)
 for(let j=0;j<3;j++)curve([57+j*4,-194,66,-169,92,-183,110,-168],alpha('edbf7b',.81),2.5)
 curve([48,-64,59,-56,58,-23,78,-8],alpha('dfa953',.87),2)
 curve([-47,-93,-38,-74,-47,-39,-39,-12],leafG,2)
 curve([93,-209,92,-187,86,-152,67,-133],'f5c071',2.7)
 g.restore()
 for(let [a,b] of [[-93,-11],[-45,-12],[15,-10],[66,-12]])line([a-7,b,a+6,b-.3],'b49364',2.7)
 // Main beams and hand placed tines sweep to the left.
 let forks=[
  [91,-244,60,-273,8,-237,-55,-298],[73,-252,48,-276,55,-312,18,-333],
  [47,-289,25,-289,12,-308,5,-320],[31,-262,5,-254,-36,-261,-72,-244],
  [-7,-269,-17,-292,-18,-306,-37,-320],[-23,-276,-60,-277,-70,-286,-87,-303],
  [-36,-285,-81,-304,-58,-322,-88,-337],[71,-257,96,-288,66,-315,109,-340],
  [80,-283,93,-308,124,-286,136,-312],[48,-285,66,-289,63,-332,56,-343]]
 for(let k=0;k<forks.length;k++){
   let f=forks[k],w=k<2?7:3.5
   curve(f,dark,w);curve(f.map((v,i)=>i%2?v-w*.32:v),alpha('d1a166',.73),w*.296)
 }
 for(let [u,v,l] of [[-50,-283,61],[27,-262,29],[102,-299,51]]){
   line([u,v,u,v+l],edge,1.3);circle(u,v+l,3.26,'c79250')
   pathD('M'+u+' '+(v+l)+'l-4 31 6 -2Z','804035')
 }
 pop()

 pop()
}


// Recessed retaining walls. A lane of irregular flood marks follows the tide.
function quay(x,y,w,h,green=true){
 local(x,y)
 rect(-4,-4,w+8,h,'21242c')
 for(let j=0;j<h;j+=25){
  let u=0
  for(;u<w-2;){
   let b=min(w-u,rand(36,96))
   let q=mixc('23252e','636056',rand(.16,.764))
   rect(u+1,j+1,b-2,23,vert(j,21,mixc(q,'978065',.28),q,mixc(q,'0e1823',.54)))
   line([u+2,j+1,u+b*.6,j+1],alpha('b99d6e',.41),rand(.56,1.58))
   for(let k=0;k<8;k++){
     let r=rand(1,b-4),v=rand(1,19)
     line([u+r,j+v,u+r+1,j+v+rand(1,5)],alpha('1b1920',.342),rand(1,2))
   }
   u+=b
  }
 }
 for(let i=-3;i<w;i+=48){
  rect(i,-11,47,14,vert(-11,14,'8a7f67','373131','26303a'))
  if(green&&chance(.679))thicket(i,-4,27,10,12,mossy,.62)
  if(green&&chance(.588))strand(i,-1,rand(29,127),rand(-23,36),shade,.786)
 }
 pop()
}
function grove(){
 quay(-896,795,816,256)

 for(let a of [[-665,784,1.071],[-97,784,1.118],[162,767,.74],[1574,821,.97],[2429,826,1.167],[3129,834,.77],[4732,792,.84]])lanternPier(...a)
 // A ruined cloister at the mill, half covered by ivy.
 for(let [x,y,s] of [[-1211,725,1.013],[1692,693,.784],[2531,733,1.129],[4827,743,1.073]]){
  local(x,y,0,s)
  quay(-235,11,419,247)
  for(let j=0;j<5;j++){
   let u=j*92-218
   let d='1e2731'
   let h=j===4?rand(97,167):207
   rect(u-15,-h,30,h,hor(u-15,31,d,'414147','4c5154','262931'))
   for(let v of [-h,-h+12,-31,-19,-11]){
    rect(u-22,v,44,10,vert(v,10,'977759','393037',d))
    rect(u-18,v+2,36,3,'58514a')
   }
   if(j>=3)continue
   let c=x>2200?'884c2f':'715447'
   rect(u+15,-h+12,62,h-21,vert(-h+13,h-21,d,c,'262530'))
   for(let k=0;k<5;k++){
    let q=u+18+k*12
    rect(q,-146,10,78,vert(-143,78,'82472a','ffc375','ad5c36'))
    rect(q,-101,10,3,d)
    if(k%2===0)rect(q+4,-141,1.41,72,d)
   }
   rect(u+14,-81,63,4,d);rect(u+14,-127,63,4,d)
   for(let k=0;k<87;k++)rect(u+rand(16,76),rand(-154,-69),rand(.72,6),rand(.65,6.74),alpha(d,.169))
   pathD('M'+u+' -172l92 0 0 39q-34 -15 -44 -33q-8 21 -48 31Z',d)
   halo(u+44,-98,94,137,'ef8933',.211)
  }
  rect(-262,-236,358,33,'17202c')
  for(let j=-260;j<81;j+=17){
   rect(j,-224,13,31,'36343a')
   line([j,-219,j+11,-219],'785e44',2.3)
  }
  for(let j=0;j<146;j++){
    let u=rand(-245,124)
    thicket(u,-236+sin(u*.018)*12,rand(17,48),rand(6,33),8,pick([mossy,shade,burnt]),.846)
    if(j%7===0)strand(u,-221,rand(41,182),rand(-42,31),mossy,.769)
  }
  cloisterLight(x)
  pop()
 }
}
make('bastion',bastion,5)
make('crossing',crossing,7)
make('grove',grove,8)

function hart(){
 guardian(-327,771,.886)
 quay(-582,858,429,141,false)
}
make('hart',hart,7)
