"""Blender 5.2 | Lise. Work in model millimetres (one unit is 2mm).
From the extracted Godot project: blender -b --factory-startup -P tools/lise_model.py -- <output_folder> [release]
All view angles share one closed head.
"""
import bpy, math, os, pathlib, sys, json, itertools, time
from math import sin, cos, pi, sqrt, exp, radians, atan2, acos
from mathutils import Vector, Matrix, Euler
from collections import defaultdict
ROOT=pathlib.Path(__file__).resolve().parents[1]
arg=sys.argv[sys.argv.index("--")+1:] if "--" in sys.argv else []
OUT=pathlib.Path(arg[0]) if arg else ROOT.parent/"model"
OUT.mkdir(parents=True,exist_ok=True)
PUB="release" in arg
bpy.ops.wm.read_factory_settings(use_empty=True)
scene=bpy.context.scene
scene.unit_settings.system='METRIC'
scene.render.film_transparent=True
scene.view_settings.view_transform='Standard'
bpy.context.preferences.filepaths.save_version=0
bpy.context.preferences.edit.use_global_undo=False
U=.002
V=Vector
def bl(v):return (v[0]*U,-v[2]*U,v[1]*U)
def rot(v,yaw=0.,pitch=0.,roll=0.):
 x,y,z=v
 x,y=cos(roll)*x-sin(roll)*y,sin(roll)*x+cos(roll)*y
 y,z=cos(pitch)*y-sin(pitch)*z,sin(pitch)*y+cos(pitch)*z
 return V((cos(yaw)*x+sin(yaw)*z,y,cos(yaw)*z-sin(yaw)*x))
def clamp(x,lo=0.,hi=1.):return max(lo,min(hi,x))
def sstep(a,b,x):
 x=clamp((x-a)/(b-a))
 return x*x*(3.-2*x)
def curve(keys,sub=3):
 if sub<2:return keys
 out=[]
 for i in range(len(keys)-1):
  a,b,c,d=keys[max(i-1,0)],keys[i],keys[i+1],keys[min(len(keys)-1,i+2)]
  for k in range(sub):
   t=k/sub
   out.append([.5*((2*B)+(C-A)*t+(2*A-5*B+4*C-D)*t*t+(3*B-A-3*C+D)*t*t*t) for A,B,C,D in zip(a,b,c,d)])
 return out+[list(keys[-1])]
class Surface:
 def __init__(self):self.xyz=[]; self.faces=[]; self.uv=[]; self.lofts=[]
 def grid(self,pts,n,reverse=False,uvfun=None,loop=True):
  L=len(pts)//n
  assert len(pts)==n*L
  base=len(self.xyz)
  self.xyz.extend(pts)
  self.lofts.append((base,n,L,loop))
  for j in range(L-1):
   for i in range(n if loop else n-1):
    f=[]; tex=[]
    for ii,jj in [(i,j),(i+1,j),(i+1,j+1),(i,j+1)]:
     idx=base+jj*n+ii%n
     f.append(idx)
     tex.append(uvfun(self.xyz[idx],ii,jj) if uvfun else (ii/(n if loop else n-1),1.-jj/(L-1)))
    self.faces.append(tuple(f[::-1] if reverse else f))
    self.uv.extend(tex[::-1] if reverse else tex)
geo=defaultdict(Surface)
def tube(name,keys,n=32,sub=1,move=(0,0,0),angle=(0,0,0),fn=None,uvfun=None):
 pts=[]
 keys=[[*k,*([0]*(5-len(k)))] for k in keys]
 rows=curve(keys,sub)
 for j,(y,w,d,x,z) in enumerate(rows):
  for k in range(n):
   a=2*pi*k/n
   p=V((x+sin(a)*max(.01,w),y,z+cos(a)*max(.01,d)))
   if fn:p=V(fn(p,a,j/(len(rows)-1)))
   pts.append(rot(p,*angle)+V(move))
 geo[name].grid(pts,n,keys[0][0]>keys[-1][0],uvfun)
def ell(name,p,r,n=24,m=12,ang=(0,0,0),fn=None):
 rows=[]
 for j in range(m+1):
  t=(j/m-.5)*pi
  rows.append((r[1]*sin(t),max(.016,cos(t)*r[0]),max(.016,cos(t)*r[2])))
 tube(name,rows,n,move=p,angle=ang,fn=fn)
def ribbon(name,keys,n=14,sub=4,normal=(0,0,1),turn=0.,off=(0,0,0),ridged=0.):
 rows=curve(keys,sub)
 pts=[]
 old=None
 for j,row in enumerate(rows):
  c=V(row[:3]); w=max(.04,row[3]); d=max(.04,row[4])
  tangent=(V(rows[min(len(rows)-1,j+1)][:3])-V(rows[max(j-1,0)][:3])).normalized()
  guide=V(normal)
  if len(row)>5:guide=rot(guide,row[5])
  side=guide.cross(tangent)
  if old is not None:
   last=(old-tangent*tangent.dot(old)).normalized()
   if side.length<.12:side=last
   if side.dot(last)<0:side=-side
   side=side.normalized().lerp(last,.24)
  if side.length<.0001:side=V((1,0,0))
  side.normalize()
  old=side
  front=tangent.cross(side).normalized()
  for i in range(n):
   a=2*pi*i/n
   coeff=1.-ridged*(.48+.52*cos(a*4+.6*j/len(rows)))
   pts.append(rot(c+side*(sin(a)*w)+front*(cos(a)*d*coeff),turn)+V(off))
 geo[name].grid(pts,n,True)
def torus(name,origin,r,d,angle=0.,n=36,m=10):
 pts=[]
 for j in range(m+1):
  v=2*pi*j/m
  for i in range(n):
   a=2*pi*i/n
   pts.append(V(origin)+rot(((r+d*cos(v))*cos(a),(r+d*cos(v))*sin(a),d*sin(v)),angle))
 geo[name].grid(pts,n)
# Rest anchors of the live local spaces. The same rest transforms drive the armature.
org={'root':(0,0,0),'pelvis':(0,461,0),'chest':(0,500,0),'head':(0,788,-8.5)}
parent={'pelvis':'root','chest':'pelvis','head':'chest'}
def sock(key,anchor,base):
 org[key]=tuple(anchor);parent[key]=base
def pigment(code):
 rgb=tuple(int(code[i:i+2],16)/255. for i in (0,2,4))
 return tuple(t/12.92 if t<=.04045 else ((t+.055)/1.055)**2.4 for t in rgb)+(1.,)

# Head. Section curves in the median plane, with orbital recesses and a
# short, convex lower face. Hair is combed in frontal and lateral stations.
def face_point(p,a,t):
 x,y,z=p
 front=sstep(-.1,.98,cos(a))
 z-=6.36*exp(-((abs(x)-38.)/22.)**2-((y+32.)/20.)**4)*(1.-exp(-(x/20.)**2))*front
 z+=3.33*exp(-((y+47.45)/3.65)**2-(x/7.4)**2)*front
 z+=1.55*exp(-((y+51.2)/4.8)**2-(x/10.1)**2)*front
 z+=2.36*exp(-((y+67.4)/3.9)**2-(x/16.)**2)*front
 # Lip roll / mentolabial fold and a soft turn under the chin.
 z+=1.8*exp(-((y+74.6)/3.5)**2-(x/19.)**2)*front
 z-=.61*exp(-((y+79.4)/3.1)**2-(x/21.)**2)*front
 y+=sstep(-73.,-92.,y)*sstep(64.,-1.,z)*14.9
 # In three-quarter profile the cheek ridge has to recede behind the
 # bridge. Taper the side of the jaw. Suppress the labial
 # projection progressively instead of hinging the chin on a single ring.
 ax=abs(x)
 bw=sstep(8.,18.,ax)*sstep(57.,37.,ax)
 cheek=exp(-((y+55.8)/18.6)**2)
 face_plane=sstep(27.,59.,z)
 z-=(4.96*bw*cheek+1.85*exp(-((y+61.)/13.6)**2)*sstep(3.,14.,ax))*face_plane
 z-=sstep(-45.,-72.,y)*(2.93+.96*sstep(-67.,-89.,y))*sstep(10.,48.,z)
 z+=.67*exp(-((y+48.25)/4.4)**2-(ax/10.4)**2)*front
 # Shorter turn under the chin and an eased jawline toward the ear.
 y+=sstep(-57.,-92.,y)*(2.7+5.8*sstep(52.,28.,z))
 x*=1.-.065*sstep(-44.,-75.,y)
 # Blend the lids into the bridge and the temple in model space.
 # Keep a monotonic tangent across the exposed eye, including its inner corner.
 ax=abs(x)
 orbit=sstep(0.,18.,ax)*sstep(68.,46.,ax)*sstep(8.,26.,z)
 orbit*=sstep(20.,-15.,y)*sstep(-65.,-45.,y)
 pad=69.38-.50*ax-.0032*(ax-30.)**2-.0019*(y+31.4)**2
 z+=(pad-z)*orbit
 return x,y,z
def face_uv(p,i,j):
 x,y,z=p
 u=x/.957
 v=(-y-34.1)/.957
 return ((352.55+.9887*u+.15*v)/1536,1.-(196.86-.15*u+.9887*v)/1024)
