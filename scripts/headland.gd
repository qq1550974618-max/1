extends "res://scripts/grove.gd"
# The four sections sit on opposing banks of a single mountain lake.
const CLIFF=11
const HILLS=12
const GRASS=13
const REED=14
const WOOD_BOARD=15
const green=Color("52704e")
const slate=Color("4d5155")
const bronze_iron=Color("755243")
func build_mesh(pigment,location=Vector3.ZERO):
	if pts.size()>0:F.put(c,surface(),m[pigment],location)
# Eroded stone, irregular polygonal ledges with chips near each seam. Vertex
# colors vary across each face and UVs carry the distance to wet edges.
func quarry(index):
	var key="stone_"+str(index)
	if meshes.has(key):return meshes[key]
	var pts0=[]
	var count=23
	var q=r.randf_range(-1.,1.)
	for j in count:
		var a=TAU*j/count+.015*q
		var slope=1.04/maxf(.267,pow(pow(absf(sin(a)),3.93)+pow(absf(cos(a)),3.93),.254))
		var v=Vector3(sin(a),.0,cos(a))*.5*slope
		pts0.append(v*like(.134))
	var profile=[[-.551,.731],[-.457,.975],[-.196,.996],[-.084,1.013],[.144,1.01],[.179,.983],[.242,.992],[.392,1.006],[.453,.936],[.483,.891],[.514,.717],[.527,.491],[.509,.219],[.526,.003]]
	var rings=[]
	for k in profile.size():
		var band=[]
		var row=profile[k]
		var shift=Vector3(row[0]*q*.152,.0,-q*.041)
		for j in count:
			var v=pts0[j]*row[1]*like(.031)
			v.y=row[0]+r.randf_range(-.023,.023)+.005*sin(j*4.24)
			band.append(v+shift)
		rings.append(band)
	for k in range(1,rings.size()):
		for j in count:
			var a=rings[k-1][j]
			var d=rings[k-1][(j+1)%count]
			var p=rings[k][j]
			var e=rings[k][(j+1)%count]
			var tone=clampf((.871+.227*profile[k][0]+.139*rand_smooth(j,q))*(.69 if k==5 else 1.),.22,1.29)
			var col=Color(tone,tone,tone)
			var n=(d-a).cross(p-a).normalized()
			var t=(a+d+p+e)*.25
			for v in [a,d,e,p]:
				var face=n.lerp(Vector3(v.x,maxf(0.,v.y-.311)*1.29,v.z).normalized(),.297).normalized()
				vert(v,face,Vector2(v.x+v.z,v.y+.5),col)
			var off=pts.size()-4
			tri(off,off+2,off+1);tri(off,off+3,off+2)
	meshes[key]=surface()
	return meshes[key]
func rand_smooth(x,s):return .78*sin(x*1.66+s)+.37*sin(x*6.61+s)
func rock(v,sz,col=slate,tilt=.0,angle=.0):
	var rot=Basis(Z,tilt)*Basis(Y,angle)
	b.add(quarry(r.randi_range(0,5)),m[CLIFF],v,sz,repeat_scale(col,.227),rot)
func cliff(x,y,z,w,d,lean=.0):
	var pos=Vector3(x,y,z)
	var col=[Color("625955"),Color("666766"),Color("565665")][r.randi_range(0,2)]
	var n=maxi(3,ceili(w*.718))
	for j in n:
		var a=(j+.5)/n-.5
		var offset=w*a
		var h=(y+2.16)*like(.11)
		var dz=-absf(a*a*1.98)*d
		var width=w/n*like(.155)*1.4
		var local=Vector3(x+offset, h*.5-2.16,z+dz)
		rock(local,Vector3(width,h,d*.618)*1.036,col,lean,r.randf_range(-.27,.26))
		for i in 6:
			var p=local+Vector3(r.randf_range(-.16,.16)*width,(.456-.158*i)*h,r.randf_range(.084,.314)*d)
			var thick=h*r.randf_range(.135,.369)
			var brim=width*like(.387)
			rock(p,Vector3(brim,thick,d*.274),col,r.randf_range(-.106,.071)+lean,r.randf_range(-.211,.216))
			if i==0 or r.randf()>.646:
				var at=p+Y*.441*thick+Z*.103*d
				spray(at,Vector3(brim*.845,.733,.926)*like(.228),Color("606d35"),8)
				if r.randf()>.56:ivy(at,like(.56)*2.44,.682)
		for i in 2:
			var v=Vector3(x+offset+.519*i,h-2.434,z+dz)
			spray(v,Vector3(width,.843,1.)*like(.29),green)
func rocks_on_shore(x0,x1,y,z,size,how_many):
	for i in how_many:
		var pos=Vector3(r.randf_range(x0,x1),y,r.randf_range(-.447,.651)+z)
		var h=like(.68)*size
		rock(pos,Vector3(h*1.57,h,h*1.09),slate,r.randf_range(-.338,.377),i*1.617)
		if r.randf()>.643:spray(pos+Y*h*.424,Vector3(.782,.432,.82)*size,green,8)

func cascade(o,width,height,bulge=1.,angle=.0):
	var cols=28
	var n=32
	for j in cols+1:
		var t=j/float(cols)
		var scale_d=like(.061)
		for i in n+1:
			var u=i/float(n)
			var d=(.804+u*.301)*width*(t-.5)+.037*sin(9.*u+t*26.)+.037*u*cos(8.06*t+u)
			var p=Vector3(d,-height*u*u+.104*scale_d*sin(t*16.17)-.129*t,bulge*u*scale_d+.172*u*sin(t*27.)+.046*sin(t*16.371+u*3.))
			var normal=Vector3(.219*sin(t*27.636),1.-smoothstep(.0,.21,u),.412+u).normalized()
			var k=pts.size()
			vert(p,normal,Vector2(t,u),Color.WHITE)
			if i and j:
				tri(k-1,k-n-2,k-n-1);tri(k-1,k-n-1,k)
	var water=c.receiver(preload("res://shaders/waterfall.gdshader"),{"height_m":height,"span":width,"slope":o.x*5.71})
	water.render_priority=c.strata(o.z)
	var node=F.put(c,surface(),water,o)
	node.rotation.y=angle
	var landing=o+Vector3(.0,-height,bulge).rotated(Y,angle)
	for j in 2:
		c.flare(landing+Vector3(.0,.61+.73*j,.629+j*.174),Vector2(width*(2.748+j*.681)+2.47,4.147+.18*height+j*1.62),2,Vector3(.447,.626,.711),.244-.061*j)
	c.shoals.append([landing,width,o])

