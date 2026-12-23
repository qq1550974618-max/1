// The return wall of the oath garden. Use the same light direction as the
// keep. Successive spans foreshorten towards the old three-bay screen.
function cutVault(x,y,w,span,rise,index){
 const key='#3e3537', half=w*.5, cx=x+half, shoulder=w*.129
 const r=half-shoulder, ledge=span-rise
 local(cx,y)
 const arr=new Path2D()
 arr.moveTo(-half-1,0);arr.lineTo(half+1,0)
 arr.lineTo(half+1,span+87);arr.lineTo(r,span+87);arr.lineTo(r,span-18)
 arr.bezierCurveTo(r,span*.61,r*.49,ledge+19,0,ledge)
 arr.bezierCurveTo(-r*.49,ledge+19,-r,span*.61,-r,span-18)
 arr.lineTo(-r,span+87);arr.lineTo(-half-1,span+87);arr.closePath()
 pathD(arr,vert(0,span,'594848','56494b','423d42','333441'),key,2.4)
 g.save();g.clip(arr)
 let delta=11+w*.031
 for(let i=0;i<ceil((span+91)/delta);i++){
  let v=i*delta
  for(let u=-half+rand(-30,0);u<half;){
   let l=delta*rand(1.33,3.68)
   rect(u,v,l-.86,delta-.91,alpha(pick(['3a3b43','756355','8d715d','5c4743']),rand(.17,.36)))
   line([u+1,v+.71,u+l*.89,v+.71],alpha('c39c79',rand(.064,.24)),.8)
   u+=l
  }
 }
 for(let i=0;i<180;i++){
  let u=rand(-half,half),v=rand(0,span)
  line([u,v,u+rand(-2,2),v+rand(2,24)],alpha('262a35',rand(.043,.16)),rand(.37,1.61))
 }
 for(let side of [-1,1]){
  local(0,0,0,side,1)
  let edge=c=>[.0,ledge-c,r*.52,ledge+16-c,r+c,span*.61,r+c,span-18]
  curve(edge(7),'332e35',13)
  curve(edge(8),'715948',9)
  curve(edge(8),alpha('baa689',side>0?.64:.28),1.81)
  curve(edge(16),'373035',2.83)
  for(let n=0;n<=17;n++){
   let t=n/17,q=1-t
   let u=3*q*q*t*r*.52+3*q*t*t*r+t*t*t*r
   let v=ledge*q*q*q+3*q*q*t*(ledge+16)+3*q*t*t*span*.61+(span-18)*t*t*t
   line([u+2*t,v-2*q,u+15*t,v-15*q],alpha('312e33',.83),1.28)
  }
  let column=half-shoulder*.76
  rect(column-shoulder*.52,22,shoulder*1.12,span+82,hor(column-shoulder*.5,shoulder,'393139','635249','474043'))
  for(let q of [18,25,span-69,span-60,span-56]){
   rect(column-shoulder*.584,q,shoulder*1.19,6,vert(q,6,'977560','564644','373136'))
  }
  pop()
 }
 rect(-half,0,w,24,vert(0,24,'261d28b1','36282c00'))
 g.restore()
 // The shaded intrados goes inside the opening on the sunward side.
 curve([-r+5,span-13,-r+5,span*.61,-r*.52+5,ledge+18,1,ledge+5],'37323b',10)
 line([-r+5,span-18,-r+5,span+87],'36323c',10)
 let keystone=ledge-22
 poly([-8,keystone,8,keystone,4,ledge+10,0,ledge+13,-4,ledge+10],'766052','47363c',1.8)
 line([-8,keystone,-4,ledge+7],'b289644d',1.4)
 let wcap=w*.243
 for(let i=0;i<4;i++){
  let p=-half+i*w*.25
  rect(p,-10,w*.25+.6,12,vert(-10,12,'b39370','715342','47363b','332f39'))
  line([p+.47,-8,p+wcap,-8],alpha('dfb378',rand(.28,.68)),1.3)
 }
 for(let j=0;j<3;j++){
  let p=rand(-half,half)
  thicket(p,-9,rand(19,39),rand(7,17),13,pick([shade,fernG,ivyAmber]),.61)
  if(j===1)strand(p,-3,rand(33,122),rand(-33,21),shade,.487)
 }
 pop()
}

