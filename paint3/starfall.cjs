// The sky theme keeps its opening phrase. Everything after the wings
// enters separately so impact holds cannot move a downbeat off its target.
const {write}=require('./suite.cjs')
const {rand}=require('./music.cjs')
const {sin,cos}=Math
write("luna",6.521,({pulse,rush,pad,piano,bell,clink})=>{
 pad(0,1.86,[50,57,64,69],.023)
 bell(.112,81,.072,-.31,1.48)
 for(let j=0;j<11;j++){
  piano(.334+.103*j,[50,57,62,65,69,74,77,81,86,89,93][j],.063,cos(j*.647)*.59,.972)
  clink(.1+j*.117,sin(1.932*j)*.817,.174)
 }
 rush(.226,.847,129,416,.191,.34,true)
 pad(1.03,1.376,[38,45,53,58,65,69],.033)
 piano(1.247,69,.109,-.511)
 for(let j=0;j<14;j++)clink(1.433+.044*j,rand()*.835,.317)
 rush(1.428,.572,132,1513,.266,-.33,true)
 pulse(1.842,.391,57);bell(1.838,74,.095,.429)
 rush(1.84,.512,1417,132,.203,.614)

 rush(2.08,.41,1461,241,.151,-.58)
 piano(2.278,77,.112,.229)
 for(let j=0;j<5;j++)bell(2.299+.071*j,[74,81,86,89,93][j],.037,rand()*.54,.72)
 pad(2.13,1.246,[43,50,58,62,69],.036)
 pad(2.942,1.027,[46,53,58,65,72],.045)
 pad(3.76,.983,[45,52,61,64,70],.047)
 for(let j=0;j<9;j++){
  const x=2.86+.178*j
  piano(x,[58,65,70,74,77,81,84,89,93][j],.086,cos(j*4.)*.447,.814)
  clink(x+.011,sin(j*4.)*.513,.286)
 }
 rush(3.842,.679,82,1136,.142,.41,true)
 bell(4.352,93,.088,-.31,1.416)
})

write("shatter",1.721,({bell,rush,pulse,clink,pad})=>{
 pulse(.008,.668,48);pulse(.103,.322,93)
 rush(.006,.38,2408,72,.261,.153)
 for(let i=0;i<53;i++){
  const x=.015+1.116*(i/52)**2.01
  clink(x,rand()*.93,.64-i*.0067)
  if(i%4==0)bell(x,[91,93,96,101,105,110][i%5],.038-i*.0005,rand()*.876,.44)
 }
 pad(.03,1.64,[43,50,55,62,70],.036)
})
write("wingbeat",.77,({pulse,rush,piano,clink})=>{
 pulse(.023,.37,79)
 rush(.016,.269,1182,102,.219,-.437)
 rush(.124,.351,131,1408,.194,.499,true)
 piano(.271,74,.136,.481,.414)
 for(let i=0;i<9;i++)clink(.044+.051*i,rand()*.76,.64)
})
write("chain",1.94,({bell,pulse,clink,rush})=>{
 bell(.004,43,.217,-.29,1.91)
 pulse(.04,.463,54)
 for(let i=0;i<28;i++){
   let x=.096+.973*(1-(1.-i/28)**1.763)
   clink(x,.37*sin(x*8.42),.731)
   bell(x,74+i%4,.042,rand()*.31,.224)
 }
 rush(.34,.854,72,319,.186,.348,true)
})
write("ratchet",1.198,({bell,clink,piano,pulse,rush})=>{
 clink(.0,-.39,1.32)
 clink(.035,.28,.88)
 pulse(.027,.226,119)
 bell(.036,61,.081,.37,.847)
 piano(.023,45,.173,-.018,.79)
 rush(.086,.287,781,58,.147,.19)
})
write("rewind",3.812,({bell,clink,rush,pulse,pad,piano})=>{
 pad(.019,2.991,[33,40,46,49,52],.042)
 for(let i=0;i<7;i++){
   let x=.046+.421*i
   rush(x,.341,161+i*20,711,.13,cos(4.*i)*.29,true)
   piano(x+.28,64-i,.121,sin(i*2.05)*.47,.632)
 }
 rush(2.447,.771,83,1382,.191,.23,true)
 bell(2.647,41,.263,-.4,1.08)
})
