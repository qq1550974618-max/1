extends RefCounted
const F=preload("res://scripts/forge.gd")
const X=Vector3.RIGHT
const Y=Vector3.UP
const Z=Vector3.BACK
var b=F.new()
var c
var r=RandomNumberGenerator.new()
var m=[]
var meshes={}
const STONE=0
const IRON=1
const BRASS=2
const LIT=3
const TILE=4
const WOOD=5
const LEAF=6
const FIRE=7
const MOSS=8
const CLOTH=9
const ASH=10
const granite=Color("6e7280")
const stone=Color("646871")
const pale=Color("918977")
const bone=Color("b4a694")
const rust=Color("69453d")
const coal=Color("282a35")
const steel=Color("474856")
const gold=Color("977055")
const rim=Color("c29965")
const dull=Color("554e49")
const amber=Color("ffbe60")
const roof=Color("35424e")

func _init(court):
	c=court
	m=court.mats
	r.seed=712912
	b.cyl.radial_segments=12
	b.leaf.radial_segments=8

func box(pos,size,col=stone,k=0,rot=Basis.IDENTITY):
	b.block(m[k],pos,size,col,rot)
func beam(a,d,w,col=steel,k=1,z=0.):
	if a.distance_squared_to(d)>.0000001:b.beam(m[k],a,d,w,z,col)
func cyl(pos,rad,h,col=granite,k=0,rot=Basis.IDENTITY):
	b.add(b.cyl,m[k],pos,Vector3(rad*2.,h,rad*2.),col,rot)
func spire(pos,rad,h,col=roof,k=4):
	b.add(b.cone,m[k],pos,Vector3(rad*2.,h,rad*2.),col)
func rod(a,d,width,col=steel,k=1):
	var len=a.distance_to(d)
	if len<.00001:return
	var up=(d-a)/len
	var side=up.cross(Z)
	if side.length_squared()<.0001:side=up.cross(X)
	side=side.normalized()
	cyl((a+d)*.5,width,len,col,k,Basis(side,up,side.cross(up)))
func globe(pos,size,col=stone,k=0,rot=Basis.IDENTITY):
	b.add(b.leaf,m[k],pos,size,col,rot)
func curve(a,b1,b2,d,w,col=steel,k=1,n=9):
	var last=a
	for i in range(1,n+1):
		var v=a.bezier_interpolate(b1,b2,d,i/float(n))
		beam(last,v,w,col,k)
		last=v
func spin(key,rows,pos,scaleV,col=granite,k=0,segments=16):
	if not meshes.has(key):
		var profile=[]
		for a in rows:profile.append([a[0],a[1],a[1]])
		meshes[key]=F.lathe(profile,segments)
	b.add(meshes[key],m[k],pos,scaleV,col)
func hoop(pos,rad,w,col=gold,k=2,yfac=1.,steps=28):
	var p=pos+X*rad
	for i in range(1,steps+1):
		var an=TAU*i/float(steps)
		var v=pos+Vector3(cos(an),sin(an)*yfac,.0)*rad
		beam(p,v,w,col,k)
		p=v
func like(x):return r.randf_range(1.-x,1.+x)
func repeat_scale(col,s):
	var x=like(s)
	return Color(col.r*x,col.g*x,col.b*x)
func finish():
	b.flush(c)
	meshes.clear()
	c=null
func detail(x,y,z):return Vector3(x,y,z)

# Fixed stone arch segments, raised mouldings and individually keyed blocks.
func arch_pt(o,a,radius,rise):
	return o+Vector3(cos(a)*radius,sin(a)*rise,.0)
