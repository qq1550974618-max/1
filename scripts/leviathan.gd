extends MeshInstance3D
# The V2 study's curved pass. The upper head does not travel in a straight
# line between poses. Body rings, flippers and flukes are bent on the GPU.
const PATH=[
 [115,-3.32,-1.199,-.67,59,0,-8],[137,-3.102,-.431,-.739,62,.59,-12],
 [159,-2.748,1.104,-.87,71,1.029,-31],[181,-2.067,2.822,-.637,55,1.101,-23],
 [200,-.934,3.781,-.514,31,1.136,-7],[219,.663,4.008,-.423,5,1.226,7],
 [244,2.44,3.665,-.144,-13,1.312,14],[262,3.167,3.432,-.041,-26,1.417,24],
 [272,3.414,3.129,.062,-42,1.399,31],[279,3.573,2.721,.061,-66,1.358,16],
 [286,3.418,1.974,.019,-85,1.274,3],[289,3.39,1.584,.012,-89,1.287,2],
 [293,3.397,1.551,.013,-89,1.283,2],[298,3.46,.403,-.018,-88,1.242,-6],
 [302,3.462,-.531,-.033,-86,1.142,-8],[313,3.441,-2.241,-.078,-83,.914,-13],
 [324,3.365,-4.153,-.16,-81,.61,-14]
]
const PROFILE=[[0,.003,.003,0],[.018,.179,.196,.046],[.058,.276,.317,.055],[.135,.412,.438,.069],[.221,.446,.511,.097],[.293,.449,.487,.128],[.403,.402,.411,.147],[.533,.319,.318,.118],[.637,.241,.201,.057],[.811,.128,.097,0],[.932,.079,.071,.029],[1,.039,.023,.013]]
const ROWS=104
const AROUND=64
var tide_material=ShaderMaterial.new()
var vs=PackedVector3Array()
var uv=PackedVector2Array()
var region=PackedVector2Array()
var indices=PackedInt32Array()
func at(keys,t):
	var j=1
	while j<keys.size()-1 and t>keys[j][0]:j+=1
	var a=keys[j-1]
	var b=keys[j]
	var before=keys[maxi(0,j-2)]
	var after=keys[mini(j+1,keys.size()-1)]
	var dt=b[0]-a[0]
	var v=clampf((t-a[0])/dt,0.,1.)
	var s=1.-v
	var answer=[]
	for k in range(1,a.size()):
		var x=(b[k]-a[k])/dt
		var l=(a[k]-before[k])/maxf(.0001,a[0]-before[0])
		var h=(after[k]-b[k])/maxf(.0001,after[0]-b[0])
		var d0=2.*l*x/(l+x) if l*x>0 else 0.
		var d1=2.*x*h/(x+h) if x*h>0 else 0.
		answer.append(lerpf(a[k],b[k],v*v*(3.-2.*v))+dt*v*s*(s*d0-v*d1))
	return answer
func sample_point(s,a,b,u,v,part,sig):
	vs.append(Vector3(s,a,b))
	uv.append(Vector2(u,v));region.append(Vector2(part,sig))
func quad(n:int):
	var j=vs.size()-1
	indices.append_array(PackedInt32Array([j-n-1,j-n,j,j,j-1,j-n-1]))
func build():
	name="GreatWhale"
	for j in ROWS+1:
		var s=pow(float(j)/ROWS,1.21)
		var dim=at(PROFILE,s)
		for i in AROUND+1:
			var r=TAU*i/AROUND
			sample_point(s,dim[2]+dim[0]*cos(r),dim[1]*sin(r),s,r,.0,.0)
			if i>0 and j>0:quad(AROUND+1)
	for sig in [-1.,1.]:
		for part in [1.,2.]:
			for u in 40:
				var t=u/39.
				var wing=sin(PI*t)
				for j in 13:
					var v=j/6.-1.
					var w=(1.-v*v)*wing
					if part==1.:
						sample_point(.262+.332*pow(t,1.23)+.069*v*sin(PI*(t+.12)),-.05-.123*wing+.148*v*wing+.079*w,sig*(.374+t*.897+.173*wing),t,v,part,sig)
					else:
						sample_point(.911+.234*t+.078*v*sin(PI*(t+.135)),-.023+.092*v*wing+.047*w,sig*(.053+t*.715),t,v,part,sig)
					if j>0 and u>0:quad(13)
	# Curved dorsal tip tapering to a point, pitched into the tail current.
	for j in 22:
		var r=j/21.
		var base=.487+r*.225
		var dim=at(PROFILE,base)
		for i in 9:
			var u=i/8.
			sample_point(base+.074*u,dim[0]+dim[2]-.05+u*pow(maxf(0.,sin(r*PI)),1.74)*.169,.01*sin(PI*r),r,2.*u-1.,3.,.0)
			if i>0 and j>0:quad(9)
	var arrays=[]
	arrays.resize(Mesh.ARRAY_MAX)
	arrays[Mesh.ARRAY_VERTEX]=vs
	arrays[Mesh.ARRAY_TEX_UV]=uv
	arrays[Mesh.ARRAY_TEX_UV2]=region
	arrays[Mesh.ARRAY_INDEX]=indices
	var creature=ArrayMesh.new()
	creature.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,arrays)
	mesh=creature
	tide_material.shader=preload("res://shaders/leviathan.gdshader")
	tide_material.render_priority=-4
	material_override=tide_material
	cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	custom_aabb=AABB(Vector3(-6,-4,-3),Vector3(9,9,6))
	visible=false
func travel(t,start,aim,dir,ground,weight):
	visible=t>=122. and t<324. and weight>.001
	if not visible:return
	var k=at(PATH,t)
	var v=deg_to_rad(k[3])
	var bank=deg_to_rad(k[5])
	var forward=Vector3(dir*cos(v),sin(v),.0)
	var normal=Vector3(-dir*sin(v),cos(v),.0)
	var s=maxf(.01,k[4])*1.942
	basis=Basis(forward,normal,Vector3.BACK).scaled(Vector3.ONE*s)
	var q=smoothstep(185.,278.,t)
	var ahead=(aim.x-start.x)*dir
	var length_scale=lerpf(1.,maxf(1.,ahead/3.42),smoothstep(165.,229.,t))
	var extra=(ahead-3.416*length_scale)*q
	# Keep the rising silhouette behind the player, swing into the plane of
	# combat only at the end and stop exactly at the target's projected feet.
	var arc=smoothstep(172.,214.,t)*(1.-smoothstep(255.,286.,t))
	position=Vector3(start.x+dir*(k[0]*length_scale+extra),lerpf(start.y,ground,q)+k[1]+.56*arc,k[2]-.93*arc)
	tide_material.set_shader_parameter("bank",bank)
	tide_material.set_shader_parameter("ground",ground)
	tide_material.set_shader_parameter("tick",t)
	tide_material.set_shader_parameter("opacity",weight)
