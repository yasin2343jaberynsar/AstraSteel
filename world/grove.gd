extends Node3D

const Land = preload("res://world/land.gd")
const Kit = preload("res://models/kit.gd")
var rng := RandomNumberGenerator.new()

func _ready():
	rng.seed = 773
	for trees in [true,false]:
		for variant in 4:
			var placements: Array[Transform3D] = []
			for index in (540 if trees else 5300):
				var span := 98 if trees else 44
				var point := Vector3(rng.randf_range(-span,span),0,rng.randf_range(-span,span))
				if trees and absf(point.x)<17 and absf(point.z)<64:
					continue
				if absf(point.x+sin(point.z*.09)*1.65)<2.8:
					continue
				point.y = Land.height(point.x,point.z)-.05
				var factor := rng.randf_range(.63,1.37)
				placements.append(Transform3D(Basis(Vector3.UP,rng.randf()*TAU).scaled(Vector3.ONE*factor),point))
				if trees and absf(point.x)<34 and absf(point.z)<65:
					Kit.block(self,point+Vector3.UP*2,Vector3(.36,5,.36)*factor)
			var batch := MultiMesh.new()
			batch.transform_format = MultiMesh.TRANSFORM_3D
			batch.mesh = plant(trees)
			batch.instance_count = placements.size()
			for index in placements.size():
				batch.set_instance_transform(index,placements[index])
			var cluster := MultiMeshInstance3D.new()
			cluster.multimesh = batch
			if not trees:
				cluster.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			add_child(cluster)

func plant(tree: bool) -> ArrayMesh:
	var mesh := SurfaceTool.new()
	mesh.begin(Mesh.PRIMITIVE_TRIANGLES)
	var paint := ShaderMaterial.new()
	paint.shader = preload("res://materials/foliage.gdshader")
	paint.set_shader_parameter("spruce",tree)
	mesh.set_material(paint)
	for index in (160 if tree else 12):
		var axis := Vector3.RIGHT.rotated(Vector3.UP,index*2.4)
		var side := axis.cross(Vector3.UP)
		var base := Vector3.UP*(1.4+index*.056) if tree else axis*rng.randf()*.19
		var length := (1.-index/170.)*rng.randf_range(1.4,2.65)
		var tip := base+axis*length-Vector3.UP*.68 if tree else base+axis*.14+Vector3.UP*rng.randf_range(.2,.54)
		var shade := Color("39472e") if tree else Color("95874c")
		var width := .42*length if tree else .024
		if tree and index<10:
			base = axis*.19-Vector3.UP
			tip = Vector3.UP*10
			width = .19
			shade = Color("493e34")
		mesh.set_color(shade*rng.randf_range(.65,1.24))
		for point in [base-side*width,base+side*width,tip]:
			mesh.add_vertex(point)
		if tree and index>=10:
			for point in [base+Vector3.UP*1.56,tip+side*width*.48,tip-side*width*.48]:
				mesh.add_vertex(point)
	mesh.generate_normals()
	return mesh.commit()
