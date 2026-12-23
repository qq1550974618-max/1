// Leaded windows. All curves, panes and ornamental joins are built procedurally.
const moonGlass=['235078','367aa1','427699','75bbcc','acdede','f8f3cc','e5af6d']
const honeyGlass=['5c3445','9d5341','d77145','f6a45b','ffce87','fff5ca','93c1ca']
const seaGlass=['1e405c','396480','429890','77bcc0','9fe0dc','fffacc','efb061']
function gothic(x,y,w,h){
 let k=min(h*.78,w*.8),s=w*.5
 let p=new Path2D()
 p.moveTo(x-s,y+h);p.lineTo(x-s,y+k)
 p.bezierCurveTo(x-s,y+k*.44,x-s*.23,y+k*.24,x,y)
 p.bezierCurveTo(x+s*.23,y+k*.24,x+s,y+k*.44,x+s,y+k)
 p.lineTo(x+s,y+h);p.closePath()
 return p
}
function foil(x,y,r,n,right,ink,penw,glass=null,cut=.57){
 local(x,y)
 let p=new Path2D(),r1=r*cut,dr=r1*.12
 let turn=pi/n
 for(let j=0;j<n;j++){
  let a=j*tau/n+right
  let x1=cos(a-turn)*r1,y1=sin(a-turn)*r1
  let m=sin(turn)*r1
  if(j===0)p.moveTo(x1,y1)
  p.bezierCurveTo(x1+cos(a)*dr+sin(a)*m*.4,y1+sin(a)*dr-cos(a)*m*.4,cos(a)*r+sin(a)*m*1.41,sin(a)*r-cos(a)*m*1.41,cos(a)*r,sin(a)*r)
  p.bezierCurveTo(cos(a)*r-sin(a)*m*1.41,sin(a)*r+cos(a)*m*1.41,cos(a+turn)*r1+cos(a)*dr-sin(a)*m*.4,sin(a+turn)*r1+sin(a)*dr+cos(a)*m*.4,cos(a+turn)*r1,sin(a+turn)*r1)
 }
 p.closePath()
 pathD(p,glass,ink,penw);pop()
}
function star(x,y,r,n,a,c,s=null,w=1,inner=.34){
 let p=[]
 for(let i=0;i<2*n;i++){
  let b=a+pi*i/n,d=i%2?inner*r:r;p.push(x+cos(b)*d,y+sin(b)*d)
 }
 poly(p,c,s,w)
}
function shards(x,y,w,h,pal,sz,brightness=.2){
 let a=alpha(pal[0],.42),e=alpha(pal[5],.57)
 for(let v=0;v<h;v+=sz){
  for(let u=0;u<w;u+=sz){
   let px=x+u, py=y+v
   let c=alpha(pal[ir(1,4)],rand(.09,.56))
   let m=rand(.21,.82)*sz,n=rand(.15,.62)*sz
   poly([px,py,px+sz,py,px+m,py+n,px,py+sz],c,a,sz*.038)
   poly([px+sz,py,px+sz,py+sz,px,py+sz,px+m,py+n],alpha(pal[ir(1,4)],rand(.12,.41)),a,sz*.038)
   if(chance(brightness))line([px+m,py+n,px+sz-1,py+1],e,sz*.09)
  }
 }
}
function lancet(x,y,w,h,pal=moonGlass,mode=0,opacity=1){
 local(x,y);g.globalAlpha*=opacity
 let lead=mixc(pal[0],'0a1725',.62),edge=alpha(pal[5],.65)
 let contour=gothic(0,0,w,h)
 let glow=vert(0,h,pal[2],pal[4],pal[3],pal[1])
 pathD(gothic(0,-w*.062,w*1.154,h+w*.086),'121e30',alpha('889194',.41),w*.026)
 pathD(contour,glow)
 g.save();g.clip(contour)
 let bar=max(.7,w*.018)
 shards(-w*.53,-2,w*1.11,h,pal,w*.231)
 for(let k of [-1,1]){
  for(let i=0;i<h/w*1.75+3;i++)
   line([-.62*w,w*(i*.59-1),.62*w,w*(i*.59+k*1.61-1)],alpha(lead,.65),bar*.47)
 }
 halo(0,h*.61,w*.73,h*.65,pal[5],.68)
 for(let j of [-1,1]){
  let sub=gothic(j*w*.221,w*.583,w*.418,h)
  pathD(sub,null,lead,bar*1.85)
  pathD(sub,null,alpha(pal[5],.61),bar*.46)
  if(mode<2)pathD(gothic(j*w*.221,w*.679,w*.317,h),null,lead,bar*.71)
  line([j*w*.225,w*1.17,j*w*.225,h],alpha(lead,.83),bar*.67)
 }
 circle(0,w*.443,w*.194,pal[1],lead,bar*1.56)
 foil(0,.443*w,w*.17,4,0,edge,bar*.55,pal[3])
 star(0,.443*w,w*.127,4,0,pal[5])
 for(let i=1;i<h/w*1.74;i++)rect(-w*.52,i*.572*w+w*.47,w*1.04,bar*.73,alpha(lead,.83))
 for(let d of [-1,1])rect(d<0?-w*.5:w*.35,w*.68,w*.15,h,hor(d<0?-w*.5:w*.35,w*.15,...(d<0?[alpha(lead,.63),alpha(lead,0)]:[alpha(lead,0),alpha(lead,.63)])))
 g.restore()
 pathD(contour,null,lead,w*.061);pathD(gothic(0,w*.064,w*.899,h-w*.09),null,edge,w*.011)
 for(let k=0;k<3;k++)rect(-w*(.54+k*.04),h+k*h*.012,w*(1.14+k*.074),h*.013,k%2?lead:mixc(lead,pal[4],.32))
 pop()
}
function rosette(x,y,R,pal=moonGlass,n=12,damage=0){
 local(x,y,0,R/360)
 let lead=mixc('0b1729',pal[0],.46)
 let trace=mixc('596974',pal[4],.54)
 const gold='ddbb82', frost=pal[5]
 circle(0,0,391,'0c1929','35465a',7)
 circle(0,0,364,radial(0,0,373,pal[4],pal[2],pal[1],pal[0]))
 g.save();g.beginPath();g.arc(0,0,352,0,tau);g.clip()
 shards(-360,-360,720,720,pal,25,.42);g.restore()
 for(let i=0;i<n;i++){
  local(0,0,tau*i/n)
  let p='M 0 -39 C -3 -85 -46 -120 -39 -171 C -36 -205 -13 -220 0 -248 C 13 -220 36 -205 39 -171 C 46 -120 3 -85 0 -39 Z'
  let q=pathD(p,vert(-249,218,pal[3],pal[5],i%3?pal[4]:pal[6],pal[2]),lead,14)
  pathD(q,null,trace,3)
  g.save();g.clip(q);shards(-46,-232,94,213,pal,18,.4);g.restore()
  pathD('M 0 -89 Q -52 -154 0 -206 Q 52 -154 0 -89 Z',pal[4],lead,2)
  foil(0,-165,24,4,0,lead,2,i%3?pal[2]:pal[6])
  star(0,-165,17.5,4,0,frost)
  line([0,-210,0,-248],lead,3);line([0,-86,0,-120],lead,3)
  for(let f of [-1,1]){
   let r=f*48
   circle(r,-224,17,pal[2],lead,6)
   circle(r,-224,9,i%2?pal[5]:pal[6],lead,1)
   curve([f*9,-48,f*47,-110,f*75,-189,f*18,-252],lead,6)
   curve([f*9,-48,f*47,-110,f*75,-189,f*18,-252],alpha(gold,.89),1.2)
   curve([r,-180,f*84,-219,f*65,-249,f*41,-251],lead,5)
   for(let j=0;j<3;j++){
     let h=129+17*j;line([f*(h*.247),-h,f*(h*.283),-h+7],gold,2)
   }
  }
  local(0,0,pi/n)
  circle(0,-266,54,pal[0],lead,9)
  circle(0,-266,48,pal[1],trace,2.5)
  foil(0,-266,44,6,pi*.5,lead,4,pal[3])
  for(let j=0;j<6;j++){
   let a=pi/2+tau*j/6
   circle(29*cos(a),-266+29*sin(a),7.7,j%2?pal[5]:pal[6],lead,1.5)
  }
  star(0,-266,21,6,pi/2,frost,lead,3,.52);circle(0,-266,7,pal[6])
  pathD('M -14 -210 Q 0 -151 0 -97 Q 0 -151 14 -210 Z',pal[6],lead,3)
  pop()
  pathD('M 0 -259 C -38 -272 -34 -303 0 -323 C 34 -303 38 -272 0 -259 Z',pal[2],lead,7)
  star(0,-291,21,4,0,pal[4],lead,2)
  pop()
 }
 for(let k=0;k<96;k++){
  local(0,0,tau*k/96);rect(-1,-355,2,29,lead)
  poly([-8,-343,0,-354,8,-343,0,-332],k%4?pal[3]:pal[6],lead,1.6)
  if(k%3===0)circle(0,-366,3,'d6c394')
  pop()
 }
 for(let j=0;j<40;j++){
  let a=j*tau/40+.006,d=tau/40-.012
  dotarc(0,0,378,a,a+d,mixc('1f3546','486475',rand()),13)
  dotarc(0,0,371,a,a+d,alpha('a1babf',.74),2)
 }
 for(let d of [76,327,357,390]){
  circle(0,0,d,null,lead,9);circle(0,0,d+2,null,trace,1.65)
 }
 circle(0,0,72,pal[2],lead,6)
 foil(0,0,69,8,pi/8,trace,2,pal[4])
 star(0,0,61,8,0,lead,lead,4,.49);star(0,0,52,8,0,pal[6],null,1,.48)
 circle(0,0,25,frost,gold,4);star(0,0,22,4,0,'ffffff')
 for(let k=0;k<7*damage;k++){
   let a=rand(.29,2),d=rand(195,350),x=cos(a)*d,y=sin(a)*d
   for(let j=0;j<3;j++){
    let nx=x+rand(-32,40),ny=y+rand(-17,32)
    poly([x,y,nx,ny,nx+rand(-17,17),ny-20],lead,trace,.91)
    line([nx,ny,nx+rand(-27,27),ny+rand(-14,30)],lead,1.8)
   }
 }
 halo(0,0,359,364,pal[4],.43)
 halo(0,0,144,144,pal[5],.49)
 pop()
}