func arch(o,rad,rise,w,depth,pig=granite,quality=1):
	var n=16 if quality==0 else 32
	var bands=[[.0,1.,.0,1.,pig]]
	if quality>=1:
		bands.append_array([[-.13,.156,.0,1.21,pale],[.13,.102,.0,1.063,stone],[.91,.231,.0,1.14,pale]])
	if quality>=2:
		bands.append_array([[-.183,.052,.0,1.283,gold],[.82,.073,.0,1.11,coal],[.354,.029,.0,1.04,gold],[1.078,.069,.0,1.187,dull]])
	for band in bands:
		for i in n:
			var u=float(i)/n
			var u2=float(i+1)/n
			var mid=(band[0]+.5*band[1])*w
			var a=arch_pt(o,u*PI,rad+mid,rise+mid)
			var d=arch_pt(o,u2*PI,rad+mid,rise+mid)
			var delta=(d-a).normalized()
			var thick=w*band[1]
			var len=a.distance_to(d)+maxf(.008,thick*.138)
			var rot=Basis(delta.cross(Z),delta,Z)
			box(.5*(a+d),Vector3(thick,len,depth*band[3]),repeat_scale(band[4],.064),STONE,rot)
			if quality>0 and band[1]==1. and i%2==0:
				var p=arch_pt(o,u*PI,rad,rise)+Z*depth*.514
				beam(p,arch_pt(o,u*PI,rad+w,rise+w)+Z*depth*.515,.016,coal,IRON)
				if quality>1:
					var pin=arch_pt(o,u*PI,rad+w*.55,rise+w*.55)+Z*depth*.523
					globe(pin,Vector3(.075,.075,.041),rim,BRASS)
	if quality>0:
		var key=o+Y*(rise+w*.47)
		box(key,Vector3(w*.586,w*1.675,depth*1.337),stone)
		box(key+Y*.636*w,Vector3(w*.741,w*.202,depth*1.419),pale)
		box(key+Z*depth*.675,Vector3(w*.267,w*.267,.045),gold,BRASS,Basis(Z,PI*.25))

func pillar(pos,height,scale=1.,rich=true):
	var d=scale
	var up=pos+Y*height
	var rr=d*.482
	box(pos+Y*(.33*d),Vector3(1.44,.792,1.49)*d,granite)
	for s in [[.076,1.691,.278],[.22,1.618,.114],[.626,1.51,.126],[.788,1.61,.149],[.9,1.278,.116]]:
		box(pos+Y*(s[0]*d),Vector3(s[1],s[2],s[1])*d,stone)
	spin("foot",[[.0,.617],[.062,.646],[.13,.598],[.14,.55],[.22,.564],[.29,.493]],pos+Y*.922*d,Vector3.ONE*d,pale)
	var center=pos+Y*(.5*(height+.33*d))
	var sh=height-1.883*d
	cyl(center,rr,sh,repeat_scale(stone,.09))
	for j in (12 if rich else 6):
		var t=j*TAU/(12. if rich else 6.)
		var offset=Vector3(cos(t),.0,sin(t))*rr*.95
		cyl(center+offset,.099*d,sh,granite)
		if rich:
			var cq=up+offset-Y*.625*d
			var leaf=offset.normalized()
			rod(cq,cq+Y*.441*d+leaf*.204*d,.063*d,pale,0)
			globe(cq+Y*.436*d+leaf*.221*d,Vector3(.206,.188,.211)*d,pale)
	for s in [[.0,.66,.2],[.112,.686,.071],[.243,.637,.126],[.673,.59,.119],[.785,.567,.048],[.982,.568,.032]]:
		cyl(up-Y*s[0]*d,s[1]*d,s[2]*d,pale if s[2]>.067 else gold)
	box(up+Y*.107*d,Vector3(1.591,.223,1.591)*d,granite)
	box(up+Y*.214*d,Vector3(1.731,.096,1.731)*d,bone)
	if rich:
		for s in [-1.,1.]:
			box(pos+Vector3(.583*s,.357,.752)*d,Vector3(.054,.312,.08)*d,dull)
			cyl(pos+Vector3(.53*s,height*.5,.22)*1.,.074*d,sh,granite)
		var wh=up+Z*.609*d-Y*.397*d
		box(wh,Vector3(.211,.211,.132)*d,gold,BRASS,Basis(Z,PI*.25))
		cyl(center+Y*(sh*.29),.571*d,.059*d,dull)
		cyl(center-Y*(sh*.332),.571*d,.083*d,granite)
