// Keep the distribution, seed, silhouette and colour family of every plant.
// A coverage mask isolates leaf edges from masonry, lamps and glass.
let foliage=null, fern=null, gardenIndex='', leavesDrawn=0
function startCanopy(name,w,h){
 gardenIndex=name
 leavesDrawn=0
 if(!['leaves','galleries','garden','frieze'].includes(name)){foliage=fern=null;return}
 foliage=createCanvas(ceil(w*.5),ceil(h*.5));fern=foliage.getContext('2d')
}
function markFoliage(x,y,l,w,a,b=.744){
 if(!fern)return
 const u=g.getTransform()
 fern.setTransform(u.a/2,u.b/2,u.c/2,u.d/2,u.e/2,u.f/2)
 fern.fillStyle='rgba(255,255,255,'+b+')'
 fern.beginPath();fern.ellipse(x,y,l,w,a,0,tau);fern.fill()
}
function softenCanopy(){
 if(!fern)return
 const w=canvas.width,h=canvas.height,fw=foliage.width
 let matte=fern.getImageData(0,0,fw,foliage.height).data
 const pixels=g.getImageData(0,0,w,h),d=pixels.data
 const deep=gardenIndex==='galleries', front=gardenIndex==='leaves'
 const blur=createCanvas(w,h),bc=blur.getContext('2d')
 bc.filter=deep?'blur(1.64px)':front?'blur(1.36px)':'blur(0.97px)'
 bc.drawImage(canvas,0,0)
 const soft=bc.getImageData(0,0,w,h).data
 for(let y=1;y<h-1;y++)for(let x=1;x<w-1;x++){
   const p=4*(y*w+x),i=(y>>1)*fw+(x>>1)
   const a=matte[4*i+3]/255
   if(a<.027)continue
   const q=a*(deep?.67:front?.51:.39)
   let ae=d[p+3],ab=soft[p+3]
   let alpha=ae+(ab-ae)*q
   if(alpha<1)continue
   let k=q*ab/alpha
   for(let c=0;c<3;c++)d[p+c]+=(soft[p+c]-d[p+c])*k
   d[p+3]=alpha
 }
 g.save();g.resetTransform();g.putImageData(pixels,0,0);g.restore()
 console.log(gardenIndex+' canopy '+leavesDrawn)
 foliage=fern=null
}
// Pencil-shaped leaves, spurs, thorns, grain heads and open roses.
const ivyCool=['0e1b29','172c38','24404a','3d5558','576958']
const ivyWarm=['211927','3c242d','63323b','7f453f','a16750']
const ivyAmber=['17202b','2a262d','554037','785443','9f7247']
const inkLeaf=['060c18','0b1422','111e2a','1e3641','577375']
function leaf(x,y,l,w,a,P,wet=false){
 leavesDrawn++
 let t=cos(a),s=sin(a),xx=x+l*t,yy=y+l*s
 let u=x+l*.45*t,v=y+l*.45*s
 let i=ir(0,2)
 let b=rand(.31,1.48)
 // Consume exactly the same random sequence as the original branching pass.
 const gloss=wet||chance(.16),vein=w>7&&chance(.59)
 const roundness=.137*l
 const base=mixc(P[i],P[1],.442)
 const lit=mixc(P[i+1],P[2],.39)
 const turn=sin(.31*x+.71*y)
 const dx=-s*w,dy=t*w
 const lobe=.92+.13*turn
 const m=1.21+.257*b
 markFoliage(u,v,l*.665,w*1.34+.55,a)
 g.beginPath();g.moveTo(x,y)
 g.bezierCurveTo(x+.12*l*t+dx,y+.12*l*s+dy,xx-roundness*t+dx*lobe,yy-roundness*s+dy*lobe,xx,yy)
 g.bezierCurveTo(xx+.016*l*t-dx*.71,yy+.016*l*s-dy*.71,u-dx*m,v-dy*m,x,y)
 g.closePath();paint(base)
 // The indirect side reads as one lit mass, never as a white sawtooth.
 curve([x,y,x+.216*l*t+dx*.74,y+.216*l*s+dy*.74,xx-.29*l*t+dx*.97,yy-.29*l*s+dy*.97,xx,yy],null,1,mixc(base,lit,.646))
 if(gloss)curve([u+dx*.526,v+dy*.526,xx-.27*l*t+dx*.69,yy-.27*l*s+dy*.69,xx-.153*l*t+dx*.31,yy-.153*l*s+dy*.31],mixc(lit,P[i+2],.22),max(.42,w*.108))
 if(vein)curve([x,y,u+dx*.143,v+dy*.143,x+l*.76*t,y+l*.76*s],mixc(base,P[2],.49),.72)
}
function floret(x,y,r,kind=0){
 if(r<1)return
 local(x,y,rand(0,pi),1,rand(.62,1.13))
 const p=kind?['553437','9a6353','d3aa90','f4dcbe','fff2d4']:['3d1425','771e35','a63247','cc4351','fd8a63']
 circle(0,0,r,p[0])
 for(let i=0;i<4;i++){
  let n=6-i
  for(let j=0;j<n;j++){
   let a=tau*j/n+1.592*i,k=r*(1.03-.207*i)
   let v=rand(.45,.79)
   oval(v*k*cos(a),v*k*sin(a),k*.46,k*rand(.42,.7),p[min(3,1+floor(i*.35)+ir(0,1))],p[0],.11*k,a)
   dotarc(k*v*cos(a),k*v*sin(a),k*.447,a-.73,a+.92,p[min(4,i+2)],k*.106)
  }
 }
 circle(0,0,.146*r,p[1]);circle(0,-.119*r,.092*r,p[4])
 pop()
}
function strand(x,y,len,bias,pal=ivyCool,s=1,fruit=0){
 let n=max(4,floor(len/(9*s))),a=rand(0,pi),v=rand(-1,1)
 let phase=rand(.2,1)
 for(let i=0;i<n;i++){
  let t=i/n,b=y+len/n,c=x+bias/n+sin(a+i*.477)*3*s+v*rand(-3,3)
  let u=s*(1.11-.68*t)*phase
  line([x,y,c,b],pal[1],max(.72,u*3.1))
  if(chance(.83)){
    for(let f of [-1,1]){
     if(chance(.21))continue
     let w=rand(13,30)*u
     leaf(c,b,w,rand(4,12)*u,pi*.5+f*rand(.43,1.38),pal,chance(.13))
    }
    if(fruit&&chance(fruit))floret(c,b,rand(5,13)*s)
  }
  x=c;y=b
 }
}
function thicket(x,y,rx,ry,count,pal,size=1,flowers=0,side=0){
 for(let i=0;i<count;i++){
  let a=rand(0,tau),r=sqrt(rand())
  let u=rx*cos(a)*r,v=ry*sin(a)*r
  let a0=side||a+rand(-1.22,1.22)
  let w=rand(7,24)*size,l=rand(.16,.51)*w
  let group=(a0>2.04&&a0<3.84)?pal.slice(0,3).concat([pal[3],pal[3]]):pal
  leaf(x+u,y+v,w,l,a0,group,r>.867&&v<.0)
 }
 if(flowers)for(let k=0;k<flowers;k++){
  let a=rand(0,tau),d=sqrt(rand())
  floret(x+d*rx*cos(a),y+d*ry*sin(a),size*rand(4.1,11.3),chance(.11))
 }
}
var courtTwigs=false
function wood(x,y,a,length,width,n,pal=ivyCool,scale=1){
 let l=length*rand(.84,1.23),t=a+rand(-.24,.24)
 let x1=x+l*cos(t),y1=y+l*sin(t)
 let b=t+rand(-.39,.39)
 let m=x+cos(b)*l*.551,k=y+sin(b)*l*.551
 let off=rand(.71,1.29)
 let p=[x-sin(a)*width,y+cos(a)*width,m-sin(t)*width*.69,k+cos(t)*width*.69,x1-sin(t)*width*.64,y1+cos(t)*width*.64,x1+sin(t)*width*.47,y1-cos(t)*width*.47,m+sin(t)*width*.81,k-cos(t)*width*.81,x+sin(a)*width,y-cos(a)*width]
 if(courtTwigs)willowJoint(x,y,a,t,x1,y1,m,k,width,n,pal)
 else poly(p,pal[0])
 if(n>1){
  if(!courtTwigs){
  line([p[0],p[1],p[2],p[3],p[4],p[5]],pal[1],width*.29)
  line([p[10],p[11],p[8],p[9],p[6],p[7]],pal[2],max(1,width*.108))
  }
  for(let j=0;j<n;j++){
   let u=rand(-.58,.57)
   if(!courtTwigs)line([x-sin(a)*u*width,y+cos(a)*u*width,m-sin(t)*u*width*.67,k+cos(t)*u*width*.67,x1-sin(t)*u*width*.46,y1+cos(t)*u*width*.46],alpha(pal[3],.23),1.21)
  }
  if(chance(.37))strand(m,k,rand(61,272),rand(-15,17),pal,scale*.83)
 }
 if(n>0){
   let fork=rand(.25,.78)
   wood(x1,y1,t-fork,l*.751,width*.577,n-1,pal,scale)
   wood(x1,y1,t+fork*.88,l*.692,width*.685,n-1,pal,scale)
   if(chance(.467)&&n>1)wood(m,k,t+rand(-1.23,1.221),l*.688,width*.42,n-1,pal,scale)
 }else{
   thicket(x1,y1,l*.63,l*.42,ir(10,28),pal,scale*rand(.41,.87),chance(.11)?1:0)
 }
}
function bunch(x,y,w,h,pal,s=1){
 for(let i=0;i<w/(21*s);i++){
  let b=(rand()-.5)*w
  let len=rand(.32,1.27)*h*(1-abs(b/w))
  strand(x+b,y,len,rand(-.31,.31)*len,pal,s,.021)
 }
 for(let j=0;j<w/(71*s);j++){
  let a=rand(-w*.5,w*.5)
  thicket(x+a,y+rand(-8,13),41*s,18*s,39,pal,s)
 }
}
function sedge(x,y,n,s,pal){
 for(let j=0;j<n;j++){
  let xx=x+rand(-33,33)*s,h=rand(9,76)*s,u=rand(-.82,.82)*h
  let w=rand(.6,4.1)*s
  const shade=mixc(pick(pal),pal[1],.531),edge=mixc(pick(pal),pal[2],.637)
  const mark=chance(.159)
  const arm=sin(j*4.47+x*.18)
  markFoliage(xx+u*.36,y-h*.5,h*.651,1.641*w,atan2(-h,u),.832)
  curve([xx-w,y,xx+u*.071-w*1.7,y-h*.58,xx+u*.79-w*(1.53+.43*arm),y-h*.97,xx+u,y-h,xx+u*.83+w*.31,y-h*.97,xx+u*.21+w,y-h*.41,xx+w,y],null,1,shade)
  curve([xx,y,xx+u*.17,y-h*.66,xx+u*.92,y-h*.961],edge,.767)
  if(mark){
   line([xx+u,y-h,xx+u*1.13,y-h*1.26],mixc(pal[2],pal[3],.28),1.13)
   oval(xx+u*1.13,y-h*1.27,1.96*s,5.43*s,mixc(pal[2],pal[3],.52),null,1,atan2(u,h))
  }
 }
}