func fern_set(index,fluffy):
	var key=("plumes" if fluffy else "tufts")+str(index)
	if meshes.has(key):return meshes[key]
	for j in (18 if fluffy else 36):
		var stem=Vector3(r.randf_range(-.381,.374),.0,r.randf_range(-.319,.31))
		var angle=j*2.414
		var a=Vector3(sin(angle),0.,cos(angle))
		var side=Vector3(cos(angle),0.,-sin(angle))
		var h=like(.339)*(.887 if fluffy else .808)
		var cap=r.randf_range(.178,.688)
		var w=r.randf_range(.019,.055)*(.49 if fluffy else 1.)
		for i in 5:
			var t=i*.25
			var center=stem+Y*((1.-t*.172)*t)*h+a*(cap*t*t)+side*.041*sin(t*PI)*cos(angle*3.)
			var tip=side*w*(.59+.456*sin(t*PI))*(1.-pow(t,2.12))
			var shade=.518+.423*t
			for pt in [center-tip,center+tip]:
				vert(pt,(a+Y*cap*t).normalized(),Vector2(.5,t),Color(shade,shade,shade))
			if i>0:
				var k=pts.size()
				tri(k-4,k-3,k-2);tri(k-2,k-3,k-1)
		if fluffy:
			var pos=stem+a*cap+Y*.828*h
			var axis=Vector3(.287+a.x*.451,.86,a.z*.536).normalized()
			for i in 14:
				var u=i/14.
				var v=pos+axis*.221*u+a*.052*u*u
				var ss=sin(PI*u)*.61+.324
				var dir=Vector3(sin(i*2.399),.47,cos(i*2.399))
				var e=v+axis*like(.21)*.101+dir*.053*ss
				var k=pts.size()
				var feather=Vector3(dir.z,.12,-dir.x)*.023*ss
				var dye=Color(.795,.772,.745).lightened(u*.22)
				var back=dir.normalized()
				var heart=v.lerp(e,.52)+Y*.015
				vert(v,back,Vector2(.94,.57),dye.darkened(.18))
				vert(heart+feather,back,Vector2(.96,.724+.13*u),dye)
				vert(e,back,Vector2(.98,.95),dye.lightened(.041))
				vert(heart-feather,back,Vector2(.99,.724+.13*u),dye.darkened(.054))
				tri(k,k+1,k+2);tri(k+2,k+3,k)
	meshes[key]=surface()
	return meshes[key]

func verge(a,d,y,z,count,h,plume=false):
	for i in ceili(count*(.679 if plume else 1.)):
		var v=Vector3(r.randf_range(a,d),y+r.randf_range(-.063,.051),z+r.randf_range(-.249,.386))
		var tall=h*like(.366)*(.813 if plume else 1.)*(.88+.193*sin(v.x*3.37+.46*z))
		# Keep the irregular silhouettes below the walking face all the way
		# through the courtyard. The front stone edge follows the slope.
		if z>.5 and z<2.:
			var edge=minf(c.floor_y(v.x-.135),c.floor_y(v.x+.135))
			v.z=clampf(v.z,1.051,1.164)
			tall*=.46
			v.y=minf(v.y,edge-.148-tall*1.18)
		elif z>6.:
			v.y-=.69 if v.x>38.2 else .26
			tall*=.76 if v.x>38.2 else .888
		elif z> -2.2 and z<-.5:
			v.z=minf(v.z,-2.37-.36*tall if v.x>38.2 else -1.94-.19*tall)
			if v.x>38.2:
				v.y-=.121
				tall*=.872
		var col=Color("998560") if plume else Color("646338")
		if i%4==0:col=Color("72452c") if plume else Color("3f6049")
		b.add(fern_set(r.randi_range(0,2),plume),m[REED if plume else GRASS],v,Vector3(.79*tall+.144,tall,tall),repeat_scale(col,.139),Basis(Y,r.randf_range(-3.,3.)))

func range_forest():

	# A series of faulted terraces with a gap over the far lake.
	for rockface in [[-32.,19.,-29.,22.,6.],[-18.56,12.49,-23.72,9.618,7.6],[-8.212,9.41,-32.8,9.729,7.139],[5.915,12.56,-27.712,11.784,7.814],[12.581,9.649,-32.791,7.132,4.137],[24.362,15.381,-23.823,12.697,7.01],[32.76,21.43,-21.447,8.024,5.63],[39.22,8.16,-29.941,7.314,5.565],[72.41,10.711,-27.441,9.942,7.135],[77.32,20.11,-36.891,12.731,7.62]]:
		cliff(rockface[0],rockface[1],rockface[2],rockface[3],rockface[4],r.randf_range(-.185,.183))
	for q in [[-14.076,8.76,-20.04,1.695],[-12.86,9.04,-19.92,.757],[-5.111,8.97,-29.1,3.83],[-2.773,8.991,-29.18,.59],[2.864,10.51,-24.43,1.477],[6.245,10.87,-23.794,2.141],[21.47,12.33,-20.882,4.068],[23.65,12.451,-20.94,.538],[66.162,11.24,-21.91,1.93]]:
		cascade(Vector3(q[0],q[1],q[2]),q[3],q[1]+1.713,1.94)
func still_water():
	cliff(-16.717,7.127,-7.176,5.653,4.181)
	cliff(4.434,4.947,-15.3,6.913,4.132)
	cascade(Vector3(2.161,4.241,-12.921),2.268,6.018,1.171)
	rocks_on_shore(-23.,-12.232,-.188,-3.45,1.417,19)
	rocks_on_shore(-10.141,-6.551,-.264,-3.47,.937,17)
	rocks_on_shore(-1.128,5.193,-.389,-5.12,1.327,18)
	rocks_on_shore(-16.,-6.977,-1.014,-14.38,1.219,19)
	for pos in [[-17.443,-.469,-2.62,8.937,5.614,1.026,2.418,0,3],[-11.728,-1.039,-8.83,7.442,4.84,.631,2.246,2,2],[-13.012,-1.24,-16.425,9.43,5.778,.634,2.5,1,1],[3.181,-.714,-5.82,8.47,5.692,.934,-1.181,0,3],[6.617,3.261,-15.419,6.14,4.512,.471,-1.624,1,1]]:
		plant(Vector3(pos[0],pos[1],pos[2]),pos[3],pos[4],pos[5],pos[6],pos[7],pos[8],is_equal_approx(pos[0],-11.728))
	for p in [[-16.,-12.176,.67],[-9.497,-7.906,.537],[-8.32,-6.741,.967],[-1.706,2.112,.643],[1.337,5.88,1.174]]:
		verge(p[0],p[1],-.181,-1.399,27,p[2],true)
		verge(p[0]-.414,p[1]+.36,-.081,-1.638,38,.457)
	verge(-16.71,-2.78,-1.12,-9.433,93,1.088)
	for q in [[-12.23,1.386],[-9.,.97],[-6.731,1.12],[.539,1.738],[6.66,1.292]]:
		bush(Vector3(q[0],-.004,-2.387),q[1],.731)
		creeper(Vector3(q[0],-.063,1.217),.66,.641)
	frame(-14.6,4.723,7.958)
	frame(-.16,4.326,7.379)
	frame(-13.29,4.8,8.613,false)
	frame(-3.821,4.261,7.526,false)
	frame(6.729,-4.632,8.711,false)
	for x in [-10.681,-2.633,4.79,11.482,18.481,27.673,34.922,42.493,46.474,54.841,62.32]:
		verge(x-1.616,x+2.071,-.624,8.9,18,1.41,true)
