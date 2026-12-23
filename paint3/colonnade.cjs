function chain(x0,y0,x1,y1,sag,r=5,color='151822',metal='8e8271',lit=false){
 let n=round((hypot(x1-x0,y1-y0)+abs(sag)*.82)/(r*1.29))
 let prev
 for(let j=0;j<=n;j++){
   let t=j/n,q=(t-.5)*2,x=x0+(x1-x0)*t,y=y0+(y1-y0)*t+(1-q*q)*sag
   if(prev){
     let a=atan2(y-prev[1],x-prev[0])
     if(j%2)line([prev[0],prev[1],x,y],color,r*.63)
     else{
      oval(x,y,r*1.14,r*.568,null,color,r*.47,a)
      if(lit||chance(.15))line([x-r*.73,y-.47*r,x+r*.21,y-.57*r],alpha(metal,.72),r*.214)
     }
   }
   prev=[x,y]
 }
}
function candle(x,y,r=1,fire=true){
 local(x,y,0,r)
 rect(-4,0,8,24,hor(-4,9,'673a2d','ffcb84','84504b'))
 rect(-.76,-5,2,7,'522216')
 const tr=g.getTransform()
 const sx=tr.e+ox,sy=tr.f+oy,scale=Math.hypot(tr.c,tr.d)
 rect(-2,1.6,1.7,9.,'ffedb3')
 oval(.2,.3,4.2,1.53,'e3a367','967358',.52)
 if(fire&&scale>.22&&sx>=ox&&sx<ox+W&&sy>=oy&&sy<oy+H){
   const key=hash(Math.round(sx),Math.round(sy))
   if(key>.11){
    tapers.push([sx*.01,sy*.01,scale,key].map(e=>+e.toFixed(5)))
    halo(0,-5,27,33,'f08a44',.113)
   }
 }
 pop()
}
function fenlight(x,y,s=1,kind=0){
 local(x,y,0,s)
 let p=kind?seaGlass:honeyGlass
 let side='150f1d',glint=kind?'86aac4':'c0854d'
 oval(0,-67,7.3,10,null,side,4)
 poly([-31,-31,-13,-52,-4,-64,3,-64,15,-49,32,-31],side,glint,2.4)
 poly([-29,-27,28,-27,19,37,-18,37],hor(-26,52,p[2],p[5],p[3],p[2]),side,4.6)
 for(let f of [-1,1]){
   let k=f*28
   line([k,-29,k*.72,33,k*.2,52],side,5)
   line([f*12,-31,f*9,34],side,2)
   line([k*.71,-31,k*.39,-51,k*.17,-54],glint,2.1)
   curve([k*.87,-19,k*1.6,-37,k*1.36,15,k*.86,19],side,3)
   poly([k,-26,k*.42,-24,k*.76,-10],side)
 }
 for(let i of [-33,-25,-12,25,33]){
  let a=i<0?33:26
  rect(-a,i,a*2,4,side);rect(-a,i+2,a*1.82,1.14,glint)
 }
 star(0,-4,11,4,0,p[2],null,1,.21);circle(0,-5,4.3,'fff7d7')
 circle(0,54,6,side,glint,2)
 halo(0,3,112,112,p[3],.22)
 halo(0,2,41,61,p[5],.35)
 pop()
}
function chandelier(x,y,s){
 local(x,y,0,s)
 let a='251922',b='7c5635',c='e2aa65'
 for(let k of [-1,1]){
  chain(k*21,-512,k*124,10,0,5,a,c,true)
  for(let n=0;n<5;n++){
    let j=k*(n+1)*31,h=30-abs(j)*.32
    curve([0,59,j*.45,55,j,h+77,j,h-12],a,8)
    curve([0,57,j*.45,53,j-1,h+76,j-1,h-12],b,2)
    candle(j,h-35,1.26)
    for(let t=0;t<3;t++)rect(j-10-t*3,h-9-t*3,21+t*6,3,t%2?b:a)
    line([j,h+24,j,h+54],b,1.5)
    poly([j,h+44,j-3,h+60,j,h+69,j+3,h+60],c,a,1.5)
  }
 }
 for(let i=0;i<3;i++){
  oval(0,i*6,143,23,null,a,6)
  oval(0,i*6,143,23,null,b,1)
 }
 chain(0,-720,0,-121,0,7,a,b)
 fenlight(0,-49,1.31)
 for(let i=-3;i<=3;i++)candle(24*i,-39,1.07)
 halo(0,-18,216,97,'ff9844',.42)
 pop()
}
function banners(x,y,w,h,warm=true){
 local(x,y)
 let base=warm?'531f34':'1e3449',light=warm?'86384a':'3b6471',dark=warm?'21192d':'102334',filigree=warm?'c27d53':'86a7ad'
 let e=w/2
 let q=[-e,-5,e,-5,e,h*.72]
 for(let i=10;i>=0;i--){
  let t=i/10
  q.push((t-.5)*w,h*(1-.6*abs(t-.5)-rand(0,.066)))
  if(chance(.47))q.push((t-.52)*w,h*rand(.44,.67))
 }
 let paint1=hor(-e,w,dark,base,light,base,light,dark,base,dark)
 poly(q,paint1,dark,3)
 g.save();g.clip()
 for(let k of [3,9])line([-e+k,-1,-e+k,h*.661,0,h*.903,e-k,h*.661,e-k,-3],alpha(filigree,.77),k===3?3:1)
 star(0,h*.512,w*.39,8,0,base,alpha(filigree,.86),1.5,.28)
 circle(0,h*.512,w*.226,null,filigree,2.2)
 foil(0,h*.51,w*.166,4,pi*.25,filigree,2)
 for(let j of [-1,1]){
  let a=j*w*.22
  curve([a,h*.39,0,h*.32,a*.9,h*.27,0,h*.21],filigree,1.4)
  line([a,h*.64,0,h*.76,0,h*.81],filigree,2)
 }
 for(let m=0;m<w*.72;m++)rect(rand(-e,e),rand(0,h),rand(1,3),rand(7,108),alpha(dark,rand(.11,.56)))
 rect(-e,0,w,h*.39,vert(0,h*.39,alpha(dark,1),alpha(dark,0)))
 g.restore();pop()
}
function colonnade(P){
 let wallcol=['0b1422','152136','263953','39536a','718995']
 // Eastern cloister. Two nested naves broken open towards the sky.
 for(let v of [-1368,-873,-365,573,1177]){
  let big=abs(v)>760
  for(let j of [-1,1]){
   let w=big?544:639
   let r=big?311:495
   let h=big?468:405
   if(j>0&&v===1177)continue
   if(j<0&&v===-365||j>0&&v===573)continue
   let start=v<0?pi*1.25:pi
   let stop=v<0?tau:pi*1.75
   if(v===-365||v===573)continue
   let x=v+w*.5*j
   archivolt(x,h,r,86,wallcol,true,j>0?pi:pi*1.5,j>0?pi*1.5:tau)
  }
  let k=v===-365||v===573
  let yy=k?418:476
  if(!k){
   wall(v-68,-385,144,802,38,'182535','405568')
   rib(v,yy,123,547,wallcol)
  }else{
   let sign=v<0?-1:1
   wall(v-36,-380,78,782,36,'192531','4d6870')
   rib(v,yy,87,546,wallcol)
   rib(v+sign*59,yy-122,48,631,deepstone)
   rib(v-sign*49,yy+90,45,488,wallcol)
   for(let i=0;i<3;i++){
    cornice(v,660+i*9,156-i*11,15,wallcol)
    cornice(v,718+i*9,131-i*5,11,bronze)
   }
   banners(v+sign*12,-128,79,599,sign<0)
   bunch(v+13,409,121,154,ivyCool,.88)
  }
 }
 // Two architectural outlines enclose the window with a large arch and narrow ribs.
 archivolt(104,404,468,72,wallcol,true)
 archivolt(104,404,546,88,deepstone,true)
 for(let s of [-1,1]){
  let v=104+425*s
  curve([v,390,104+423*s,86,104+211*s,-42,104,-155],deepstone[0],29)
  curve([v,390,104+423*s,86,104+211*s,-42,104,-155],deepstone[3],3)
  for(let i of [0,1]){
   let cx=104+s*(485-i*19)
   let zz=rand(-.11,.11)
   let b=pick([649,721,768])
   line([cx,384,cx+zz*18,b-53],deepstone[0],4)
   fenlight(cx+zz*18,b,.63)
  }
 }
 for(let d of [-1,1]){
   let u=104+d*519
   for(let j=0;j<4;j++)blockface(u-51,405+27*j-(j===3?7:0),rand(62,98),rand(21,37),'182638','446178')
   bunch(u,476,115,172,ivyCool,1.24)
 }
 for(let z of [[-828,239],[-1023,222],[690,179],[898,195],[1211,308],[2824,211]]){
   bunch(z[0],z[1],166,186,ivyCool,1.13)
 }
 chain(-530,213,643,122,115,4.4,'121827','986943',true)
 chain(-1110,334,-370,154,156,5)
 chain(-377,313,-81,-148,113,4.1)
 chain(584,305,302,-71,92,3.2)
 suspended('rose',-679,-120,396,756,()=>chandelier(-679,478,.83))
 suspended('rose',819,-531,562,1016,()=>chandelier(819,318,1.18))
 for(let u of [-912,-377,611,1171]){
   bunch(u,110,174,246,ivyCool,1.38)
   bunch(u,699,159,185,ivyAmber,.91)
   thicket(u+12,746,91,24,134,ivyCool,.9,3)
 }
 // Colonnade steps, a rhythm of bright windows under deep ivy.
 for(let x=-1522;x<1173;x+=221){
  for(let k=0;k<5;k++){
   let r=x+32+38*k
   lancet(r,822,34,94,k%4===1?honeyGlass:moonGlass,1,.3)
  }
  rib(x,816,22,151,deepstone,false)
 }
 for(let k=0;k<6;k++)cornice(-166,888+k*22,2761,22,deepstone)
 rect(-1544,725,2658,423,vert(725,423,'1b2b4700','203d54d0','101e32'))
 for(let k=0;k<4;k++)cornice(-166,778+k*11,2761,12,deepstone)
 // Winter garden. Wrought iron dome, bent panes, clerestory and orangery.
 let cx=2116
 local(cx,0)
 for(let j=0;j<2;j++){
  let r=465-j*136,h=634
  local(0,h,0,1,.879)
  g.beginPath();g.arc(0,0,r,pi,tau);g.closePath()
  paint(radial(j?-80:162,-62,r,'eabf8f9c','b8dade8d','2474926c','3e4e688e'),'1b2736',9)
  for(let l=-8;l<=8;l++){
    let a=l/8
    curve([0,-r,r*a*.55,-r,r*a,-r*.54,r*a,5],'2a3744',l%2?2.2:7)
    curve([1,-r,r*a*.55+1,-r+2,r*a+1,-r*.54,r*a+1,5],'94b6b485',1.3)
  }
  for(let j=0;j<10;j++){
   let a=pi/2*j/10
   rect(-r*cos(a),-r*sin(a),r*2*cos(a),j%2?2:6,'263040e1')
  }
  rect(-r,-11,r*2,30,'172636')
  pop()
  if(j===0){
    let apex=222
    rib(0,79,76,159,deepstone,false)
    for(let k of [-1,0,1])lancet(k*24,74,22,103,honeyGlass,1)
    poly([-62,85,0,-33,61,85],'152135','4d6271',4);rect(-2,-51,4,89,'152435')
    for(let i=0;i<12;i++){let v=rand(-467,467);bunch(v,637,71,rand(66,175),ivyAmber,.72)}
  }
 }
 for(let k=-7;k<=7;k++){
  let x=k*68
  lancet(x,669,66,238,chance(.69)?honeyGlass:seaGlass,1,.84)
  if(k%2===0)rib(x-33,655,20,288,deepstone,false)
 }
 for(let i=0;i<5;i++)cornice(0,608+i*11,1000,14,slate)
 for(let j of [-1,1]){
   rib(491*j,496,65,440,deepstone)
   wood(j*331,922,-pi*.5-j*.18,143,24,6,ivyWarm,1.24)
   halo(j*274,799,221,246,'f79a51',.46)
 }
 halo(0,549,489,346,'e5af84',.17)
 pop()
 for(let x of [1294,1555,2721,2982,3998,4313,4892,5405]){
  let dark=deepstone,y=round(414+94*sin(x*.18))
  if(x<3100||x>4080){
   let stop=pi*rand(1.152,1.402)
   archivolt(x+331,y,320,52,deepstone,true,pi,stop)
   let u=x+331+320*cos(stop),v=y+320*sin(stop)
   for(let i=0;i<6;i++)blockface(u+rand(-34,21),v+rand(-28,7),rand(21,41),rand(13,29),'1c2943','525563')
   bunch(u,v+19,120,156,ivyCool,1.13)
  }
  if(x!==2982&&x!==3998)rib(x,y,71,1080-y,deepstone)
  else{
    for(let s of [-1,1]){
     let d=x+s*47
     poly([d-67,-240,d+53,-240,d+71,y-121,d+22,y-63,d-37,y-99],deepstone[1],deepstone[3],4)
     rib(d,y-135,58,1063-y,deepstone)
    }
    banners(x,y-142,107,442,true)
  }
  bunch(x,y,130,159,ivyCool,1.1)
  if(x!==2982){
   chain(x+29,y-348,x+209,y+1,44,7)
   fenlight(x+209,y+41,.81)
  }
 }
 for(let x of [1486,2635,3028,4077]){
  wood(x,1064,x<2000?-1.28:-1.86,221,28,6,x<3000?ivyAmber:ivyCool,1.46)
 }
 for(let k=0;k<4;k++)cornice(3241,914+k*14,4398,18,deepstone)
 for(let x=1074;x<5709;x+=207){
  archivolt(x,1070,102,32,deepstone)
  rib(x-103,1066,43,376,deepstone,false)
 }
}