tube("head__face",[(-92,.3,.2,0,55.),(-90.8,9,9,0,49.5),(-89,18,17,0,43.),(-85,31,30,0,32.4),(-80,43,39.6,0,27.7),(-74,51,47.8,0,23.7),(-70,56,51.3,0,21.35),(-62,63,59,0,17.6),(-54,68,64.8,0,12.92),(-47,71,67.2,0,8.3),(-42,72.,68.1,0,5.43),(-34,73.4,69.4,0,4.7),(-16,75.8,73,0,7.66),(4,76,76.,0,1.6),(23,72,69,0,1),(49,57,56,0,0),(62,40,40,0,-1),(70,.1,.1,0,-2)],128,6,fn=face_point,uvfun=face_uv)
for s,L in [(-1,'L'),(1,'R')]:
 key='ear'+L
 sock(key,(50*s,833,-8.5),'head')
 sock('strand'+L,(75*s,789,24.5),'head')
 # Continuous auricle. Both colours live on the same skin section, and
 # its transverse width closes before the fur at the tip.
 yaw=.302*s
 arch=[(-22.,22.,18.,0.,-19.),(-6.,32.,26.,1.,-11.),(10.,37.,32.,6.,-9.),(29.,31.,28.,12.,-4.),(52.,21.,19.,20.,.5),(75.,9.1,6.,25.,2.),(87.,3.8,2.4,27.,3.),(91.,.24,.22,28.,3.6)]
 shell=[];inner=[];segments=64;iris_n=32
 for y,w,d,cx,cz in curve(arch,6):
  def auricle(a,offset=0.):
   pos=rot(V((w*sin(a),0.,d*cos(a))),yaw)
   return pos+V((s*cx,y,cz))+rot(V((offset*sin(a),0.,offset*cos(a))),yaw)
  for i in range(segments):shell.append(auricle(2*pi*i/segments))
  if y<1. or y>84.:continue
  opening=(.13+.722*sstep(3.,21.,y))*(1.-.77*sstep(59.,86.,y))
  for i in range(iris_n):
   value=i/(iris_n-1)
   inner.append(auricle(opening*(2*value-1)-.031*s,.84))
 geo[key+'__silk'].grid(shell,segments)
 geo[key+'__petal'].grid(inner,iris_n,loop=False)
 def fur(rows,mat):
  ribbon(key+'__'+mat,[(x*s,y,z,w,d) for x,y,z,w,d in rows],20,5,turn=yaw)
 # Several small, curved tufts overlap the inner wall at different depths.
 for arr in [
 [(1,3,25,4,2),(5,13,32,8,4),(3,21,34,6,3),(-5,30,35,.2,.1)],
 [(7,6,29,4,3),(10,18,34,7.5,4),(9,29,34,5.8,3.5),(2,41,31,.14,.11)],
 [(8,7,27,4,2),(12,22,31,6,4),(12,34,31,4.8,2.7),(9,46,25,.15,.13)],
 [(10,8,29,3,2),(14,22,36,8,4),(17,34,32,5.1,3),(19,42,27,.1,.1)],
 [(13,7,30,4,2),(18,17,36,7.7,4.3),(23,26,34,5.6,3.1),(26,34,29,.1,.2)],
 [(15,7,30,5,1),(24,14,35,7,4),(30,21,33,4.5,2.4),(34,27,29,.1,.1)],
 [(7,2,30,3,2),(20,9,38,6.3,3.8),(29,12,36,4.9,3.1),(36,15,32,.1,.18)],
 [(8,3,33,4,2),(16,6,39,5.7,3.4),(26,6,40,3.2,2.1),(34,5,35,.1,.16)]]:
  fur(arr,'cream')
for j in range(3):sock("bob"+str(j),(0,854,-8.5),'head')

# Preserve the frontal width at the eye sockets but soften the turning
# angle beneath the cheek. The neck and temples stay in head-local space.
for key,obj in list(geo.items()):
 group,kind=key.split('__')
 if group not in ('head','earL','earR'):continue
 for i,v in enumerate(obj.xyz):
  x,y,z=v
  u=abs(x);s=-1. if x<0. else 1.
  if group.startswith('ear') and kind=='cream':
   x-=s*4.4;z+=4.5
  elif kind=='face':
   x*=1.-.167*sstep(43.,8.,y)*sstep(12.,60.,u)
   x*=1.-.051*sstep(-46.,-68.,y)*sstep(-87.,-71.,y)
   z+=.21*exp(-((y+47.)/5.)**2)*sstep(50.,68.,z)
   z-=.84*exp(-((y+54.)/6.)**2)*sstep(50.,68.,z)
  elif kind in ('skin','peach'):
   x+=s*8.8
   z+=3.8
   y+=3.2
  obj.xyz[i]=V((x,y,z))
face=geo['head__face']
face.uv=[face_uv(face.xyz[k],0,0) for ids in face.faces for k in ids]

def lock(rows,s=1,joint='head',material='silk',samples=20):
 a=V(org['head'])-V(org[joint])
 points=[]
 for x,y,p,w,d,theta in rows:
  v=V((s*x*.959,(163.3-y)*.959,(761.-p)*.959))+a
  points.append((*v,w,d,radians(s*theta)))
 ribbon(joint+'__'+material,points,samples,5,ridged=.006)

# The sheet is an orthographic drafting plane with its origin on the skull.
# v points down the sheet. z is measured perpendicular to it, toward the nose.
PX=.7685
H=111.96
def localpx(u,v,d):return V((u/PX,(H-v)/PX,d/PX))
def facing_shell(p):
 # Tabulate the actual forehead from the same closed facial mesh.  A combed
 # section sits on this surface regardless of where the view is rotated.
 table=[]
 for k in range(0,len(p),128):
  row=p[k:k+33]
  if len(row)<2:continue
  table.append([(pt[0]*PX,H-pt[1]*PX,pt[2]*PX) for pt in row])
 def interp(x,xt,yt):
  if x<xt[0]-.01 or x>xt[-1]+.01:return -50.
  for i in range(len(xt)-1):
   if xt[i+1]>=x:
    return yt[i]+(yt[i+1]-yt[i])*clamp((x-xt[i])/max(.00001,xt[i+1]-xt[i]))
  return yt[-1]
 cols=[]
 for x in range(65):
  lines=[]
  for r in table:
   if r[0][1]>168. or r[0][1]<61.:continue
   xs,ys,zs=zip(*r)
   if xs[-1]<x:continue
   lines.append((interp(x,xs,ys),interp(x,xs,zs)))
  lines.sort()
  cols.append([interp(v,*zip(*lines)) if lines else -50. for v in range(170)])
 def depth(u,v):
  if abs(u)>=63 or v<61. or v>167.:return -50.
  x=abs(u); i=int(x);j=int(v);d=x-i;t=v-j
  return (1.-d)*((1.-t)*cols[i][j]+t*cols[i][j+1])+d*((1.-t)*cols[i+1][j]+t*cols[i+1][j+1])
 return depth
skin_z=facing_shell(geo['head__face'].xyz)
# Closed lenticular sections. One UV axis follows each bundle of fibres.
def fall(stations,s=1,joint='head',dye='silk',level=0,n=28,sub=5):
 points=[]
 base=V(org['head'])-V(org[joint])
 for v,x,z,dx,dz,thick in curve(stations,sub):
  ll=sqrt(dx*dx+dz*dz+.0001)
  for i in range(n):
   t=2*pi*i/n
   along,across=sin(t),cos(t)
   height=max(.026,thick)*across*(1.-.028*cos(8.*t))
   u=x+along*dx-(dz/ll)*height
   d=z+along*dz+(dx/ll)*height
   if level:
    # Always shape the depth against the underlying forehead. The inside
    # of each part is never lifted by an unrelated lock in front of it.
    zskin=skin_z(u,v)
    k=sstep(62.,86.,v)*sstep(14.,37.,zskin)
    if level==1:
     lift=.59+.43*across+max(0.,thick)*(.868+.868*across)
     lift*=1.-.68*sstep(119.,135.,v)
     # Keep the inner edge close from the forehead to the tips.
     lift*=1.-.27*sstep(85.,114.,v)*sstep(.14,.91,-across)
     base_z=zskin+lift
     d+=k*(base_z-d)
    elif level==2:
     d+=k*max(0.,zskin+.34+max(0.,thick)*(.45+.48*across)-d)
   points.append(localpx(s*u,v,d)+base)
 geo[joint+'__'+dye].grid(points,n,s>0)
def strand(stations,s=1,joint='head',dye='silk',n=22):
 base=V(org['head'])-V(org[joint])
 pts=[]
 for u,v,z,w,d,tilt in stations:
  p=localpx(u*s,v,z)+base
  pts.append((*p,w/PX,d/PX,radians(tilt*s)))
 ribbon(joint+'__'+dye,pts,n,6,ridged=.009)
# One continuous, low-contrast crown. Its front edge retreats into the
# skull under the fringe. The oval turns into a narrower nape.
def hood(name,rows,seg=108):
 tube(name,[( (H-v)/PX,r/PX,d/PX,0.,z/PX ) for v,r,d,z in rows],seg,4)
hood('head__silk',[(44,.15,.2,-13),(47,19,26,-8),(53,33,41,-8),(63,46,48,-8),(80,59,56,-16),(106,60,53,-17),(125,53,51,-17),(143,47,43,-20),(156,26,31,-24),(167,2,.6,-31)])
hood('head__shade',[(63,11,15,-9),(99,53,54,-17),(134,54,42,-26),(156,45,33,-25),(169,33,23,-22),(177,19,11,-21),(180,.5,.6,-21)])
# Leaving a gap below the crown loop keeps it recognizable in profile.
strand([(-1,55,28,3.63,2.48,24),(5,46,28,4.14,2.99,21),(9,36,29,4.7,3.3,28),(4,26,32,4.35,3.44,45),(-6,23,38,3.54,2.74,42),(-15,26,43,2.64,2.33,50),(-19,32,44,1.45,1.36,54),(-18,38,43,.095,.088,57)],-1,n=30)
strand([(3,49,28,.09,.12,31),(6,42,31,1.68,1.11,29),(6,34,33,2.1,1.43,39),(1,28,36,1.39,1.08,44),(-7,26,41,.73,.62,49),(-13,28,42,.07,.09,53)],-1,n=14)
# Directly fitted forelocks. The ends point towards the centre instead of
# hanging over the pupil. The light catches a thin outer return above them.
fall([(45,-1,21,3,1,2.1),(54,-2,39,10,0,4.9),(68,-5,57,15,-2,5.2),(83,-7,65,17,-2,5.77),(102,-8,66,15,0,6.1),(116,-6,67,11,1,5.5),(125,.5,66,6,0,3.4),(131,5.5,62,3.2,0,1.53),(133,11.2,61,.12,.01,.11)],level=1)
fall([(49,3,21,2,0,1),(61,8,44,10,-2,4.9),(79,10,60,11,-4,5.95),(98,10,64,9,-4,4.9),(113,10,63,5.4,-1,3.6),(126,8,63,.11,0,.15)],level=1)
fall([(56,-10,42,3,-1,2),(72,-16,56,8,1,4.5),(94,-18,63,10,1,4.8),(110,-17,65,7,2,4.1),(118,-12,64,5,1,2.9),(129,1,63,.14,.04,.11)],level=1)
# Float just one thin accent outside the contacting fringe, closest at
# the part and curving back to the brow at its end.
fall([(48,0,21,1.1,.2,1.),(56,-5,44,4,1,3.1),(69,-9,58,6,.6,4.6),(86,-12,66,7,.8,5.8),(104,-12,67,6.5,.64,5.4),(119,-9,67,5.8,-1,4.4),(127,-4,65.3,3.1,0,2.76),(129,2.8,63,.16,0,.17)],1,'head','silk',2)
for s,L in [(-1,'L'),(1,'R')]:
 # The long side lock is kept in front of the ear and travels beyond the
 # collar with a single shallow S, following its own secondary-motion bone.
 strand([(38,83,34,8,5,61),(53,108,20,11,7,72),(52,137,12,9,6,61),(44,172,13,8,6,52),(41,193,24,7.3,5.6,47),(48,219,30,7,5,39),(55,245,33,6.6,5,31),(53,268,33,5,3.7,27),(46,279,34,3.4,2.4,26),(38,282,33,.14,.1,24)],s,'strand'+L)
 strand([(58,114,11,3.5,2.3,58),(57,148,7,5,3,64),(49,176,9,4.9,3.2,56),(47,196,18,3.7,2.9,54),(58,231,26,3.4,2.4,47),(58,256,29,2.7,2.1,31),(51,273,29,.12,.1,24)],s,'strand'+L)
 # Sweeping sides part gradually. Leave the outside lash readable.
 fall([(49,2,22,2,0,2.1),(54,10,37,11,-3,5.2),(67,19,52,14,-6,5.9),(82,25,57,15,-8,6.6),(97,30,57,14,-8,6.9),(104,32,54,12,-6,5.8),(112,35,48,10,-6,5.25),(119,38,43,6.2,-4,3.37),(125,42,35,2.47,-2,1.54),(129,45,32,.1,-.1,.18)],s,'head','silk',1)
 fall([(56,14,24,4,-1,1.1),(68,32,29,12,-6,5),(82,44,31,10,-12,6.4),(105,52,23,9,-13,6.6),(124,51.6,10,10,-9,6.7),(137,50.2,11,10,-10,6.7),(147,46,17,9,-11,5.5),(153,40,23,6,-10,3.8),(156,34,33,3.5,-4,1.9),(156,29,41,.13,-.06,.15)],s)
 # Keep the outside lash and the visible edge of the iris clear in profile.
 strand([(37,79,33,.42,.23,48),(46,98,30,4.36,2.37,55),(50.5,109,27,5.05,2.78,61),(52.9,125,22,5.71,2.52,69),(52.2,139,19,4.06,2.3,66),(48,148,22,3.73,2.,58),(40,153,29,1.69,1.,48),(35,155,36,.09,.075,52)],s,'head','silk',24)
 fall([(106,51,18,2,-2,1.),(112,51,15,4,-3,2.2),(124,51,11,4,-4,2.8),(134,50,13,5,-5,3.3),(142,46,20,6,-7,3.1),(148,43,26,6,-7,3.5),(153,38,34,5,-5,3.1),(157,33,38,3,-3,1.8),(157,29,43,.09,-.04,.14)],s)

 # Long layer at the part. Leave a soft triangular space at the brow.
 strand([(3,53,27,1,.8,13),(15,56,34,6,3,21),(30,65,43,10,4.7,37),(40,81,48,10,5.5,53),(46,100,42,9,5,51),(50,111,25,7,5,56),(52,125,13,7,5,64),(50,140,14,7,5,64),(47,150,21,5,4,59),(39,154,32,2.7,1.9,52),(33,153,37,.12,.09,48)],s,'head','silk',28)
 strand([(23,66,24,4,3,55),(48,81,20,12,7,56),(58,111,10,11,6,60),(58,132,6,10,5,68),(56,155,6,6,4,72),(50,172,11,2.6,1.7,68),(48,181,16,.08,.1,65)],s)
 strand([(43,158,15,1,1,57),(40,182,20,2.7,1.8,49),(43,205,33,3,2,48),(53,227,35,2.6,1.6,47),(58,249,37,1.25,1.1,46),(52,271,37,.11,.1,39)],s,'strand'+L,'cream',14)

