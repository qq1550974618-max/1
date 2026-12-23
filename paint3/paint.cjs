'use strict'
const {createCanvas,Path2D}=require('@napi-rs/canvas')
const out = process.env.PLATE_FOLDER || path.join(folder,'..','prints')
fs.mkdirSync(out,{recursive:true})
const pi=Math.PI, tau=pi*2, {sin,cos,pow,abs,min,max,round,floor,ceil,sqrt,atan2,hypot}=Math
let tapers=[],riggings=[]
let seed=3746, W=0,H=0,ox=0,oy=0,canvas,g
const chance=p=>rand()<p, ir=(a,b)=>floor(rand(a,b+1)),pick=v=>v[floor(rand()*v.length)]
function rand(a=0,b=1){seed=(Math.imul(seed,1664525)+1013904223)>>>0;return a+(b-a)*(seed/4294967296)}
function sat(q){return max(0,min(1,q))}
function hash(x,y,period=0){
 if(period){x=(x%period+period)%period;y=(y%period+period)%period}
 let h=Math.imul(x,374761393)+Math.imul(y,668265263)|0
 h=Math.imul(h^(h>>>13),1274126177)
 return ((h^(h>>>16))>>>0)/4294967295
}
function noise(x,y,period=0){
 let xx=floor(x),yy=floor(y),u=x-xx,v=y-yy
 u=u*u*(3-2*u);v=v*v*(3-2*v)
 return (hash(xx,yy,period)*(1-u)+hash(xx+1,yy,period)*u)*(1-v)+(hash(xx,yy+1,period)*(1-u)+hash(xx+1,yy+1,period)*u)*v
}
const hexcache={}
function rgb(h){if(Array.isArray(h))return h
 if(hexcache[h])return hexcache[h]
 let c=parseInt(h.replace('#',''),16)
 return hexcache[h]=[c>>>16,(c>>>8)&255,c&255]
}
function col(a){return typeof a=='string' && /^[a-fA-F0-9]{6,8}$/.test(a)?'#'+a:a}
function mix(A,B,t=.5){let a=rgb(A),b=rgb(B)
 return [a[0]+(b[0]-a[0])*t,a[1]+(b[1]-a[1])*t,a[2]+(b[2]-a[2])*t]}
