extends RefCounted
const MeshBook=preload("res://scripts/silver_mesh.gd")
const F=preload("res://scripts/forge.gd")
# One costume. Separate materials stay on the same source meshes in both passes.
static func palette(g):
	return {
		"skin":g.skin,"gold":g.gold,"edge":g.edge,"ivory":g.ivory,
		"wine":g.toon("75132a","391321",.106,.067),
		"ruby":g.toon("b32e48","580e2b",.136,.093),
		"belt":g.toon("494450","201c31",.142,.086),
		"shirt":g.toon("fffafe","c2b6d1",.095,.061,2.),
		"satin":g.toon("fffaff","bdaecc",.087,.07,3.),
		"collar":g.toon("f2eafd","aca0c2",.109,.018),
		"fold":g.toon("bcaabc","997d99",.01),
		"shoe":g.toon("48404d","181623",.161,.431,4.),
		"rubber":g.toon("4b4048","241b29",.12,.024),
		"sock":g.toon("fffaff","cabfd3",.08,.042,5.),
		"shine":g.toon("fffbff","c4b9d0",.01,.097)
	}
static func torso(g):
	MeshBook.bind_group(g.torso,"chest",g.palette)
	for side in [-1,1]:
		g.streamers.append(MeshBook.joint(g.torso,Vector3(4*side,156,55),"ribbon"+("L" if side<0 else "R"),g.palette))
	for i in 2:
		var m=F.shader(g.Fabric,{"kind":i})
		g.silk.append(m)
		var o=MeshBook.surface(g.stem,"overskirt__wool" if not i else "petticoat__linen",m)
		o.position.y=33. if not i else 28.
static func arm(g,s):
	var sign_name="L" if s<0 else "R"
	var shoulder=MeshBook.joint(g.stem,Vector3.ZERO,"brachium"+sign_name,g.palette)
	var cuff=MeshBook.joint(g.stem,Vector3.ZERO,"sleeve"+sign_name,g.palette)
	var palm=MeshBook.joint(g.stem,Vector3.ZERO,"palm"+sign_name,g.palette)
	for i in 4:
		MeshBook.joint(palm,Vector3(0.,-26.,10.6-7.2*i),"finger"+str(i)+sign_name,g.palette)
	MeshBook.joint(palm,Vector3(-4*s,-10,12),"thumb"+sign_name,g.palette)
	return [shoulder,cuff,palm]
static func leg(g,s):
	var sign_name="L" if s<0 else "R"
	var flesh=F.shader(preload("res://shaders/knee.gdshader"))
	var thigh=MeshBook.surface(g.stem,"leg"+sign_name+"__porcelain",flesh)
	var knee=F.joint(g.stem)
	var shin=MeshBook.joint(g.stem,Vector3.ZERO,"legStock"+sign_name,g.palette)
	MeshBook.surface(shin,"leg"+sign_name+"__stocking",g.palette.sock)
	MeshBook.surface(shin,"leg"+sign_name+"__welt",g.toon("fffafe","c9b9d2",.079,.015,6.))
	var foot=MeshBook.joint(g.stem,Vector3.ZERO,"shoe"+sign_name,g.palette)
	return [thigh,knee,shin,foot]
