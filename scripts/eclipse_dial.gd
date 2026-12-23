extends MeshInstance3D
# The front surface is continuous while assembling. Distinct indexed
# sections allow the rim and inner glass to split in depth on the fourth hit.
const F=preload("res://scripts/forge.gd")
const ARIA=preload("res://scripts/aria.gd")
const RADII=[.0,.299,.605,.768,1.018]
const SECTIONS=[9,14,17,24]
func _ready():
	var vertices=PackedVector3Array()
	var uv=PackedVector2Array()
	var uv2=PackedVector2Array()
	var idx=PackedInt32Array()
	for ring in 4:
		var slices=SECTIONS[ring]
		var step=TAU/slices
		var detail=ceili(192./slices)
		for i in slices:
			var center=(i+.5)*step+.319*ring
			var begin=vertices.size()
			for k in detail+1:
				var turn=center+step*(k/float(detail)-.5)
				for side in 2:
					var radius=RADII[ring+side]
					var v=Vector3(cos(turn),sin(turn),.0)*radius
					vertices.append(v)
					uv.append(Vector2(v.x,v.y))
					uv2.append(Vector2(center,ring))
				if k==detail:continue
				var j=begin+k*2
				idx.append_array(PackedInt32Array([j,j+1,j+3,j,j+3,j+2]))
	var surfaces=[]
	surfaces.resize(Mesh.ARRAY_MAX)
	surfaces[Mesh.ARRAY_VERTEX]=vertices
	surfaces[Mesh.ARRAY_TEX_UV]=uv
	surfaces[Mesh.ARRAY_TEX_UV2]=uv2
	surfaces[Mesh.ARRAY_INDEX]=idx
	mesh=ArrayMesh.new()
	mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,surfaces)
	material_override=F.shader(preload("res://shaders/eclipse_dial.gdshader"),{"grain":preload("res://prints/grain.png")})
	material_override.render_priority=-8
	cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	layers=1
	custom_aabb=AABB(Vector3(-4.,-4.,-4.),Vector3(8.,8.,8.))
	visible=false

func reveal(cam,foot,sec,dir,level,scale1):
	visible=sec>2.684 and sec<5.842
	if not visible:return
	var build=smoothstep(2.731,3.926,sec)
	var push=smoothstep(4.179,4.682,sec)
	var expand=smoothstep(ARIA.FINISH,5.42,sec)
	var accent=.0
	for hit in ARIA.KISSES:
		accent+=smoothstep(hit-.114,hit,sec)*(1.-smoothstep(hit+.02,hit+.334,sec))
	var r=scale1*(1.432+build*.714+.104*accent-.183*push+.807*expand)
	var rest=Basis(Vector3.UP,dir*(.262-.453*build+.329*push))*Basis(Vector3.RIGHT,-.07-.072*expand)
	var origin=foot+Vector3(.0,level+.489+.557*build+.32*expand,.0)
	# Keep the inlaid moon behind the real actors throughout the camera arc.
	origin-=cam.basis.z*2.289
	global_transform=Transform3D(rest.scaled(Vector3.ONE*r),origin)
	material_override.set_shader_parameter("sec",sec)
	material_override.set_shader_parameter("side",dir)
	material_override.set_shader_parameter("pulse",accent)