func footing():
	for s in c.SPANS:
		var a=s[0]
		var d=s[1]
		var dx=d-a
		var rot=atan2(s[3]-s[2],dx)
		var n=ceili(dx/1.446)
		var span=dx/n
		for j in n:
			var x=a+(j+.5)*span
			var y=lerpf(s[2],s[3],(j+.5)/float(n))
			var p=Vector3(x,y,-.178)
			if a>=7.17 and a<20.8:
				box(p-Y*.216,Vector3(span,.391,2.348),Color("554036"),15)
				continue
			box(p-Y*.121,Vector3(span+.022,.187,2.249),slate,CLIFF,Basis(Z,rot))
			rock(p-Y*.214,Vector3(span*1.133,.337,2.207),Color("697179"),rot)
			var height=like(.309)*2.413
			rock(p-Y*(.311+height*.5),Vector3(span*1.077,height,2.113),slate,rot+r.randf_range(-.13,.1))
			for i in 2:
				var u=p+Vector3(r.randf_range(-.46,.487),-.531-i*.626,1.113)
				rock(u,Vector3(span*like(.36),like(.22)*.712,like(.23)*.706),slate,rot+r.randf_range(-.213,.287),.215*j)
			if j%4==1:verge(x-.7,x+.88,y-.064,1.103,11,.246)


func fall_bank():
	r.seed=717023
	for entry in c.shoals:
		var v=entry[2]
		var width=entry[1]
		var start=v+Vector3(.0,-.32,-1.429)
		var hue=Color("585151")
		rock(start-Y*(.298*v.y),Vector3(1.343*width+.514,v.y*.661,2.322),hue,.0)
		rock(start-Y*(.774*v.y),Vector3(1.284*width+.844,v.y*.716,2.533),hue,.0)
		rock(start+Y*.38-Z*1.8,Vector3(width*1.416,1.561,3.154),slate)
		for dir in [-1.,1.]:
			var k=dir*.451*width
			var q=v+Vector3(k,.192,-.218)
			var h=r.randf_range(.569,1.788)
			rock(q,Vector3(width*.317+.731,h,1.719),hue,.182*dir)
			rock(q-Y*1.481+X*.377*dir,Vector3(1.329,3.541,1.894),hue,.0)
			spray(q+Y*.477*h,Vector3(1.267,.751,1.098),green)
			ivy(q+Vector3(dir*.254,.587,.741),h*1.496,.447)
			var foot=entry[0]
			rocks_on_shore(foot.x+k-.544,foot.x+k+.491,-1.418,foot.z+.178,1.241,6)
		for i in 6:
			var h=like(.869)*.271
			rock(v+Vector3(r.randf_range(-.389,.389)*width,-.062,.153),Vector3(width*.14,h,.457),slate,r.randf_range(-.213,.226))
		for j in 12:
			var p=v+Vector3(r.randf_range(-.451,.451)*width,.43,-2.416)
			spray(p,Vector3(1.87,.942,1.472)*like(.219),green)

# An old pennon, vertically pinned. The shader adds wind under the fixed hem.
func pennon(o,w,h,hue,loss=1.):
	var before=PackedVector3Array()
	var a=PackedVector3Array()
	var tv=PackedVector2Array()
	var n=PackedVector3Array()
	var idx=PackedInt32Array()
	var colors=PackedColorArray()
	var steps=42
	var rows=18
	for i in steps+1:
		var t=i/float(steps)
		var drape=h*(1.-.147*absf(2.*t-1.))-.0031*loss*r.randf_range(.19,4.)*h
		if i%11==1:drape-=r.randf_range(.018,.061)*loss*h
		if w<.35:drape=h*(.826+.125*absf(t*2.-1.)+.024*cos(t*TAU))
		for j in rows+1:
			var q=j/float(rows)
			var f=sin(27.3*t+q*3.77)
			var offset=Vector3((t-.5)*w+q*q*w*.358,-drape*q+.04*f,.093*f+.184*q*sin(q*5.135))
			if o.x>36.0 and w>.35:
				before.append(offset)
				# Cloth collects at the pole and trails in the prevailing wind.
				var gather=sin(t*PI)*q
				offset.x+=w*q*(.064*sin(6.3*q+o.x)-.126*gather)
				offset.y+=h*q*q*(.081*sin(t*5.86+o.x)+.057*gather)
				offset.z+=.155*gather*cos(6.4*q+t*2.93)
			if w<.35:
				var bend=sin(6.3*q+o.x)
				offset=Vector3((t-.5)*w*(.745-.143*q)+q*q*.149+.101*q*bend,-drape*q+.018*bend*q*sin(t*3.14),.023*sin(t*6.8+q*4.7)+.103*q*cos(q*5.84))
			a.append(offset)
			tv.append(Vector2(t,q))
			n.append(Vector3(-cos(27.3*t+q*3.77)*.52,.0,1.).normalized())
			colors.append(Color(hue,.43 if w<.35 else 1.))
			if i>0 and j>0:
				var k=a.size()-1
				var b1=k-rows-1
				idx.append_array(PackedInt32Array([k,b1,k-1,b1-1,k-1,b1]))
	var arr=[]
	arr.resize(Mesh.ARRAY_MAX)
	arr[Mesh.ARRAY_VERTEX]=a
	arr[Mesh.ARRAY_TEX_UV]=tv
	arr[Mesh.ARRAY_NORMAL]=n
	arr[Mesh.ARRAY_INDEX]=idx
	arr[Mesh.ARRAY_COLOR]=colors
	var mesh=ArrayMesh.new()
	mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,arr)
	var bar=.054 if w<.35 else .167
	rod(o-X*(bar+w*.5),o+X*(w*.5+bar),.023 if w<.35 else .041,dull,2)
	for side in [-1.,1.]:
		var p=o+X*side*(bar+w*.5)
		globe(p,Vector3(.097,.126,.092)*(.532 if w<.35 else 1.),gold,2)
	var flag=F.put(c,mesh,m[CLOTH],o)
	if not before.is_empty():
		var early_mesh=ArrayMesh.new()
		arr[Mesh.ARRAY_VERTEX]=before
		early_mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,arr)
		c.flag_shapes.append([flag,mesh,early_mesh])

func bell(o,sz):
	# The lip, clapper, aged brass crown and short red cord form one wind chime.
	spin("cup",[[-.381,.24],[-.356,.241],[-.319,.196],[-.194,.153],[-.09,.143],[.012,.104],[.071,.042]],o,Vector3.ONE*sz,bronze_iron,2)
	hoop(o+Y*.099*sz,.068*sz,.016*sz,gold,2)
	rod(o,o-Y*.738*sz,.012*sz,gold,2)
	globe(o-Y*.407*sz,Vector3(.081,.136,.081)*sz,rim,2)
	for i in 3:rod(o-Y*.736*sz,o+Vector3((i-1)*.042,-.952,.02*i)*sz,.016*sz,Color("842631"),15)
func cord(a,d,w,sag,n=29):
	var prev=a
	var braided=w>.033
	for j in n:
		var k=float(j+1)/n
		var p=a.lerp(d,k)-Y*4.*sag*k*(1.-k)
		rod(prev,p,w,Color("725642") if braided else Color("635040"),15)
		if braided:
			var tangent=(p-prev).normalized()
			var up=Z.cross(tangent)
			for e in 2:
				var v=p.lerp(prev,(e+.34)*.5)+Z*w*.78
				rod(v-w*(.247*tangent+.683*up),v+w*(.247*tangent+.683*up),.0074,Color("9b805d"),15)
		prev=p
