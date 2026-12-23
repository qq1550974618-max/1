// Synthetic, timed to the combat score. No samples or external packages.
// In game the cue starts at tick zero, except the strike accents, which
// are dispatched at the exact point of contact so hit-stop cannot skew them.
const {track,rand,freq}=require('./music.cjs')
const {sin,cos,exp,PI,abs,min,max}=Math, TAU=PI*2
function write(name,len,compose,loop=false){
 track(name,len,(emit)=>{
  function add(at,seconds,pan,synth){
    if(at>=len)return
    const actual=loop?seconds:min(len-at,seconds)
    if(actual<=.01)return
    emit(at,actual,pan,(t,u)=>synth(t,u)*min(1,64*(1-u),144*u))
  }
  function piano(t,key,g=.09,p=0,length=2.4){
   const w=freq(key)*TAU
   add(t,length,p,(x,u)=>g*(1-exp(-300*x))*exp(-2.11*x)*(1-u)*
    (sin(w*x+.39*sin(2.003*w*x)*exp(-16*x))+.613*sin(w*1.004*x)+.31*sin(w*2.012*x)+.094*sin(w*3.92*x)*exp(-8*x)))
  }
  function bell(t,key,g=.11,p=0,length=3.7){
   let w=freq(key)*TAU
   for(let [i,h] of [1,2.004,2.712,3.997,5.633,7.278,8.92].entries()){
    add(t+.001*i,length,p,(x,u)=>g/(1+i*1.016)*sin(w*x*h+.144*sin(x*TAU*5.2))*(1-u)*exp(-(1.381+.39*i)*x))
   }
  }
  function rush(t,l,lo,hi,g,p=.0,reverse=false){
   let bufA=0,bufB=0,phase=0
   add(t,l,p,(x,u)=>{
    const shape=sin(PI*u)**1.72
    const k=reverse?u*u:u*(2-u)
    const sweep=lo+(hi-lo)*k
    phase+=TAU*sweep/32000
    const raw=rand()
    bufA+=min(.82,sweep/830)*(raw-bufA)
    bufB+=min(.65,.027+sweep/4211)*(bufA-bufB)
    return g*shape*((bufA-bufB)*1.835+.143*sin(phase)+.217*sin(phase*1.412)+.39*bufB)
   })
  }
  function pulse(t,g=.63,hz=54){
   let wind=0
   add(t,.94,0,(x,u)=>{
     wind+=.061*(rand()-wind)
     const v=TAU*(hz*x-1.551*exp(-51*x))
     return g*exp(-6.1*x)*(sin(v)+.297*sin(1.99*v)+.132*sin(3.03*v)+.172*wind)+.283*rand()*exp(-86*x)
   })
  }
  function pad(t,l,notes,amp=.056){
   for(let [i,key] of notes.entries()){
    let w=TAU*freq(key)
    for(let z of [-1,1]){
      add(t+.007*i,l,.46*z,(x,u)=>{
        const v=w*(1+z*.00271)*x+.149*sin(31*x+key)+.147*z
        const envelope=(sin(PI*u)**.803)
        return amp*envelope*(.823*sin(v)+.298*sin(2*v)+.189*sin(3*v)+.057*sin(v*5+sin(x*3)))
      })
    }
   }
  }
  function clink(t,p=.0,amt=1.){let high=0
   add(t,.103,p,(x,u)=>{let noise=rand();high+=(noise-high)*.21;return amt*exp(-x*55.)*((noise-high)*.136+sin(9599.*x)*.079+sin(12746*x)*.057)})
  }
  compose({piano,bell,rush,pulse,pad,clink})},loop)
}
module.exports={write}
if(require.main===module){
write("butterfly",.966,({piano,bell,rush,clink})=>{
 rush(0,.26,821,216,.163,-.35)
 rush(.076,.41,114,632,.247,.23)
 for(let j=0;j<9;j++){let x=.067+.052*j
  clink(x,rand()*.712,.394)
  if(j%2===0)bell(x,[86,88,93,100,105][j/2],.053-.0037*j,rand()*.8,.433)
 }
 piano(.417,76,.076,.429)
})
write("scarlet",1.471,({pulse,rush,clink,piano,bell})=>{
 rush(.0,.27,127,1183,.249,-.58,true)
 pulse(.237,.473,71)
 rush(.193,.326,1361,173,.32,.536)
 bell(.293,70,.111,-.217,1.09)
 for(let j=0;j<8;j++)clink(.249+.018*j,rand()*.67,.61)
 piano(.343,86,.103,.401)
})
write("luna",4.534,({pulse,rush,pad,piano,bell,clink})=>{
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
 rush(2.117,.426,86,587,.229,-.437)
 pulse(2.359,.714,46)
 pad(2.343,2.171,[38,50,57,65,69],.047)
 for(let j=0;j<5;j++)bell(2.42+.106*j,[86,81,77,74,69][j],.079-.009*j,rand()*.781,1.2)
})
write("vow",4.845,({pulse,rush,pad,piano,bell,clink})=>{
 pulse(.017,.442,44);bell(.043,38,.196,.081)
 pad(.0,1.827,[38,45,52,61],.058)
 for(let j=0;j<19;j++)clink(.041+1.707*(1-(1.-j/19)**1.68),j%2?.442:-.441,1.52)
 rush(.29,1.514,87,1111,.339,.0,true)
 pad(.85,1.681,[46,53,58,64,73],.04)
 pulse(1.808,.743,46);bell(1.813,50,.193,-.23)
 for(let j=0;j<3;j++)rush(1.72+.189*j,.48,1191,61,.337,rand()*.61)
 pad(1.796,2.77,[33,45,52,60,64,70],.066)
 for(let j=0;j<9;j++)piano(2.16+.169*j,[81,82,76,73,69,70,64,61,57][j],.104,rand()*.62)
})
write("requiem",5.09,({pulse,rush,pad,piano,bell,clink})=>{
 bell(.022,45,.194,-.2)
 pad(.07,1.961,[33,40,49,58],.051)
 for(let j=0;j<31;j++)clink(.416+1.59*(.5+.5*rand()),rand()*.842,1.3)
 rush(.918,1.141,89,1125,.224,.327,true)
 pulse(1.962,.681,43);rush(1.901,.764,1071,36,.278,-.31)
 bell(1.98,62,.151,.164,2.94)
 pad(1.933,2.681,[38,50,57,65,69],.045)
 for(let j=0;j<8;j++)piano(2.116+j*.222,[89,88,81,77,76,69,65,62][j],.094,rand()*.69,1.263)
 bell(3.711,86,.076,.281,1.066)
})
write("cadence",6.724,({pad,bell,piano})=>{
 pad(0,4.78,[38,45,54,62,69],.049)
 for(let j=0;j<11;j++)piano(.079+.198*j,[50,57,62,66,69,74,76,81,86,81,78][j],.117,sin(j*.846)*.556,2.876)
 bell(.476,62,.126)
 bell(1.79,81,.092,.447)
 piano(2.56,74,.111,.123)
})
write("eclipse",24,({pad,clink,pulse,bell,piano,rush})=>{
 const keys=[[38,45,50,57],[34,46,53,62],[41,48,57,64],[36,48,55,60],[31,50,58,65],[34,41,53,62],[33,45,57,60],[33,45,52,61]]
 keys.forEach((chord,index)=>{
  const t=index*3
  pad(t,3.71,chord.slice(0,3),.038)
  for(let i=0;i<8;i++){
   const x=t+i*.375
   const n=chord[[1,2,3,2,1,3,2,3][i]]
   piano(x,n,i%3?.072:.12,sin(i*1.9)*.474,.29)
   if(i%2===0)pulse(x,i===0?.421:.249,i%4?73:53)
   else clink(x,i%3?.406:-.318,.724)
   // Consume the original noise stream silently to preserve all other transients.
   if(i===3||i===7)rush(x-.162,.224,81,314,0,.374)
  }
  if(index%2===0)bell(t+.173,chord[1]+24,.062,-.32)
 })
},true)

}
