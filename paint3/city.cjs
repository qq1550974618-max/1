function belfry(x,y,w,h,tone,rim,rich,spire,light){
 local(x,y)
 let side=mixc(tone,'000b21',.28),sh=alpha('000817',.37),lit=alpha(rim,.39)
 rect(-w/2,-h,w,h+rand(55,196),hor(-w/2,w,tone,tone,[.57,side],side))
 let count=max(1,floor(w/11))
 if(spire){
  let top=rand(.46,1.14)*w*(rich?2.69:1.44)
  poly([-.69*w,-h+4,-.31*w,-h-top*.25,-.042*w,-h-top,.13*w,-h-top*.76,.38*w,-h-top*.23,.65*w,-h+2],tone)
  poly([0,-h-top,0,-h+3,.61*w,-h+3,.28*w,-h-.28*top],side)
  line([-.58*w,-h,-.31*w,-h-.25*top,0,-h-top-24],lit,1)
  rect(-1,-h-top-24,2,34,tone)
  rect(-7,-h-top-16,14,2,tone)
  if(rich){
   for(let s of [-1,1])for(let i of [.43,.29]){
    let ww=i*w,xx=s*ww
    let y0=-h-rand(.18,.42)*top
    rect(xx-w*.065,y0,w*.13,h*.55+top*.47,s<0?tone:side)
    poly([xx-w*.109,y0,xx,y0-rand(20,58),xx+w*.109,y0],tone)
    rect(xx-1,y0-52,1.4,55,tone)
    rect(xx-w*.096,y0+7,w*.19,3,rim)
   }
   let r=w*.18
   circle(0,-h+w*.34,r,tone,lit,2)
   circle(0,-h+w*.34,.88*r,chance(.35)?alpha(light,.49):sh)
   for(let i=0;i<8;i++)line([0,-h+w*.34,r*cos(i*pi/4),-h+w*.34+r*sin(i*pi/4)],tone,1.5)
  }
 }else{
   for(let u=-w*.52;u<w*.51;u+=13)if(chance(.4))rect(u,-h-rand(7,35),rand(3,8),39,tone)
 }
 for(let top=-h;top<1;top+=rand(19,48)){
  rect(-w*.54,top,w*1.08,rand(3,7),side)
  rect(-w*.53,top,w*rand(.22,1),1.4,lit)
  if(!rich||top>-h+w*.63)for(let j=0;j<count;j++){
    let x=-w*.5+(j+.5)*w/count
    if(chance(.18))continue
    let hh=rand(3,13), b=rand(1.5,3.5)
    let q=chance(.33)?alpha(light,rand(.31,.99)):sh
    rect(x-1,top+9,b+2,hh+2,side);rect(x,top+10,b,hh,q)
    if(chance(.2))rect(x,top+10+hh*.32,b,1,tone)
  }
 }
 line([-w/2,-h-1,-w/2,0],lit,1.2)
 pop()
}
function quay(x0,x1,y,r,c,s){
 local(x0,y)
 let len=x1-x0
 for(let x=0;x<len;x+=r*2){
   // Deep bays, small stones, brass uprights and open fill between piers.
   g.beginPath();g.moveTo(x,-21);g.lineTo(x+2*r,-21);g.lineTo(x+2*r,r+140)
   g.lineTo(x+1.89*r,r+140);g.lineTo(x+1.89*r,r);g.arc(x+r,r,.89*r,0,-pi,true)
   g.lineTo(x+.11*r,r+140);g.lineTo(x,r+140);g.closePath();paint(c)
   dotarc(x+r,r,r*.952,pi,tau,s,2.1)
   rect(x-r*.18,-8,.36*r,2*r,c)
   rect(x-r*.14,27,.28*r,7,s)
   for(let j=0;j<15;j++)rect(x+j*2*r/15,-35,2,19,c)
   rect(x-10,-53,20,45,c);rect(x-14,-54,28,3,c)
   rect(x-2,-75,4,29,c);circle(x,-77,3,'e2af86')
  }
 rect(0,-37,len,2.5,c);rect(0,-17,len,2.5,s)
 pop()
}
function remote(P){
 for(let i=0;i<4;i++){
   let ybase=741+i*61
   let c=['4c6981','3a5168','2b4257','1b2d42'][i]
   for(let x=-1560;x<3800;){
      let w=rand(13,29+i*19),h=rand(44,160)+51*noise(x*.017,i),y=ybase+rand(-82,29)
      let tall=chance(.085)
      if(tall){w*=1.64;h+=rand(47,239)}
      belfry(x,y,w,h,mixc(c,'142137',rand(.07,.38)),'9cc3cf',tall,tall||chance(.35),pick(['ffcab3','f9aa71','fdead6']))
      x+=w*rand(.61,1.15)
   }
   rect(ox,ybase,W,870,vert(ybase,640,c,'406581','152333'))
   rect(ox,279,W,918,vert(279,918,'729bb700','6d9aba1f','77adc778','2c405c2c'))
   if(i==1||i==3)quay(-1620,3690,ybase-54,rand(79,136),mixc(c,'131b33',.13),alpha('d4baa0',.3))
 }
 for(let [x,y,w,h] of [[-417,850,98,334],[657,819,75,388],[1018,877,111,386],[1597,828,70,252],[2136,795,90,402],[2636,838,62,238],[3020,822,148,400]]){
  belfry(x,y,w,h,'21344c','99cedb',true,true,'ffce8e')
  for(let j of [-1,1])belfry(x+w*j*.7,y,w*.49,h*rand(.43,.79),'22354c','839ebe',true,true,'f0ce8e')
  for(let j of [-1,1]){
   curve([x,y-h*.69,x+rand(69,118)*j,y-92,x+207*j,y-62],'27344a',3)
   curve([x,y-h*.69+5,x+rand(82,114)*j,y-62,x+207*j,y-62],'192335',1.8)
  }
 }
 for(let i=0;i<5600;i++){
   let x=rand(ox,ox+W),y=rand(694,1040)
   rect(x,y,rand(1,6),rand(1,4),alpha(pick(['ffb28a','ffb582','df8045','ffe7c6']),.66))
 }
 rect(ox,312,W,840,vert(312,840,'8eafc800','80b6cd16','699cbd59','6c9db97b'))
 for(let j=0;j<31;j++){
   let x=rand(-1320,3550),y=rand(712,943)
   halo(x,y,rand(149,906),rand(12,92),'b6dcdf',rand(.084,.25))
 }
 // Canal, rippled reflections and rain.
 rect(ox,973,W,580,vert(973,580,'44637a','163347','0d2235'))
 for(let i=0;i<322;i++){
   let x=rand(ox,ox+W),h=rand(29,352),c=pick(['e1c9ab','ffbd8f','96c9d1'])
   for(let j=0;j<h;j+=rand(2,8))rect(x+rand(-1,1)*(.03*j+3),973+j,rand(2,12+j*.16),rand(.76,2.7),alpha(c,.58*(1-j/h)*rand(.2,.89)))
 }
}