func charms(a,d,n,sag):
	cord(a,d,.022,sag)
	for i in n:
		var k=(.07+float(i)/n)*.964
		var p=a.lerp(d,k)-Y*4.*sag*k*(1.-k)
		var end=p-Y*like(.474)*.531
		rod(p,end,.011,dull)
		if i%3==1:
			pennon(end,.16,.946*like(.281),Color("9c292a"))
		else:bell(end-Y*.107,.637*like(.424))
func garden():
	r.seed=9966
	for params in [[-13.491,-1.748,1.12],[-8.26,-1.914,.686],[-6.89,-1.731,1.214],[.37,-2.041,1.082],[2.318,-1.914,.919],[6.736,-1.666,1.082]]:
		var pos=Vector3(params[0],-.19,params[1])
		var width=params[2]
		rock(pos,Vector3(1.577,.754,1.121)*width,slate,.14)
		var level=.155
		var tilt=0.
		for i in (3 if width<1. else 5):
			var h=.279*like(.249)
			var d=(.862-.104*i)*like(.092)
			var v=pos+Vector3(.017*i*tilt,.21+(level+h*.49)*width,.0)
			rock(v,Vector3(d,h+.031,d*.718)*width,Color("76726a"),tilt,i*1.401)
			level+=h*.847
			tilt=r.randf_range(-.12,.12)
		if width>1.:
			var p=pos+Y*(.199+level*width)
			c.flame(p+Y*.187,.324)
			globe(p+Y*.149,Vector3(.094,.247,.094),Color("ff903b"),7)
			c.flare(p+Y*.179,Vector2(.439,.583),4,Vector3(1.506,.498,.143),.894,p.x)
	charms(Vector3(-12.739,6.889,-6.185),Vector3(-7.31,6.641,-5.793),6,1.278)
	charms(Vector3(.537,6.597,-4.72),Vector3(6.982,6.58,-4.751),7,1.42)


func rail_post(p,height,size):
	var color=Color("594135")
	var angle=r.randf_range(-.052,.038)
	var v=p+Y*height
	box(p+Y*(height*.5),Vector3(.231,height+.091,.24)*size,color,WOOD_BOARD,Basis(Z,angle))
	for y in [.16,.818]:
		var o=p+Y*height*y
		box(o,Vector3(.256*size,.131,.269*size),coal,1)
		pin_iron(o+Z*.139*size)
	for j in 4:
		var u=.028*j
		cyl(v-Y*(.124+u),.17*size,.024,Color("947345"),WOOD_BOARD)
	var top=v+Y*.004
	# Weathered endgrain, wrap-around ferrule and a proper turn of rope.
	box(top+Y*.045,Vector3(.283,.079,.281)*size,Color("594238"),15)
	box(top+Y*.017,Vector3(.298,.028,.288)*size,dull,1)
	box(top+Y*.092,Vector3(.217,.03,.222)*size,Color("84644a"),15)
	for j in 4:
		var tie=top-Y*(.204+.033*j)
		cyl(tie,.154*size,.029*size,Color("8f7054") if j%2==0 else Color("70553c"),15,Basis(Z,.06*j-.087))
	for dx in [-.06,.06]:
		rod(top+Vector3(dx,-.31,.124),top+Vector3(dx+.006,-height+.21,.124),.0091,Color("413632"),15)
	rod(top+Vector3(-.111,-.31,.124),top+Vector3(-.111,-height+.132,.124),.0104,Color("876340"),15)
	return top-Y*.061
func pin_iron(v):
	globe(v,Vector3(.037,.041,.032),Color("957858"),2)
func paper(o,tall):
	# Shielded trail torch, carried in a split-wood basket on the old ropeway.
	var v=o+Y*tall
	rod(o,v,.043,Color("472e24"),WOOD_BOARD)
	var s=.74
	spin("basket",[[.0,.084],[.167,.216],[.348,.258]],v,Vector3.ONE*s,Color("41281e"),1,7)
	for i in 8:
		var d=Vector3(sin(TAU*i/8.),.0,cos(TAU*i/8.))
		beam(v+d*.061*s,v+d*.297*s+Y*.41*s,.039,bronze_iron,2)
	globe(v+Y*.336,Vector3(.201,.27,.171),Color("ffc458"),7)
	c.flame(v+Y*.467+Z*.277,.563)
	c.flare(v+Y*.534+Z*.147,Vector2(.916,1.216),4,Vector3(1.741,.71,.289),1.541,v.x)