function leanReturn(){
 field('coast',2720,410,2710,759,1.51,751113)
 // A pale, wet shoreline seen through the openings. Dissolve the foot
 // of every pier in the same valley mist.
 for(let i=0;i<4;i++){
  let y=832+i*37
  g.beginPath();g.moveTo(2720,1140)
  for(let x=2720;x<=5520;x+=6){
   let v=y+17*cos(.014*x+i)+9*sin(.034*x)+rand(-6,4)+54*Math.sin(x*.003+i*.38)
   g.lineTo(x,v)
  }
  g.lineTo(5520,1190);g.closePath()
  fills(vert(y-73,267,alpha('a7806b',.33),'6f6164aa','564c54e6'));g.fill()
 }
 for(let j=0;j<1033;j++){
  let u=rand(2740,5368),v=rand(858,1097)
  let bright=exp(-abs(u-3739)*.0072)
  oval(u,v,rand(3,41)*(.91+.64*bright),rand(.43,1.33),alpha(pick(['b49682','fcd598','e8c7a3']),rand(.04,.21)*(.61+bright)))
 }
 const ends=[[2740,789],[3002,783],[3151,827],[3293,844],[3482,831],[3793,759],[3931,754],[4049,759],[4171,783],[4333,809],[4537,806],[4701,781],[5030,746],[5360,783]]
 for(let i=0;i<ends.length-1;i++){
  let [x,y]=ends[i], [to,v]=ends[i+1]
  let w=to-x
  // Curved deck seen in foreshortening.
  g.save();g.translate(x,y);g.transform(1,(v-y)/w,0,1,0,0)
  let h=rand(174,212), rise=h-(31+w*.078)
  cutVault(0,0,w,h,rise,i)
  if(i===4||i===5||i===8||i===9){
   let n=round(w/23)
   line([0,-41,w,-41],'564144',3.6)
   line([0,-44,w,-44],'aa79645e',1.57)
   for(let k=0;k<n;k++){
    let a=k*w/n,d=w/n
    line([a,-40,a,-11],'48373c',2)
    curve([a+1,-14,a+2,-30,a+d*.5,-34],'564348',1.81)
    curve([a+d-1,-14,a+d-2,-30,a+d*.5,-34],'564348',1.81)
   }
   for(let k=0;k<3;k++){
    let a=k*w/2
    let h=k===0&&i===4?94:rand(47,58)
    rect(a-4,-h,9,h-8,hor(a-4,9,'49383c','735349','4b3a3c'))
    rect(a-6,-h,13,5,vert(-h,5,'95715d','523e3f'))
    circle(a,-h-3,4,'755448','#483742',1.3)
   }
  }else{
   for(let u=0;u<w-9;u+=rand(19,41)){
    let hi=rand(8,23),l=rand(17,29)
    poly([u,-8,u+2,-hi,u+7,-hi-3,u+l,-hi,u+l,-7],'574448')
   }
  }
  g.restore()
 }
 // Broken ends recede behind the surviving masonry. Canted stones stop
 // the arcade reading as a row of equal arches.
 for(let [x,y,side] of [[3276,839,-1],[3486,829,-1],[4173,779,1],[4333,801,1],[4780,788,1]]){
  local(x,y,0,side,1)
  poly([-14,-21,14,-21,25,178,43,206,49,302,-24,301],hor(-21,60,'41383e','644949','514145','3b353d'))
  for(let i=0;i<13;i++){
   let v=i*16.7,off=12+i*.99
   line([-12,v,off,v,off+3,v+2],'42323a',1.43)
   line([-9,v+1,off-2,v+1],'bd967540',1.22)
  }
  for(let v of [-34,-27,6,47,171,180]){
   rect(-21,v,45,9,vert(v,9,'916957','503e3f','352d35'))
  }
  for(let k=0;k<6;k++){
   thicket(rand(-44,33),rand(-31,-15),rand(11,39),rand(9,22),14,pick([fernG,burnt,ivyAmber]),.598)
   if(k%2===1)strand(rand(-18,27),-16,rand(37,102),rand(-27,42),shade,.57)
  }
  pop()
 }
 // A reflected ochre light coming through the open west arch.
 halo(3630,926,267,142,'eeb477',.334)
 for(let i=0;i<47;i++){
  let x=rand(2756,5352),y=rand(939,1044)
  halo(x,y,rand(105,371),rand(11,37),'a28b7d',rand(.042,.16))
 }
 g.save();g.globalCompositeOperation='destination-in'
 rect(2720,410,2710,759,hor(2720,2710,'ffffff00','ffffff','ffffff','ffffff','ffffff','ffffff00'))
 rect(2720,410,2710,759,vert(883,256,'ffffff','ffffffdc','ffffff7a','ffffff00'))
 g.restore()
 finish('yard_abbey',4)
}

