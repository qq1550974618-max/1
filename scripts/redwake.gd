extends MeshInstance3D
const F=preload("res://scripts/forge.gd")
var ink=ImmediateMesh.new()
var material
var started=false
var origin=Vector3.ZERO
var s=1.
func setup():
	mesh=ink
	material=F.shader(preload("res://shaders/redwake.gdshader"),{"grain":preload("res://prints/grain.png")})
	material_override=material
	material.render_priority=1
	cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	custom_aabb=AABB(Vector3(15,-5,-13),Vector3(75,24,26))
func clear():
	ink.clear_surfaces()
	visible=false

func begin(at,sign_x):
	origin=at
	s=sign_x
	visible=true

func vertex(point,uv,tint):
	ink.surface_set_color(tint)
	ink.surface_set_uv(uv)
	ink.surface_add_vertex(point)

func strip(a,b,c,d,u,v,rgba):
	if not started:
		ink.surface_begin(Mesh.PRIMITIVE_TRIANGLES)
		started=true
	vertex(a,Vector2(u,.0),rgba)
	vertex(b,Vector2(u,1.),rgba)
	vertex(c,Vector2(v,.0),rgba)
	vertex(c,Vector2(v,.0),rgba)
	vertex(b,Vector2(u,1.),rgba)
	vertex(d,Vector2(v,1.),rgba)

func point(x,y,z):
	return origin+Vector3(s*x,y,z)

# A tracked rising crest tears away from the horizontal cut. It travels on an oblique ring,
# with the toe near the floor and the upper curl passing behind the fighters.
func breaker(age,idx):
	if age<.0 or age>.53:return
	var shift=-idx*.223
	var l=age/.53
	var power=(1.-smoothstep(.185,.484,age))*(1. if idx==0 else .726 if idx==1 else .618)
	var ratio=[2.25,1.69,1.046][idx]
	var size=lerpf(.9 if idx==0 else .85,ratio,smoothstep(-.036,.107,age))
	var cx=.71*size+shift+age*(15.8+idx*.867)+27.*age*age
	var rx=(4.27+.068*idx+age*2.82)*size
	var ry=(2.742+age*3.77-.11*idx)*size
	var first=1.722-.072*idx-1.86*smoothstep(.095,.49,age)
	var last=.369-1.32*smoothstep(-.054,.072,age)-.334*l
	var zside=-.74+idx*.261
	var prev=Vector3.ZERO
	var inner=Vector3.ZERO
	for i in 69:
		var u=i/68.
		var a=lerpf(first,last,u)
		var x=cos(a)*rx
		var y=sin(a)*ry
		var z=zside-.874*sin(a+.218)+.516*cos(1.71*a)
		var w=pow(maxf(.0,sin(PI*u)),.743)
		var edge=point(cx+x,y-.107*x-.19*idx+.13*sin(3.1*a+age*5.),z)
		var curl=Vector3(s*(cos(a)+.232),.691*sin(a),-.17*cos(a)).normalized()
		var stretch=2.47 if idx==0 else .987 if idx==1 else 1.121
		var thin=1.01+.232*cos(a*2.92+idx)+.123*sin(a*5.39-27.*age)
		var width=maxf(.003,(1.09+age*1.98)*thin*stretch*w*sqrt(size))
		var tail=edge-curl*width
		if i>0:strip(prev,inner,edge,tail,u-1./68.,u,Color(.19*idx,1.,.3*idx,power))
		prev=edge;inner=tail

# A foreshortened rolling stroke follows the spin. The camera sees the near half and
# the far half on opposite sides of the sword, with a narrow unpainted seam.
func horizon(age,idx):
	if age<.0 or age>.431:return
	var k=float(idx)
	var sail=1.-smoothstep(.075,.382,age)
	var front=11.48+age*57.+8.1*smoothstep(-.01,.094,age)
	var from=.36+age*age*62.+.13*k
	var prev=Vector3.ZERO
	var inner=Vector3.ZERO
	for i in 59:
		var u=i/58.
		var d=lerpf(from,front,u)
		var h=(.847+.515*k+.665*age)*sin(u*PI*1.096)
		var offset=h*(1. if idx!=1 else -1.)+.047*d+.201*sin(u*7.1-17.*age+.2*k)
		var z=-.36-.918*idx+.53*cos(u*5.+age*24.)
		var edge=point(d,offset,z)
		var w=pow(maxf(.0,sin(PI*u)),.941)
		var width=(1.823 if idx==0 else .421 if idx==1 else .216)*w
		var shed=edge-Vector3(.473*s,-1. if idx==1 else 1.,.191)*width
		if i>0:strip(prev,inner,edge,shed,u-1./58.,u,Color(.09,.96,idx*.386,sail))
		prev=edge;inner=shed

func advance(age):
	started=false
	ink.clear_surfaces()
	if age>=.59:
		visible=false;return
	material.set_shader_parameter("age",age)
	for j in 3:breaker(age-.048*j,j)
	for j in 2:horizon(age-.014*j,j)
	if started:ink.surface_end()
