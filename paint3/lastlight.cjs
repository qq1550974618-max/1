// Battered iron fan-work and iris beds, close enough to see the old gilding.
function gateLeaf(a,b,c,p){
 const [x,y]=a,[u,v]=b
 curve([x,y,x+c*11,y-31,u+c*7,v+6,u,v],p[0],1.73)
 curve([x,y,x+c*11,y-31,u+c*7,v+6,u,v],alpha(p[3],.91),.523)
}
function fan(x,y,s,torn){
 local(x,y,0,s)
 const p=metalG
 let second=1.
 for(let k=0;k<7;k++){
   let a=(k-3)*.326,u=sin(a)*45,v=-cos(a)*55-21
   if(torn&&k>=4){v+=15;u+=6}
   gateLeaf([0,0],[u,v],k-3,p)
   local(u,v,a)
   poly([0,-5,3,1,0,8,-3,1],p[2],p[0],.8)
   line([0,-4,0,7],p[4],.611)
   pop()
 }
 for(let sign of [-1,1]){
   local(0,0,0,sign,1)
   for(let a of [0,-1]){
    let q=pathD('M 0 -9 C 4 -26 31 -48 41 -31 C 49 -16 33 -3 27 -12 C 21 -20 29 -27 34 -21 C 36 -19 34 -15 31 -16',null,a?'3d413e':'161921',a?1.15:3.697)
   }
   pop()
 }
 poly([0,-28,8,-15,0,-5,-8,-15],metalG[0],metalG[2],1.65)
 oval(0,-15,2.871,6.91,metalG[3])
 pop()
}
function railing(x,y,count,s,damage=false){
 local(x,y,0,s)
 for(let k=0;k<count;k++){
   let u=k*98
   fan(u+49,0,1,damage&&k===1)
   rect(u-3,-91,7,96,hor(u-3,7,metalG[0],metalG[2],metalG[0]))
   for(let h of [-16,-76,-85]){
    rect(u-5,h,11,4,metalG[1]);line([u-5,h,u+5,h],metalG[3],.935)
   }
   poly([u,-113,u-6,-96,u,-86,u+6,-96],metalG[1],metalG[2],.741)
   if(!damage||k!==1){
    rect(u,-83,99,6,metalG[0])
    rect(u,-83,99,1.1,metalG[3])
   }
 }
 moulding(-18,-4,count*98+41,18,metalG)
 for(let i=0;i<count*2;i++){
  if(chance(.439))continue
  let u=rand(0,count*98)
  strand(u,-81,rand(33,126),rand(-37,19),fernG,.438)
 }
 pop()
}
function iris(x,y,s,paint){
 // A wind-bent spray seen in three-quarter view. Keep exactly the fifteen
 // original draws from the shared seed so the garden plan stays in place.
 const h=rand(38,98),u=rand(-37,31)
 const anchors = [0,1,2].map(i=>[rand(-28,18),rand(29,77)])
 const lean=rand(-.36,.42), stretch=rand(.771,1.155)
 for(let skip=0;skip<5;skip++)rand()
 const seedling=hash(x*2181,y*791),silk=mixc(paint[0],paint[1],.3)
 const shadow=mixc(paint[2],'222834',.27)
 local(x,y,0,s)
 curve([0,0,u*.12,-h*.64,u,-h],'242e2d',1.82)
 curve([.61,0,u*.12+.5,-h*.64,u+.41,-h],'6b724d',.64)
 anchors.forEach(([dx,v],i)=>{
   const shoulder=.32+.11*i
   curve([0,0,dx*.84,-v*shoulder,dx*.42,-v*.872,dx,-v,dx*.71,-v*.934,dx*.59,-v*.37,0,0],
       '2f382e',.44,lin(0,0,dx,-v,'1e2928',i===1?'475444':'384737','636641'))
   curve([0,0,dx*.39,-v*.638,dx,-v],'677058',.52)
 })
 local(u,-h,lean,stretch*.848, .56+.395*seedling)
 const r=.658+.311*seedling
 if(seedling<.232){
   pathD('M-2 2Q-10 -4 -4 -12 Q-2 -15 2 -11Q9 -8 2 2Z',hor(-6,12,shadow,paint[1],silk,paint[2]))
   pathD('M0 3L-7 -8L0 -1L6 -5L3 2Z','364135')
 }else{
   // Curled petals and two staggered arcs of outer sepals, with the lip
   // casting a cool shadow into the middle of each blossom.
   for(let b=0;b<5;b++){
     const a=b*1.246+seedling*.62,rise=.813+.216*cos(seedling*19.+b)
     local(0,.75,a,r*.953,r*rise)
     const light=.37+.46*cos(a-.5)
     const tip=mixc(paint[1],silk,max(.04,light))
     pathD('M0 1 C-2 -1 -8 -6 -7 -11 Q-5 -15 -1 -14 L1 -12 Q6 -15 7 -11 C7 -6 3 -1 0 1Z',vert(-14,15,tip,paint[1],shadow),alpha(shadow,.56),.52)
     curve([-5,-11,-5,-9,-1,-5,-1,-2],alpha(tip,.84),.83)
     curve([1,-11,4,-8,2,-4],alpha(shadow,.44),.68)
     pop()
   }
   for(let n=0;n<3;n++){
     local(0,0,n*2.13+1.45, .89, .74)
     pathD('M-5 -6 Q-2 -10 3 -7 Q4 -4 1 1 Q-3 -2 -5 -6Z',vert(-8,9,silk,paint[1],shadow))
     curve([-4,-6,-2,-7,2,-6],alpha(paint[0],.5),.87)
     pop()
   }
   oval(-.6,0,2.32,1.83,shadow)
   for(let j=0;j<4;j++)oval(cos(j*1.72)*1.94,sin(j*1.72)*1.46-.77,.72,.92,j===1?'cf9763':'997245')
 }
 pop();pop()
}
function planting(p){
 // The back of the playable strip is kept open opposite the wheel and the duel.
 let flower=[['d6be9c','af7762','62394a'],['c48964','873e40','582838'],['93a8b7','395467','272d43']]
 for(let [x,y,n,s] of [[-1377,946,3,.92],[-668,937,3,.842],[-37,908,3,.93],[368,863,2,.856],[1749,879,2,.88],[2009,925,2,.912],[2796,938,2,.66],[3326,945,2,.745],[3618,939,3,.833],[5362,940,2,.859],[5777,913,3,.921],[6172,917,3,.831]]){
   let w=n*98*s
   terrace(x-17,y,w+36,204)
   railing(x,y,n,s,true)
   for(let u of [x,x+w]){
    let h=rand(123,181)
    spindle(u,y+39,h,47)
    if(chance(.475))vase(u,y+36-h,.725,chance(.677)?burnt:mossy)
   }
   for(let j=0;j<19;j++){
    let u=x+rand(0,w)
    thicket(u,y+5,21,13,13,pick([fernG,ivyCool,ivyAmber]),.717)
    if(chance(.367))iris(u,y,rand(.372,.726),pick(flower))
   }
 }
 for(let [start,stop,h] of [[-1370,-919,951],[-769,-374,951],[-127,297,951],[306,608,915],[1772,2213,926],[2840,2948,938],[3209,3773,958],[3841,4126,951],[5124,5581,951],[5741,6616,952]]){
   for(let j=start;j<stop;j+=rand(27,97)){
    let y=h+rand(-16,32)
    scar(j,y+119,rand(96,156),138,tileG)
    sedge(j,y,16,rand(.417,1.),fernG)
    thicket(j,y,38,24,25,pick([fernG,mossy,ivyAmber]),.867)
    if(chance(.524)){
      let tones=pick(flower)
      for(let i=0;i<9;i++)iris(j+rand(-27,21),y+rand(6,18),rand(.461,1.012),tones)
    }
   }
 }
}
function sill(){
 for(let [x,end,y] of [[-1596,381,1028],[759,1321,958],[1493,2144,961],[2652,3487,1028],[3761,7571,1029]]){
  // Trailing vines reveal discontinuities in the platform, leaving every gap visible.
  for(let u=x+57;u<end-47;u+=rand(148,447)){
   let w=rand(46,128)
   thicket(u,y+8,w*.61,14,46,shade,.91)
   bunch(u,y+4,w,rand(37,155),pick([fernG,shade,ivyAmber]),.831)
   if(chance(.43))strand(u+11,y+2,rand(67,181),rand(-12,11),ivyCool,.746)
  }
 }
}
function lens(p){
 // Foreground occlusion comes from a different set of plants, never a scaled backplate.
 for(let [x,y,d,s] of [[-1869,201,1,1.167],[-692,126,-1,1.31],[236,101,-1,1.02],[968,68,1,1.014],[2112,177,1,.96],[2743,122,-1,.972],[3650,152,1,1.02],[4976,158,1,.961],[6873,52,-1,1.15],[8330,128,1,1.072],[9407,197,-1,1.17]]){
   for(let i=0;i<2;i++){
     let a=d===1?rand(.08,.45):pi-rand(.12,.448)
     wood(x,y,a,rand(218,336)*s,rand(8,24),4,inkLeaf,1.627)
   }
 }
 for(let x=ox-100;x<ox+W;x+=rand(346,708)){
   let v=rand(1191,1264)
   let w=rand(91,184)
   for(let j=0;j<9;j++){
     let u=x+rand(-w,w)
     sedge(u,v+rand(-27,56),27,rand(1.24,2.553),inkLeaf)
     thicket(u,v,rand(66,121),rand(47,92),rand(18,49),inkLeaf,rand(1.37,2.411))
   }
   wood(x,v+76,rand(-2.716,-.51),rand(75,177),11,3,inkLeaf,1.418)
 }
}
const tasks={peak:mountainRange,weir:footHills,copse:pinewood,walk:paths,border:planting,lip:sill,screen:lens}
let level=0
for(let [key,job] of Object.entries(tasks)){make(key,job,[5,6,7,8,8,9,6][level],0);level++}
