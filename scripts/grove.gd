extends "res://scripts/masonry.gd"

var colors=[Color("82382b"),Color("ad4830"),Color("733422"),Color("c46732"),Color("8f3822"),Color("525632"),Color("303c31")]
var ink=PackedColorArray()
var pts=PackedVector3Array()
var norms=PackedVector3Array()
var uv=PackedVector2Array()
var ids=PackedInt32Array()

func empty():
	pts.clear();ink.clear();norms.clear();uv.clear();ids.clear()
func vert(v,n,st,col):
	pts.append(v);norms.append(n);uv.append(st);ink.append(col)
func tri(a,d,e):
	ids.append(a);ids.append(d);ids.append(e)
func surface():
	var array=[]
	array.resize(Mesh.ARRAY_MAX)
	array[Mesh.ARRAY_VERTEX]=pts
	array[Mesh.ARRAY_COLOR]=ink
	array[Mesh.ARRAY_NORMAL]=norms
	array[Mesh.ARRAY_TEX_UV]=uv
	array[Mesh.ARRAY_INDEX]=ids
	var mesh=ArrayMesh.new()
	mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,array)
	empty()
	return mesh
func leaf(v,axis,side,col):
	var n=axis.cross(side).normalized()
	if n.z<.0:n=-n
	var j=pts.size()
	vert(v,n,Vector2(.5,.0),col.darkened(.28))
	vert(v+.48*axis-side,(n-side*2.47).normalized(),Vector2(.0,.45),col.darkened(.073))
	vert(v+.58*axis+.018*n,n,Vector2(.5,.61),col)
	vert(v+.436*axis+side,(n+side*1.273).normalized(),Vector2(1.,.41),col)
	vert(v+axis,n,Vector2(.5,1.),col.lightened(.037))
	tri(j,j+1,j+2);tri(j,j+2,j+3);tri(j+1,j+4,j+2);tri(j+2,j+4,j+3)
# Keep the exact twig transforms and the original random sequence. A leaf has
# a short petiole, a bowed midrib and two uneven shoulders. The same mesh is
# used by the colour, reflected and directional-shadow views.
func maple(root:Vector3,axis:Vector3,side:Vector3,tone:Color):
	var n=axis.cross(side).normalized()
	if n.z<.0:n=-n
	var i=pts.size()
	var curl=axis.length()*(.061+.045*sin(root.x*47.31+root.z*19.))
	var tangent=axis.normalized()
	var fold=side.normalized()
	var left=(n-fold*.31).normalized()
	var right=(n+fold*.25).normalized()
	vert(root,n,Vector2(.5,.0),tone.darkened(.29))
	vert(root+axis*.31-side*.832+n*curl*.22,left,Vector2(.086,.31),tone.darkened(.137))
	vert(root+axis*.49+n*curl*1.16,n,Vector2(.5,.49),tone)
	vert(root+axis*.28+side*.729+n*curl*.13,right,Vector2(.86,.28),tone.darkened(.203))
	vert(root+axis*.526-side*1.04-n*curl*.28,left,Vector2(.0,.526),tone.darkened(.068))
	vert(root+axis*.464+side*.993-n*curl*.37,right,Vector2(1.,.464),tone.darkened(.109))
	vert(root+axis*.752-side*.606-n*curl*.07,left,Vector2(.198,.752),tone)
	vert(root+axis*.726+side*.459-n*curl*.21,right,Vector2(.73,.726),tone.darkened(.036))
	vert(root+axis+n*curl*.33-side*.108,(n-tangent*.142).normalized(),Vector2(.445,1.),tone.lightened(.019))
	tri(i,i+1,i+2);tri(i+2,i+3,i)
	tri(i+1,i+4,i+2);tri(i+2,i+5,i+3)
	tri(i+4,i+6,i+2);tri(i+2,i+7,i+5)
	tri(i+6,i+8,i+2);tri(i+2,i+8,i+7)
