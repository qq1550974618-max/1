// Coordinates are hundredths of the projected metre. y=619 is the eye level.
const tiers={
 peak: [3.82,-1700,-420,5180,1790,.872,91851,'coast'],
 weir: [2.72,-1670,-400,5950,1800,.942,10221,'coast'],
 copse:[1.88,-1780,-350,7260,1730,.83,72151,'galleries'],
 walk: [1.462,-1975,-210,8520,1520,.88,4102,'galleries'],
 border:[1.122,-1880,171,9750,1050,1.18,89152,'garden'],
 lip:  [.959,-2060,884,11080,570,.726,61351,'frieze'],
 screen:[.777,-2380,-224,13110,1860,.595,28230,'leaves']
}
function make(n,fn,grain,quant=0){
 if(args.length&&!args.includes(n))return
 let [p,x,y,w,h,scale,code,destination]=tiers[n]
 field(destination,x,y,w,h,scale,code)
 arrangeCourt(n,fn,p);finish('glen_'+n,grain,quant)
}
function smooth(a,b,t){let k=sat((t-a)/(b-a));return k*k*(3-2*k)}
const exp=Math.exp
function tint(x,ice,autumn,last){
 let mixv=smooth(-430,591,x)*(1-smooth(1923,3317,x))
 return mixc(mixc(autumn,ice,mixv),last,smooth(2883,4205,x))
}

