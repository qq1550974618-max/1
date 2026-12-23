function cloudbank(x,y){
 let a=noise(x*.00316+91,y*.00521),b=noise(x*.0062-a,y*.0134+a*1.45)
 let xx=x+144*b,yy=y+57*a+32*b
 let q=.41*a+.31*b+.14*noise(.017*xx,.035*yy)+.084*noise(.031*xx,.064*yy)+.049*noise(.053*xx,.087*yy)+.019*noise(x*.117,y*.22)
 return q
}
function wash(){
 let w=canvas.width,h=canvas.height,im=g.createImageData(w,h),buf=im.data
 for(let j=0;j<h;j++){
  let y=oy+j*H/h, high=sat((y-107)*.00189), lower=sat((y-686)*.0021)
  for(let i=0;i<w;i++){
   let x=ox+i*W/w
   let vapor=cloudbank(x+2000,y+41)
   let k=sat((vapor-.26)*2.8+high*.16)
   let light=sat(1-Math.abs(vapor-.52)*14)
   let dusk=sat(.19+.76*sat((x-445)/842)+.26*(k-.44))*(.56+.46*high)
   let eye=(x-1240),dy=(y-450)
   let n=Math.sqrt(eye*eye+dy*dy)
   let glow=Math.pow(sat(1-n/940),2.)
   let bloom=glow*(.46+.67*k)*1.27
   let silver=sat(1-Math.abs(x-360)/664)*(.4+high)*k
   let lf=pow(k,1.65)
   let air=light*.29*(.35+glow)
   let a=(j*w+i)*4
   buf[a]=12+high*39+lf*(43+high*42)+dusk*(15+39*k)+bloom*(106+29*light)+silver*36-lower*42+air*35
   buf[a+1]=25+high*66+lf*61+silver*68-dusk*26+bloom*(44+32*light)-lower*77+air*52
   buf[a+2]=49+high*82+lf*53+silver*64-dusk*16+bloom*22-lower*96+air*56
   buf[a+3]=255
  }
 }
 g.save();g.resetTransform();g.putImageData(im,0,0);g.restore()
 for(let j=0;j<6400;j++){
  let x=rand(ox,ox+W),y=rand(-50,760)
  let d=rand()**5
  if(y<435&&chance(.43))circle(x,y,.46+d,alpha(pick(['fff2d2','b5f8eb','e3faff']),.12+.7*d))
  else rect(x,y,rand(5,111)*(1+d),rand(.67,4),alpha('bbe5f7',rand(.012,.059)))
 }
 for(let i=0;i<874;i++){
  let x=rand(-1620,3150),y=rand(332,835),w=rand(28,390)
  line(stitch([x,y],[x+w,y-rand(7,28)],16,3),alpha(pick(['e7dacb','192944','9ccfe1']),rand(.031,.094)),rand(.6,5))
 }
 // Spindrift in front of a double row of peaks.
 for(let l=0;l<3;l++){
  let p=[ox-1,1720],peak=[]
  for(let x=ox-1;x<=ox+W+10;x+=6){
   let y=558+l*92+115*noise(x*.0028+l,l*3)-192*pow(abs(2*noise(x*.0039+.1,3+l)-1),1.3)+64*noise(x*.016,2+l)+rand(-9,9)
   y+=111*sat(1-abs(x-1314)/539)
   p.push(x,y);peak.push([x,y])
  }
  p.push(ox+W+11,1720)
  poly(p,vert(400,600,['536e89','38556c','254558'][l],['8093a2','658098','425973'][l]))
  for(let k=0;k<peak.length-1;k++){
    let [x,y]=peak[k]
    let len=rand(8,89)
    if(peak[k+1][1]-y<2)poly([x,y,x+5,y-2,x-15,y+len*.44,x-30,y+len],alpha('c9e6eb',rand(.02,.135)))
  }
  rect(ox,365,W,706,vert(365,706,'768eb300','96bcc73c','abc3c52d'))
 }
 rect(ox,930,W,709,vert(930,709,'18283900','2c4653','172d45'))
}
function spectrum(){
 // Seamless multi-scale fields for mist, glass and reflected water.
 let s=768
 field('paper',0,0,s,s,1,8866)
 let im=g.createImageData(s,s),b=im.data
 for(let j=0;j<s;j++)for(let i=0;i<s;i++){
   let x=i/s,y=j/s,index=(j*s+i)*4
   let sum=0,t=.52
   for(let r=4;r<512;r*=2){sum+=noise(x*r,y*r,r)*t;t*=.5}
   b[index]=sum*255
   b[index+1]=(.51*noise(x*17+41,y*17+30,17)+.35*noise(x*54,y*54,54)+.14*noise(x*212,y*212,212))*255
   b[index+2]=rand(0,255);b[index+3]=255
 }
 g.putImageData(im,0,0);finish('grain')
}