function hex(a){return a.map(v=>Math.max(0,Math.min(255,Math.round(v))).toString(16).padStart(2,'0')).join('')}
const mixc=(a,b,t)=>hex(mix(a,b,t))
function alpha(c,a){return col(c).slice(0,7)+max(0,min(255,round(a*255))).toString(16).padStart(2,'0')}
function grad(q,st){for(let i=0;i<st.length;i++){let v=st[i];if(Array.isArray(v))q.addColorStop(v[0],col(v[1]));else q.addColorStop(i/(st.length-1),col(v))}return q}
const lin=(x,y,xx,yy,...st)=>grad(g.createLinearGradient(x,y,xx,yy),st)
const vert=(y,h,...st)=>lin(0,y,0,y+h,...st)
const hor=(x,w,...st)=>lin(x,0,x+w,0,...st)
const radial=(x,y,r,...st)=>grad(g.createRadialGradient(x,y,0,x,y,r),st)
function local(x,y,r=0,sx=1,sy=sx){g.save();g.translate(x,y);if(r)g.rotate(r);if(sx!==1||sy!==1)g.scale(sx,sy)}
function pop(){g.restore()}
function fills(style){g.fillStyle=col(style)}
function pen(style,w=1){g.strokeStyle=col(style);g.lineWidth=w}
function rect(x,y,w,h,c){fills(c);g.fillRect(x,y,w,h)}
function paint(f,s,w){if(f){fills(f);g.fill()}if(s){pen(s,w);g.stroke()}}
function circle(x,y,r,c,s=null,w=1){if(r<=0)return;g.beginPath();g.arc(x,y,r,0,tau);paint(c,s,w)}
function oval(x,y,rx,ry,c,s=null,w=1,ang=0){
 if(rx<=0||ry<=0)return;g.beginPath();g.ellipse(x,y,rx,ry,ang,0,tau);paint(c,s,w)
}
function halo(x,y,rx,ry,c,opacity=1,power=1){
 if(rx<.1||ry<.1)return
 local(x,y,0,1,ry/rx)
 let q=radial(0,0,rx,alpha(c,opacity),[.16,alpha(c,opacity*.71)],[.46,alpha(c,opacity*.25*power)],[.75,alpha(c,opacity*.051*power)],alpha(c,0))
 rect(-rx,-rx,2*rx,2*rx,q);pop()
}
function pathOf(p,close=false){
 g.beginPath();g.moveTo(p[0],p[1]);for(let j=2;j<p.length;j+=2)g.lineTo(p[j],p[j+1]);if(close)g.closePath()
}
function poly(p,c,s,w=1){pathOf(p,true);paint(c,s,w)}
function line(p,c,w=1){pathOf(p);pen(c,w);g.stroke()}
function pathD(p,c,s,w=1){let v=typeof p=='string'?new Path2D(p):p;if(c){fills(c);g.fill(v)}if(s){pen(s,w);g.stroke(v)}return v}
function curve(p,c,w=1,f=null){
 g.beginPath();g.moveTo(p[0],p[1]);if(p.length===6)g.quadraticCurveTo(...p.slice(2));else for(let i=2;i<p.length;i+=6)g.bezierCurveTo(...p.slice(i,i+6))
 if(f)g.closePath();paint(f,c,w)
}
function stitch(a,b,n,off=2){
 let q=[];for(let i=0;i<=n;i++){let f=i/n,t=rand(-off,off)*sin(f*pi);q.push(a[0]+(b[0]-a[0])*f,a[1]+(b[1]-a[1])*f+t)}return q
}
function dotarc(x,y,r,start,end,c,w=1){
 g.beginPath();g.arc(x,y,r,start,end);pen(c,w);g.stroke()
}
// Suspend a hand-painted fixture as a separate physical body. It keeps its
// exact world registration and layer-local flame positions. Random calls
// happen in the original order so all adjacent vines remain identical.
function suspended(prefix,x,hinge,width,height,build){
 const index=riggings.length
 const id='pendulum_'+prefix+'_'+index
 const stash=[g,canvas,tapers,ox,oy,W,H]
 ox=x-width/2;oy=hinge;W=width;H=height
 canvas=createCanvas(width,height);g=canvas.getContext('2d')
 g.translate(-ox,-oy);g.lineCap='round';g.lineJoin='round'
 tapers=[];build()
 fs.writeFileSync(path.join(out,id+'.png'),canvas.toBuffer('image/png'))
 riggings.push([id,x*.01,hinge*.01,width*.01,height*.01,tapers]);[g,canvas,tapers,ox,oy,W,H]=stash
}
function field(name,x,y,w,h,sc=1,code=8871){
 tapers=[];riggings=[];seed=code;ox=x;oy=y;W=w;H=h
 canvas=createCanvas(round(w*sc),round(h*sc));g=canvas.getContext('2d')
 startCanopy(name,canvas.width,canvas.height);g.scale(sc,sc);g.translate(-x,-y);g.lineCap='round';g.lineJoin='round'
}
function finish(name,grain=0,crunch=0){
 softenCanopy()
 const w=canvas.width,h=canvas.height
 if(grain>0){
  let id=g.getImageData(0,0,w,h),d=id.data
  let step=crunch?crunch:1
  for(let i=0;i<d.length;i+=4){
   if(d[i+3]<2)continue
   seed=(Math.imul(seed,1664525)+1013904223)>>>0
   let q=((seed>>>16)/65535-.5)*grain
   for(let k=0;k<3;k++){let u=d[i+k]+q;d[i+k]=round(u/step)*step}
  }
  g.save();g.resetTransform();g.putImageData(id,0,0);g.restore()
 }
 if(name==='garden'||name==='galleries'){
   fs.writeFileSync(path.join(out,'wicks_'+name+'.gd'),'extends RefCounted\nconst DATA='+JSON.stringify(tapers)+'\n')
   console.log(name,'live tapers',tapers.length)
 }
 if(riggings.length){
  const rows=riggings.map(([id,...v])=>'[preload("res://prints/'+id+'.png"),'+JSON.stringify(v).slice(1))
  fs.writeFileSync(path.join(out,'rig_'+name+'.gd'),'extends RefCounted\nconst FIXTURES=[\n'+rows.join(',\n')+'\n]\n')
  console.log(name,'suspended',riggings.length,'wicks',riggings.reduce((n,r)=>n+r[5].length,0))
 }
 const p=canvas.toBuffer('image/png')
 fs.writeFileSync(path.join(out,name+'.png'),p)
 console.log(name,w+'x'+h,(p.length/1048576).toFixed(1)+' MiB')
 g=null;canvas=null
}
const landings=[[-14,9,0,0],[9,11.6,0,.416],[11.6,14,.416,.416],[15.86,20.1,.416,.416],[20.1,22.72,.416,0],[24.24,36.71,0,0],[38.54,69,0,0]]
function floorAt(x){for(let a of landings)if(x>=a[0]&&x<=a[1])return a[2]+(a[3]-a[2])*(x-a[0])/(a[1]-a[0]);return -2}
const stageLamps=[[-7.26,1.86],[-3.94,.72],[4.34,1.09],[8.45,2.6],[12.81,1.71],[16.75,2.09],[21.63,1.11],[25.01,1.09],[28.33,2.52],[33.42,.84],[36.05,2.61],[39.32,1.3],[43.61,2.46],[49.65,.71],[54.31,1.64],[59.7,2.48]]
const layout={
 wash:[3.82,-1600,-400,4750,2050,.79],
 coast:[2.74,-1520,-360,5230,1880,.94],
 apse:[1.86,-1450,-385,6200,1860,1],
 galleries:[1.435,-1480,-380,7160,1850,1],
 garden:[1.144,-1440,-310,8100,1760,1],
 frieze:[.949,-1270,855,8150,530,.98],
 leaves:[.777,-1800,-180,10600,1770,.669],
 clock:[1.68,-677,-677,1354,1354,1.31]
}
function layer(n,func,gr=0,c=0){
 let [p,x,y,w,h,sc]=layout[n]
 field(n,x,y,w,h,sc,1137+n.charCodeAt(1)*1001);func(p);finish(n,gr,c)
}