# Thin returning slides along the main fringe, with space above the lash.
fall([(56,-7,35,.3,.1,.23),(66,-15,54,1.5,-.3,1.15),(80,-20,64,2.2,-.3,1.24),(101,-21,68,1.95,.1,1.4),(114,-18,68,1.6,.2,1.1),(123,-12,66,1.2,.15,.71),(126,-8,64,.13,.04,.08)],1,'head','silk',2)
for s in (-1,1):
 fall([(54,7,36,.4,.15,.25),(68,19,53,1.8,-1.36,1.37),(82,27,60,2.84,-2.1,1.6),(95,31,61,2.35,-2.16,1.52),(106,34,58,2.1,-1.53,1.27),(115,39,49,1.32,-.91,.98),(118,43,42,.15,-.065,.11)],s,'head','silk',2)

# The masses are combed from crown to tip using paired cross sections. The
# first three stations in each path are crown, overhang, and the turn into
# the lower layer. All six dimensions are in reference pixels, except yaw.
def wave(keys,side=1,joint='bob1',dye='silk',segments=22):
 keys=[(x,y,z,w*(1.-.227*sstep(118.,177.,y)),d*(1.-.19*sstep(115.,165.,y)),yaw) for x,y,z,w,d,yaw in keys]
 strand(keys,side,joint,dye,segments)
for s in (-1,1):
 # Recessed locks and the hollow near the nape.
 wave([(20,103,-26,3,3,155),(30,126,-36,21,10,157),(28,157,-45,21,11,163),(22,176,-35,15,9,172),(15,187,-22,7,5,170),(19,191,-9,.08,.09,166)],s,'bob2','shade')
 wave([(36,96,-34,5,5,120),(49,126,-22,19,12,114),(50,156,-17,15,11,105),(42,176,-4,11,8,83),(35,184,3,7,5,72),(29,180,13,.09,.1,64)],s,'bob2','shade')
 wave([(11,105,-59,4,4,167),(18,139,-65,19,12,162),(11,167,-64,15,12,169),(13,183,-55,10,8,147),(24,190,-48,4,3,146),(31,186,-40,.07,.1,140)],s,'bob2','shade')
 # The sculpted fall behind each ear. Tips are staggered in all three axes.
 wave([(42,86,-23,6,5,103),(53,111,-26,13,9,105),(57,139,-32,14,10,103),(59,157,-26,10,8,92),(55,169,-14,8,6,75),(46,177,-5,5,4,76),(39,175,-1,.15,.07,67)],s,'bob1')
 wave([(36,80,-44,4,4,134),(51,109,-53,16,10,120),(58,139,-64,18,13,124),(49,163,-60,15,11,132),(45,183,-48,9,8,124),(54,190,-39,5,4,119),(61,185,-30,.09,.1,109)],s,'bob1','shade')
 wave([(14,101,-64,5,5,154),(27,129,-73,16,13,150),(28,154,-77,14,10,149),(33,174,-73,11,8,152),(47,186,-65,6,5,148),(55,184,-55,.12,.09,138)],s,'bob0')
 wave([(22,98,-44,4,4,157),(37,129,-62,16,10,142),(39,156,-66,15,10,148),(31,179,-59,12,7,161),(28,191,-44,5,4,146),(34,195,-35,.08,.06,134)],s,'bob1')
 # Side folds with a round inner turn and a slightly lifted end. The gaps
 # are between the tips, never between the mass and the scalp.
 wave([(39,77,-19,6,3,98),(55,108,-25,12,7,102),(60,128,-34,14,8,95),(67,148,-47,14,9,112),(68,165,-45,11,8,113),(61,178,-35,7,6,94),(52,181,-24,3,3,86),(43,176,-16,.09,.16,83)],s,'bob0')
 wave([(43,86,-26,4,4,111),(58,112,-48,15,9,125),(69,137,-65,12,10,120),(76,155,-73,10,8,127),(73,170,-72,9,7,139),(62,182,-63,7,5,126),(57,189,-51,4,3,118),(60,191,-41,.11,.12,104)],s,'bob1')
 wave([(31,88,-56,5,4,150),(44,123,-72,16,12,145),(48,146,-83,13,11,150),(56,161,-87,10,9,154),(60,177,-81,9,8,146),(55,188,-71,6,5,140),(45,192,-61,3,2.6,133),(38,189,-55,.09,.12,135)],s,'bob0')
 # Short tapers emerge at the lower turn and fall behind separate tips.
 wave([(54,105,-30,2.4,1.7,105),(64,127,-47,11,8,105),(72,146,-61,9,7,114),(74,161,-71,6,5,126),(75,174,-66,3,2,120),(71,181,-53,.12,.14,113)],s,'bob1')
 wave([(47,117,-24,1.4,1.1,80),(57,141,-11,9,5,95),(59,164,-5,8,6,89),(52,181,-10,5,4,97),(47,187,-22,2,2,114),(49,186,-32,.08,.11,120)],s,'bob2','silk',18)
 wave([(32,114,-69,2,2,160),(35,138,-85,10,7,157),(30,157,-91,9,6,156),(25,173,-86,6,5,156),(27,184,-73,3,2,156),(34,188,-64,.09,.13,154)],s,'bob0')
 # The small return at the outside edge.
 wave([(41,101,-43,3,3,134),(57,128,-72,14,7,136),(65,147,-88,12,8,143),(67,163,-93,8,6,135),(65,177,-88,6,5,123),(72,186,-81,3,2.5,116),(80,184,-74,.16,.1,117)],s,'bob1')
 wave([(48,88,-28,5,3,115),(61,114,-55,12,8,119),(74,131,-81,9,6,118),(82,148,-101,7,5,125),(82,163,-99,5,3,135),(79,173,-91,3,2.6,139),(70,176,-79,.14,.11,144)],s,'bob2')
 wave([(50,101,-33,2.4,1.7,123),(71,119,-65,5,3.8,119),(87,139,-101,5,3.2,124),(95,151,-110,3,2.4,135),(93,163,-107,2.4,1.9,154),(88,169,-100,1.4,1.4,152),(81,172,-92,.11,.1,147)],s,'bob0','silk',16)

 # Overlapping mantle. These sections stay on the cranium. The two pairs
 # of lifted ends occupy distinct depths clear of the curl below them.
 wave([(0,50,-7,4,2,168),(11,49,-37,12,5,150),(22,55,-53,15,8,144),(34,73,-65,17,9,142),(37,97,-74,17,11,146),(40,118,-78,15,10,145),(42,136,-86,12,7,147),(48,151,-84,8,5,144),(54,158,-77,.14,.09,149)],s,'bob0')
 wave([(2,51,5,3,3,104),(29,56,-1,10,6,77),(47,74,-15,16,10,80),(60,96,-26,17,9,90),(64,116,-46,14,9,108),(72,131,-64,12.6,8.4,121),(82,139,-79,9,6,124),(93,142,-88,6.1,3.8,128),(102,141,-94,3.1,2.16,129),(108,135,-97,.12,.09,131)],s,'bob0',segments=30)
 wave([(0,48,-10,1,2,146),(24,52,-22,9,6,135),(42,64,-35,13,9,126),(52,84,-56,16,10,136),(53,105,-73,14,9,137),(46,125,-84,11,8,142),(41,139,-90,6,4,151),(43,147,-86,.14,.09,146)],s,'bob1')
 wave([(0,53,17,4,2,25),(21,54,15,10,6,46),(40,66,13,15,9,60),(53,83,-11,17,9,75),(62,99,-32,14,9,94),(75,111,-59,11,7.1,106),(84,114,-77,7.72,5.23,108),(93,114,-92,4.15,3.06,118),(99,111,-99,2.1,1.49,128),(101,105,-102,.11,.09,135)],s,'head',segments=34)
 wave([(17,57,18,1.7,1.5,48),(38,68,20,10,6,65),(55,86,9,14,9,78),(61,105,-4,12,8.6,88),(64,117,-14,10,7,92),(65,126,-24,7,5,99),(67,130,-34,3.8,2.9,104),(68,130,-44,.13,.12,106)],s,'head')
 # A low arc softens the crown behind the cat ear without filling the tips.
 wave([(15,55,-28,2,1,129),(38,58,-44,11,7,136),(58,68,-56,12.3,8,138),(68,82,-62,12.2,7.2,132),(70,96,-64,8.4,5.2,136),(65,110,-68,5.1,2.6,136),(69,128,-66,.13,.12,124)],s,'bob0')
 wave([(22,55,-27,2,1,136),(45,60,-42,4.3,3.4,140),(64,71,-50,4.83,3.1,126),(75,83,-59,3.53,2.3,132),(77,93,-62,2.96,1.9,124),(74,101,-67,1.4,1.13,122),(68,111,-68,.08,.09,117)],s,'bob0','silk',22)