func ropeway():
	r.seed=138148
	for h in [[6.996,12.745],[14.386,20.931]]:
		var a=h[0]
		var d=h[1]
		var span=d-a
		var mid=(a+d)*.5
		var n=roundi(span/.318)
		for j in n:
			var pos=Vector3(lerpf(a,d,(j+.5)/n),.519,-.141)
			box(pos,Vector3(span/n-.009,.194,2.486+like(.05)*.094),repeat_scale(Color("664130"),.227),15,Basis(Y,r.randf_range(-.023,.028)))
			# Exposed ends project past the continuous backing. Recessed
			# seams line up with the wet planks and the nails above them.
			var tip=Vector3(pos.x,pos.y-.071,1.092)
			var width=span/n-.014
			var tone=Color("584034").lightened(.046*(.5+.5*sin(j*4.175)))
			box(tip,Vector3(width,.306,.118),tone,15)
			box(tip+Y*.136+Z*.043,Vector3(width-.007,.035,.041),Color("7d644c"),15)
			box(tip-Y*.146+Z*.048,Vector3(width,.056,.058),Color("372c2a"),15)
			rod(tip+Vector3(-width*.31,.103,.062),tip+Vector3(-width*.27,.058+.063*sin(j),.062),.0085,Color("2e2726"),15)
			for pin in [-1.,1.]:
				cyl(tip+Z*.065+X*pin*.094,.014,.012,Color("654f36"),1,Basis(X,PI*.5))
			for z in [-1.162,.938]:
				cyl(pos+Vector3(.0,.101,z),.025,.022,steel,1)
		for z in [-1.034,.986]:
			box(Vector3(mid,.218,z),Vector3(span+.02,.271,.243),Color("533c31"),15)
			box(Vector3(mid,.098,z),Vector3(span+.014,.048,.259),Color("735640"),15)
		var last=Vector3.ZERO
		for j in 4:
			var t=float(j)/3.
			var x=lerpf(a+.177,d-.181,t)
			var back=Vector3(x,.614,-1.354)
			var letter=rail_post(back,like(.083)*1.031,1.)
			if j:
				cord(last,letter,.041,.22)
				if not (j==2 and a>13.):cord(last-Y*.357,letter-Y*.349,.018,.279)
			if j==0 or j==3:
				if (a<13. and j==3) or (a>13. and j==0):paper(letter,.036)
				else:pennon(letter+Z*.182,.166,.821,Color("7b2924"))
			last=letter
			var x1=x-.473 if j<3 else x+.46
			for z in [-1.033,.792]:
				var v=Vector3(x,.123,z)
				box(v-Y*1.381,Vector3(.268,2.771,.273),Color("604837"),15)
				beam(v-Y*.986,Vector3(x1,.167,z),.134,Color("49312a"),15)
				box(v-Y*.522,Vector3(.321,.12,.333),steel,1)
				box(v-Y*.67,Vector3(.321,.067,.334),steel,1)
				if j<3:beam(v-Y*1.56,v+X*(span-.37)*.333,.158,Color("694f3e"),15)
			box(Vector3(x,.283,.0),Vector3(.323,.313,2.663),Color("513925"),15)
			pin_iron(Vector3(x,.267,1.34))
			for k in 4:box(Vector3(x+(k-1.5)*.059,.23,1.178),Vector3(.039,.378,.036),dull,15)
		cord(Vector3(a,.139,1.241),Vector3(mid,.179,1.186),.024,.549)
		cord(Vector3(mid,.182,1.224),Vector3(d,.109,1.196),.027,.438)
		# Short cut ends of ropes hang into the open break.
		var side=1. if a<13. else -1.
		var point=Vector3(d-.21 if a<13. else a+.177,1.539,-1.253)
		cord(point,point+Vector3(side*.352,-1.293,.191),.029,.136)
		cord(point,point+Vector3(side*.279,-.851,-.253),.018,.069)
	for p in [[6.472,.241],[11.967,.197],[15.147,.262],[18.321,.491],[20.628,.319]]:
		creeper(Vector3(p[0],p[1],1.321),.718,.573)
	rocks_on_shore(9.369,12.344,-1.523,-6.842,.926,9)
	rocks_on_shore(17.894,22.731,-1.073,-5.88,1.671,14)
	verge(8.232,10.419,-1.41,-6.498,31,1.307,true)
	verge(17.514,22.306,-1.377,-4.713,47,1.373,true)
	verge(18.98,22.83,-.772,-4.951,27,1.714)
	# A ruined passage high above the lake. Its profile never touches the foot path.
	for j in 17:
		var k=j/17.
		var y=6.654-6.85*k*(1.-k)
		var o=Vector3(5.954+k*20.312,y,-21.717-1.817*k)
		var p=Vector3(o.x+1.196,6.654-6.85*(k+.059)*(.941-k),o.z-.107)
		beam(o,p,.206,Color("46362f"),15,.978)
		beam(o+Y*1.021,p+Y*1.021,.072,Color("573627"),15,.098)
		beam(o,o+Y*1.433,.147,Color("544341"),15)
		if j%4==2:bell(o-Y*.48,.966)
		if j%3==0:pennon(o-Y*.135,.32,1.663*like(.517),Color("86312a"))
	for a in [[24.26,-19.83,8.85,4.11,.695,1.97,1],[20.891,-18.794,5.971,3.237,.382,1.754,2],[5.291,-20.196,9.114,3.967,.591,-1.46,1]]:
		plant(Vector3(a[0],-1.39,a[1]),a[2],a[3],a[4],a[5],a[6],1 if a[1]<-8. else 2)
	verge(20.729,24.618,.0,-1.459,62,.566,true)
	verge(19.731,23.711,.451,-1.612,38,.452)
	frame(4.464,5.791,9.281)
	frame(19.616,-5.968,9.414)
	frame(13.517,-4.887,8.81,false)
	frame(22.317,4.536,7.91,false)

# Water arrives in the open trough, spills onto the right paddles and
# drains through the broken spillway. Only the wheel is parented to the axle.
func mill_parts(hub,angle):
	var oak=Color("6a4433")
	var seasoned=Color("4b3128")
	var band=Color("3a3431")
	var turn=Basis(Y,angle)
	var axle=turn*Z
	var save=b
	b=F.new()
	var wheel=Node3D.new()
	wheel.name="OvershotWheel"
	c.add_child(wheel)
	c.rotor=wheel
	wheel.position=hub
	wheel.rotation.y=angle
	for s in [-1.,1.]:
		var p=Z*.58*s
		for size in [2.82,3.18]:
			hoop(p,size,.166,seasoned,15,1.,44)
			hoop(p+Z*.094*s,size+.034,.036,band,1,1.,44)
		hoop(p,1.074,.111,seasoned,15,1.,24)
		hoop(p+Z*.064*s,1.015,.045,gold,2,1.,24)
		for j in 11:
			var d=Y.rotated(Z,TAU*j/11.)
			var side=d.cross(Z)
			beam(p+d*.21,p+d*3.177,.149,oak,15)
			for direction in [-1.,1.]:
				beam(p+d*1.509,p+d*2.769+side*.769*direction,.097,seasoned,15)
				beam(p+d*.837,p+d*.578+side*.441*direction,.114,oak,15)
			for h in [.416,1.056,2.832,3.17]:
				cyl(p+d*h+Z*.103*s,.056,.08,gold,2,Basis(X,PI*.5))
		for k in 3:
			cyl(p+Z*(.012+.103*k)*s,.452-k*.061,.132,band if k==1 else seasoned,15 if k!=1 else 1,Basis(X,PI*.5))
	for j in 33:
		var theta=TAU*j/33.
		var d=Y.rotated(Z,theta)
		var shade=repeat_scale(oak,.236)
		var a=Basis(Z,theta-.416)
		box(d*3.126,Vector3(.113,.645,1.438),shade,15,a)
		box(d*3.126+a.y*.285,Vector3(.126,.076,1.472),band,1,a)
		rod(d*2.932+Z*.787,d*2.932-Z*.787,.037,bronze_iron,2)
		for s in [-1.,1.]:
			var front=d*3.126+Z*.719*s
			beam(front-a.y*.226,front+a.y*.226,.036,Color("604d39"),15,.052)
			cyl(front+a.y*.166+Z*.022*s,.031,.041,dull,2,Basis(X,PI*.5))
			cyl(front-a.y*.132+Z*.022*s,.031,.041,steel,1,Basis(X,PI*.5))
		if j%3==0:beam(d*2.011-Z*.642,d*2.011+Z*.642,.119,seasoned,15)
	b.flush(wheel)
	b=save
	rod(hub-axle*1.58,hub+axle*1.58,.181,seasoned,15)
	for s in [-1.,1.]:
		var boss=hub+axle*(1.448*s)
		cyl(boss,.319,.179,steel,1,turn*Basis(X,PI*.5))
		cyl(boss+axle*.092*s,.253,.037,dull,2,turn*Basis(X,PI*.5))
		cyl(boss+axle*.131*s,.172,.104,coal,1,turn*Basis(X,PI*.5))
		for j in [-1.,1.]:
			var out=turn*X*j
			beam(boss+Y*.057,boss-Y*3.741+out*2.448,.269,seasoned,15,.275)
			box(boss+out*1.936-Y*3.31,Vector3(.984,1.726,1.167),stone,0,turn)
			beam(boss-Y*2.736,boss-Y*.431+out*.279,.137,oak,15)
		beam(boss-turn*X*.587-Y*.238,boss+turn*X*.587-Y*.238,.287,oak,15,.447)
		for k in 3:
			cyl(boss+axle*(k*.126+.071)*s,.359-k*.059,.142,band if k!=1 else gold,1 if k!=1 else 2,Basis(X,PI*.5).rotated(Y,angle))
		beam(boss-turn*X*1.764-Y*2.362,boss+turn*X*1.764-Y*2.362,.186,seasoned,15)
		ivy(boss+X*.516-Y*.137+Z*.259,1.48,.259)
		ivy(boss-X*.123-Y*.241+Z*.289,.824,.203)