function plantedMargin(){
 field('garden',-1550,659,8530,421,1.38,5694019)
 const spans=[[-1420,360,0,0],[360,720,0,62],[2080,2540,62,0],[2540,3353,0,0],[3594,7110,0,0]]
 for(let [a,b,h0,h1] of spans){
  g.save();g.scale(1/1.086,1);g.translate(a,976-h0*.94)
  g.transform(1,.94*(h0-h1)/(b-a),0,1,0,0)
  // Turf and shade on the back of the coping. Skip the open bridge spans.
  g.beginPath();g.moveTo(0,80)
  for(let j=0;j<b-a;j+=6)g.lineTo(j,8-2*sin(j*.13)+rand(-3,3))
  g.lineTo(b-a,80);g.closePath();fills(vert(2,51,'232831','141d27','17233300'));g.fill()
  for(let j=11;j<b-a-9;j+=rand(23,63)){
   let lap=rand(4,17),q=rand(19,48)
   let pal=pick([shade,fernG,ivyCool])
   let v=j+a
   let tall=1.-smooth(114,285,abs(v-5170))
   if(abs(v+382)<165)continue
   if(v>4690&&v<5660&&chance(.56))continue
   oval(j,7,q*1.66,lap,'151e25a5')
   let opt=chance(.63)?'243531':'35332c'
   let plain=chance(.23)
   for(let k=0;k<17;k++){
    let p=rand(-q,q),x=j+p,t=abs(p/q),h=(1.-t*.54)*lap*rand(.62,2.3),y=rand(-3,9)
    let turn=p*.46,tip=x+turn
    curve([x,y,tip-turn*.89,y-h*.91,tip,y-h],opt,rand(1.34,2.31),pick(['242e30',opt,'2e3630','16242a']))
    if(!plain&&chance(.38))line([tip-1,y-h+2,tip,y-h],alpha('b29a69',.63),.9)
   }
   if(!plain){
    thicket(j,3,q*.88,lap,12,pal,.563)
    if(chance(.5)){
     let k=pick([ivyAmber,burnt,fernG])
     thicket(j+q*.387,-6,q*.47,lap*.33,5,k,.489)
    }
   }
  }
  g.restore()
 }
 finish('yard_spandrel',5)
}
if(args.includes('abbey'))leanReturn()
if(args.includes('spandrel'))plantedMargin()