# Lower back in three different lengths and a central part that sweeps
# to one side. Cross in depth instead of mirroring the parting.
wave([(-8,85,-76,3,3,168),(-10,112,-85,20,10,168),(-8,139,-90,17,12,170),(-14,159,-87,12,9,162),(-20,176,-77,9,8,162),(-20,187,-64,5,4,161),(-12,193,-53,.1,.1,170)],1,'bob1')
wave([(8,82,-67,3,3,156),(15,104,-78,13,11,166),(18,133,-83,15,10,167),(12,153,-91,13,10,164),(5,169,-89,9,7,167),(8,181,-80,4,3,168),(17,184,-68,.16,.08,155)],1,'bob0')
wave([(-2,49,-19,3,2,168),(-6,48,-43,13,6,162),(-8,64,-65,20,8,174),(-6,91,-82,21,9,175),(-4,112,-91,18,10,171),(5,134,-96,14,9,172),(3,152,-98,9,6,169),(-6,166,-97,5,4,161),(-19,173,-91,.15,.1,157)],1,'bob0')
wave([(1,51,-22,2,1,158),(9,49,-38,8,4,167),(15,58,-60,14,7,163),(16,78,-76,15,9,162),(18,103,-87,16,10,157),(23,125,-94,13,8,158),(33,145,-97,12,9,150),(34,163,-94,8,6,145),(28,175,-85,4,3,146),(22,178,-77,.09,.1,146)],-1,'bob1')
wave([(1,49,-19,3,1,162),(4,47,-41,14,6,172),(6,59,-66,17.3,7.55,169),(2,82,-85,18,8,171),(8,101,-94,15.4,8.6,170),(20,114,-99,11.5,7.4,163),(34,122,-99,7.6,4.5,158),(47,122,-96,4.2,2.6,149),(56,118,-91,1.85,1.1,145),(61,112,-87,.11,.07,142)],1,'bob0',segments=28)
wave([(4,49,-22,2,1,147),(21,50,-45,10,6,141),(36,67,-63,15,9,143),(34,90,-81,15,9,148),(31,108,-92,13,9,147),(21,129,-100,9,7,162),(8,138,-102,5,4,163),(-10,143,-99,.09,.13,159)],-1,'bob0')

for s in (-1,1):
 # Narrow edge locks. Each emerges from a broad fold and rejoins it
 # below the crest. Their tips split only at the outer silhouette.
 wave([(37,70,6,1.3,1,61),(50,78,-3,5.5,3.8,72),(60,94,-19,4.7,3.3,90),(68,106,-43,3.4,2.22,91),(78,113,-59,2.46,1.64,99),(88,116,-78,1.65,1.24,116),(95,113,-95,.09,.07,118)],s,'head','silk',18)
 wave([(52,114,-45,1,.8,101),(66,136,-56,5,4,103),(70,153,-63,5,3.7,126),(69,168,-57,4,3,112),(62,180,-39,2.1,1.7,103),(58,182,-30,.16,.14,106)],s,'bob0','silk',16)
 wave([(51,126,-69,1,.9,135),(67,144,-84,5,3,137),(77,155,-88,5,3,138),(81,169,-84,3,2,122),(78,177,-75,1.9,1.5,118),(71,181,-65,.1,.1,122)],s,'bob1','silk',18)
 wave([(45,153,-73,3,2,150),(48,169,-86,7.5,6,144),(49,184,-79,5.5,4.5,140),(44,192,-66,3,2,144),(38,195,-57,.1,.1,154)],s,'bob0','silk',18)
 wave([(21,83,-75,1.2,1,156),(32,110,-89,4.8,3,160),(30,128,-95,4,3,158),(23,146,-97,3,2.6,160),(18,158,-95,1.6,1.2,154),(19,168,-91,.11,.08,162)],s,'bob0','silk',16)

# Flyaway contours. The tips fold back at staggered stations along the nape.
for s in (-1,1):
 wave([(45,114,-53,1,.7,120),(62,131,-69,4.4,3,118),(76,143,-68,5.6,3.2,109),(83,156,-59,4.7,2.56,86),(84,171,-46,3.1,1.76,76),(79,182,-36,2.1,1.28,72),(65,188,-29,.11,.1,64)],s,'bob1','silk',18)
 wave([(59,127,-59,1,.6,112),(71,139,-69,2.1,1.4,117),(82,151,-65,2.5,1.63,101),(89,164,-54,1.9,1.27,89),(86,178,-39,1.1,.96,76),(76,186,-28,.12,.1,59)],s,'bob0','silk',16)
 if s>0:wave([(3,61,-51,.5,.21,167),(4,77,-75,4.1,1.5,165),(1,101,-95,3.6,2.1,166),(-9,118,-101,3,2,158),(-26,129,-103,1.78,1.4,159),(-39,127,-95,.11,.1,141)],s,'bob0','silk',20)

# Delicate overlay sections bridge the primary locks and taper off at
# different heights. Their curvature follows the clumps under them.
wave([(6,53,-34,1,.8,168),(7,59,-59,4,2,164),(11,77,-81,3.8,2.6,161),(20,94,-94,3.2,2.5,155),(33,106,-98,3.8,2.1,155),(45,110,-96,2,1.5,144),(54,106,-91,.09,.07,141)],1,'bob0','silk',20)
wave([(7,59,-56,1,.5,162),(7,73,-78,2.4,1.8,168),(8,94,-96,2.3,1.73,170),(6,110,-103,2.4,1.7,175),(-2,124,-107,1.6,1.1,171),(-12,128,-105,.12,.09,174)],-1,'bob0','silk',20)
wave([(17,87,-79,1,.7,162),(16,104,-93,3.7,2.25,158),(11,121,-103,4.8,2.8,160),(1,138,-106,5.46,3.1,165),(-9,151,-102,4.2,2.6,169),(-7,159,-98,2.9,2.2,154),(-1,164,-93,.12,.11,152)],1,'bob1','silk',22)
for s in (-1,1):
 wave([(42,87,-63,2,1.2,125),(57,104,-76,3,1.8,133),(60,123,-85,3.65,2.32,143),(56,137,-91,3.4,2.35,150),(43,152,-94,2.74,1.6,154),(39,163,-92,.11,.07,143)],s,'bob1','silk',20)
 wave([(48,79,1,.5,.3,52),(58,92,-3,3.5,2.17,66),(64,104,-18,4,2.49,83),(71,113,-33,3.4,2.16,92),(77,117,-55,2,1.5,103),(85,115,-77,.13,.1,109)],s,'head','silk',22)

# Stagger the flyaways into the hair rather than restarting the same curl
# on either side. These slender outlines lead the eye along a major wave.
for s in (-1,1):
 wave([(52,124,-34,.24,.13,110),(68,135,-48,3.51,2.69,117),(74,143,-57,4.41,2.94,123),(78,155,-58,4.3,2.81,123),(79,168,-51,3.2,2.2,107),(76,179,-44,2.63,1.63,92),(74,185,-40,1.62,1.35,87),(79,184,-38,.16,.12,81)],s,'bob1','silk',18)
 wave([(81,141,-74,.09,.21,127),(89,148,-74,1.67,1.33,125),(90,157,-69,1.46,1.37,131),(88,168,-61,1.15,.81,124),(77,176,-52,.08,.11,108)],s,'bob1','silk',16)
 wave([(9,109,-79,.09,.07,163),(24,123,-94,4.3,3.42,156),(33,138,-101,4.6,2.98,150),(35,152,-100,3.66,2.39,142),(32,166,-94,2.96,1.86,141),(22,179,-84,1.5,1.2,146),(19,185,-76,.11,.09,152)],s,'bob1','silk',18)
wave([(-1,50,-32,.3,.22,160),(-15,57,-61,2.25,1.96,154),(-19,73,-82,3.21,2.4,164),(-18,100,-94,3.26,2.28,168),(-13,119,-102,2.6,1.8,170),(-3,130,-104,1.6,1.21,166),(5,131,-100,.11,.09,163)],-1,'bob0','silk',20)

for L in ('L','R'):
 for k in ('silk','petal','cream'):
  g=geo['ear'+L+'__'+k]
  for i,(x,y,z) in enumerate(g.xyz):
   x*=.976
   z+=sstep(4.,81.,y)*9.4+3.3*sstep(60.,20.,y)
   y*=.942
   if k=='cream':
    x*=1.006
    y=y*1.137+2.77
    z+=1.55
   g.xyz[i]=V((x,y,z))

# Fit the common contour to the matched profile. Only the mass above the
# ears is compressed; the two long swept tufts and face are excluded.
for tag,surf in geo.items():
 group,mat=tag.split("__")
 if not group.startswith("bob"):continue
 delta=V(org[group])-V(org["head"])
 for i,pt in enumerate(surf.xyz):
  p=V(pt)+delta
  x,y,z=p.x*PX,H-p.y*PX,p.z*PX
  a=sstep(-15.,-84.,z)*(1.-sstep(101.,143.,y))
  p.z+=(9.2+2.4*sstep(88.,45.,y))*a/PX
  depth=p.z*PX
  top=46.2+.0038*x*x+.0037*(depth+27.)**2
  if y<87 and top<82:
   yy=max(y,top)+math.log1p(math.exp(-abs(y-top)/3.65))*3.65
   p.y-=(yy-y)/PX
  surf.xyz[i]=p-delta