func clump(i,ivy=false):
	var profiles=[]
	var key=("sprig" if ivy else "spray")+str(i)
	if meshes.has(key):return meshes[key]
	var stems=5 if ivy else 11
	for j in stems:
		var a=TAU*j/float(stems)+r.randf_range(-.19,.19)
		var dir=Vector3(cos(a),r.randf_range(-.17,.47),sin(a))
		var rise=r.randf_range(.17,.531)
		var span=r.randf_range(.39,.911)
		var center=Vector3(.0,r.randf_range(-.22,.17),.0)
		for s in (8 if ivy else 13):
			var k=(s+1)/float(9 if ivy else 14)
			var root=center+dir*span*k+Y*(rise*k*(1.-k)-k*k*.176)
			root+=Vector3(r.randf_range(-.096,.096),r.randf_range(-.108,.108),r.randf_range(-.105,.105))
			var angle=a+(.79 if s%2 else -.973)+r.randf_range(-.69,.548)
			var up=Vector3(cos(angle),r.randf_range(-1.02,.564),sin(angle)).normalized()
			var side=up.cross(Vector3(.3,1.,-.38)).normalized().rotated(up,r.randf_range(-1.11,1.16))
			var length=r.randf_range(.11,.299) if not ivy else r.randf_range(.236,.566)
			var tone=r.randf_range(.54,1.)*(.89+.21*k)
			var dye=Color(tone,tone*r.randf_range(.698,1.08),tone*.88)
			var half_width=side*length*(.294 if not ivy else .38)
			leaf(root,up*length,half_width,dye)
			profiles.append([root,up*length,half_width,dye])
	meshes[key]=surface()
	for v in profiles:maple(v[0],v[1],v[2],v[3])
	c.foliage_shapes[meshes[key]]=surface()
	return meshes[key]
func spray(v,d,col,tier=6,slant=.0,omit=false):
	var rot=Basis(Y,r.randf_range(-1.314,1.46))*Basis(Z,slant)
	var shape=clump(r.randi_range(0,3),tier==8)
	if not omit:b.add(shape,m[tier],v,d,col,rot)
func bush(v,w,h,reddish=false):
	for i in ceili(w*4.):
		var k=r.randf()
		var offset=Vector3(w*(k-.5),.0,r.randf_range(-.22,.185))
		var high=like(.32)*h
		var p=v+offset
		var top=p+Y*high+X*r.randf_range(-.16,.129)
		rod(p,top,.011,Color("463834"),WOOD)
		for j in 3:
			var col=[Color("263a39"),Color("3a5041"),Color("627148")][j]
			var tip=top.lerp(p,.24*(2-j))
			spray(tip,Vector3(.42,.29,.341)*like(.49),col,8,r.randf_range(-.71,.83))
		if reddish and r.randf()>.29:rose(top,.144*like(.39))
func rose(v,size):
	var dye=Color("912934") if r.randf()>.32 else Color("581c32")
	for i in 6:
		var a=i*2.42
		var pt=v+Vector3(sin(a),cos(a),-.11)*size*.429
		globe(pt,Vector3(.89,.68,.62)*size,repeat_scale(dye,.211),8,Basis(Z,a+.36))
	globe(v+Z*.361*size,Vector3(.76,.73,.512)*size,dye.lightened(.129),8)
func ivy(o,length,w=.348,red=false):
	var p=o
	var a=r.randf_range(.0,PI)
	var count=clampi(roundi(length/.201),2,48)
	for i in count:
		var t=(i+1.)/count
		var next=o+Vector3(w*(.32*sin(a+t*6.21)+.18*sin(12.062*t+a)),-t*length,.14*cos(3.96*t+a))
		beam(p,next,.017,Color("3a3229"),WOOD)
		var col=colors[r.randi_range(0,4)] if red else Color("496044")
		var scale=like(.41)*(1.-.67*t)
		if i%2==1:spray(p,Vector3(w*1.24,.37,.27)*scale,repeat_scale(col,.16),8,(-.56 if i%4==1 else .57))
		p=next