// Keep every seeded fork. C1-aligned shoulders replace the old mitred, flat
// widths. The small side shoots have their own seed so that distant groups
// cannot move when bark or terminal leaves are adjusted.
function willowJoint(x,y,a,t,x1,y1,m,k,width,n,pal){
 let keep=seed;seed=round(x*76+y*297+n*133)
 let dx=x1-x,dy=y1-y,L=Math.hypot(dx,dy)
 let r=width*(n===4?.84:.72),cap=r*(n===0?.079:.66)
 const p=new Path2D(),nx=-sin(t),ny=cos(t)
 let cx=m+(m-x-dx*.551)*.17,cy=k+(k-y-dy*.551)*.17
 let bx=x+L*.25*cos(a),by=y+L*.25*sin(a)
 let ex=x1-dx*.116,ey=y1-dy*.116
 p.moveTo(x-sin(a)*r,y+cos(a)*r)
 p.bezierCurveTo(bx+nx*r,by+ny*r,cx+nx*r*.76,cy+ny*r*.76,ex+nx*cap,ey+ny*cap)
 p.lineTo(x1+nx*cap,y1+ny*cap)
 p.quadraticCurveTo(x1+cap*cos(t),y1+cap*sin(t),x1-nx*cap,y1-ny*cap)
 p.bezierCurveTo(cx-nx*r*.87,cy-ny*r*.87,bx-nx*r*.96,by-ny*r*.96,x+sin(a)*r,y-cos(a)*r)
 p.closePath()
 pathD(p,pal[0])
 if(n>1){
  g.save();g.clip(p)
  for(let j of [-.83,-.47,.29,.68]){
   let v=r*j
   curve([x+nx*v,y+ny*v,bx+nx*v,by+ny*v,cx+nx*v*.78,cy+ny*v*.78,x1+nx*cap*j,y1+ny*cap*j],alpha(pal[j<0?2:1],j===-.83?.48:.32),max(.88,r*.15))
  }
  g.restore()
 }
 if(n<=2){
  let d=chance(.54)?1:-1
  for(let j=0;j<2;j++){
   let u=.46+.29*j+rand(-.07,.1),v=1-u
   let X=v*v*v*x+3*v*v*u*bx+3*v*u*u*cx+u*u*u*x1,Y=v*v*v*y+3*v*v*u*by+3*v*u*u*cy+u*u*u*y1
   local(X,Y,t+d*rand(.39,1.12))
   let l=rand(.12,.32)*L+5
   pathD("M-2 -1Q"+l*.74+" 1 "+l+" -4 Q"+l*.7+" 2 -2 1Z",pal[0])
   for(let j=0;j<(n?6:4);j++){
    local(l*rand(.71,1.16),rand(-6,-1),rand(-1.3,1.6))
    pathD("M0 0Q3 -4 9 0 Q4 2 0 0Z",alpha(pick(pal),rand(.52,.93)))
    pop()
   }
   pop();d=-d
  }
 }
 seed=keep
}