# Bring the back contour into the nape. The fringe, chin, ears and two long
# sidelocks are outside this envelope, including their animated end joints.
for tag,surf in geo.items():
 group,mat=tag.split("__")
 if group not in ("bob0","bob1","bob2","head") or mat not in ("silk","shade","cream"):continue
 delta=V(org[group])-V(org["head"])
 for i,vtx in enumerate(surf.xyz):
  p=V(vtx)+delta
  x,y,z=p.x*PX,H-p.y*PX,p.z*PX
  p.z+=(8.8+2.2*sstep(111.,170.,y))*sstep(-28.,-99.,z)/PX
  p.y+=3.8*sstep(148.,194.,y)*sstep(0.,-38.,z)/PX
  surf.xyz[i]=p-delta

# A soft taper above the brow, and staggered ends instead of a continuous cut.
for tag,surf in geo.items():
 group,mat=tag.split("__")
 if group not in ("bob0","bob1","bob2","head") or mat not in ("silk","shade","cream"):continue
 delta=V(org[group])-V(org["head"])
 for i,vtx in enumerate(surf.xyz):
  p=V(vtx)+delta
  x,y,z=p.x*PX,H-p.y*PX,p.z*PX
  p.z-=3.55*sstep(29.,71.,z)*sstep(58.,79.,y)*sstep(131.,96.,y)/PX
  if group.startswith("bob"):
   p.x*=1.+.078*sstep(160.,189.,y)
   p.y+=sstep(137.,181.,y)*(1.08+2.86*math.sin(.135*x+.09*z+.77))/PX
  surf.xyz[i]=p-delta

# Shape the ear in the skull's coordinate system. One continuous loft from
# the concha to a rolled rim, lobe, and a root buried inside the cheek.
for s in (-1,1):
 shell=[]; N=56
 rings=curve([(.001,55.1),(.31,55.35),(.46,57.6),(.54,58.2),(.65,57.6),(.76,60.45),(.841,61.08),(.93,60.3),(1.,57.5),(.99,53.),(.82,48.),(.41,43.),(.01,42.)],3)
 for r,h in rings:
  for i in range(N):
   a=2*pi*i/N
   u,v=cos(a),sin(a)
   dy=v*r*13.27
   z=-8.5+dy*.198+9.1*r*u*(1.-.135*v)+.82*v*v*r
   x=h-.114*dy-1.48*u*r+.85*max(.0,v)*r
   shell.append(localpx(s*x,141.49+dy,z))
 geo["head__skin"].grid(shell,N,s<0,lambda pt,i,j:(i/N,1.-j/(len(rings)-1)))

# Inset the section underneath the ear. Keep a continuous root and drape
# the temporal lock in front of it. Nape strands retain their own pivots.
for tag,surf in geo.items():
 group,mat=tag.split("__")
 if group not in ("bob0","bob1","bob2","strandL","strandR","head") or mat not in ("silk","shade","cream"):continue
 delta=V(org[group])-V(org["head"])
 for i,vtx in enumerate(surf.xyz):
  p=V(vtx)+delta
  x,y,z=p.x*PX,H-p.y*PX,p.z*PX
  ax=abs(x)
  side=sstep(12.,44.,ax)
  near=sstep(-18.,25.,z)*sstep(88.,125.,y)*(1.-sstep(177.,232.,y))
  ax-=side*(3.48*near+2.28*sstep(43.,72.,ax)*sstep(80.,142.,y))
  z0=z-(y-142.)*.15
  inset=sstep(-31.,-15.,z0)*sstep(10.,-2.,z0)*sstep(113.,133.,y)*sstep(173.,151.,y)
  ax-=max(0.,ax-49.)*.926*inset
  p.x=math.copysign(ax,x)/PX
  surf.xyz[i]=p-delta
for s in (-1,1):
 # Smooth front edge of the tucked side lock and a small curling strand.
 strand([(37,70,30,2,1,45),(49,87,22,10.2,4.4,57),(57,106,13,10.7,5.7,72),(60.2,124,6.7,9.2,4.6,86),(60.2,140,4.46,8.63,3.7,91),(57.7,154,5.99,8.7,3.4,92),(50.1,168,12.8,4.83,2.6,82),(46.6,181,16.8,2.7,1.6,64),(45.,192,20.,.07,.05,72)],s,'head','silk',30)
 strand([(53,92,4,.46,.32,72),(59.6,114,.7,3.3,2.6,78),(61,127,-1.8,3.12,2.,87),(61,140,-2.,1.37,1.,86),(60,150,.2,.68,.4,84),(57,158,5,.06,.04,89)],s,'head','silk',16)
 strand([(52,96,17,1,1,65),(59.,111,4,10.7,4.3,79),(60.,122,-9,9.4,4.,83),(60.5,126,-22.,5.6,3.44,92),(61.,126,-32,2.31,1.71,96),(61.,123,-38,.1,.08,94)],s,'head','silk',26)

# Leave the inner skull and hairline intact. Redistribute only the lower,
# trailing volume around the sides of the head. Free tips keep their layers.
for tag,surf in geo.items():
 group,mat=tag.split("__")
 if group not in ("bob0","bob1","bob2","head") or mat not in ("silk","shade","cream"):continue
 delta=V(org[group])-V(org["head"])
 for i,vtx in enumerate(surf.xyz):
  p=V(vtx)+delta
  x,y,z=p.x*PX,H-p.y*PX,p.z*PX
  ax=abs(x)
  bulk=sstep(-30.,-96.,z)*sstep(70.,138.,y)
  skirt=sstep(119.,172.,y)
  p.z+=(6.1+6.6*skirt)*bulk/PX
  p.x*=1.+(.065+.063*skirt)*sstep(12.,51.,ax)*sstep(85.,59.,ax)*bulk
  surf.xyz[i]=p-delta

# 2. Blouse, placket, belt and bow. Collar and belt ride the torso; the skirt
# pivots below the belt so the facets respond independently to leg clearance.
def tailoring(p,a,t):
 x,y,z=p
 d=.009*cos(24*a+.25*sin(y*.09))+.023*(1-t)**2*sin(a*12.0+.17*y)
 return (x*(1+d),y,z*(1+d)+12.2*sin(pi*t)*max(.0,cos(a))**2*sstep(68.,92.,y))
tube("chest__shirt",[(44,42,32),(56,45,34),(68,46,39),(77,49,44),(85,54,41,0,2),(102,57,46,0,5),(116,58,49,0,7),(129,59,49,0,6),(140,61,44,0,4),(152,62,39,0,2),(160,60,35),(167,55,31),(172,41,26),(176,25,22),(177,1,1)],96,2,fn=tailoring)
tube("chest__skin",[(162,20,18),(174,18.5,18),(199,17.3,18,0,3),(217,24,22,0,3),(231,33,27,0,2),(236,31,23,0,1)],44,3)
tube("chest__collar",[(158,30,26),(171,34,27),(187,22,22),(189,17,17)],60,2)
for s,L in [(-1,'L'),(1,'R')]:
 tube("chest__collar",[(148,1,1,30*s,46),(156,7,4,25*s,42),(165,13,5,19*s,37),(174,14,6,19*s,29),(185,10,6,17*s,22),(186,1,1,16*s,16)],18,2)
 # Structured bow loops, angular ribbon cuts and a shaded inner fold.
 tube('chest__ruby',[(134,1,1,24*s,60),(143,9,4,24*s,61),(151,14,5,17*s,61),(160,8,4,10*s,55),(163,1,1,7*s,54)],24,2)
 ribbon('chest__wine',[(s*4,159,59,.3,.13),(s*13,151,66,1.54,1.2),(s*21,144,65,1,1),(s*25,144,64,.13,.18)],12,3)
 key='ribbon'+L
 sock(key,(s*4,656,55),'chest')
 def tails(p,a,t):
  x,y,z=p
  return x,y+(1-t)**6*(3.8*sin(a)*s),z
 tube(key+'__ruby',[(-40,9,2,s*13,15),(-38,9,2.4,s*13,15),(-25,8.7,2.7,s*8,14),(-10,7,3,s*4,9),(0,5.6,3.2,0,3)],20,3,fn=tails)
 ribbon('chest__fold',[(s*6,77,39,.34,.33),(s*6,92,48,.39,.31),(s*6,115,56.5,.47,.35),(s*6,130,55,.39,.31),(s*6,143,46,.35,.29)],8,4)
tube('chest__ruby',[(148,5,4,0,64),(151,8,5,0,64),(162,8,6,0,64),(165,6,5,0,64)],28,3)
for y,z in [(91,52.8),(122,69.4)]:
 ell('chest__gold',(0,y,z),(3.72,4.37,2.16),18,10)
 ell('chest__ivory',(-1,y+1,z+2),(1.16,.84,.37),12,6)
tube("chest__belt",[(29,51,39),(31,52,40),(35,51,39.7),(55,49,38.6),(69,50,39),(73,51,40),(75,49,39),(73,45,34)],72,3)
for y,w,z in [(31,52,40.5),(73,51,40.3)]:
 tube('chest__edge',[(y-1,w-1,z-.82),(y-.62,w,z),(y+.75,w,z),(y+1,w-1,z-.7)],64)
for s in (-1,1):
 for y in (41,62):
  ell('chest__edge',(s*20.6,y,36.3),(6.7,7.,2.6),20,9,(s*.324,0.,0.))
  ell('chest__gold',(s*20.6,y,37.6),(5.83,6.07,3.5),24,12,(s*.324,0.,0.))
  ell('chest__ivory',(s*20.6-1.56,y+1.81,40.31),(1.54,1.,.48),12,6)
# Panels share the waist ring. The hem has an independent rise over
# each flank and a smaller one at the back. The petticoat has its own
# depth curve, providing coverage during the large displacements.
def pleats(p,a,t):
 k=1.-t
 w=40.+116.*k**.756
 d=34.+106.*k**1.04
 ph=12.*(a+.096)
 radial=1.+( .041*cos(ph+.21)-.012*cos(2*ph)-.009*sin(3*ph))*k**1.16
 fluting=(.5+.5*cos(ph))**1.78
 rise=18.*fluting-4.7+16.*sin(a)**4+10.*max(-cos(a),0.)**4
 y=54.-177.*k+k**3.5*rise
 z=13.4*(1.-sstep(.02,.62,k))-4.*k
 return w*radial*sin(a),y,d*radial*cos(a)+z
def lining(p,a,t):
 k=1.-t
 ripple=sin(36.*a+.32*cos(12.*a))
 w=45.+122.*k**1.01
 d=41.+103.*k**1.09
 r=1.+.035*ripple*k**2.
 lift=17.*sin(a)**6+14.*abs(cos(a))**6+3.*max(-cos(a),0.)**2+5.*cos(12.*a+1.)+5.1*ripple
 y=9.-169.*k+lift*k**3.4
 z=-6.*k+5.6*(1.-k)
 return w*r*sin(a),y,d*r*cos(a)+z