func mill_race():
	r.seed=4273
	var origin=c.MILL_HUB
	var lip=origin+Vector3(2.383,3.784,.253)
	mill_parts(origin,-.186)
	# A skewed flume recedes towards a broken weir.
	var d=Vector3(1.,.049,-.538)
	# Expose the two boards and the splayed throat of the sluice. The iron
	# shoes wrap the corner instead of projecting below the outlet.
	for side in [-1.,1.]:
		var shoe=lip+Z*.668*side
		var spout=shoe+Vector3(-.426,-.068,-.071*side)
		beam(shoe+Y*.581,spout+Y*.314,.103,dull,1,.102)
		beam(shoe+Y*.358,spout+Y*.187,.236,Color("4d3629"),WOOD_BOARD,.094)
		beam(shoe+Y*.086,spout+Y*.047,.231,Color("564332"),WOOD_BOARD,.104)
		beam(spout+Y*.31,spout-Y*.093,.081,coal,1)
		beam(shoe-Y*.079,spout-Y*.09,.079,dull,1)
		for offset in [.008,.243]:
			pin_iron(spout+Y*offset+Z*.064*side)
		for k in 5:
			var far=shoe+d*(2.34*k)
			var near=shoe+d*(2.34*(k+1))
			if k==4:near=shoe+d*9.95
			beam(far+Y*.566,near+Y*.566,.071,Color("78614a"),WOOD_BOARD,.105)
			beam(far-Y*.087,near-Y*.087,.061,Color("302923"),1,.134)
			if k<4:
				var brace=far+d*.324+Z*.072*side
				for h in [.062,.46]:pin_iron(brace+Y*h)
				beam(brace-Y*.106,brace+Y*.639,.069,Color("373333"),1,.061)
		for seg in 4:
			var n=spout.lerp(shoe,seg/3.)
			rod(n-Y*.094,n-Y*(.145+.061*sin(float(seg))),.014,rust,WOOD_BOARD)
	for k in 7:
		var plate=lip+Z*(k*.174-.521)
		beam(plate,plate+Vector3(-.45,-.072,.0),.157,Color("543e2d"),WOOD_BOARD,.168)
	# Top rim, planks, stays and water-stained retaining bands.
	for j in 6:
		var offset=Z*(j*.226-.53)
		beam(lip+offset,lip+d*9.93+offset,.223,Color("4b3024"),15,.209)
	for sign_ in [-1.,1.]:
		for h in 3:
			var a=lip+Z*.691*sign_+Y*(.166+.184*h)
			beam(a,a+d*9.937,.193,Color("5d3c2d"),15,.093)
		var prev=Vector3.ZERO
		for j in 4:
			var p=lip+d*(.326+2.341*j)+Z*.689*sign_
			box(p+Y*.231,Vector3(.161,.802,.138),Color("403732"),1)
			if j==0:continue
			beam(p+Y*.726,p-Y*7.587,.24,Color("5b3e2d"),15)
			beam(p-Y*2.023,p-d*1.849-Y*.07,.183,Color("654839"),15)
			for dy in [.127,1.861,2.127,4.913]:
				box(p-Y*dy,Vector3(.316,.099,.313),Color("363333"),1)
			if j>1:beam(p-Y*5.813,prev-Y*2.124,.164,Color("473328"),15)
			ivy(p+Y*.386+Z*.181,like(.539)*2.156,.367)
			prev=p
	for j in 24:
		var p=lip+d*r.randf_range(.029,8.)+Vector3(.0,.625,.634)
		spray(p,Vector3(.572,.327,.618)*like(.49),green,8)
		if j%4==0:ivy(p+Z*.181,like(.65)*1.758,.231)
	cascade(lip+Y*.243-X*.416,1.148,3.424,1.286,PI*.369)
	cascade(lip-Y*2.278+X*.721+Z*.393,.936,5.32,.601,PI*.213)
	c.flare(origin+Vector3(2.846,2.121,1.215),Vector2(2.21,2.32),2,Vector3(.422,.573,.618),.31)
	cliff(39.744,6.141,-10.952,5.323,5.408,-.019)
	cascade(Vector3(38.156,5.987,-8.23),2.513,7.723,1.318)
	rocks_on_shore(33.694,40.653,-.297,-6.672,1.719,25)
	rocks_on_shore(20.831,25.985,-.421,-5.771,1.47,19)
	plant(Vector3(23.462,-.19,-6.264),10.821,3.811,.534,1.092,2,2)
	plant(Vector3(37.715,-.33,-7.481),9.925,4.475,.373,2.464,1,2)
	for q in [[21.113,26.521,-2.457],[32.242,34.896,-2.661],[36.269,41.184,-2.329]]:
		var lo=q[0];var hi=q[1];var z=q[2]
		rocks_on_shore(lo,hi,-.375,z,.749,10)
		verge(lo,hi,.02,z+.806,23,.646)
		verge(lo,hi,.01,z+.767,14,.968,true)
		for j in 4:
			var p=Vector3(r.randf_range(lo,hi),.142,z-.192)
			bush(p,.881,.476,j%2==0)
	for h in 4:
		var v=Vector3(34.074-.119*h,-1.318+.307*h,-3.798-h*.377)
		for k in 8:
			box(v+X*.718*k,Vector3(.704,.464,.5),repeat_scale(stone,.211),0)
	# A small wind-bell on the repair pier.
	var pos=Vector3(26.085,.0,-2.022)
	box(pos-Y*.619,Vector3(.236,5.072,.249),Color("48332d"),15)
	beam(pos+Y*1.768-X*.229,pos+Y*1.819+X*.927,.119,Color("604535"),15)
	beam(pos+Y*1.023,pos+Y*1.718+X*.621,.098,Color("47322c"),15)
	bell(pos+Y*1.751+X*.777,.918)
	ivy(pos+Y*1.736+Z*.196,1.364,.248)
	for x in [32.83,36.531]:
		rock(Vector3(x,.126,-1.65),Vector3(.885,.832,1.115),granite)
		pyre(Vector3(x,.424,-1.591),.645)
	frame(22.951,4.173,8.137,false)
	frame(36.966,6.314,8.754)

# One instanced mesh for all votive blades. Broad flats and a shallow
# central groove catch light at different angles from the ground to the hilt.
func offering():
	var key="blade_etched"
	if meshes.has(key):return meshes[key]
	var stations=[Vector2(-.067,.009),Vector2(.274,.046),Vector2(.814,.069),Vector2(.978,.078),Vector2(1.026,.093),Vector2(1.052,.081),Vector2(1.135,.081)]
	var cross_section=[Vector2(-1,.0),Vector2(-.76,.24),Vector2(-.21,.362),Vector2(0,.251),Vector2(.21,.362),Vector2(.76,.24),Vector2(1,.0)]
	var silver=[.97,.74,.48,.55,.65,.86]
	for front in [1.,-1.]:
		for j in range(stations.size()-1):
			for i in range(cross_section.size()-1):
				var face=[]
				for k in [j,j+1]:
					var u=stations[k]
					for f in [i,i+1] if k==j else [i+1,i]:
						var sc=cross_section[f]
						face.append(Vector3(sc.x*u.y*front,u.x,sc.y*u.y*front))
				var normal=(face[1]-face[0]).cross(face[3]-face[0]).normalized()
				for v in face:
					var tone=silver[i]*(.79+.15*v.y)
					vert(v,normal,Vector2(v.x*5.+.5,v.y),Color(tone,tone,tone))
				var n=pts.size()-4
				tri(n,n+2,n+1)
				tri(n,n+3,n+2)
	meshes[key]=surface()
	return meshes[key]