# Swept, fluted branches. Parallel transport keeps every ring aligned at forks.
func limb(chain_points,rs,dye,n=11):
	# Smooth the trunk between forged control rings. Terminal leaf stems
	# keep their own lighter mesh and the random sequence remains stable.
	if rs.max()>.024:
		var path=[]
		var widths=[]
		for j in range(chain_points.size()-1):
			var a0=chain_points[maxi(0,j-1)]
			var b0=chain_points[j]
			var d0=chain_points[j+1]
			var e0=chain_points[mini(j+2,chain_points.size()-1)]
			for k in 4:
				var u=k*.25
				var p0=b0.cubic_interpolate(d0,a0,e0,u)
				path.append(p0)
				widths.append(lerpf(rs[j],rs[j+1],u))
		path.append(chain_points[-1])
		widths.append(rs[-1])
		chain_points=path;rs=widths
	var a=Vector3.ZERO
	var phase=r.randf_range(-PI,PI)
	var s=.0
	var last=-1
	for i in chain_points.size():
		var p=chain_points[i]
		var u=chain_points[maxi(i-1,0)]
		var end=chain_points[mini(i+1,chain_points.size()-1)]
		var tang=(end-u).normalized()
		if i==0:a=tang.cross(Z if absf(tang.z)<.94 else X).normalized()
		else:a=(a-tang*a.dot(tang)).normalized()
		var h=tang.cross(a).normalized()
		s+=p.distance_to(u)
		var j=pts.size()
		for e in n:
			var az=TAU*float(e)/n
			var mangle=az+phase+s*.276
			var spine=sin(mangle*3.0+s*.135)*.086+.043*sin(az*5.+phase+.67*s)+.041*sin(2.28*s+phase)
			var dir=a*cos(az)+h*sin(az)
			var nrm=dir+.22*(a*sin(az)-h*cos(az))*cos(mangle*4.)+.008*Y
			var bark=dye*(.946+.516*spine)
			bark.a=1.
			vert(p+dir*rs[i]*(1.+spine)*(.8 if i==chain_points.size()-1 else 1.),nrm.normalized(),Vector2(float(e)/n,s),bark)
		if i>0:
			for e in n:
				var next=(e+1)%n
				tri(last+e,j+e,last+next);tri(j+e,j+next,last+next)
		last=j