sock("overskirt",(0,494,0),"pelvis")
sock("petticoat",(0,489,0),"pelvis")
tube("overskirt__wool",[(-124,156,140),(47,40,34)],216,24,fn=pleats)
tube("petticoat__linen",[(-155,167,144),(9,45,41)],288,18,fn=lining)
# 3. Articulated sleeves, cuffs and hands.
for s,L in [(-1,'L'),(1,'R')]:
 shoulder=V((s*55,649,0))
 elbow=V((s*164,649,0))
 wrist=V((s*282,649,0))
 up='brachium'+L; low='sleeve'+L; hand='palm'+L
 sock(up,(shoulder+elbow)*.5,'chest')
 sock(low,(elbow+wrist)*.5,up)
 sock(hand,wrist,low)
 def fold(p,a,t):
  x,y,z=p
  mul=1.+(.068*cos(a*5.+t*4.7)+.054*sin(7.*a+sin(t*5.1)+1.3*t))*(1.-t*.54)
  return (x*mul*.923,y+1.6*sin(a*3.+t*2.),z*mul*.93)
 tube(up+'__satin',[(-66,.6,.6),(-61,16,17),(-55,21,22),(-42,22,22),(-23,20,19),(15,21.8,23),(39,21.7,23),(49,21,22),(61,16,17),(68,7,9),(70,1,1)],48,2,fn=fold)
 tube(low+'__satin',[(-36,14,14),(-27,22,22),(-20,30,30),(-8,35.6,36),(6,36.8,36),(21,32,33),(43,25,26),(55,23,23),(63,19,19),(68,15,14),(71,.6,.6)],56,3,fn=fold)
 tube(low+'__belt',[(-58,18,17),(-56,19,19),(-50,19,18),(-33,20,19.5),(-29,19,18),(-28,17,16)],42,2)
 for y in [-57,-30]:
  tube(low+'__edge',[(y-1,18,18),(y-.48,19.4,19),(y+.7,19.5,19),(y+.95,18,18)],36)
 ell(low+'__gold',(9*s,-43,16.6),(4.2,5.1,3.6),20,12)
 ell(low+'__ivory',(9*s-1,-41.7,20.2),(1.06,.97,.27),10,5)
 tube(hand+'__skin',[(-33,4,9),(-30,7.7,14),(-22,8.6,15.1),(-12,9.9,12.7),(-3,10,11),(6,11,12),(12,10,11),(14,4,4)],28,3)
 for i in range(4):
  ll=[28,33,31,24][i]
  zz=10.6-7.2*i
  rr=[3.65,3.76,3.44,3.28][i]
  key='finger'+str(i)+L
  sock(key,wrist+V((0,-26,zz)),hand)
  ribbon(key+'__skin',[(0,3,0,rr,rr),(0,-6,0,rr,rr),(-s*1.4,-ll*.67,(1.5-i)*1.36,rr*.88,rr*.88),(-s*3.7,-ll+2.8,(1.5-i)*2.4,rr*.77,rr*.79),(-s*4.6,-ll,(1.5-i)*3.04,.21,.25)],12,3)
 key='thumb'+L
 sock(key,wrist+V((-4*s,-10,12)),hand)
 ribbon(key+'__skin',[(s*1,5,-4,5.,5.),(0,0,0,6.,5.),(-5*s,-9,5,5.2,4.8),(-10*s,-16,7,4.1,4.),(-11*s,-20,7,.16,.16)],14,3)

# Waist depth at the front and back is different. Carry the offset into the brass fittings.
for key,data in geo.items():
 group,kind=key.split("__")
 if group=="chest":
  for i,point in enumerate(data.xyz):
   x,y,z=point
   if y<82 and kind in ('belt','gold','ivory','edge','fold'):
    data.xyz[i]=(x,y,z+11.9*sstep(-12,34,z))
   if kind=='shirt':data.xyz[i]=(x,y,z+6.8*sstep(-7,28,z)*(1-sstep(78,96,y))+5.8*sstep(-7,-33,z)*(1-sstep(75,92,y)))
 if group.startswith('finger'):
  for i,point in enumerate(data.xyz):data.xyz[i]=(point[0],point[1]*1.09,point[2])

# Keep the bow seated directly on the gathered placket. The cuff pleats grow
# into the slender upper sleeve and the shoe heel meets the floor plane.
for key,data in geo.items():
 group,mat=key.split("__")
 for i,(x,y,z) in enumerate(data.xyz):
  if group=="chest":
   if mat in ("shirt","gold","edge","fold","ivory") and y>=77.:
    if mat in ("gold","ivory") and y<100.:z=56.1+(z-52.8)
    z+=7.1*sstep(88.,111.,y)*sstep(141.,120.,y)*sstep(7.,45.,z)
   if mat in ("ruby","wine"):z-=6.3*sstep(135.,157.,y)
  if group.startswith("brachium"):
   x*=1.1;z*=1.15
  if group.startswith("sleeve"):
   if mat=="satin":z*=1.12;x*=.962
  if group.startswith("thumb"):
   x*=.73
  data.xyz[i]=V((x,y,z))

  if group=="chest" and mat in ("gold","ivory") and y>80.:
   # Interpolate the exact cross-section of the placket.
   row=geo["chest__shirt"].xyz
   top,bottom=(122,69.4) if y>108. else (91,56.1)
   surface=max([v[2] for v in row if abs(v[1]-top)<4.5] or [bottom])
   data.xyz[i]=V((x,y,surface+1.+z-bottom-7.1*sstep(88.,111.,y)*sstep(141.,120.,y)))

  x,y,z=data.xyz[i]
  if group=="chest" and mat=="collar":
   z+=6.9*sstep(145.,160.,y)*sstep(3.,19.,z)
   x*=1.13
  if group=="chest" and mat in ("wine","ruby"):
   x*=1.006;z+=4.1
  if group.startswith("ribbon"):z+=7.6*sstep(-4.,-25.,y)
  if group.startswith("thumb"):x*=.786
  
  data.xyz[i]=V((x,y,z))

# Full-volume fitting. Numbers are offsets from the original joint positions.
# Cloth is altered at rest, with no changes to the gameplay pose clock.
for key,obj in geo.items():
 group,kind=key.split('__')
 if group not in ('chest',) and not group.startswith(('brachium','sleeve','ribbon','finger')):continue
 for i,v in enumerate(obj.xyz):
  x,y,z=v
  if group=='chest':
   belt=sstep(106.,68.,y)
   x*=1.-.09*belt
   z+=belt*(9.8-.095*z)
   z-=(1.-belt)*max(0.,z)*.12*sstep(198.,134.,y)
   y+=sstep(203.,99.,y)*7.9
  elif group.startswith('ribbon'):
   z-=7.
   y+=.94
  elif group.startswith('brachium'):
   x*=1.099
   z*=1.065
  elif group.startswith('sleeve'):
   x*=.963 if kind=='satin' else .908
   z*=1.008 if kind=='satin' else .991
  elif group.startswith('finger'):
   y*=1.067
  obj.xyz[i]=V((x,y,z))
# Fit the neckline independently of the head. The two lapels fall away
# from the centre into a shallow V and tuck into the ribbon.
for key,obj in geo.items():
 group,kind=key.split('__')
 if group!='chest' and not group.startswith("ribbon"):continue
 for i,v in enumerate(obj.xyz):
  x,y,z=v
  if group=='chest':
   if kind=='skin':
    x*=1.-.079*sstep(151.,183.,y)
    z+=1.65*sstep(136.,186.,y)
   if kind=='collar':
    y-=5.45*sstep(131.,179.,y)*sstep(33.,4.,abs(x))*sstep(-19.,14.,z)
   if kind in ('wine','ruby'):y+=3.7
   if kind in ('gold','ivory','belt','edge','fold') and y<87.:
    y+=(57.-y)*.105-.9
  else:
   y+=5.14
  obj.xyz[i]=V((x,y,z))

# 4. Knee, ankle and low block heel. The stocking and its band share the
# knee's lower bone, including the compression zone near full flexion.
for s,L in [(-1,'L'),(1,'R')]:
 leg='leg'+L; shoe='shoe'+L
 sock(leg,(s*33,261,0),'pelvis')
 sock(shoe,(s*39,0,0),leg)
 # Rest surface, from below sock line through the patella to hip.
 def patella(p,a,t):
  x,y,z=p
  z+=1.75*exp(-((y-1.)/13.)**2)*max(0.,cos(a))**2
  x+=s*(1.8*exp(-((y-14.)/17.)**2)-1.5*exp(-((y+9)/9.)**2))
  return (x,y,z)
 tube(leg+'__porcelain',[(-57,23.1,22,0,-2),(-47,25,24,0,-1.4),(-38,25,24.6,0,-1.5),(-20,23.3,21.7,0,-.7),(-9,23.7,22,0,.7),(0,24.4,23.6,0,2.1),(10,24.6,23.4,0,1.9),(20,24.8,24.5),(46,28.8,30,0,-1.8),(83,32.5,37),(129,34,40),(172,33,36),(195,26,25),(205,13,15),(208,1,1)],48,3,fn=patella)
 tube(leg+'__stocking',[(-216,14,16),(-210,18,20,0,1),(-206,19,20.2,0,1),(-189,18.1,19.6),(-159,18.2,20.7,0,-1.),(-137,20.8,23,0,-2.4),(-106,25.7,27,0,-4.7),(-86,28,29,0,-5.2),(-69,28.9,29.7,0,-4.3),(-58,28.2,28.2,0,-3.6),(-47,26.1,25.8,0,-3.4),(-43,25.1,24.9,0,-2.6)],44,3)
 tube(leg+'__welt',[(-62,27.4,27.2,0,-4),(-61,28.8,28.9,0,-4),(-59,29.1,29.3,0,-4),(-48,28,28,0,-3.),(-43,27,27.3,0,-3),(-41,26.2,26,0,-2.5),(-41,24,23.1,0,-2.4)],48,3)
 # An uninterrupted white instep that extends into the toe box.
 ell(shoe+'__sock',(0,51,13),(20.2,19,31),28,16,(0,.42,0))
 ell(shoe+'__sock',(0,48,25),(21.6,19.3,35),32,14,(0,.46,0))
 tube(shoe+'__sock',[(42,20,22,0,0),(62,20,22,0,1),(77,18,20,0,2),(80,16,17)],36,2)
 # Heel and outsole. The sole sweeps upward toward the ankle.
 tube(shoe+'__rubber',[(.35,16,16,0,-17),(1.2,18,17,0,-17),(6,18.5,17.8,0,-17),(22,19.3,18,0,-17),(36,21,20,0,-16),(39,21,20,0,-16)],42,2)
 def arch(p,a,t):
  x,y,z=p
  e=sstep(48.,-27.,z)
  w=1.-.24*exp(-((z-10.)/24.)**2)
  return (x*w,y+e*29,z)
 tube(shoe+'__rubber',[(.4,26,55,0,25),(1.3,27,59,0,25),(7,28.3,61.5,0,25),(12,28.7,61.5,0,25),(14.6,27,61,0,25),(15,25,60,0,25)],56,3,fn=arch)
 tube(shoe+'__shoe',[(12,27,60,0,25),(15,29,62,0,25),(21,29,61,0,25),(26,26,56,0,25),(27,21,48,0,25)],56,3,fn=arch)
 tube(shoe+'__shoe',[(10,22,30,0,55),(16,28.1,33,0,55),(23,29,33.5,0,55),(29,28.4,31,0,55),(36,25.6,26.8,0,55),(39,21,24,0,55),(41.7,14,16,0,57),(42.3,1.4,1.6,0,59)],52,3)
 # A padded crescent around the heel counter, open on top.
 tube(shoe+'__shoe',[(31,20,19,0,-15),(40,23.9,23.1,0,-14),(52,24.7,19.4,0,-15),(62,23,16.2,0,-16),(68,21,13,0,-16),(69.6,18.5,12,0,-16),(67.9,15,10,0,-16)],46,3)
 for h in [-1,1]:
  ribbon(shoe+'__shoe',[(h*19,56,-19,7,5),(h*21,51,2,10,6),(h*21,42,22,9,5),(h*24,30,43,6,4),(h*26,24,59,2,2)],20,4,(h,0,0))
 def strap(p,a,t):return p.x,p.y-4.1*cos(a)+1.1*sin(a),p.z
 tube(shoe+'__shoe',[(55,23,29,0,6),(57,25,30,0,6),(63,25,30.4,0,6),(68,24.7,30,0,6),(70,23,29.7,0,6),(70.4,20,26,0,6)],52,2,fn=strap)
 # Round brass rim with inset dark leather.
 a=s*1.04
 o=V((22*s,62,23))
 ell(shoe+'__edge',o,(10.7,10.9,3.6),24,12,(a,0,0))
 torus(shoe+'__gold',o+rot((0,0,3),a),8.17,2.01,a)
 ell(shoe+'__ivory',o+rot((-4,7,4.8),a),(1.79,1.16,.54),12,6,(a,0,0))
 ell(shoe+'__shine',(-8,36,76),(6.8,1.57,1.7),16,8,(-.2,.07,-.09))
 ell(shoe+'__shine',(1.4,35.4,78),(1.86,1.26,1.73),12,6)

