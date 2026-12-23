extends RefCounted

static var paints := {}
static var wear: NoiseTexture2D

static func part(parent: Node3D, at: Vector3, dims: Vector3, tint: String, form := "box", solid := false) -> MeshInstance3D:
	var piece := MeshInstance3D.new()
	if form == "round":
		var oval := SphereMesh.new()
		oval.radial_segments = 12
		oval.rings = 7
		oval.height = 1
		piece.mesh = oval
	elif form == "tube":
		var pipe := CylinderMesh.new()
		pipe.height = 1
		pipe.radial_segments = 12
		piece.mesh = pipe
	else:
		piece.mesh = BoxMesh.new()
	if not paints.has(tint):
		if wear==null:
			wear = NoiseTexture2D.new()
			wear.noise = FastNoiseLite.new()
			wear.noise.frequency = .092
			wear.seamless = true
		var paint := ShaderMaterial.new()
		paint.shader = preload("res://materials/finish.gdshader")
		paint.set_shader_parameter("wear",wear)
		paint.set_shader_parameter("tint",Color(tint))
		paint.set_shader_parameter("equipment",tint in ["24282a","393e3c","101418","424a46"])
		paints[tint] = paint
	piece.material_override = paints[tint]
	parent.add_child(piece)
	piece.position = at
	piece.scale = dims
	if solid:
		block(parent,at,dims)
	return piece

static func block(parent: Node3D, at: Vector3, dims: Vector3):
	var body := StaticBody3D.new()
	parent.add_child(body)
	body.position = at
	var collider := CollisionShape3D.new()
	var box := BoxShape3D.new()
	box.size = dims
	collider.shape = box
	body.add_child(collider)

static func actor(body: CharacterBody3D) -> CollisionShape3D:
	var collider := CollisionShape3D.new()
	var capsule := CapsuleShape3D.new()
	capsule.radius = .34
	capsule.height = 1.8
	collider.shape = capsule
	body.add_child(collider)
	collider.position.y = .9
	body.floor_snap_length = .35
	return collider