var blade_batch=[F.new(),F.new()]
func longblade(origin,sz,rot):
	var shared=b
	b=blade_batch[0]
	etched_blade(origin,sz,rot)
	b=blade_batch[1]
	plain_blade(origin,sz,rot)
	b=shared

func plain_blade(origin,sz,rot):
	var blade=Color("68737e")
	var dir=Y.rotated(Z,rot)
	var side=X.rotated(Z,rot)
	var guard=origin+dir*1.135*sz
	var tip=guard+dir*.49*sz
	beam(origin,guard,.141*sz,blade,1,.069*sz)
	rod(origin+Z*.042*sz,guard+Z*.042*sz,.011*sz,dull,2)
	rod(guard,tip,.043*sz,coal,1)
	for i in 5:cyl(guard+dir*(i*.072+.091)*sz,.046*sz,.023*sz,gold,2,Basis(Z,rot))
	for s in [-1.,1.]:
		var a=guard+side*s*.31*sz
		beam(guard-dir*.029*sz,a,.064*sz,bronze_iron,2)
		beam(a,a+side*s*.085*sz-dir*.077*sz,.049*sz,gold,2)
	globe(tip,Vector3(.136,.168,.131)*sz,gold,2)
	box(guard+Z*.029,Vector3(.139,.139,.106)*sz,gold,2,Basis(Z,.784+rot))

func etched_blade(origin,sz,rot):
	var dir=Y.rotated(Z,rot)
	var side=X.rotated(Z,rot)
	var pose=Basis(Z,rot)
	var guard=origin+dir*1.135*sz
	var tip=guard+dir*.49*sz
	var bronze=Color("76604c")
	b.add(offering(),m[1],origin,Vector3.ONE*sz,Color("8a9097"),pose)
	rod(guard,tip,.036*sz,Color("403338"),1)
	for i in 6:
		cyl(guard+dir*(i*.055+.107)*sz,.039*sz,.014*sz,Color("604940"),1,pose)
	for loc in [.068,.41,.431]:
		cyl(guard+dir*loc*sz,.047*sz,.016*sz,bronze,2,pose)
	for s in [-1.,1.]:
		var a=guard
		for k in 5:
			var t=(k+1.)/5.
			var height=-.014+.056*sin(t*PI)-.066*pow(t,4.)
			var f=guard+(side*s*t*.38+dir*height)*sz
			beam(a,f,(.061-.032*t)*sz,bronze_iron,2,.051*sz)
			rod(a+Z*.027*sz,f+Z*.027*sz,.0067*sz,bronze,1)
			a=f
		globe(a,Vector3(.065,.08,.06)*sz,bronze,2,pose)
	globe(tip,Vector3(.121,.148,.124)*sz,bronze,2,pose)
	globe(tip+Z*.051*sz,Vector3(.072,.093,.028)*sz,steel,1,pose)
	globe(guard,Vector3(.19,.16,.1)*sz,bronze,2,pose)
	box(guard+Z*.052*sz,Vector3(.098,.098,.021)*sz,bronze,2,Basis(Z,.784+rot))
	box(guard+Z*.067*sz,Vector3(.068,.068,.018)*sz,Color("482c30"),1,Basis(Z,.784+rot))
func pyre(o,scale_v):
	spin("urn",[[.0,.31],[.1,.433],[.2,.37],[.239,.278],[.299,.272],[.39,.162],[.44,.113],[.51,.135],[.611,.336],[.782,.521],[.834,.57],[.931,.567]],o,Vector3.ONE*scale_v,steel,1)
	for i in 10:
		var a=TAU*i/10.
		var d=Vector3(cos(a),.0,sin(a))
		var p=o+(Y*.852+d*.601)*scale_v
		beam(o+Y*.437*scale_v,p,.031*scale_v,gold,2)
		beam(p,p+(Y*.229-d*.034)*scale_v,.036*scale_v,gold,2)
		var pos=o+(Y*.912+d*.267)*scale_v
		var h=like(.5)*.365*scale_v
		# Broken coals below the lip, with the active flame following above.
		globe(pos,Vector3(.248*scale_v,h*.207,.168*scale_v),Color("743019") if i%3 else Color("441d19"),1,Basis(Z,cos(a)*.21))
	c.flame(o+Y*1.015*scale_v,scale_v*.764,true)
	var bed=c.flare(o+Y*1.41*scale_v+Z*.047,Vector2(1.834,1.56)*scale_v,6,Vector3.ONE,1.057,o.x)
	c.fires.append(bed.material_override)

# The oath site: an open reflecting pool, old swords and frayed standards.
# Keep the middle free from upright shapes in the duellists' eye line.
func oath_standard(o,h,sign_,scarlet):
	var top=o+Y*h
	var basecol=Color("53382e")
	rod(o,top,.058,basecol,15)
	for x in [.072,.149,.215,1.074,1.536]:
		cyl(top-Y*x,.078,.057,bronze_iron,2)
	globe(top+Y*.062,Vector3(.21,.263,.21),gold,2)
	spire(top+Y*.302,.085,.381,rim,2)
	var colour=Color("7c2522") if scarlet else Color("423944")
	var pole=top-Y*.293
	var w=.228*h+.141
	var tip=pole+X*sign_*(w+.114)
	beam(pole-X*sign_*.221,tip,.069,basecol,15)
	rod(top-Y*.084,pole+X*.497*sign_,.016,bronze_iron,2)
	globe(tip,Vector3.ONE*.118,gold,2)
	pennon(pole+X*sign_*(w*.492+.029)-Y*.073,w,.627*h,colour,.974)
	pennon(pole-X*sign_*.118-Y*.029,.121,h*.415,Color("9e4832"))
	for j in 4:
		var q=o+X*sign_*(j*.174-.229)
		rock(q,Vector3(.542,.528,.699)*like(.414),slate,sign_*.194)
func buried_swords(o,h,n):
	rock(o-Y*.581,Vector3(2.845,1.876,1.731)*h,Color("515157"),r.randf_range(-.269,.226))
	rock(o+X*.447-Y*.209+Z*.211,Vector3(1.712,.916,1.611)*h,Color("615958"),.334)
	for i in n:
		var len_v=like(.54)*h*.851 if i else h*1.41
		var lean=r.randf_range(-.74,.52) if i else .253
		var p=o+Vector3(r.randf_range(-1.,1.) if i else .065,.061,r.randf_range(-.581,.141))
		longblade(p,len_v,lean)
		if i==0 or i==2:
			var v=p+Y.rotated(Z,lean)*len_v*1.061+Z*.076
			pennon(v,.133*len_v,.842*len_v,Color("8d2d21"))
	for i in 8:
		rock(o+Vector3(r.randf_range(-1.4,1.53),-.426,r.randf_range(.41,1.143))*h,Vector3(.746,.674,.95)*h*like(.424),slate,r.randf_range(-.221,.331))
