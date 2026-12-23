function flagstones(){
 let w=2304,h=564
 field('slate',0,0,w,h)
 rect(0,0,w,h,'172535')
 let p=['162737','344453','54646a','74818a','b1c1bf']
 for(let j=0;j<6;j++){
   let v=h*j/6,k=j===2||j===3?6:9,ww=w/k
   for(let i=-1;i<k;i++){
    let x=i*ww+(j%2)*ww*.5
    let c=mixc('384755','63737f',rand(.21,.89))
    blockface(x+2,v,ww-4,h/6-3,c,'9aaaae',1.8)
    for(let i=0;i<36;i++){
      let r=rand(6,45),a=rand(x+7,x+ww-7),b=rand(v,v+h/6)
      halo(a,b,r,r*.64,pick(p),rand(.041,.291))
    }
    if(chance(.67))crack(x+rand(.04,.96)*ww,v+1,rand(47,115),'25313b','8c9da0',1.61)
   }
 }
 for(let y of [53,505]){
  for(let k of [-1,1]){
    rect(0,y+k*27,w,9,'141b2a')
    rect(0,y+k*27,w,3,'8b755b')
    rect(0,y+k*27+2,w,2,'756346')
    rect(0,y+k*22,w,2,'a18a65')
  }
  for(let u=0;u<48;u++){
    let x=u*(w/48)+17
    star(x,y,21,4,0,'2d3640','b29b62',2,.37)
    circle(x,y,5,'445465','84624e',3)
    line([x-9,y-3,x-3,y-8],'b6a884',2)
  }
 }
 for(let x of [384,1152,1920]){
  for(let k of [126,136,164,183]){
    circle(x,282,k,null,'273844',6);circle(x,282,k-1,null,'927654',2)
  }
  star(x,282,127,12,pi/12,'405462','8b7759',3,.67)
  star(x,282,93,6,0,'364a5d','948668',2,.6)
  circle(x,282,62,'354554','947757',2)
  foil(x,282,55,6,0,'938369',6)
  for(let j=0;j<72;j++){
    let a=tau*j/72
    line([x+cos(a)*142,282+sin(a)*142,x+cos(a)*(j%3?151:163),282+sin(a)*(j%3?151:163)],'9b8359',j%3?2:4)
  }
 }
 for(let i=0;i<20000;i++){
  let u=rand(1,w),v=rand(0,h)
  let q=rand(1,11)
  let c=pick(['101925','42535d','adaba4'])
  rect(u,v,q,rand(.5,3),alpha(c,rand(.064,.481)))
 }
 for(let i=0;i<110;i++){
   let u=rand(0,w),v=rand(0,h)
   let s=rand(1,9)
   oval(u,v,s*1.74,s*.88,'121d29bb')
   if(chance(.65))leaf(u,v,s*1.85,s,rand(0,tau),ivyWarm,true)
   else blockface(u,v,s*1.56+4,s+5,'303748','9a8882')
 }
 finish('slate',16,3)
}
function abutment(P){
 let rock=['070f1b','151d2a','223545','415b68','697e82']
 let edge=10000
 // Cut the spans along the same slope as the floor used for collision.
 for(let [u0,u1,h1,h2] of landings){
  let x=u0*100/P,x1=u1*100/P,base=619+(381-h1*100)/P-2
  let length=x1-x
  local(x,base)
  g.transform(1,-(h2-h1)/(u1-u0),0,1,0,0)
  g.save();g.beginPath();g.rect(0,0,length,650);g.clip()
  rect(0,0,length,94,'060e17')
  for(let r=0;r<2;r++){
   let a=-r*32
   while(a<length){
    let w=rand(72,181)
    let k=rand(23,32)
    blockface(a,1+r*26,w,k,rock[1],rock[3])
    line([a+8,2+r*26,a+w*.56,2+r*26],alpha(rock[4],.63),1.4)
    a+=w
   }
  }
  for(let t=0;t<length;t+=48){
   let c=pick([rock[3],rock[4],'645045'])
   rect(t,48,48,3,c)
   star(t+23,71,14,4,0,rock[1],alpha(c,.81),1.54,.47)
   circle(t+23,71,3,c)
   line([t,60,t+9,70,t,80],rock[2],2.43)
  }
  for(let t=0;t<length;t+=298){
    let r=151
    archivolt(t+r,241,r,53,rock,false)
    rib(t,234,55,183,rock,false)
    for(let j=0;j<2;j++){
      let x1=t+rand(3,100)
      line([x1,84,x1+35,112,x1+28,143],rock[0],4)
    }
    rect(t-42,42,84,86,rock[0])
    blockface(t-29,46,58,72,rock[1],rock[3])
    foil(t,75,20,4,0,rock[3],2,'0d1426')
    cornice(t,109,73,11,rock)
    if(chance(.71)){
      bunch(t+28,94,116,rand(65,281),inkLeaf,.97)
      chain(t,129,t+298,144,rand(45,114),6,'0b1220','4e4845',true)
    }
    if(chance(.27))fenlight(t,194,.57,1)
  }
  rect(0,2,length,248,vert(2,248,'070d1a22','030a16b6','0308142a'))
  for(let t=0;t<length;t+=rand(27,212)){
    if(chance(.73))strand(t,13,rand(71,318),rand(-47,53),chance(.73)?inkLeaf:ivyCool,rand(.58,1.11),.017)
    thicket(t,8,rand(12,61),rand(2,9),ir(17,51),inkLeaf,.62)
  }
  g.restore()
  for(let t=0;t<length;t+=rand(3,58)){
    let a=rand(.57,4.16)
    let c=pick(['172632','29414b','795753'])
    poly([t,2,t+a,-a*.29,t+a*2,-a*.36,t+a*2.42,2.4],c,alpha('5a7e82',.46),.71)
    if(chance(.15))leaf(t,3,a*2.6,a,rand(-1.8,0),ivyWarm)
  }
  pop()
 }
}
