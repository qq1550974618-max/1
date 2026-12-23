extends "res://scripts/brocade.gd"
func _ready():
	super()
	material_override.shader=preload("res://shaders/vapour.gdshader")
	material_override.set_shader_parameter("dist",preload("res://prints/grain.png"))
	material_override.render_priority=0
func whirl(p,x,y,op,col,t,spin=.0,ground=false,mode=2):
	if op<.003 or x<.001 or y<.001:return
	begin(col+mode*10,t)
	var dx=Vector3(cos(spin),sin(spin),.0)*x
	var dy=Vector3(-sin(spin),cos(spin),.0)*y
	if ground:dx=Vector3.RIGHT*x;dy=Vector3.BACK*y
	pair(p-dx-dy,p-dx+dy,.0,op)
	pair(p+dx-dy,p+dx+dy,1.,op)