function washedHills(x,y,w,c,scatter=1){
 for(let j=0;j<34;j++){
  let h=rand(1.47,11.916)*scatter,len=rand(22,179)*scatter
  oval(x+rand(-.53,.53)*w,y+rand(-30,31)*scatter,len,h,alpha(c,rand(.025,.108)),null,1,rand(-.053,.028))
 }
}
// A hand-placed skyline, with eroded ridges and broken, nearly horizontal snow light.
function pathSample(way,x){
 let j=1
 while(j<way.length&&way[j][0]<x)j++
 let a=way[max(0,j-1)],b=way[min(j,way.length-1)]
 let t=sat((x-a[0])/max(1,b[0]-a[0]))
 return a[1]+(b[1]-a[1])*(.54*t+.46*t*t*(3-2*t))
}
function crags(way,cold,summer,embers,fuzz,far){
 let heights=[],b=ox+W
 for(let x=ox;x<=b;x++) {
  let dil=(noise(x/176,fuzz)-.5)*.67+(noise(x/47,6)-.5)*.34+(noise(x/17,3)-.5)*.139+(noise(x/6,2)-.5)*.08+rand(-.021,.021)
  heights.push(pathSample(way,x)+dil*fuzz)
 }
 let edge=x=>heights[min(W,max(0,floor(x-ox)))]
 let base=x=>tint(x*3.82,cold,summer,embers)
 let shape=[]
 for(let x=ox;x<=b;x+=2)shape.push(x,edge(x))
 poly([...shape,b,oy+H,ox,oy+H],lin(ox,0,b,0,...Array.from({length:26},(_,i)=>base(ox+W*i/25))))
 g.save();g.clip()
 for(let j=0;j<1087;j++){
   let x=rand(ox,b),y=edge(x),h=rand(52,352),w=rand(11,124),s=sin(x*.01621)*.61+.1
   let illum=x<1403?1:-1
   let path=[x,y-5,x+s*w*.51,y+h*.256,x+rand(-.37,.17)*w+s*w*.841,y+h*.371,x+s*w*.97-w*.25*illum,y+h*.691,x+s*w,y+h,x+w*.308,y+h*.161]
   poly(path,alpha(s*illum<0?'ffe0bd':'192641',rand(.024,.107)))
   if(far&&chance(.577))for(let i=0;i<5;i++){
    let u=x+rand(-24,28),a=edge(u)-rand(2,8),dy=rand(15,123)
    let lit=edge(u+11*illum)>a+6
    if(lit)poly([u,a,u+rand(-6,11),a-3,u+dy*s*.57,a+dy*.449,u+dy*s*.326,a+dy],alpha('ffe5bd',rand(.12,.439)))
   }
 }
 for(let x=ox;x<b;x+=3){
   let sign=x<1407?1:-1
   if(edge(x+sign*11)>edge(x)+4){
    line([x,edge(x)+1,x+4,edge(x+4)+1,x+8,edge(x+8)+1],alpha('ffe6c8',far?.82:.298),rand(.4,3.7))
   }
 }
 rect(ox,275,W,941,vert(275,411,'efc79900','d4b6a425','dbb09b69'))
 for(let k=0;k<37;k++)washedHills(rand(ox,b),rand(438,681),633,'f9cfa4',1.21)
 g.restore()
}
function mountainRange(){
 // Thin drifting cloud sheets leave a clean disc above the watershed.
 for(let j=0;j<104;j++){
   let x=rand(ox,ox+W),y=rand(-98,453)
   washedHills(x,y,rand(112,484),pick(['f5cfad','e3c9be','bfb5b0']),rand(.24,.76))
 }
 crags([[-1760,176],[-1274,342],[-1071,219],[-715,405],[-173,224],[98,333],[285,157],[668,336],[812,269],[1150,459],[1435,561],[1614,503],[1865,296],[1951,317],[2140,135],[2289,270],[2471,189],[2708,354],[2903,291],[3417,164],[3612,223]],'6c92a8','977e89','a8757c',114,true)
 crags([[-1883,349],[-1223,292],[-612,338],[0,393],[457,479],[916,354],[1251,532],[1574,614],[1882,423],[1993,472],[2247,351],[2465,472],[2919,344],[3395,484],[3718,401]],'3e6d85','66596b','785460',88,false)
 halo(1426,488,593,458,'ffc078',.36)
}
// Fine silhouettes, starting with the forked trunk and ending at the sunward needles.
function spruce(x,y,h,w,ink,light,stroke=1){
 local(x,y,rand(-.076,.076))
 
 poly([-w*.039,0,w*.041,0,0,-h],ink)
 for(let j=0;j<2;j++){
   let s=j*2-1,outline=[0,-h]
   for(let f=.028;f<.919;f+=rand(.056,.147)){
    let dy=-h*(1-f),rx=w*s*pow(f,.673)*rand(.629,1.096)
    outline.push(rx*.392,dy,rx*.916,dy+h*.086,rx,dy+h*.055,rx*.823,dy+h*.123,rx*.431,dy+h*.099)
    if(h>65&&chance(.81)){
     let tip=rx*.874,hh=dy+h*.093
     for(let i=0;i<6;i++)line([tip,hh,tip+rand(-.35,.31)*w,hh+rand(-.051,.053)*h],alpha(ink,.831),stroke*rand(.61,2.27))
    }
   }
   poly(outline.concat([0,-h*.072]),ink)
   if(light&&j==1)line(outline,alpha(light,.46),max(.42,min(1.76,h*.007)))
 }
 pop()
}
function footHills(){
 let depth=p=>524-93*sin(p*.004)-73*sin(.0031*p+1.1)+noise(p*.008,44)*41+148*exp(-((p-1931)**2)/186423)
 for(let i=0;i<3;i++){
   let y=x=>depth(x+133*i)+i*44-20+68*noise(x/193,8+i)
   let base=x=>mixc(tint(x*2.72,'456b7b','66627a','7f4b4a'),'101f32',i*.172)
   for(let x=ox;x<ox+W;x+=36)poly([x,y(x),x+37,y(x+37),x+37,1242,x,1242],base(x))
   for(let x=ox;x<ox+W;x+=rand(2,9)){
    let h=rand(6,43)*(1+.32*i)
    spruce(x,y(x)+6,h,h*rand(.126,.41),mixc(base(x),'1a2131',rand(.04,.24)))
   }
   g.save();g.globalCompositeOperation='source-atop';rect(ox,0,W,1401,vert(314,396,'dfae8c00','dfae8c00',i===2?'f9ba8a36':'f5c9a553'));g.restore()
 }
 // A string of roofs and smoke winding along the contour of the lost shore.
 for(let j=0;j<92;j++){
   let x=rand(ox,ox+W),y=742-82*noise(x/332,6)
   village(x,y,rand(.39,1.18))
 }
 for(let x=ox;x<ox+W;x+=rand(3,11)){
  let h=rand(21,78),y=791-55*noise(x/332,6)+noise(x/67,2)*48
  let ink=tint(x*2.72,'284958','3c3845','513440')
  rect(x,y-3,13,548,ink)
  spruce(x,y+4,h,h*rand(.174,.365),ink)
 }
 halo(1984,541,624,489,'ffd39c',.407)
}
function village(x,y,s){
 local(x,y,0,s)
 let dark=tint(x*2.72,'293e51','474350','53353b')
 for(let k=0;k<ir(3,9);k++){
  let u=rand(-66,73),w=rand(14,51),h=rand(13,34),top=-h-rand(2,16),v=rand(5,19)
  rect(u,top,w,h+101,mixc(dark,'e7cda7',rand(.029,.139)))
  poly([u-4,top,u+.29*w,top-v,u+w,top-v,u+w+5,top+2],dark)
  line([u-4,top,u+.29*w,top-v,u+w,top-v],alpha('fcce9c',.596),.9)
  if(chance(.31))rect(u+5,top-v-6,4,13,dark)
  for(let t=4;t<w-3;t+=7)if(chance(.43)){
   rect(u+t,top+3,2,5,'ffdb8a');halo(u+t,top+5,9,9,'ffb264',.334)
  }
 }
 pop()
}