var canopy=[]
var leaf_hue=0
func fan(v,dir,w,d,size,dye,amount):
	var a=dir.normalized()
	var k=a.cross(Z if absf(a.z)<.91 else X).normalized()
	var p0=v-a*.35*w
	var p1=v+dir*.253+k*r.randf_range(-.18,.14)*size
	var p2=v+dir*.536+Vector3(.081,.067,.075)*size*like(.52)
	var p3=v+dir*.724+Vector3(-.036,-.094*like(.36),.112)*size
	var p4=v+dir
	# Start and end the fork inside its parent. The daughter branches have
	# to taper from the diameter at the actual fork, not the trunk base.
	var collar=v.lerp(p1,.27)+Y*w*.119
	var sidebud=p1.lerp(p2,.35)-Y*.113*w
	var taper_pt=p3.lerp(p4,.61)+k*.11*w
	var feather=dir.normalized()*.143*size
	var last=p4+feather+Y*(.066*size)
	limb([p0,v,collar,p1,sidebud,p2,p3,taper_pt,p4,last],[w*.26,w*.917,w*.894,w*.728,w*.647,w*.516,w*.344,w*.245,w*(.16 if d>1 else .071),w*.014],dye,clampi(roundi(w*16.)+5,6,14))
	var signx=1. if a.x>0. else -1.
	if d>0:
		var a1=dir.rotated(Z,-.401*signx)*r.randf_range(.366,.782)+Y*.119*size
		var a2=dir.rotated(Z,.749*signx)*.594+Y*.226*size
		a1.z+=r.randf_range(-.84,.71)*size
		a2.z+=r.randf_range(-.75,.71)*size
		fan(p3,a1,w*.311,d-1,size*.791,dye,amount)
		fan(p2,a2,w*.467,d-1,size*.912,dye,amount)
		if d>1:
			fan(p4,dir*.38+Vector3(signx*.33,.73,.47)*size,w*.147,d-1,size*.746,dye,amount)
		if d>1 or r.randf()>.52:
			if r.randf()<.489:canopy.append([p2,Vector3(.94,.68,.89)*size,colors[4] if leaf_hue==0 else colors[6],.0])
			return
	for i in amount:
		var tip=p4+Vector3(r.randf_range(-.581,.533),r.randf_range(-.316,.325),r.randf_range(-.385,.461))*size
		if i==0:tip=p3
		var scale_value=r.randf_range(.678,1.29)*size
		var hue=colors[r.randi_range(0,4)] if leaf_hue==0 else colors[r.randi_range(5,6)]
		if leaf_hue==2:hue=[Color("c3762f"),Color("9b4c27"),Color("cf8b42"),Color("95512a")][r.randi_range(0,3)]
		if leaf_hue==3:hue=Color("383029")
		var col=repeat_scale(hue,.238)
		canopy.append([tip,Vector3(1.219,.911,.934)*scale_value,col,r.randf_range(-.681,.56)])
func plant(base,rise,reach,rad,sway,hue,rich=2,omit=false):
	leaf_hue=hue
	var dye=Color("51403d")
	var p0=base-Vector3(.0,.52,.0)
	var p1=base+Vector3(-sway*.092+.07*sin(1.27*base.x),rise*.126,.19)
	var p2=base+Vector3(sway*.227+.12*cos(base.x*.93),rise*.332,.38)
	var p3=base+Vector3(sway*.139,rise*.513,-.001)
	var p4=base+Vector3(sway*.616,rise*.721,-.43)
	var p5=base+Vector3(sway*.72,rise*.877,-.19)
	var p6=base+Vector3(sway,rise,.0)
	limb([p0,p1,p2,p3,p4,p5,p6],[1.482*rad,rad,.849*rad,.714*rad,.476*rad,.221*rad,.028*rad],dye,19)
	for j in 7:
		var angle=j*.887+r.randf_range(-.23,.23)
		var dir=Vector3(sin(angle),.0,cos(angle))
		var out=base+dir*r.randf_range(1.44,3.64)*rad
		limb([p2.lerp(p1,.54),p1+dir*rad*.568,out+Y*.23,out+dir*rad+Vector3(.23,-.21,.24)],[rad*.31,rad*.578,rad*.355,rad*.038],dye,7)
	var count=9 if rich>1 else 7
	for j in count:
		var k=j/float(count)
		var cp=p3
		if j<3:cp=p3.lerp(p4,k)
		elif j<6:cp=p4.lerp(p5,k)
		else:cp=p5.lerp(p6,k)
		var side=1. if j%2==0 else -1.
		var dx=reach*.684*side*(1.-.361*k)*like(.227)
		var dy=rise*r.randf_range(.135,.345)
		var dz=r.randf_range(-.91,.76)*reach*.642
		var axis=Vector3(dx,dy,dz)
		fan(cp,axis,rad*(.529-.298*k),2 if rich>1 and j<6 else 1,clampf(reach*.308,1.198,2.748),dye,rich+1)
	# Preserve every subsequent random draw, including the shared clump shapes.
	if omit:empty()
	else:F.put(c,surface(),m[WOOD]).set_meta("root_x",base)
	for frond in canopy:spray(frond[0],frond[1],frond[2],6,frond[3],omit)
	canopy.clear()

