extends Node3D

const Kit = preload("res://models/kit.gd")
var source
var travel: Vector3
var life := 1.35
var kind := 0
var wave := 0

func launch(actor,variant := 0):
	kind = variant
	source = actor
	top_level = true
	global_position = actor.eye.global_position
	travel = -actor.eye.global_basis.z*15+Vector3.UP*4
	Kit.part(self,Vector3.ZERO,Vector3.ONE*.21,"454e4b","round")
	Kit.part(self,Vector3.ZERO,Vector3(.224,.055,.224),["f7a641","96babe","ba4934"][kind],"tube")
	actor.item.position.y -= .19

func _physics_process(delta: float):
	life -= delta
	travel.y -= 16*delta
	var next := position+travel*delta
	var ray := PhysicsRayQueryParameters3D.create(position,next,1,[source.get_rid()])
	var contact = get_world_3d().direct_space_state.intersect_ray(ray)
	if not contact.is_empty():
		position = contact.position+contact.normal*.09
		travel = travel.bounce(contact.normal)*.35
	else:
		position = next
	rotate_x(delta*9)
	if life<=0:
		explode()

func explode():
	set_physics_process(false)
	wave += 1
	for part in get_children():
		if part is MeshInstance3D:
			part.hide()
	burst()
	if kind==1 and wave==1:
		create_tween().tween_callback(explode).set_delay(.65)
	else:
		create_tween().tween_callback(queue_free).set_delay(3.)

func burst():
	source.sound.play("boom",position)

	if source.duel != null:
		source.duel.explosive_hit(global_position,kind)
	else:
		for actor in get_tree().get_nodes_in_group("arena_bots"):
			if actor.team==source.team or actor.health<=0:
				continue
			var point: Vector3 = actor.position+Vector3.UP
			if position.distance_to(point)<[6.,6.5,9.][kind]:
				var ray := PhysicsRayQueryParameters3D.create(position,point)
				if get_world_3d().direct_space_state.intersect_ray(ray).get("collider")==actor:
					actor.damage([110,70,105][kind],source)
	var light := OmniLight3D.new()
	add_child(light)
	light.light_color = Color("ff9731")
	light.omni_range = 11
	light.light_energy = 14
	var tween := create_tween().set_parallel()
	tween.tween_property(light,"light_energy",0.,.42)
	for ember in [true,false]:
		var spray := CPUParticles3D.new()
		add_child(spray)
		spray.global_rotation = Vector3.ZERO
		spray.one_shot = true
		spray.explosiveness = .96
		spray.amount = 62 if ember else 29
		spray.lifetime = .72 if ember else 2.8
		spray.direction = Vector3.UP
		spray.spread = 84.
		spray.gravity = Vector3.DOWN*14 if ember else Vector3(.31,.62,0)
		spray.initial_velocity_min = 3. if ember else .32
		spray.initial_velocity_max = 11. if ember else 1.42
		spray.scale_amount_min = .025 if ember else 1.25
		spray.scale_amount_max = .09 if ember else 2.7
		spray.mesh = QuadMesh.new()
		var paint := StandardMaterial3D.new()
		paint.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		paint.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		paint.billboard_mode = BaseMaterial3D.BILLBOARD_ENABLED
		paint.vertex_color_use_as_albedo = true
		var haze := GradientTexture2D.new()
		haze.fill = GradientTexture2D.FILL_RADIAL
		haze.fill_from = Vector2(.5,.5)
		haze.fill_to = Vector2(1,.5)
		haze.gradient = Gradient.new()
		haze.gradient.colors = PackedColorArray([Color.WHITE,Color(1,1,1,0)])
		paint.albedo_texture = haze
		spray.mesh.material = paint
		spray.color_ramp = Gradient.new()
		spray.color_ramp.colors = PackedColorArray([Color(5,2,.4),Color(1,.25,.03,0)]) if ember else PackedColorArray([Color(.19,.16,.13,.82),Color(.46,.43,.39,0)])
		spray.emitting = true
	tween.chain().tween_callback(light.queue_free)
