function fringe(P){
 let p=inkLeaf
 for(let k of [-1280,1520,2510,4311,5715,7120,8352]){
   local(k,1557)
   wood(0,0,-rand(1.29,2.17),rand(155,218),29,5,p,1.62)
   pop()
 }
 for(let u of [-1107,1039,1812,2991,4396,5290,6841,7750,8411]){
   local(u,1294,rand(-.23,.23))
   thicket(0,-33,308,80,375,p,2.33)
   for(let i=0;i<8;i++){
     let a=rand(-358,358)
     thicket(a,rand(-101,7),119,78,94,p,2.18,chance(.16)?3:0)
     sedge(a,-98,20,1.38,p)
   }
   pop()
 }
 for(let j=-1800;j<8860;j+=83){
   let y=1267+31*sin(j*.005)+rand(-57,45)
   thicket(j,y,82,66,121,p,2.39)
   if(chance(.33))sedge(j,y-39,16,rand(1.01,1.62),p)
 }
 for(let v of [-828,1044,2333,3587,4874,5452,6986,7644]){
   let h=rand(263,390)
   if(v<800)h=310
   chain(v-603,-58,v+528,53,rand(131,286),12,'070e1a','674e44',true)
   suspended('lily',v,-144,426,766,()=>{
    chain(v,-137,v+17,h,0,12,'09111c','645148',true)
   fenlight(v+17,h,rand(.91,1.63),v===3587?1:0)
   halo(v+17,h,174,182,'ff812d',.18)
   })
   for(let k=0;k<5;k++){
     let a=rand(-444,198)
     local(v+a,-136)
     wood(0,0,rand(1.13,2.01),rand(71,139),rand(7,36),4,p,2.01)
     pop()
   }
   bunch(v-166,127,302,175,p,1.73)
 }
 // Crossing ironwork and short rail silhouettes below the path.
 for(let u=-1610;u<8912;u+=639){
   local(u,1264,.07*sin(u*.029))
   tracery(0,0,641,119,p)
   bunch(27,-119,111,131,p,1.63)
   chain(0,-119,641,-122,rand(55,95),7.2,'0a111c','937050')
   pop()
 }
}