func frame(a,span,z,top=true):
	# Foreground overhangs and defocused leaves in front of the quay.
	leaf_hue=3
	var side=1. if span>0. else -1.
	var v=Vector3(a,7.641 if top else -.63,z)
	var dir=Vector3(span,-.037 if top else .93,.316)
	if top:
		fan(v,dir,.216,2,1.185,Color("36282a"),4)
		fan(v+dir*.5,-.59*dir-Y*.716,.086,1,.927,Color("382c2a"),3)
	else:
		for j in 3:
			fan(v+X*side*r.randf_range(-1.,1.623),dir*like(.32)*.382,.122,1,.896,Color("352927"),3)
	F.put(c,surface(),m[WOOD])
	for spr in canopy:
		var pt=spr[0]
		if top:pt.y=maxf(pt.y,6.844+sin(pt.x)*.19)
		else:pt.y=minf(.78+.36*sin(pt.x*1.311+z),pt.y)
		spray(pt,spr[1],spr[2],6,spr[3])
	canopy.clear()
func creeper(a,h,span=1.):
	for i in ceili(span*4.):
		var pt=a+Vector3(r.randf_range(-.671,.674)*span,r.randf_range(.0,.142),r.randf_range(-.21,.113))
		# The vine starts in a joint below the coping. A root cap on the
		# horizontal face reads as a solid clump at the player's feet.
		var lip=a.z>.8 and a.z<1.9 and a.y<1.
		var cap=Vector3(.59,.296,.58)*like(.325)
		if lip:
			pt.y=minf(pt.y,c.floor_y(pt.x)-.194-.44*cap.y)
			pt.z=clampf(pt.z,1.054,1.213)
			cap*=Vector3(.784,.53,.48)
		spray(pt,cap,Color("4a493a") if lip else Color("5b653e"),8)
		ivy(pt,h*like(.592),.528*like(.39),r.randf()>.843)
func entry_foliage():
	plant(Vector3(-15.21,-.52,-2.88),9.62,5.23,.698,1.762,0)
	plant(Vector3(-8.94,-1.41,-12.95),10.263,7.6,.518,-2.36,1,1)
	plant(Vector3(4.92,-1.041,-4.79),9.242,5.819,.742,-2.236,2)
	plant(Vector3(-.78,-1.24,-22.),11.38,8.212,.542,2.31,0,1)
	creeper(Vector3(-8.687,6.237,-4.102),1.8,2.05)
	creeper(Vector3(-14.716,6.211,-4.294),.987)
	creeper(Vector3(1.421,6.155,-4.189),2.143,1.819)
	for p in [[-13.5,1.282,.85],[-12.,1.48,.81],[-9.231,1.78,1.014],[-7.533,1.18,.92],[-6.87,1.529,.633],[-1.383,1.622,.75],[.31,1.562,1.36],[2.468,2.712,.798],[4.74,2.125,1.524]]:
		bush(Vector3(p[0],-.058,-1.803),p[1],p[2],true)
	for pt in [[-11.897,-3.821],[-9.67,-4.42],[.746,-3.618]]:
		bush(Vector3(pt[0],-.38,pt[1]),3.282,1.518)
	for x in [-14.1,-8.824,-7.769,-1.633,1.65,4.73]:
		creeper(Vector3(x,.034,1.46),1.308,.982)
	frame(-14.6,4.723,7.958)
	frame(-.16,4.326,7.379)
	frame(-13.29,4.8,8.613,false)
	frame(-3.821,4.261,7.526,false)
	frame(6.729,-4.632,8.711,false)

