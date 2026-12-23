// Repaint the actual garden vista on its native canvas, with its original
// seed and the same stoneLanding pass. Never render a second pane overlay.
if(args.includes('yard_grove')){
 function house(x,y,s){
  const idx=[-665,-97,162,1574,2429,3129,4732].indexOf(x)
  // Entrance is a single vaulted terrace. Leave the view through the trees
  // open and let the existing ashlar and distant arches read uninterrupted.
  if(idx<3)return
  const saved=seed, strength=[.58,.37,.18,.31,.33,.17,.38][idx]
  local(x,y,0,s)
  let cap=idx<2?(795-y)/s:9
  let shade='2a2a32',ridge='5d5048',cool='343238'
  let body=hor(-44,88,'303039','40383a','363539','313039')
  // The foot disappears behind the parapet instead of floating above it.
  rect(-43,-30,86,cap+32,body)
  if(idx>1||idx===1){
    rect(-42,cap,84,235,hor(-42,84,'303038','37373e','34343a','2c3037'))
    for(let h=cap;h<200;h+=25){
      rect(-42,h,84,2,'242833')
      rect(-41,h+2,83,.9,'474347')
      line([h%2?12:-17,h+2,h%2?12:-17,h+25],'292a33',1.6)
    }
  }
  for(let j=0;j<2;j++){
    let w=j?46:50
    rect(-w,cap-7*j,w*2,9,vert(cap-7*j,9,'464244','373438','2d3036'))
  }
  rect(-41,-134,82,119,body)
  let bright=mixc('765446','f4b45b',strength)
  for(let j=0;j<4;j++){
    let z=-34+j*18,v=idx===2&&j>=2?.06:Math.max(.09,strength+.13*Math.cos(j*1.97+idx*3))
    // Amber reflected from inside the room. The eave shades the upper third.
    rect(z,-113,13,52,vert(-113,52,'553e39',mixc('936454','de9657',v),mixc('a86c48','ffbf69',v),'79523f'))
    line([z+6.5,-113,z+6.5,-61],alpha(shade,.72),1.4)
    for(let k=0;k<5;k++)line([z,-105+9*k,z+13,-105+9*k],alpha(shade,.7),1.5)
    for(let k=0;k<8;k++)rect(z+rand(0,9),rand(-98,-66),rand(1,4),rand(1,3),alpha(bright,.17))
    rect(z,-58,13,18,'2f2a31')
    rect(z+1,-56,10,14,'41383a')
  }
  rect(-43,-125,86,39,vert(-125,39,alpha('171d2c',.91),alpha('28262b',0)))
  for(let z of [-41,37]){rect(z,-128,4.5,104,hor(z,4.5,'252932','51413e','272632'))}
  for(let h of [-125,-60,-34,-15]){
    rect(-45,h,90,5,vert(h,5,'504640','353136','272632'))
  }
  rect(-25,-178,50,54,body)
  for(let k=0;k<2;k++){
   let v=-121-k*48,w=k===0?68:44
   local(0,v)
   pathD('M-'+w+' -12Q-27 -10 -9 -48L9 -48Q28 -10 '+w+' -12L34 0L-34 0Z',vert(-48,50,'262936','353540','393840','202633'),shade,1.3)
   for(let side of [-1,1]){
    local(0,0,0,side,1)
    for(let j=0;j<12;j++){
     let a=j/12,i=6*a,b=35*a,d=-5-4*a
     curve([i,-46,i+1,-20,b,d],alpha('111722',.47),1.87)
     curve([i+1,-46,i+3,-21,b+1,d],alpha('78655b',.23),1.28)
    }
    curve([w,-12,25,-12,8,-47],alpha('947157',.55),1.65)
    curve([0,-4,w*.72,-7,w,-12],ridge,2)
    curve([0,-3,w*.66,-5,w,-11],shade,2.4)
    for(let j=0;j<4;j++)rect(9*j,-3,4.5,7,shade)
    pop()
   }
   pop()
  }
  line([0,-212,0,-244],shade,3.5);circle(0,-225,7,cool);circle(0,-233,4,ridge)
  halo(0,-81,75,58,'e69147',.102*strength)
  if(idx<2)oval(0,cap+7,71,5,alpha('171d2a',.51))
  pop();seed=saved
 }
 const spec=tiers.grove
 field(spec[7],spec[1],spec[2],spec[3],spec[4],spec[5],spec[6])
 const originalPier=lanternPier
 lanternPier=house
 arrangeCourt('grove',grove,spec[0])
 lanternPier=originalPier
 finish('yard_grove',7)
}