# Carry the knee forward a little. Shoe soles and the ankle anchors are fixed.
for key,obj in geo.items():
 group,kind=key.split('__')
 if group.startswith('leg'):
  for i,v in enumerate(obj.xyz):
   x,y,z=v
   z+=7.3*exp(-((y-28.)/95.)**2)+4.9*exp(-((y+114.)/60.)**2)
   upper=sstep(-75.,-24.,y)
   x*=1.-.124*sstep(-61.,-110.,y)-.051*upper
   z*=1.+.071*upper
   y+=10.9*sstep(-121.,-59.,y)*sstep(11.,-47.,y)
   obj.xyz[i]=V((x,y,z))

# Local contact light for the combed hair. Store measured occlusion and
# a stable lock coordinate in the second UV set. No per-frame shadow maps.
from mathutils.bvhtree import BVHTree
from math import tau
def hair_contact(layers):
 vertices=[]; faces=[]; names=[]
 details={}
 for tag,surf in layers.items():
  key,kind=tag.split('__')
  if kind not in ('silk','shade','petal','cream') and tag!='head__face':continue
  offset=V(org[key])-V(org['head'])
  start=len(vertices)
  vertices.extend(V(v)+offset for v in surf.xyz)
  faces.extend(tuple(i+start for i in f) for f in surf.faces)
  if tag!='head__face':names.append((tag,start))
 tree=BVHTree.FromPolygons(vertices,faces,all_triangles=False,epsilon=.00002)
 ns=[V((0,0,0)) for _ in vertices]
 for i,j,k,l in faces:
  n=(vertices[k]-vertices[i]).cross(vertices[l]-vertices[j]).normalized()
  ns[i]+=n;ns[j]+=n;ns[k]+=n;ns[l]+=n
 samples=16
 # Cosine-weighted spiral in the outward hemisphere. Weight contacts at
 # the edge of a fold more heavily than the opposite side of the bob.
 spiral=[]
 for j in range(samples):
  phi=j*2.3999632297
  r=sqrt((j+.55)/samples)
  spiral.append((r*cos(phi),r*sin(phi),sqrt(1.-r*r)))
 up=V((0,1,0)); side=V((1,0,0));strand_no=0
 for tag,start in names:
  surf=layers[tag]
  details[tag]=out=[(0.,0.)]*len(surf.xyz)
  for base,n,L,loop in surf.lofts:
   strand_no+=1
   seed=(.6180339887*strand_no)%1.
   shade=[]
   for i in range(base,base+n*L):
    index=i+start;N=ns[index].normalized()
    X=N.cross(up if abs(N.y)<.916 else side).normalized()
    Y=N.cross(X)
    a=vertices[index]+N*.23
    value=0.
    for tx,ty,tz in spiral:
     direction=X*tx+Y*ty+N*tz
     hit=tree.ray_cast(a,direction,41.)[3]
     if hit is not None:value+=max(0.,1.-hit/41.)**1.24
    shade.append(value/samples)
   # Filter only within one loft to keep the boundary of each lock sharp.
   for _ in range(3):
    orig=shade;shade=[]
    for j in range(L):
     for i in range(n):
      k=n*j+i
      l=n*j+((i-1)%n if loop or i>0 else i)
      r=n*j+((i+1)%n if loop or i<n-1 else i)
      shade.append(.42*orig[k]+.15*(orig[r]+orig[l])+.14*(orig[k-n if j>0 else k]+orig[k+n if j+1<L else k]))
   for i,val in enumerate(shade):out[base+i]=(.038+.93*clamp(val),1.-(.04+.92*seed))
 return details
lighting=hair_contact(geo)
print('HAIR_LIGHT',len(lighting),sum(len(q) for q in lighting.values()),flush=True)
# A pure mesh transport for the game. Save the same Blender vertices in the local
# axes of the named rig spaces. Godot applies ik, cloth and cel shading per frame.
def mesh_object(tag,surf,unit,coll):
 mesh=bpy.data.meshes.new(tag)
 p=[(x*unit,-z*unit,y*unit) for x,y,z in surf.xyz]
 mesh.from_pydata(p,[],surf.faces)
 mesh.update()
 mesh.polygons.foreach_set("use_smooth",[True]*len(mesh.polygons))
 uv=mesh.uv_layers.new(name="UVMap")
 uv.data.foreach_set("uv",list(itertools.chain.from_iterable(surf.uv)))
 if tag in lighting:
  detail=mesh.uv_layers.new(name="LockLight")
  data=lighting[tag]
  detail.data.foreach_set("uv",list(itertools.chain.from_iterable(data[k] for f in surf.faces for k in f)))
  mesh.uv_layers.active_index=0
  uv=mesh.uv_layers[0];uv.active_render=True
 obj=bpy.data.objects.new(tag,mesh)
 coll.objects.link(obj)
 return obj
def export(path,materials="NONE",arm=False):
 log=OUT / "gltf-transport.log"
 r=bpy.ops.export_scene.gltf(filepath=str(path),export_format="GLB",export_materials=materials,export_yup=True,export_tangents=False,export_texcoords=True,export_normals=True,export_animations=False,export_skins=arm,export_extras=False,use_selection=False,export_cameras=False,export_lights=False,export_keep_originals=False)
 assert 'FINISHED' in r and path.is_file(),str(r)
game=bpy.data.collections.new("Local geometry")
scene.collection.children.link(game)
for name,fs in geo.items():
 assert name.split("__")[0] in org,name
 mesh_object(name,fs,1.,game)
export(ROOT/"prints"/"lise.glb")
print("SILVER_MESH",len(geo),sum(len(b.xyz) for b in geo.values()),sum(len(b.faces)*2 for b in geo.values()),flush=True)
for obj in list(game.objects):
 data=obj.data
 bpy.data.objects.remove(obj,do_unlink=True)
 bpy.data.meshes.remove(data)
bpy.data.collections.remove(game)


# The editable master. It has metric dimensions, grouped armature, soft knee
# weights, packed facial pigments, and named orthographic cameras.
if not PUB:raise SystemExit(0)
art=bpy.data.collections.new("01 | Lise")
scene.collection.children.link(art)
parts={}
for nm in ["01 Hair & ears","02 Face","03 Dress","04 Arms & hands","05 Legs & shoes","06 Skeleton","07 Orthographic"]:
 coll=bpy.data.collections.new(nm)
 art.children.link(coll);parts[int(nm[:2])]=coll
palette=dict(skin="ffe5dc",peach="f59692",petal="f6b2bc",silk="e5dff0",cream="f2ecfc",shade="c8bfdf",face="ffe3da",edge="211f2a",belt="353341",gold="ffd688",shirt="fff9ff",satin="fff9ff",collar="f9f3ff",fold="b49fb7",wine="681526",ruby="a32a45",ivory="fffaee",shine="fff7ff",rubber="41363b",shoe="3f3945",wool="393648",linen="f7edf6",porcelain="ffe0d6",welt="f8f2fa",stocking="fffafd",sock="fffbff")
tex=bpy.data.images.load(str(ROOT/'prints'/'silver_model.png'))
tex.name="Lise | A | 1536 by 1024"
tex.pack()
def material(key):
 mat=bpy.data.materials.new("Pearl • "+key)
 mat.use_nodes=True
 mat.diffuse_color=pigment(palette[key])
 nt=mat.node_tree; nt.nodes.clear()
 def node(kind,x,y):
  n=nt.nodes.new(kind);n.location=(x,y);return n
 def connect(a,b):nt.links.new(a,b)
 dest=node('ShaderNodeOutputMaterial',510,90)
 emit=node("ShaderNodeEmission",255,90)
 connect(emit.outputs[0],dest.inputs[0])
 base=node("ShaderNodeVertexColor",-568,146);base.layer_name="Paint"
 tone=base.outputs[0]
 if key=="face":
  features=node("ShaderNodeTexImage",-582,-24);features.image=tex;features.interpolation='Cubic'
  mask=node("ShaderNodeVertexColor",-590,340);mask.layer_name="Makeup"
  mix=node("ShaderNodeMixRGB",-171,132)
  connect(mask.outputs[0],mix.inputs[0]);connect(tone,mix.inputs[1]);connect(features.outputs[0],mix.inputs[2])
  tone=mix.outputs[0]
 roll=node("ShaderNodeFresnel",-143,-231)
 roll.inputs['IOR'].default_value=1.284
 mix=node("ShaderNodeMixRGB",34,102)
 mix.inputs[2].default_value=pigment("864c58" if key in ('porcelain','skin','face') else "594b72" if key in ('silk','cream','shade') else '412d48')
 connect(roll.outputs[0],mix.inputs[0]);connect(tone,mix.inputs[1]);connect(mix.outputs[0],emit.inputs[0])
 return mat