func crossing_foliage():
	for x in [5.517,17.846]:
		creeper(Vector3(x,4.271,-14.376),3.05,1.26)
		bush(Vector3(x,-.76,-14.03),3.66,1.632)
		bush(Vector3(x,4.127,-16.63),4.37,1.831,true)
	creeper(Vector3(8.84,4.07,-14.807),2.317,1.316)
	creeper(Vector3(14.371,4.056,-14.497),1.732,.741)
	plant(Vector3(3.41,-2.5,-24.53),9.715,6.192,.559,-1.13,1,1)
	plant(Vector3(23.59,-1.7,-13.793),10.119,7.788,.782,1.883,1,2)
	plant(Vector3(16.8,-1.817,-22.78),7.12,4.143,.347,-3.077,2,1)
	for x in [7.753,8.79,10.44,17.13,19.464,20.09]:
		bush(Vector3(x,.44,-1.832),1.716,.643*like(.296),r.randf()>.566)
	for x in [6.45,11.375,14.991,20.702]:
		creeper(Vector3(x,.359,1.41),1.594,.811)
	creeper(Vector3(7.849,5.508,-2.447),1.086,.55)
	creeper(Vector3(19.961,6.586,-2.692),1.397,.57)
	frame(4.195,5.737,9.158)
	frame(20.676,-5.574,9.33)
	frame(13.029,-4.387,8.023,false)
	frame(21.135,4.317,7.797,false)

func spring_foliage():
	for x in [23.794,36.427,37.813]:
		creeper(Vector3(x,6.96 if x<37. else 4.537,-4.377 if x<37. else -3.53),3.27,1.773)
		bush(Vector3(x,-.102,-2.587),3.274,1.472,true)
	for p in [[27.11,-14.112],[31.009,-14.462],[34.736,-13.723],[25.424,-12.867]]:
		creeper(Vector3(p[0],7.46,p[1]),1.926,1.249)
		bush(Vector3(p[0],.024,p[1]),3.48,1.355,true)
	for x in [25.91,26.781,32.633]:
		bush(Vector3(x,-.071,-1.82),1.532,.81,true)
		creeper(Vector3(x,-.113,1.32),1.469,.625)
	for x in [27.41,32.948]:
		bush(Vector3(x,-.319,-6.164),2.225,1.353)
	plant(Vector3(25.894,-1.883,-17.872),11.7,6.885,.58,2.255,2,1)
	plant(Vector3(34.361,-1.346,-13.33),10.317,6.036,.715,-1.341,0,1)
	plant(Vector3(38.917,-1.22,-3.761),8.897,4.693,.516,1.57,1,2)
	frame(25.275,4.861,7.982)
	frame(34.221,-4.37,7.912)
	frame(26.28,-4.477,8.9,false)
	frame(32.921,4.621,8.611,false)

func battleground():
	# The ancestral plane leans towards the open sky. Keep the duelling line clear.
	plant(Vector3(42.137,-1.141,-4.617),10.937,7.64,1.145,3.577,0,3)
	plant(Vector3(36.68,-1.663,-22.382),12.764,6.4,.888,-1.811,1,1)
	plant(Vector3(66.18,-1.944,-21.441),12.644,8.,1.729,-2.72,2,2)
	plant(Vector3(64.683,-1.31,-3.72),10.391,7.304,.927,-3.614,0,2)
	for x in [39.939,43.721,45.873,47.171,54.973,57.351,59.141,62.518,64.68]:
		bush(Vector3(x,-.123,-2.018),2.18,.784*like(.346),true)
		bush(Vector3(x,-.311,-3.512),2.817,1.125)
		if x<45. or x>57.:creeper(Vector3(x,-.077,1.333),1.282,1.426)
	for x in [39.35,59.341,64.451]:
		creeper(Vector3(x,8.921 if x>50. else 7.826,-5.846),2.792,1.341)
	frame(42.76,5.664,8.334)
	frame(55.673,5.418,8.54)
	frame(64.617,-5.731,9.008)
	frame(39.847,5.171,8.646,false)
	frame(46.418,-3.343,8.625,false)
	frame(53.799,4.737,8.447,false)
	frame(59.799,-4.517,7.622,false)
	frame(68.22,-4.224,7.885,false)
