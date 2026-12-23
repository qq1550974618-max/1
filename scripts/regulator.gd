extends Node3D
# Pendant in three moving gimbals. Relief on the glass is procedural.
var shell
var dial
var spokes=[]
var stone
var glass
func put(parent,m,mat):
	var o=MeshInstance3D.new()
	o.mesh=m;o.material_override=mat
	o.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	parent.add_child(o)
	return o
func metal(hue,shimmer):
	var m=StandardMaterial3D.new()
	m.albedo_color=Color(hue)
	m.metallic=.79
	m.roughness=.27
	m.emission_enabled=true
	m.emission=Color(shimmer)
	m.emission_energy_multiplier=.57
	return m
func hoop(parent,r,w,mat):
	var t=TorusMesh.new()
	t.inner_radius=r-w;t.outer_radius=r+w
	t.rings=58;t.ring_segments=10
	return put(parent,t,mat)
func _ready():
	visible=false
	var gold=metal("f8c760","b17537")
	var deep=metal("3b1b38","441820")
	var pearl=metal("f6dcb1","eba660")
	shell=Node3D.new()
	add_child(shell)
	for i in 3:
		var arm=Node3D.new();shell.add_child(arm)
		var h=hoop(arm,.784-.164*i,.026 if i!=1 else .046,gold if i!=1 else deep)
		h.rotation.x=PI*.5
		spokes.append(arm)
	for i in 12:
		var t=TAU*i/12.
		var n=Node3D.new();spokes[0].add_child(n)
		n.rotation.z=t
		var major=i%3==0
		var h=.286 if major else .084
		var needle=CylinderMesh.new()
		needle.radial_segments=4
		needle.height=h;needle.top_radius=.001;needle.bottom_radius=.089 if major else .038
		var spike=put(n,needle,pearl if major else gold)
		spike.position.y=.784+h*.5
		if major:
			var inset=put(n,needle,deep);inset.position=Vector3(.0,.867,.033)
			inset.scale=Vector3(.676,.739,.693)
			var bead=hoop(n,.069,.021,pearl)
			bead.position.y=.704;bead.rotation.x=PI*.5
	stone=StandardMaterial3D.new()
	stone.albedo_color=Color("87102e")
	stone.emission_enabled=true
	stone.emission=Color("f32344")
	stone.emission_energy_multiplier=1.55
	stone.roughness=.23
	var ruby=SphereMesh.new()
	ruby.radius=.223;ruby.height=.533;ruby.radial_segments=12;ruby.rings=6
	put(shell,ruby,stone).position.z=.042
	var pane=QuadMesh.new()
	pane.size=Vector2.ONE*1.921
	glass=ShaderMaterial.new()
	glass.shader=preload("res://shaders/orrery.gdshader")
	glass.render_priority=9
	dial=put(shell,pane,glass)
	dial.position.z=.051
func pose(p,t,scale1,attack,cyan):
	visible=scale1>.006
	if not visible:return
	position=p
	shell.scale=Vector3.ONE*scale1
	shell.rotation=Vector3(.14*cos(t*5.443),.166*sin(t*4.362),.191*sin(t*5.533))
	spokes[0].rotation.z=t*1.981
	spokes[1].rotation.y=t*3.971
	spokes[2].rotation.x=t*5.133
	glass.set_shader_parameter("t",t)
	glass.set_shader_parameter("pulse",attack)
	glass.set_shader_parameter("blue",cyan)
	stone.albedo_color=Color("204b79") if cyan else Color("87102e")
	stone.emission=Color("51dfff") if cyan else Color("f32344")
	stone.emission_energy_multiplier=1.56+1.211*attack