// A glazed ambulatory: each group has a lit room, its shadow bay, and a
// return. Paint across the old panes in local space, never over the sky.
function cloisterLight(site){
 const old=seed;seed=site+4070
 let west=site>4200, lit=west?1:site>2100?2:0
 for(let j=0;j<3;j++){
  let u=j*92-218
  local(u,-161)
  g.save()
  let pane=new Path2D('M15 15 H77 V93 H15Z')
  g.clip(pane)
  let weight=j===lit?.88:j===((lit+1)%3)?.56:.14
  rect(14,12,65,83,vert(14,79,'232332e1',alpha(west?'373038':'202d3a',.94-.73*weight),'25253177'))
  let d=rand(7,41)
  pathD('M-10 -4 H108 V'+d+' L-10 '+(d+55)+'Z','221f3166')
  pathD('M17 62 V45 Q17 22 46 12 Q75 22 75 45 V62',null,'262431',5.2)
  for(let h of [-1,1]){
   local(46,14,0,h,1)
   pathD('M1 48 V29 Q1 21 13 13 Q25 19 25 34 V49 M11 35L13 13',null,'292632',2)
   pop()
  }
  line([15,74,77,74],'211e2a',1.6)
  for(let k=0;k<5;k++){
   let rim=u+17+12*k
   rect(rim-u,42,10,47,alpha('141f2b',(1-weight)*rand(.09,.6)))
  }
  g.restore()
  pathD('M11 80 H79 L86 86 H5 Z',vert(77,10,'453639','695043','29232e'))
  line([12,80,72,80],alpha('dd9f60',weight*.47),1.2)
  if(j!==lit){
   let e=j===0?-1:1
   local(46,8,0,e,1)
   for(let r=0;r<9;r++){
    let h=rand(4,55)
    thicket(30-h*.18,h,rand(5,19),rand(7,19),12,pick([mossy,shade]),.43)
   }
   pop()
  }
  pop()
 }
 seed=old
}
function edgeReturn(){
 const old=seed;seed=94175
 const shadeA='262831',rim='b68761'
 local(3998,765)
 // Edge turrets and a sloping parapet break up the frontal silhouette.
 for(let d of [-1,1]){
  local(d<0?0:332,0,0,d,1)
  let w=d<0?102:176
  pathD('M-10 12 L24 5 Q77 29 '+w+' 72 V98 Q42 55 30 194 L12 242 L-6 217Z',vert(0,206,'464043','363339','212733'))
  curve([16,7,w*.45,21,w,73],alpha(rim,.5),2.6)
  curve([16,23,w*.45,34,w,94],'23252c',4.8)
  for(let i=0;i<7;i++){
   let t=(i+1)/9,x=16+t*(w-16),y=9+29*t+34*t*t
   line([x,y,x-3,y+12],'292530',1.15)
   if(i===0||i===4){
    thicket(x,y,19,9,15,pick([shade,mossy]),.65)
    strand(x,y,rand(33,113),rand(-12,18),mossy,.41)
   }
  }
  if(d<0){
   // A further, much smaller pier supports the spring of the last open bay.
   pathD('M84 80 L93 61 L114 62 L119 133 L131 146 L139 267 H78 V153 L87 145 L92 98Z',hor(78,53,'2f2d35','44383a','292b38'))
   blockWall(91,64,23,201,'393037','765649',15)
   merlon(85,62,37,11,'313038','7d5c47')
   merlon(81,133,43,10,'2c2d36','7a5b4c')
   for(let f=0;f<8;f++)thicket(rand(81,121),rand(54,69),13,14,11,pick([mossy,shade]),.51)
   strand(87,62,78,-9,shade,.51)
  }
  let cap=d>0?-53:-21
  pathD('M-15 183 L-14 '+cap+' H18 L19 66 L32 94 L35 158 L47 190 L55 284 H-16Z',hor(-16,62,'33323b','524646','292b34','262431'))
  blockWall(-11,cap,26,245,'2f3037','775e4a',16)
  for(let j of [cap,cap+9,24,86,159,189]){
   let q=j>90?33:j===86?23:17
   pathD('M-16 '+j+' h'+(q+24)+' l-7 10 h-'+(q+12)+'Z',vert(j,11,'785f4f','3d3537','262832'))
  }
  for(let j=0;j<8;j++){
   let x=rand(-17,17),y=cap+rand(-8,5)
   thicket(x,y,rand(7,21),rand(5,14),16,pick([shade,mossy,burnt]),.63)
   if(j%3===0)strand(x,y,rand(23,118),rand(-7,12),mossy,.5)
  }
  pop()
 }
 for(let j=0;j<3;j++){
  local(j*112+58,0)
  for(let d of [-1,1]){
   local(0,0,0,d,1)
   pathD('M0 23 Q44 48 44 98L39 103Q37 56 0 33Z',vert(24,79,'504041','3f363c','302d37'))
   pathD('M0 32Q41 58 40 97',null,alpha(rim,.69),1.43)
   pathD('M0 23Q43 47 44 97',null,shadeA,2.27)
   for(let t of [.19,.42,.61,.84]){
    let x=44*(2*t-t*t),y=23+50*t+25*t*t
    line([x+1,y-1,x-5,y+6],'252732',1.68)
   }
   pop()
  }
  pathD('M-9 17 L0 12 L8 17 L4 38 L0 42 L-5 38Z',hor(-9,18,'54433f','795443','302c31'),'282633',1.64)
  if(j!==1){
   let d=j===2?1:-1
   for(let k=0;k<6;k++){
    let x=d*rand(26,56)
    thicket(x,rand(4,17),rand(12,27),rand(5,17),10,pick([shade,mossy]),.62)
    if(k%2)strand(x,12,rand(34,133),d*rand(-16,11),mossy,.47)
   }
  }
  pop()
 }
 pop()
 seed=old
}
