// Each masonry course has a clipped, chipped face and unequal mortar joints.
function crack(x,y,len,c,light,weight=1.2){
 let q=[x,y],k=ir(3,7),f=rand(-.45,.36)
 for(let i=0;i<k;i++){
   x+=len*(rand(-.52,.54)+f)/k;y+=len/k;q.push(x,y)
   if(i>1&&chance(.19))line([x,y,x+len*.16,y+len*.03,x+len*.14,y+len*.24],c,weight*.67)
 }
 line(q.map((e,i)=>i%2?e:e+weight*.84),light,weight*.6);line(q,c,weight)
}
function blockface(x,y,w,h,c,lit,wet=1){
 let a=rand(1,5),e=rand(1,5),j=rand(0,h*.23),b=rand(0,h*.16)
 let p=[x+a,y,x+w-e,y,x+w,y+b,x+w-1,y+h-3,x+w-e,y+h,x+j*.62,y+h,x,y+h-j,x+1,y+4]
 let tint=mixc(c,lit,rand(.04,.31))
 poly(p,vert(y,h,tint,mixc(c,lit,.14),c,c))
 let clr=alpha(lit,rand(.21,.55))
 line([x+1,y+h*.46,x+1,y+3,x+a,y+1,x+w-e,y+1],clr,1.7)
 line([x+2,y+h-j,x+j*.62,y+h-1,x+w-3,y+h-2,x+w-2,y+h-7],alpha('08111d',.6),1.85)
 if(h>25){
  for(let i=0;i<w/7;i++){
   let a=rand(x,x+w-6),u=rand(y+1,y+h-4)
   rect(a,u,min(x+w-a,rand(1,16)),rand(.7,3),chance(.67)?alpha(c,.48):alpha(lit,.084))
  }
  if(chance(.4*wet))crack(rand(x+w*.27,x+w*.78),y+1,rand(.34,.89)*h,alpha('020a16',.42),alpha(lit,.45))
  for(let i=0;i<3;i++){
   let u=rand(x+7,x+w-4)
   poly([u,y+2,u+rand(2,9),y+1,u-2,y+rand(4,9)],alpha(c,.77))
  }
 }
}
function wall(x,y,w,h,s,c,lit,wet=1){
 g.save();g.beginPath();g.rect(x,y,w,h);g.clip()
 rect(x,y,w,h,mixc(c,'050818',.42))
 for(let j=0;j<h/s;j++){
  let u=x-(j%2)*s*.93-rand(0,s*.17)
  while(u<x+w){
   let wid=rand(s*1.33,s*2.41)
   let base=mixc(c,pick(['405863','100e19','142331','5b524e']),rand(.04,.34))
   blockface(u,y+j*s,wid-2,s-2,base,lit,wet);u+=wid
  }
 }
 for(let k=0;k<w*h/14076;k++){
  let x1=rand(x,x+w),y1=rand(y,y+h)
  halo(x1,y1,s*rand(.34,2.4),s*rand(.59,3.16),pick(['0a142a','090d19','87afa4']),rand(.088,.32))
 }
 g.restore()
}
const bronze=['100f1e','31252c','745243','b68a56','e3b877']
const slate=['0e1624','192937','2d4554','526978','7fa0ac']
const deepstone=['0b121d','0f1c2c','1b2a39','344554','638494']
function cornice(x,y,w,h,p=slate){
 rect(x-w*.5,y,w,h,vert(y,h,p[3],p[1],[.63,p[2]],p[0]))
 rect(x-w*.495,y,w*.99,h*.088,p[4])
 rect(x-w*.5,y+h*.475,w,h*.087,p[0])
 rect(x-w*.512,y+h*.32,w*1.024,h*.159,vert(y+h*.32,h*.159,p[3],p[0]))
 rect(x-w*.512,y+h*.87,w*1.024,h*.12,p[0])
 for(let j=0;j<w*.16;j++)rect(x+rand(-.49,.45)*w,y+rand(.01,.88)*h,rand(.5,7),rand(1,2.6),alpha(pick(p),.52))
}
function rib(x,y,width,h,p=slate,detail=true){
 let w=width
 local(x,y)
 rect(-w*.5,0,w,h,hor(-w*.5,w,p[0],p[1],p[0],p[2],p[1],p[0]))
 for(let j=-2;j<3;j++){
   let mw=(j===0?.29:.201)*w,u=j*w*.192-mw*.5
   let r=hor(u,mw,p[0],j<1?p[2]:p[1],p[2],j<1?p[3]:p[2],p[0])
   rect(u,0,mw,h,r)
   rect(u+.61*mw,0,.045*mw,h,alpha(p[4],.48))
   for(let k=0;k<h/(w*.94);k++){
    let v=w*(k+(.1+j*.021))*.93
    rect(u,v,mw,2,p[0]);rect(u+1,v+2,mw*.81,1.4,p[3])
    if(chance(.36))crack(u+.48*mw,v,w*.24,p[0],alpha(p[3],.44),.78)
   }
   for(let i=0;i<h/13;i++){
     let u1=rand(u,u+mw),y1=rand(0,h-16)
     rect(u1,y1,rand(.5,2.41),rand(1,26),alpha(pick(p),rand(.05,.5)))
   }
 }
 for(let i of [0,.32,.35,.67,.82,.86,.9,.96]){
   cornice(0,h*i,(i===0?1.24:1.104)*w,w*(i===0?.24:.091),p)
 }
 if(detail){
  for(let j=-3;j<4;j++){
   local(w*j*.129,w*.26,j*.137)
   pathD('M 0 21 Q 3 -4 17 -28 Q 8 -46 -1 -22 Q -18 -53 -15 -22 Q -7 -5 0 21 Z',p[2],p[0],1.4)
   line([0,17,0,-18,6,-26],p[3],2);circle(4,-21,2.2,p[4]);pop()
  }
  for(let z of [-1,1]){
   local(z*w*.29,-w*.296,0,w*.00227)
   pathD('M -90 150 L -89 -69 Q 0 -143 0 -227 Q 22 -156 92 -61 L 92 147 Z',p[1],p[3],6)
   pathD(gothic(0,-115,114,229),p[0],p[2],12)
   foil(0,34,43,4,0,p[3],7)
   rect(-107,109,216,19,p[3]);pop()
  }
 }
 cornice(0,-.134*w,1.45*w,.213*w,p)
 cornice(0,h-.084*w,1.31*w,.195*w,p)
 cornice(0,h+.081*w,1.55*w,.142*w,p)
 pop()
}
function archivolt(x,y,r,w,p=slate,ornate=true,start=pi,stop=tau){
 local(x,y)
 g.lineCap='butt'
 dotarc(0,0,r,start,stop,p[0],w*1.07)
 dotarc(0,0,r,start,stop,p[2],w*.88)
 let n=round((stop-start)*r/(w*.69))
 for(let j=0;j<n;j++){
  let a=start+(stop-start)*(j+.5)/n
  let da=(stop-start)*.49/n
  let hot=mixc(p[1],p[3],rand(.04,.62))
  dotarc(0,0,r,a-da,a+da,hot,w*.7)
  dotarc(0,0,r-w*.29,a-da,a+da,p[3],2)
  dotarc(0,0,r-w*.17,a-da,a+da,p[0],4)
  if(j%2===0&&ornate){
    let m=r+w*.151
    local(cos(a)*m,sin(a)*m,a,w*.009)
    foil(0,0,22,4,0,p[0],3,p[1]);star(0,0,15,4,0,p[3]);pop()
  }
 }
 for(let [off,c,k] of [[-.5,0,.096],[-.462,3,.041],[-.419,1,.054],[-.374,2,.033],[-.285,0,.036],[.01,1,.057],[.048,3,.027],[.33,1,.042],[.41,3,.036],[.48,0,.064]]){
   dotarc(0,0,r+w*off,start,stop,p[c],w*k)
 }
 if(ornate){
  for(let i=1;i<n*3;i++){
    let a=start+(stop-start)*i/(n*3)
    circle(cos(a)*(r-w*.1),sin(a)*(r-w*.1),w*.023,alpha(p[4],.69))
  }
 }
 pop()
}
