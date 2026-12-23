extends Node3D
const F=preload("res://scripts/forge.gd")
const Atelier=preload("res://scripts/silver_mesh.gd")
const Hair=preload("res://shaders/moonhair.gdshader")
const Face=preload("res://shaders/face.gdshader")
var mats=[]
var portrait
var loose=[]
var trailing=[]
var ears=[]
var strands=[]
func china(value,pink=.0,anchor=Vector3.ZERO):
	var ink=F.shader(Hair,{"luma":value,"pink":pink,"root":anchor})
	ink.next_pass=F.shader(preload("res://shaders/ink.gdshader"),{"width":.42 if pink<.1 else .27,"color":Color("78678f") if pink<.1 else Color("b47883")})
	mats.append(ink)
	return ink
func group_paint(root):
	return {"silk":china(1.,.0,root),"shade":china(.783,.0,root),"cream":china(1.098,.0,root),"petal":china(.96,.92,root)}
func setup(g):
	name="Head"
	portrait=F.shader(Face,{"reference":preload("res://prints/silver_model.png")})
	portrait.next_pass=F.shader(preload("res://shaders/ink.gdshader"),{"width":.72,"color":Color("9d5362")})
	var ear=F.shader(preload("res://shaders/auricle.gdshader"),{})
	mats.append(ear)
	var palette={"silk":china(1.),"cream":china(1.119),"shade":china(.766),"petal":china(.96,.92),"face":portrait,"skin":ear}
	Atelier.bind_group(self,"head",palette)
	for i in 3:
		var paint=group_paint(Vector3(0,66,0))
		loose.append(Atelier.joint(self,Vector3(0,66,0),"bob"+str(i),paint))
		trailing.append(paint.values())
	for i in 2:
		var f=i*2-1
		var suffix="L" if not i else "R"
		ears.append(Atelier.joint(self,Vector3(f*50,45,0),"ear"+suffix,group_paint(Vector3(f*50,45,0))))
		strands.append(Atelier.joint(self,Vector3(75*f,1,33),"strand"+suffix,group_paint(Vector3(75*f,1,33))))
func react(t,blink,hurt,pace,turn,lean,glance,step_phase=.0):
	for m in mats:m.set_shader_parameter("flash",hurt)
	portrait.set_shader_parameter("hurt",hurt)
	portrait.set_shader_parameter("eyelid",blink)
	portrait.set_shader_parameter("glance",glance)
	for i in 3:
		# The scalp stays attached even at the fastest change of facing.
		var phase=2.*step_phase-.56-.71*i
		var gust=clampf(turn,-8.,8.)
		var drift=.009*sin(t*3.6-.83*i)+pace*(.059+.012*i+.029*sin(phase))
		var pitch=clampf(drift-.082*lean,-.064,.132)
		var yaw=gust*(.005+.0011*i)+.009*sin(t*3.1-i)
		var bank=.013*sin(t*4.35+i*1.18)+pace*.012*sin(step_phase-.61*i)
		var bias=Vector3(pitch,yaw,bank)
		if t==.0 and pace==.0:bias=Vector3.ZERO
		for mat in trailing[i]:
			mat.set_shader_parameter("bob_bend",bias)
			mat.next_pass.set_shader_parameter("bob_bend",bias)
	for i in 2:
		var f=i*2-1
		ears[i].rotation.z=f*(.019*sin(2.*t+i)+.127*pow(maxf(0.,sin(4.1*t-.83*i)),24.))
		strands[i].rotation=Vector3(.025*sin(t*3.9+i)-.12*pace-.29*lean,-.013*turn,.037*sin(t*4.93+i)+.008*turn)