func parapet(x0,x1,y,z,s=1.,detailed=true):
	var count=maxi(1,roundi((x1-x0)/(.456*s)))
	var step=(x1-x0)/count
	var cen=Vector3((x0+x1)*.5,y,z)
	for q in [[.12,.071],[.268,.031],[.989,.029],[1.172,.066]]:
		box(cen+Y*q[0]*s,Vector3(x1-x0,q[1]*s,.117*s),steel,1)
	for i in count+1:
		var p=Vector3(x0+step*i,y,z)
		var thick=i%6==0 or i==count
		if thick:
			box(p+Y*.675*s,Vector3(.115,1.35,.123)*s,coal,1)
			box(p+Y*1.193*s,Vector3(.189,.186,.18)*s,steel,1)
			box(p+Y*.202*s,Vector3(.19,.158,.18)*s,dull,1)
			globe(p+Y*1.349*s,Vector3(.149,.147,.152)*s,gold,2)
			spire(p+Y*1.528*s,.077*s,.292*s,steel,1)
		else:
			box(p+Y*.683*s,Vector3(.034,1.268,.031)*s,coal,1)
			box(p+Y*1.332*s,Vector3(.091,.091,.038)*s,steel,1,Basis(Z,.785))
		if detailed and i<count:
			var o=p+X*step*.5
			for sig in [-1.,1.]:
				var edge=o+X*(sig*step*.44)
				beam(edge+Y*.601*s,o+Y*.972*s,.022*s,steel)
				beam(edge+Y*.601*s,o+Y*.284*s,.022*s,steel)
			globe(o+Y*.612*s,Vector3(.069,.126,.039)*s,dull,2)
func chain(a,d,w=.023,sag=.57):
	var prev=a
	var len=d.distance_to(a)
	var count=clampi(ceili(len/(w*5.8)),2,73)
	for i in range(1,count+1):
		var t=float(i)/count
		var q=a.lerp(d,t)-Y*(4.*sag*t*(1.-t))
		beam(prev,q,w*1.146,coal,1)
		globe((q+prev)*.5,Vector3(w*(1.753 if i%2 else 2.334),w*2.14,w*2.11),steel,1)
		prev=q
func lantern(o,d=1.,pole=false,large=false,ignite=true):
	if pole:
		cyl(o-Y*1.676*d,.068*d,2.519*d,steel,1)
		spin("pole",[[0.,.176],[.16,.184],[.21,.112],[.624,.128],[.72,.112],[.767,.08]],o-Y*2.714*d,Vector3.ONE*d,steel,1)
		for j in [-1.,1.]:
			curve(o-Y*1.175*d,o+Vector3(.24*j,-.62,.0)*d,o+Vector3(.53*j,-.806,0.)*d,o-Y*.384*d,.042*d,steel,1)
	var bronze=Color("6c4a32")
	for a in [[-.436,.252,.087],[-.343,.212,.051],[.322,.334,.048],[.389,.349,.036],[.592,.169,.082],[.67,.099,.112]]:
		cyl(o+Y*a[0]*d,a[1]*d,a[2]*d,bronze,2)
	spin("lamp_hood",[[-.344,.183],[-.432,.229],[-.47,.157],[-.575,.073],[-.666,.024]],o,Vector3.ONE*d,steel,1,8)
	spin("lamp_top",[[.32,.326],[.44,.306],[.477,.213],[.541,.161],[.68,.04]],o,Vector3.ONE*d,steel,1,8)
	spin("lamp_glass",[[-.338,.161],[.31,.252]],o,Vector3.ONE*d,amber,7,8)
	for j in 6:
		var v=Vector3(cos(j*PI/3.),.0,sin(j*PI/3.))
		rod(o+(v*.173-Y*.345)*d,o+(v*.277+Y*.357)*d,.021*d,coal,1)
		if large:rod(o+(v*.284+Y*.363)*d,o+(v*.077+Y*.637)*d,.015*d,gold,2)
	hoop(o+Y*.746*d,.116*d,.033*d,steel,1,1.18,13)
	if ignite:c.flame(o+Z*.338*d,d,large)
func archwing(left,right,y,z,h,top,d,rich=true):
	var l=Vector3(left,y+h,z)
	var rr=(right-left)*.5
	var rad=rr-d*.534
	arch(l+X*rr,rad,top,.716*d,.906*d,granite,2 if rich else 1)
	for sign_ in [-1.,1.]:
		var q=l+X*rr*(1.+sign_)
		for i in 3:
			var u=(i+1)*.108
			var gap=top*(1.-sqrt(1.-pow(1.-u,2.)))
			if gap<.321:continue
			box(q+Vector3(rr*u*-sign_,top-gap*.39,.0),Vector3(rr*.116,gap*.933,.818*d),stone)
	box(l+Vector3(rr,top+.941*d,0.),Vector3(rr*2.,.562*d,1.062*d),stone)
	for a in [.628,1.21]:
		box(l+Vector3(rr,top+a*d,0.),Vector3(rr*2.,.101*d,1.217*d),pale)
