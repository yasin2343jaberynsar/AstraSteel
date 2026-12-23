extends Node3D

signal fired

const Kit = preload("res://models/kit.gd")
var owner_actor
var ammo := 28
var reserve := 112
var delay := 0.
var loading := 0.
var kick := 0.
var sway := Vector2.ZERO
var flash := OmniLight3D.new()
var mark := 0.
var slot := 0
const LABELS := ["SABLE","SWIFT","ONYX","TERN","VISTA","COBALT","ATLAS","ECLIPSE"]
const CAPACITY := [28,40,12,32,18,45,60,14]
const POWER := [34,26,69,42,78,39,51,110]
const INTERVAL := [.14,.092,.24,.13,.21,.1,.115,.23]
const COLORS := ["393e3c","485b69","85684a","62654a","403b3c","384855","534939","24282a"]

func refill():
	ammo = CAPACITY[slot]
	reserve = ammo*4
	loading = 0
	delay = 0
	flash.light_energy = 0

func _ready():
	refill()
	position = Vector3(.19,-.19,-.36)
	var dark := "24282a"
	Kit.part(self,Vector3.ZERO,Vector3(.095,.116,.45),COLORS[slot])
	for side in [-1,1]:
		for index in 4:
			Kit.part(self,Vector3(side*.048,.034,.13-index*.08),Vector3(.008,.012,.012),"676d69","tube").rotation.z = PI/2
			Kit.part(self,Vector3(side*.051,-.021,.138-index*.013),Vector3(.005,.026,.006),"24282a").rotation.x = -.22
		Kit.part(self,Vector3(side*.046,.062,-.032),Vector3(.014,.018,.397),dark,"tube").rotation.x = PI/2
	for finger in 4:
		Kit.part(self,Vector3(-.072,.002,-.234-finger*.027),Vector3(.062,.078,.032),"494134","round").rotation.z = -.35
	if slot>=3:
		scale.z = [.8,1.22,.93,1.09,1.33][slot-3]
		Kit.part(self,Vector3(0,.007,-.35),Vector3(.108,.11,.30),COLORS[slot],"tube").rotation.x = PI/2
		for index in slot:
			Kit.part(self,Vector3(0,.007,-.23-index*.038),Vector3(.119,.013,.119),dark,"tube").rotation.x = PI/2
		if slot in [4,7]:
			for index in 12:
				var angle := TAU*index/12
				Kit.part(self,Vector3(.059*sin(angle),.124+.059*cos(angle),.045),Vector3(.036,.022,.159),dark).rotation.z = -angle
		elif slot==6:
			Kit.part(self,Vector3(0,-.118,-.108),Vector3(.2,.2,.15),COLORS[slot],"round")
	Kit.part(self,Vector3(0,.046,-.285),Vector3(.084,.058,.36),dark)
	Kit.part(self,Vector3(0,-.12,-.11),Vector3(.073,.22,.11),dark).rotation.x = .23
	Kit.part(self,Vector3(0,.018,-.51),Vector3(.036,.22,.036),dark,"tube").rotation.x = PI/2
	for index in 24:
		Kit.part(self,Vector3(0,.078,.15-index*.024),Vector3(.078,.012,.013),dark)
	for signum in [-1,1]:
		Kit.part(self,Vector3(signum*.043,.124,.032),Vector3(.012,.082,.052),dark)
		for index in 7:
			Kit.part(self,Vector3(signum*.049,.014,-.02-index*.029),Vector3(.006,.025,.016),"101418")
	Kit.part(self,Vector3(0,.166,.032),Vector3(.098,.012,.052),dark)
	Kit.part(self,Vector3(-.115,-.133,-.056),Vector3(.136,.137,.59),"565840","round").rotation = Vector3(.32,-.38,0)
	Kit.part(self,Vector3(-.038,-.034,-.269),Vector3(.148,.126,.186),"312e28","round")
	add_child(flash)
	if slot==1:
		scale = Vector3(.84,.93,.68)
		Kit.part(self,Vector3(0,-.062,-.27),Vector3(.105,.135,.185),"485b69")
	if slot==2:
		scale.z = 1.18
		Kit.part(self,Vector3(0,.005,-.44),Vector3(.119,.09,.43),"85684a")
		for side in [-1,1]:
			Kit.part(self,Vector3(.059*side,.119,.04),Vector3(.038,.136,.14),dark,"round")
	flash.position.z = -.64
	flash.light_color = Color("ffab53")
	flash.omni_range = 3
	flash.light_energy = 0
	for child in get_children():
		if child is MeshInstance3D:
			child.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF

func reload_clip():
	if ammo<CAPACITY[slot] and reserve>0 and loading<=0:
		loading = 1.75
		owner_actor.sound.play("click",global_position)

func tick(delta: float,bob: float,running: bool):
	delay -= delta
	mark -= delta
	kick = move_toward(kick,0,delta*7)
	flash.light_energy = maxf(0,flash.light_energy-delta*135)
	sway = sway.lerp(Vector2.ZERO,minf(delta*8,1))
	var focus := Input.is_action_pressed("focus")
	var rest := Vector3(0,-.124,-.39) if focus else Vector3(.19,-.19,-.36)
	position = position.lerp(rest+Vector3(sway.x+bob,sway.y+absf(bob),kick*.064),minf(delta*23,1))
	rotation.x = kick*.068-.66*sin(loading*PI/1.75)-(.35 if running else 0.)
	rotation.z = -.56*sin(loading*PI/1.75)
	if loading>0:
		loading = maxf(0,loading-delta)
		if loading==0:
			var count := mini(CAPACITY[slot]-ammo,reserve)
			reserve -= count
			ammo += count
			owner_actor.sound.play("click",global_position)
	elif Input.is_action_pressed("fire") and not running and delay<=0:
		if ammo>0:
			fire()
		else:
			reload_clip()

func fire():
	fired.emit()
	delay = INTERVAL[slot]
	ammo -= 1
	kick = 1
	flash.light_energy = 5
	owner_actor.sound.play("report",global_position)
	var camera: Camera3D = get_parent()
	var origin := camera.global_position
	var spread := .002 if Input.is_action_pressed("focus") else .007
	var direction := camera.global_basis*Vector3(randf_range(-spread,spread),randf_range(-spread,spread),-1)
	var query := PhysicsRayQueryParameters3D.create(origin,origin+direction*130,1,[owner_actor.get_rid()])
	var contact := get_world_3d().direct_space_state.intersect_ray(query)
	camera.rotation.x = minf(1.43,camera.rotation.x+[.008,.005,.022,.009,.017,.006,.012,.025][slot])
	if contact.is_empty():
		return
	if contact.collider.has_method("damage") and contact.collider.team!=owner_actor.team and contact.collider.shield<=0:
		contact.collider.damage(POWER[slot],owner_actor)
		mark = .14
		return
	owner_actor.sound.play("impact",contact.position)
	var dust := Kit.part(owner_actor.get_parent(),contact.position,Vector3.ONE*.09,"c5ad84","round")
	var puff := dust.create_tween()
	puff.tween_property(dust,"position",contact.position+contact.normal*.25+Vector3.UP*.16,.14)
	puff.tween_callback(dust.queue_free)
