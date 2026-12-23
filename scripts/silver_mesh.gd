extends RefCounted
# The original rests in Blender, indexed here by bone space and material.
const Source=preload("res://prints/lise.glb")
const F=preload("res://scripts/forge.gd")
static var library={}
static func load_shapes():
	if not library.is_empty():return
	var model=Source.instantiate()
	for child in model.find_children("*","MeshInstance3D",true,false):
		if child.mesh:
			var key=String(child.name)
			library[key]=child.mesh
	model.free()
	assert(library.has("head__face"),"The editable character model has not been imported.")
static func surface(parent,key,material):
	load_shapes()
	var ob=F.put(parent,library[key],material)
	ob.name=key
	ob.extra_cull_margin=.49
	return ob
static func bind_group(parent,marker,palette):
	load_shapes()
	for key in library:
		if key.begins_with(marker+"__"):
			surface(parent,key,palette[key.split("__")[1]])
static func joint(parent,at,key,palette):
	var j=F.joint(parent,at)
	j.name=key
	bind_group(j,key,palette)
	return j
