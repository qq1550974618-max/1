function cog(x,y,R,n,p,angle=0,solid=true){
 local(x,y,angle)
 let r=R*.896
 for(let i=0;i<n;i++){
   local(0,0,tau*i/n)
   let w=R*pi/n*.72
   poly([-w*.8,-r*1.021,-w*.71,-R,w*.64,-R,w*.89,-r*1.034],p[1],p[0],3)
   line([-w*.64,-r*1.02,-w*.6,-R+1.2,w*.45,-R+1.2],p[3],1.73)
   pop()
 }
 for(let k=0;k<4;k++)circle(0,0,r*(1.-.027*k),null,p[[0,2,3,0][k]],max(2,R*.039))
 if(solid){
  for(let k=0;k<6;k++){
   local(0,0,tau*k/6)
   poly([-R*.14,-R*.17,-R*.064,-R*.43,-R*.067,-R*.716,-R*.16,-R*.82,R*.17,-R*.82,R*.066,-R*.71,R*.067,-R*.4,R*.14,-R*.17],p[1],p[0],4)
   line([-R*.039,-R*.2,-R*.035,-R*.68,-R*.121,-R*.8],p[3],1.9)
   star(0,-R*.574,R*.079,4,0,p[3])
   circle(R*.04,-R*.86,2,p[4])
   pop()
  }
  circle(0,0,R*.245,p[0],p[3],3)
  circle(0,0,R*.165,p[2],p[1],6)
  star(0,0,R*.136,6,.0,p[0],p[4],1.7)
 }
 pop()
}
function numeral(d,r){
 const arr=['XII','I','II','III','IV','V','VI','VII','VIII','IX','X','XI']
 let s=arr[d],w=0
 for(let k of s)w+=k==='I'?14:26
 let u=-w/2
 for(let k of s){
  let v=k==='I'?14:26
  let p=bronze
  for(let a=0;a<2;a++){
   let col=a===0?p[0]:p[4], t=a===0?8:3.6
   if(k==='X'){
    line([u+2,-r-19,u+v-2,-r+21],col,t*1.6)
    line([u+v-3,-r-19,u+3,-r+21],col,t*.68)
   }else if(k==='V'){
    line([u+3,-r-21,u+.53*v,-r+22],col,t*1.48)
    line([u+v-3,-r-21,u+.5*v,-r+22],col,t*.77)
   }else line([u+v*.5,-r-20,u+v*.5,-r+21],col,t*1.4)
   rect(u+1,-r-22,v-2,t*.69)
   rect(u+2,-r+20,v-3,t*.57)
  }
  u+=v
 }
}
function mechanism(){
 local(0,0)
 let br=['100f1c','281d2b','755038','c28c54','efd8a2']
 let cold=['0b1523','14202d','31465b','6b8087','bbd1c6']
 for(let [x,y,r] of [[-429,357,178],[-215,478,110],[479,239,151],[469,-359,123],[298,483,162],[-543,-199,116]]){
  cog(x,y,r,round(r*.25),chance(.67)?br:cold,rand()*tau)
 }
 cog(0,0,506,120,br,0,false)
 circle(0,0,388,null,'201924df',98)
 for(let k of [304,319,331,347,407,422,437,457,476]){
   circle(0,0,k,null,br[0],k===437?22:7)
   circle(0,0,k+1,null,br[2],k===437?16:4.1)
   circle(0,0,k-2,null,br[4],1.7)
 }
 for(let j=0;j<120;j++){
   local(0,0,tau*j/120)
   let k=j%5
   let h=k?8:17
   rect(-1.7,-428,3.3,h,br[k?3:4]);circle(0,-438,1.9,k?br[0]:br[4])
   if(j%10===0){
    numeral(floor(j/10),378)
    pathD('M 0 -529 Q 2 -489 21 -479 L 0 -446 L -22 -479 Q -8 -497 0 -529 Z',br[0],br[2],3)
    star(0,-476,27,4,0,br[3],br[0],2,.23)
    circle(0,-476,5,'ffe6af')
   }
   if(k===0){
     pathD('M -35 -318 C -46 -283 -22 -265 -15 -298 Q -12 -302 -23 -295 M 35 -318 C 46 -283 22 -265 15 -298 Q 12 -302 23 -295 M 0 -338 L 7 -293 L 0 -265 L -7 -293 Z',br[1],br[3],2.8)
     circle(0,-321,6,br[0],br[4],2)
   }
   pop()
 }
 for(let d of [-1,1]){
   local(0,0,0,d,1)
   for(let j of [241,398,529]){
    let h=sqrt(abs(503*503-j*j))
    chain(j,h,j+12,636,16,j%2?5:7,'171420','948672',true)
    if(j>398)fenlight(j+11,586,.72)
   }
   pop()
 }
 pop()
}