func pyre_step(x,z,h):
	var v=Vector3(x,h,z)
	box(v-Y*.796,Vector3(1.251,1.452,1.143),slate,11)
	for j in 3:
		box(v+Y*(.171*j-.122),Vector3(1.349-j*.158,.164,1.188-j*.141),repeat_scale(stone,.149),0,Basis(Y,.092-.067*j))
	pyre(v+Y*.261,.861)
	for i in [-1.,1.]:
		ivy(v+Vector3(i*.46,.241,.587),.831,.299)
func vigil():
	r.seed=9907
	# Air between the cliffs. Each successive bank is cooler and more broken.
	for q in [[37.913,43.841,-12.724,1.363],[58.918,69.767,-13.542,1.256],[41.729,46.243,-6.749,.94],[57.878,63.651,-6.9,.931],[63.31,75.619,-7.8,1.426]]:
		rocks_on_shore(q[0],q[1],-.926,q[2],q[3],24)
		verge(q[0],q[1],-.618,q[2]+1.093,36,1.128)
	for q in [[42.937,-.679,-6.954,11.084,5.496,.886,1.571,0,3],[39.838,-.63,-13.639,8.719,5.817,.464,1.529,3,1],[65.19,-.847,-9.362,9.528,4.593,.948,.957,0,3],[66.583,-.215,-4.932,8.391,4.43,.559,3.878,2,2],[74.197,.095,-4.832,8.767,6.144,.736,-3.659,0,2]]:
		plant(Vector3(q[0],q[1],q[2]),q[3],q[4],q[5],q[6],q[7],q[8])
	# Broken viaduct foundations, half submerged with a clear opening in the middle.
	for s in [-1.,1.]:
		var x=51.97+s*6.916
		for k in 11:
			var v=Vector3(x+k*.973*s,-.627+like(.361)*.157,-2.698-.36*sin(k*1.376))
			rock(v,Vector3(1.865,like(.473)*1.427,1.456),slate,r.randf_range(-.241,.28))
		for j in 3:
			var p=Vector3(x+s*2.491,-.072-j*.281,-4.818-j*.644)
			for k in 6:
				box(p+X*s*(k+.5*j)*1.314,Vector3(1.262,.324,.699),repeat_scale(slate,.211),0,Basis(Z,r.randf_range(-.05,.05)))
		if s<.0:pyre_step(45.863,-3.527,.321)
		else:pyre_step(59.114,-5.174,-.127)
		if s<.0:pyre_step(40.671,-4.73,.129)
		else:pyre_step(65.758,-3.078,.568)
		var a=51.984+6.177*s
		var d=51.984+12.343*s
		verge(minf(a,d),maxf(a,d),-.077,-1.648,50,.772)
		verge(minf(a,d),maxf(a,d),-.079,-1.739,31,1.013,true)
		for k in 5:
			var v=Vector3(a+1.32*k*s,-.047,-2.68)
			bush(v,like(.347)*.811,.613,k==3)
	# The closer standards bracket the foremost duelling space without dividing it.
	oath_standard(Vector3(43.549,.183,-4.349),5.124,-1.,true)
	oath_standard(Vector3(44.582,.18,-5.291),3.797,1.,false)
	oath_standard(Vector3(63.741,.21,-6.732),3.586,1.,false)
	oath_standard(Vector3(67.927,.19,-4.811),3.763,-1.,false)
	buried_swords(Vector3(46.897,.113,-5.078),1.197,5)
	buried_swords(Vector3(59.318,.056,-6.337),1.213,4)
	buried_swords(Vector3(41.584,.218,-3.134),.937,4)
	buried_swords(Vector3(65.151,.359,-3.791),1.074,4)
	buried_swords(Vector3(69.826,.183,-3.617),1.424,6)
	# Left-facing central relic. Only the lower three steps show above the water.
	for i in 5:
		var h=.392-.323*i
		var dx=.717+.39*i
		var pos=Vector3(54.113,h,-12.733)
		rock(pos,Vector3(dx*2.207,.52,dx*1.916),granite,0.,.33*i)
	longblade(Vector3(54.113,.56,-12.733),2.013,-.076)
	pennon(Vector3(54.231,2.839,-12.557),.232,1.235,Color("762520"))
	var far_rock=Vector3(50.797,-1.706,-26.793)
	for i in 17:
		var px=r.randf_range(-9.333,10.751)
		var h=like(.774)
		rock(far_rock+X*px+Z*r.randf_range(-3.187,1.247),Vector3(like(.391)*2.517,h*1.014,1.77),slate,px*.042)
	for q in [[43.718,-4.091],[39.872,6.39],[58.514,-6.19],[65.73,6.127],[74.681,-4.47]]:
		frame(q[0],q[1],8.651)
	for q in [[39.89,4.647],[45.202,3.223],[52.71,3.986],[61.846,-4.721],[72.931,-5.612]]:
		frame(q[0],q[1],8.838,false)
	for x in [42.3,45.719,58.313,60.229,67.184,71.416]:
		creeper(Vector3(x,-.287,1.172),.886,.551)
		verge(x-.63,x+.685,-.062,-1.116,14,.366)
	# Broken leaves and crumbs of shale collect at the edges of each landing.
func eddies():
	r.seed=43955
	for s in c.SPANS:
		var start=s[0];var reach=s[1]-start
		for j in ceili(reach*.711):
			var x=start+reach*r.randf()
			var side=1 if r.randf()>.54 else -1
			var azimuth=r.randf_range(-3.,3.)
			for k in r.randi_range(4,11):
				var pos=clampf(x+r.randfn(.0,.339),start,s[1])
				var y=lerpf(s[2],s[3],(pos-start)/reach)
				var p=Vector3(pos,y+.011,side*r.randf_range(.56,1.131)-.167)
				var ang=azimuth+r.randf_range(-1.49,1.41)
				var l=like(.74)*.067
				var axis=Vector3(sin(ang),.0,cos(ang))*l
				var cross_dir=Vector3(axis.z,.0,-axis.x)
				var tone=[Color("a95c26"),Color("a14d1c"),Color("873320"),Color("a37e43")][r.randi_range(0,3)]
				leaf(p,axis,cross_dir*.466+Y*l*r.randf_range(.047,.373),repeat_scale(tone,.31))
	build_mesh(10)

func build():
	for batch in blade_batch:
		batch.cyl.radial_segments=12
		batch.leaf.radial_segments=8
	r.seed=943732
	range_forest()
	still_water()
	fall_bank()
	garden()
	ropeway()
	footing()
	mill_race()
	vigil()
	eddies()
	# Break the planar weir lip with a recessed shelf and two mossy shoulders.
	rock(Vector3(2.149,3.781,-13.68),Vector3(3.63,1.04,1.264),Color("565352"),.035,.035)
	for q in [[1.035,4.138,1.007,.82],[3.33,4.064,1.37,.94],[1.43,4.164,.433,.294],[2.935,4.014,.49,.59]]:
		rock(Vector3(q[0],q[1],-12.694),Vector3(q[2],q[3],.891),Color("56584a"),.132,-.325)
	for i in 2:
		var start=c.get_child_count()
		blade_batch[i].flush(c)
		for j in range(start,c.get_child_count()):c.offerings[i].append(c.get_child(j))
	finish()
