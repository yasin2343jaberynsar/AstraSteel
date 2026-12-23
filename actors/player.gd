extends CharacterBody3D

signal defeated(attacker)
var team := 0
var callsign := "YOU"
var shield := 0.
var inventory := []
var unlocked := range(8)
var stock := [0,0,0]
var selected_bomb := 0
var charges: int:
	get: return stock[0]+stock[1]+stock[2]
var toss_delay := 0.
signal hurt
var health := 100
var eye := Camera3D.new()
var item = preload("res://actors/rifle.gd").new()
var hitbox: CollisionShape3D
var stride := 0.
var sound
var duel = null
var sensitivity := .002

func _ready():
	hitbox = preload("res://models/kit.gd").actor(self)
	add_child(eye)
	eye.position.y = 1.63
	eye.near = .025
	eye.current = true
	for slot in item.LABELS.size():
		var gun = item if slot==0 else preload("res://actors/rifle.gd").new()
		gun.slot = slot
		gun.owner_actor = self
		eye.add_child(gun)
		gun.visible = slot==0
		inventory.append(gun)

func equip(slot: int):
	if not unlocked.has(slot) or item==inventory[slot]:
		return
	item.loading = 0
	item.flash.light_energy = 0
	item.hide()
	item = inventory[slot]
	item.position.y = -.45
	item.delay = .24
	item.visible = health>0

func cycle_bomb():
	for offset in stock.size():
		selected_bomb = (selected_bomb+1)%stock.size()
		if stock[selected_bomb]>0:
			break

func _unhandled_input(event):
	if health<=0:
		return
	if event is InputEventKey and event.pressed and not event.echo and event.keycode>=KEY_1 and event.keycode<=KEY_8:
		equip(event.keycode-KEY_1)
	if event is InputEventKey and event.pressed and not event.echo and event.physical_keycode==KEY_Q and charges>0:
		cycle_bomb()
	if event is InputEventKey and event.pressed and not event.echo and event.physical_keycode==KEY_G and charges>0 and toss_delay<=0:
		stock[selected_bomb] -= 1
		toss_delay = .55
		var pulse := preload("res://actors/pulse.gd").new()
		add_child(pulse)
		pulse.launch(self,selected_bomb)
		if stock[selected_bomb]==0:
			cycle_bomb()
	if event is InputEventMouseMotion:
		rotate_y(-event.relative.x*sensitivity)
		eye.rotation.x = clampf(eye.rotation.x-event.relative.y*sensitivity,-1.43,1.43)
		item.sway = (item.sway-event.relative*.00024).limit_length(.025)
	if event is InputEventKey and event.pressed and event.keycode==KEY_R:
		item.reload_clip()
	if event.is_action_pressed("jump") and is_on_floor():
		velocity.y = 5.4

func _physics_process(delta):
	if health<=0:
		return
	shield -= delta
	toss_delay -= delta
	var motion := Input.get_vector("left","right","forward","back")
	var crouch := Input.is_action_pressed("duck")
	var sprint := Input.is_action_pressed("run") and not crouch and not Input.is_action_pressed("focus")
	var speed := 2.0 if crouch else (7.0 if sprint else 4.1)
	var target := basis*Vector3(motion.x,0,motion.y)*speed
	velocity.x = move_toward(velocity.x,target.x,delta*23)
	velocity.z = move_toward(velocity.z,target.z,delta*23)
	velocity.y -= delta*16
	hitbox.shape.height = 1.2 if crouch else 1.8
	hitbox.position.y = hitbox.shape.height*.5
	move_and_slide()
	var pace := Vector2(velocity.x,velocity.z).length() if is_on_floor() else 0.
	var prior := floori(stride/PI)
	stride += pace*delta*1.93
	if floori(stride/PI)>prior:
		sound.play("step",global_position)
	eye.position.y = lerpf(eye.position.y,hitbox.shape.height-.17+sin(stride*2)*pace*.004,minf(1,delta*14))
	eye.fov = move_toward(eye.fov,49 if Input.is_action_pressed("focus") else 74,delta*140)
	item.tick(delta,cos(stride)*pace*.002,sprint and pace>4.5)

func damage(amount: int,attacker=null):
	if health<=0 or shield>0:
		return
	health = maxi(0,health-amount)
	hurt.emit()
	if health==0:
		collision_layer = 0
		item.hide()
		var drop := create_tween().set_parallel()
		drop.tween_property(eye,"position:y",.26,.65).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
		drop.tween_property(eye,"rotation:z",1.22,.78)
		defeated.emit(attacker)

func respawn(point: Vector3):
	position = point
	velocity = Vector3.ZERO
	rotation = Vector3.ZERO
	eye.rotation = Vector3.ZERO
	eye.position.y = 1.63
	health = 100
	collision_layer = 1
	shield = 1.25
	for gun in inventory:
		gun.refill()
	item.show()