mats={k:material(k) for k in palette}
bones={}
def bone(name,h,t,p=None):
 bones[name]=(V(h),V(t),p)
bone("root",(0,0,0),(0,75,0))
bone("pelvis",org["pelvis"],org["chest"],"root")
bone("chest",org["chest"],(0,673,0),"pelvis")
bone("neck",(0,673,0),(0,709,0),"chest")
bone("head",(0,709,0),(0,855,0),"neck")
for s,L in [(-1,'L'),(1,'R')]:
 leg,foot="leg"+L,"shoe"+L
 bone("hip"+L,(s*33,461,0),org[leg],"pelvis")
 bone(leg,org[leg],(s*39,63,-5),"hip"+L)
 bone(foot,(s*39,63,-5),(s*39,25,72),leg)
 bone("brachium"+L,(s*55,649,0),(s*164,649,0),"chest")
 bone("sleeve"+L,(s*164,649,0),(s*282,649,0),"brachium"+L)
 bone("palm"+L,(s*282,649,0),(s*314,649,0),"sleeve"+L)
def xyz(group,p):
 x,y,z=p
 s=1 if group[-1]=='R' else -1
 if group.startswith(('palm','finger','thumb')):
  wrist=V((s*282,649,0))
  orig=org["palm"+group[-1]]
  pt=V(p)+V(org[group])-V(orig)
  return wrist+rot(pt,roll=s*pi*.5)
 if group.startswith(('brachium','sleeve')):
  h,t,pr=bones[group]
  u=(h-t).normalized();side=u.cross(V((0,0,1))).normalized()
  return (h+t)*.5+side*x+u*(y*(h-t).length/(107. if group.startswith("brachium") else 111.))+side.cross(u)*z
 if group.startswith("leg"):
  v=sstep(-15.,-195.,y)
  return V(org[group])+V((x+6.*s*v,y,z-5*v))
 return V(org[group])+V(p)
for group,p in org.items():
 if group in bones:continue
 h=xyz(group,(0,0,0))
 d=V((0,-24,0))
 if group.startswith("finger") or group.startswith("thumb"):d=xyz(group,(0,-23,0))-h
 if group.startswith("ear"):d=V((0,60,0))
 if group.startswith("strand"):d=V((0,-136,0))
 if group.startswith("bob"):d=V(((int(group[-1])-1)*58,-97,-66))
 if group in ("overskirt","petticoat"):d=V((0,-115,67 if group=='overskirt' else -67))
 bone(group,h,h+d,parent[group])
arm=bpy.data.armatures.new("Lise | Rest")
rig=bpy.data.objects.new("Lise • rig",arm)
parts[6].objects.link(rig)
bpy.context.view_layer.objects.active=rig
rig.select_set(True)
arm.display_type='STICK'
bpy.ops.object.mode_set(mode='EDIT')
for name,(p,q,k) in bones.items():
 b=arm.edit_bones.new(name);b.head=bl(p);b.tail=bl(q)
 if k:b.parent=arm.edit_bones[k]
bpy.ops.object.mode_set(mode='OBJECT')
rig.show_in_front=False
def paint(obj,group,key,src):
 me=obj.data
 mat=mats[key]
 me.materials.append(mat)
 me.update()
 if key=="face":mask=me.color_attributes.new(name="Makeup",type='FLOAT_COLOR',domain='POINT')
 attr=me.color_attributes.new(name="Paint",type='FLOAT_COLOR',domain='POINT')
 vals=[]
 masks=[]
 base=V(pigment(palette[key])[:3])
 for i,vert in enumerate(me.vertices):
  x,y,z=src.xyz[i]
  n=vert.normal
  v=max(0.,min(1.,.45-.28*n.x-.31*n.y+.55*n.z))
  c=base*(.72+.31*v)
  if key in ('silk','shade','cream'):
   c=V((.3,.256,.446)).lerp(base,.17+.94*v)
   ao,seed=lighting[obj.name][i]
   v=clamp(.51-.19*n.x-.31*n.y+.44*n.z-.72*(ao-.086))
   c=V((.085,.058,.133)).lerp(base,.04+.96*sstep(.04,.83,v))
   c+=V((.19,.17,.21))*max(0.,1.-5.*abs(n.z-.39-.11*n.x+.18*(seed-.5)))*sstep(.56,.09,ao)
  elif key in ('stocking','welt','satin','shirt','linen'):
   c=V((.493,.389,.579)).lerp(base,.26+.79*v)
   if key=="shirt" and abs(x)>.01:c*=1.-.145*exp(-(cos(.28*x)/.23)**2)
   if key=="linen":c*=1.-.28*sstep(-160.,-129.,y)
  elif key=="face":
   u=x/.957;w=(-y-34.1)/.957
   c=V((1.,.791,.714))*(.89+.12*v)
   a=sstep(8.,15.,abs(u))*sstep(56.,50.,abs(u))*sstep(-26.,-17.,w)*sstep(22.,13.,w)
   a=max(a,sstep(8.,14.,w)*sstep(50.,43.,w)*sstep(21.,9.,abs(u)))*sstep(17.,40.,z)
   masks.extend([a,a,a,1.])
  elif key=="porcelain":
   c=V((.926,.543,.487)).lerp(base,.16+.81*v)*(1.-.264*sstep(36.,101.,y))
   c.y*=1.-.142*exp(-(y/21.)**2)
  elif key=="wool":
   # Scalloped piping is inherited from the same ordered loft rows.
   q=(i//216)
   if q==2:c=V((.896,.748,.542))
   else:c=base*(.54+.44*v+.17*cos(12*atan2(x,z)))
  elif key=="gold":
   c=V((.47,.19,.081)).lerp(base,.22+.88*v)
  vals.extend([c[0],c[1],c[2],1.])
 attr.data.foreach_set("color",vals)
 if masks:me.color_attributes["Makeup"].data.foreach_set("color",masks)
 me.color_attributes.active_color=attr
def assign(tag,fs):
 key,mat=tag.split('__')
 sector=1 if key=="head" or key.startswith(("ear","bob","strand")) else 3 if key in ("chest","overskirt","petticoat") or key.startswith("ribbon") else 5 if key.startswith(("leg","shoe")) else 4
 if key=="head" and mat in ("face","peach","skin"):sector=2
 data=Surface();data.xyz=[xyz(key,pt) for pt in fs.xyz];data.faces=fs.faces;data.uv=fs.uv
 obj=mesh_object(tag,data,U,parts[sector])
 obj["GameSpace"]=key;obj["CelMaterial"]=mat
 paint(obj,key,mat,fs)
 weights=obj.vertex_groups.new(name=key)
 if key.startswith("leg") and mat=='porcelain':
  upper=obj.vertex_groups.new(name="hip"+key[-1])
  for i,p in enumerate(fs.xyz):
   t=sstep(-28,28,p[1])
   if t<1:weights.add([i],1.-t,'REPLACE')
   if t>0:upper.add([i],t,'REPLACE')
 else:weights.add(list(range(len(fs.xyz))),1.,'REPLACE')
 armature=obj.modifiers.new("Lise","ARMATURE");armature.object=rig
 obj.parent=rig
 return obj
for k,g in geo.items():assign(k,g)
guide=bpy.data.collections.new("08 | T-Pose • show overlays to compare")
art.children.link(guide)
style_sheet=bpy.data.images.load(str(ROOT / "prints" / "tpose.png"))
style_sheet.name="Colour and cel reference | original T"
style_sheet.pack()
style_sheet.use_fake_user=True
sheet=bpy.data.images.load(str(ROOT / "tools" / "studio" / "volume.png"))
sheet.name="Body + hair silhouette | volume T"
sheet.pack()
# A single sheet with separate origins for the four orthographic axes. This
# keeps all the guide images on exactly the same metric scale and baseline.
for label,ang,center in [('Front',0,347.2),('Left-facing',90,829.),('Back',180,1343.),('Right-facing',-90,1831.)]:
 a=radians(ang)
 ob=bpy.data.objects.new("Reference | "+label,None)
 guide.objects.link(ob)
 ob.empty_display_type='IMAGE'
 ob.data=sheet
 ob.empty_display_size=2119./.7685*U
 ob.empty_image_offset=(-center/2119.,-23.0/742.)
 ob.empty_image_side='FRONT'
 ob.empty_image_depth='BACK'
 ob.color=(1.,1.,1.,.53)
 ob.show_empty_image_perspective=False
 ob.show_empty_image_orthographic=True
 ob.show_empty_image_only_axis_aligned=True
 ob.location=(-.53*sin(a),.53*cos(a),0.)
 ob.rotation_euler=(pi/2,0,a)
 ob.hide_render=True
 ob.hide_select=True
cams=[]
for nam,ang in [('Face',0),('FacingLeft',90),('FacingRight',-90),('Back',180),('ThreeQuarter',54)]:
 c=bpy.data.cameras.new(nam);c.type='ORTHO';c.ortho_scale=1.96
 o=bpy.data.objects.new(nam,c);parts[7].objects.link(o)
 ang=radians(ang)
 o.location=V((4*sin(ang),-4*cos(ang),.932))
 o.rotation_euler=(pi/2,0,ang)
 cams.append(o)
scene.camera=cams[0]
scene.render.engine='CYCLES'
scene.cycles.samples=3
scene.cycles.use_denoising=False
scene.render.resolution_x=1352;scene.render.resolution_y=1560
scene.render.resolution_percentage=100
scene.render.image_settings.file_format='PNG'
scene.render.filepath="//Lise.png"
w=bpy.data.worlds.new("Linen");w.color=(.824,.816,.893);scene.world=w
scene.render.film_transparent=False
bpy.ops.object.select_all(action='DESELECT')
for area in bpy.context.screen.areas:
 if area.type=='VIEW_3D':
  area.spaces.active.shading.type='MATERIAL'
  area.spaces.active.shading.color_type='VERTEX'
  area.spaces.active.shading.use_scene_world=True
  area.spaces.active.overlay.show_overlays=False
  region=area.spaces.active.region_3d
  region.view_distance=3.55
  region.view_location=(0.,0.,.934)
  region.view_rotation=Euler((pi/2,0,0)).to_quaternion()
  region.view_perspective='ORTHO'
# Orthographic cameras are named, with a front view as the default render.
bpy.context.view_layer.update()
bpy.ops.wm.save_as_mainfile(filepath=str(OUT/'Lise.blend'),compress=True)
print("SILVER_RIG",len(bones),len(geo),sum(len(a.xyz) for a in geo.values()),"reference_packed",tex.packed_file is not None)
