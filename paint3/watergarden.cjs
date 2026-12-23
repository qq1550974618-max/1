// Weathered pines stand in several irregular belts, with a hanging towpath
// only glimpsed through the gaps. No first-chapter architecture is reused.
const burnt=['271e2a','46252c','84382b','b6542d','cf8d46']
const mossy=['15232c','1b3035','374543','51604e','979456']
const shade=['161825','1d1e2c','3a3940','5b4b49','8a785a']
function hangingTrail(x0,h0,x1,h1,sag,scale){
 let ink='332e34',top='967755'
 let profile=t=>h0+(h1-h0)*t+4*t*(1-t)*sag
 let n=ceil((x1-x0)/(27*scale))
 for(let k=0;k<=n;k++){
  let t=k/n,x=x0+t*(x1-x0),y=profile(t),w=(x1-x0)/n,dy=profile(t+1/n)-y
  if(k%5===0){
   let h=41*scale
   line([x+4,y+3,x,y-h],ink,5*scale)
   circle(x,y-h,2.18*scale,top)
   if(k<n)for(let j=0;j<2;j++){
     let z=y-35*scale+j*16*scale
     curve([x,z,x+2.362*w,z+18*scale+dy*2.45,x+w*5,profile(t+5/n)-35*scale+16*scale*j],ink,1.1*scale)
   }
   if(chance(.241)){strand(x,y+3,rand(27,112)*scale,6,mossy,.4*scale)}
  }
  for(let i=0;i<4;i++){
   let u=x+w*i/4,v=y+dy*i/4
   poly([u,v,u+w*.221,v+dy*.221,u+w*.246,v+9*scale,u+.46,v+9*scale],pick(['473635','3c3535','473631']))
  }
  line([x,y+9*scale,x+w,y+dy+9*scale],ink,4.9*scale)
  line([x,y,x+w,y+dy],top,1.39*scale)
 }
 for(let x of [x0,x1]){
  let y=x===x0?h0:h1
  for(let j of [-1,1])line([x+j*18*scale,y+232*scale,x,y-152*scale],ink,11.5*scale)
  line([x-24*scale,y-139*scale,x+24*scale,y-139*scale],ink,5.27*scale)
 }
 for(let delta of [0,5]){
  let q=[]
  for(let j=0;j<=n;j++){
   let t=j/n,x=x0+t*(x1-x0)
   let h=h0+(h1-h0)*t+4*t*(1-t)*(sag+92*scale)-136*scale+delta
   q.push(x,h)
   if(j%4===1&&delta===0)line([x,h,x,profile(t)],ink,1.276*scale)
  }
  line(q,ink,2.512*scale)
 }
}
function pinewood(p){
 let belt=(x)=>653-165*noise(x*.0048,11.97)+24*sin(x*.0123)+75*noise(x*.017,77)+135*exp(-((x-2701)**2)/250719)
 for(let i=0;i<2;i++){
  let floorY=x=>belt(x-111*i)+94*i
  for(let x=ox;x<ox+W;x+=21){
   let a=tint(x*p,'244a59','343e51','663939')
   poly([x,floorY(x),x+23,floorY(x+23),x+23,1349,x,1349],mixc(a,'171e29',i*.32))
  }
  for(let x=ox;x<ox+W;x+=rand(7,23)){
   let h=rand(31,147)*(1-.67*exp(-((x-2777)**2)/179210))
   let a=tint(x*p,'294558','343947','553a42')
   spruce(x,floorY(x)+27,h,h*rand(.129,.339),mixc(a,'10192d',rand(0,.282)+.19*i),chance(.48)?'d9aa70':null)
  }
  g.save();g.globalCompositeOperation='source-atop'
  rect(ox,oy,W,H,vert(312,582,'ecb18700','96a2a535','cba58bac'))
  g.restore()
  if(i===0){
   hangingTrail(127,538,1217,471,113,.719)
   hangingTrail(1681,607,2335,538,58,.681)
  }
 }
 for(let [x,y,h,w] of [[-1086,693,553,112],[-737,568,306,69],[-549,684,218,56],[73,647,546,88],[198,727,376,104],[936,597,387,79],[1049,646,546,85],[1477,734,409,79],[1884,652,486,96],[2177,683,354,43],[3286,631,365,68],[3698,614,371,69],[4011,703,371,73]]){
  let a=tint(x*p,'142c3c','272735','372836')
  spruce(x,y,h,w,a,'d4a067',2.8)
  for(let j=0;j<4;j++)spruce(x+rand(-123,139),y+rand(46,111),h*rand(.3,.93),w*rand(.48,1.02),mixc(a,'67585b',rand(.028,.242)))
 }
 // Wind-scoured stone ledges. Thin silver lines break into discrete wet patches.
 for(let k=0;k<19;k++){
  let x=rand(ox,ox+W),y=rand(809,884)
  if(x>2226&&x<3450)continue
  let w=rand(156,589),h=rand(91,193)
  scar(x,y,w,h,['2b303c','3c4147','50494b','978371'])
  for(let i=0;i<32;i++){
   let u=x+rand(-w*.353,w*.36)
   thicket(u,y-h+1,28,17,8,shade,.93)
   if(i%5==0)strand(u,y-h,rand(43,139),rand(-31,37),mossy,.665)
  }
 }
}
function scar(x,y,w,h,m){
 let v=[]
 for(let i=0;i<14;i++){
   let f=(i+.53)/14,q=rand(-.046,.048)
   let u=x+w*(f-.5+q*.29),a=y-h*(1-.182*abs(f-.5)+q)
   v.push(u,a)
 }
 poly([x-w*.56,y,...v,x+w*.582,y],vert(y-h,h,m[1],m[0]))
 for(let i=0;i<v.length-2;i+=2){
  let a=v[i],b=v[i+1],c=v[i+2],d=v[i+3]
  let len=(c-a)*rand(.47,1.242),drip=rand(.43,.924)*h,q=rand(-.12,.089)*w
  poly([a,b,c,d,c+q*.16,d+drip*.38,a+q*.43+len*.731,b+drip*.69,a+len*.441+q*.7,b+drip,a+q*.15,b+drip*.56],vert(b,drip,mixc(m[1],m[2],rand(.076,.94)),alpha(m[0],.146)))
  line([a,b,c,d],alpha(m[3],rand(.09,.662)),rand(.56,3.681))
  if(chance(.531))line([a,b,a+q*.12,b+drip*.48,a+q*.37,b+drip*.716],alpha(m[0],.727),rand(.52,2.74))
 }
}
function lodge(x,y,scale,tilt){
 // Offset half-timbered mill with a tiled roof and shutters.
 local(x,y,0,scale*tilt,scale)
 let f='27242c',beam='4d3e39',cut='8e7256'
 let stagger=pick([0,45])
 rect(-147,-270,302,381,hor(-148,306,'483f3a','674e3f','343235'))
 for(let x of [-144,-57,35,129]){
   rect(x,-267,12,373,f)
   for(let y of [-218,-121,-26]){
    if(x===129)continue
    let a=pick(['eaa85b','ac7648','667378','847561','574943'])
    rect(x+21,y-7,55,64,f)
    rect(x+26,y,43,51,vert(y,54,mixc(a,'faeca6',.18),a))
    for(let u of [11,22,33])rect(x+26+u,y,2,52,f)
    for(let v of [14,41])rect(x+26,y+v,44,3,f)
    rect(x+16,y+51,66,7,beam)
    if(a==='eaa85b')halo(x+46,y+23,66,59,'ff9239',.218)
   }
 }
 for(let y of [-249,-153,-57,36]){
  rect(-178,y,358,14,f)
  rect(-165,y+1,337,2,cut)
  for(let x=-147;x<143;x+=23)rect(x,y,7,17,beam)
 }
 for(let k=0;k<2;k++){
  local(-56+k*119,-235,0,k?.68:1,k?.71:1)
  let z=k?89:0
  poly([-147,6,-33,-122,119,-136,182,0],f)
  rect(-33,-178,27,99,f)
  rect(-38,-184,36,9,beam)
  for(let j=0;j<15;j++){
    let v=-133+j*8.77,u=-32-j*8.281
    line([u,v+5,117+j*4.23,v-5],pick(['474348','414048','594742','3b3842']),8.561)
    for(let i=0;i<10;i++)rect(rand(u,117+j*4),v-3,rand(1,8),1.641,alpha('dda560',.268))
  }
  line([-161,13,-32,-132,131,-142],cut,4)
  line([-166,9,189,-5],f,14)
  line([-166,3,178,-11],cut,2.2)
  bunch(12,3,273,76,mossy,.635)
  pop()
 }
 pop()
}
// Dark stone and bronze frame the raised gardens and reflected water below.
const fernG=['14222d','1b3237','3b5149','586453','869672']
const tileG=['20232b','33343e','514e4a','817765','9a8c75']
const metalG=['171c23','262b2d','544839','927552','c7aa75']
function moulding(x,y,w,h,p=tileG){
 rect(x,y,w,h,vert(y,h,p[1],p[2],p[1],p[0]))
 rect(x,y,w,1.48,p[3])
 rect(x,y+h-2.8,w,1.04,alpha(p[3],.36))
 for(let j=0;j<w*.39;j++){
  let u=rand(1,w-1)
  rect(x+u,y,rand(.76,3.239),rand(.38,h),alpha(pick(p),rand(.05,.46)))
 }
}
function terrace(x,y,w,h,water=false){
 let dark='1f2630'
 rect(x,y,w,h,dark)
 for(let j=0;j<h/22;j++)for(let k=-1;k<ceil(w/57);k++){
  let u=x+k*57+(j%2)*27
  let left=max(u,x),right=min(x+w,u+57)
  if(right-left<2)continue
  let stain=mixc('2d3740','544639',rand())
  let v=y+j*22
  rect(left,v,right-left-1,21,vert(v,21,mixc(stain,'938166',rand(0,.24)),stain))
  if(chance(.596))line([left+2,v+.8,left+rand(2,right-left),v+.8],'85765b63',rand(.44,1.37))
  for(let l=0;l<8;l++)rect(rand(left,right),v+rand(2,18),rand(.51,3),rand(1,5),alpha(dark,rand(.04,.24)))
 }
 for(let i=0;i<w;i+=rand(8,24)){
   let d=rand(3.7,28)
   rect(x+i,y,d,h,vert(y,h,alpha('0a121e',rand(.08,.61)),alpha('0f161d',rand(0,.242))))
 }
 moulding(x-3,y,w+6,16)
 moulding(x-1,y+19,w+2,6)
 for(let i=0;i<w-36;i+=57){
   let u=x+i
   rect(u+4,y+28,51,31,'262831')
   for(let j of [-1,1])curve([u+30,y+49,u+30+j*22,y+65,u+30+j*26,y+18,u+30,y+45],tileG[2],2.49)
   poly([u+30,y+32,u+35,y+42,u+30,y+53,u+25,y+42],metalG[3])
 }
 moulding(x-3,y+61,w+6,5)
 if(water){
  for(let j=0;j<w-75;j+=113){
    for(let k=0;k<3;k++){
     let u=x+j+k*37+18
     rect(u-4,y-42,8,43,hor(u-4,8,tileG[2],tileG[4],tileG[1]))
     oval(u,y-27,7,11,hor(u-7,14,tileG[1],tileG[3],tileG[0]))
     moulding(u-7,y-4,14,4)
    }
    moulding(x+j,y-47,114,7)
  }
 }
 for(let j=0;j<w/51;j++){
  let u=x+rand(-2,w)
  if(chance(.48))bunch(u,y+rand(-1,13),rand(24,101),rand(33,h*.887),pick([fernG,mossy,ivyCool]),rand(.42,.97))
  thicket(u,y,rand(12,36),rand(5,14),ir(4,15),pick([fernG,ivyCool,ivyAmber]),.677)
 }
}
function stairway(x,y,s,n){
 for(let i=n-1;i>=0;i--){
   let v=y+i*13,u=x+i*15*s
   rect(u-68,v,136,231,'242732')
   moulding(u-71,v,142,13)
   moulding(u+48*s-3,v-5,24,15)
   for(let j of [-1,1])if(chance(.91))thicket(u+j*59,v,18,6,14,mossy,.51)
 }
}
function vase(x,y,s,tonal=ivyAmber,roses=true){
 local(x,y,0,s)
 let base=hor(-36,72,'242936','65584b','91816b','504541','272834')
 moulding(-23,-12,46,12)
 pathD('M-17 -13 Q -4 -18 -8 -29 Q-31 -42 -30 -59 L31 -59 Q30 -40 9 -29 Q4 -19 17 -13Z',base,'232333',1)
 for(let j=-3;j<4;j++)curve([j*7,-55,j*7,-43,j*1.39,-31],alpha('c9ac87',.426),1.49)
 for(let u of [-1,1])curve([u*31,-56,u*44,-71,u*45,-36,u*21,-35],metalG[3],3.3)
 moulding(-37,-63,74,8)
 thicket(-3,-76,42,19,63,tonal,.85,roses?.068:0)
 for(let i=0;i<4;i++)strand(rand(-32,32),-74,rand(27,94),rand(-39,41),mossy,.52)
 sedge(2,-77,31,.72,tonal)
 pop()
}
function spindle(x,y,h,w=46){
 local(x,y)
 let top=-h,gradient=hor(-w/2,w,'24272e','555047','706659','4e4a47','232434')
 rect(-w*.5,top,w,h,gradient)
 for(let j=0;j<h-18;j+=31){
   let u=top+j
   line([-w*.5,u,w*.5,u],'141820',1.166)
   line([-w*.39,u+1.586,w*.399,u+1.5],'746857',.77)
   for(let i=0;i<7;i++)line([rand(-.46,.37)*w,u,rand(-.471,.31)*w,u+rand(0,31)],'38363033',.7)
 }
 for(let u of [top+22,top+h-55,top+h-16])moulding(-w*.58,u,w*1.16,9)
 moulding(-w*.72,top+6,w*1.44,13)
 moulding(-w*.777,top-3,w*1.554,10)
// Scalloped capital, cut stone channels and water worn corners.
let foot=top+h
for(let d of [-1,1]){
  let edge=d*w*.442,inner=d*w*.256
  pathD('M'+edge+' '+(top+19)+' l'+(-d*7)+' 15 v'+(h-84)+' l'+(d*7)+' 11 Z',alpha('151d29',.54))
  curve([inner,top+34,inner-d*.6,top+52,inner,foot-53],alpha('29282a',.847),2.7)
  line([inner+1.13,top+41,inner+1.13,foot-56],alpha('bea27e',.57),1.02)
}
pathD('M-31 '+(top+16)+' q14 3 17 15 h28 q3 -12 17 -15 Z',hor(-31,62,'20222a','67584b','776853','2c2b31'),'262730',1.17)
for(let k=-2;k<=2;k++){
 local(k*8.83,top+17,0,.926)
 pathD('M0 11 Q-2 8 -3 2Q0 1 3 2Q2 9 0 11Z',k<0?'8a785a':'564d41','3b3a39',.82)
 pop()
}
for(let i=0;i<9;i++){
 let d=hash(i+x,y*121)
 curve([-w*.46,top+34+i*5,-w*.37,top+33+i*5+d*5,-w*(.17+d*.17),top+37+i*5],alpha('293236',.64),.96)
}
for(let j of [0,1,2,3,4]){
 let a=top+3+j*1.23
 let d=-w*.697+hash(j,13+x)*w*1.4
 line([d,a,d+6,a-.39],alpha('c9b48f',.38),.84)
}

 for(let j of [-1,1]){
  if(chance(.714))strand(w*.471*j,top,rand(31,134),j*13,mossy,.791)
 }
 pop()
}
// The dam lifts above a pair of stepped basins. Water and wheel remain movable.
function paths(p){
 let f='292731'
 for(let q of [[-1228,801,520,318,true],[-176,751,548,371,true],[417,808,208,328,false],[1173,782,323,297,true],[1493,679,352,412,false],[2353,624,438,419,true],[2746,778,286,381,true],[3812,805,471,315,false],[4527,738,786,361,true]]){
   let [x,y,w,h]=q
   for(let j=0;j<6;j++){
    let u=x+rand(0,w)
    wood(u,y+136,-1.7,rand(69,152),rand(6,14),3,pick([shade,fernG,ivyAmber]),.63)
   }
   if(x===1493)lodge(1646,693,.892,1)
   if(x===2353)lodge(2524,631,1.17,-1)
   terrace(...q)
   for(let k=0;k<w;k+=137){
    let u=x+k
    spindle(u,y+211,rand(213,309),42)
    if(chance(.733))vase(u,y-72,rand(.714,1.251))
   }
   if(x===-176||x===1173||x===3812)stairway(x-44,y-.38,-1,15)
   if(x===-1228||x===2746||x===1493)stairway(x+w+23,y,1,17)
 }
 // Long offset runs of slender boughs, with sun on just one edge.
 for(let [x,y,s] of [[-838,91,1],[-712,115,1],[205,143,-1],[417,278,1],[1168,182,-1],[1326,128,1],[1218,82,-1],[2567,171,-1],[2577,239,1],[2984,91,1],[3996,137,-1],[4213,209,1],[4481,176,1]]){
  let pal=x>1800?burnt:ivyAmber
  courtTwigs=true
  for(let n=0;n<2;n++)wood(x,y,s===1?.226:pi-.226,rand(117,278),rand(7,15),4,pal,.721)
  courtTwigs=false
 }
 for(let i=0;i<161;i++){
  let x=rand(ox,ox+W),y=rand(865,1024)
  if(x>3050&&x<3740)continue
  scar(x,y+133,rand(34,193),rand(71,163),tileG)
  thicket(x,y,47,16,19,fernG,.91)
 }
}
