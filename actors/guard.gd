extends CharacterBody3D

signal defeated(attacker)
enum State { PATROL, ALERT, ENGAGE, SEARCH, FALLEN }
var state := State.PATROL
var team := 1
var callsign := ""
var roster := []
var arena := false
var sound
var target
var home: Vector3
var memory: Vector3
var health := 100
var clock := 0.
var scan := 0.
var cooldown := 0.
var lost := 0.
var shield := 0.
var model := preload("res://models/soldier.gd").new()
var lane := 0.
var routes
var veteran := false
var destination: Vector3
var path := PackedVector2Array()
var refresh := 0.
var shelter := 0.
var recovery := 0.
var hideout: Vector3
var leg := 0

func _ready():
	preload("res://models/kit.gd").actor(self)
	model.team = team
	add_child(model)
	respawn(position)

func respawn(point: Vector3):
	position = point
	home = point
	lane = signf(point.x)*randf_range(4,15)
	leg = 0
	refresh = 0
	recovery = 0
	shelter = 0
	path.clear()
	destination = Vector3(lane,0,point.z*.37)
	clock = randf()*TAU
	velocity = Vector3.ZERO
	target = null
	state = State.PATROL
	health = 100
	collision_layer = 1
	shield = 1.25 if arena else 0.
	model.reset_pose()

func choose_target():
	var best := (25. if veteran else 21.) if arena else 26.
	var selected = null
	for other in roster:
		if other.team==team or other.health<=0 or other.shield>0:
			continue
		var point: Vector3 = other.position+Vector3.UP*1.03
		var distance := position.distance_to(point)
		if distance>=best:
			continue
		var ray := PhysicsRayQueryParameters3D.create(position+Vector3.UP*1.44,point,1,[get_rid()])
		if get_world_3d().direct_space_state.intersect_ray(ray).get("collider")==other:
			selected = other
			best = distance
	return selected

func seek_shelter():
	var space := get_world_3d().direct_space_state
	var closest := INF
	for index in 18:
		var point := position+Vector3.RIGHT.rotated(Vector3.UP,index*2.4)*(3+index*.36)
		var cell: Vector2i = routes.nearest(point)
		point = Vector3(cell.x,preload("res://world/land.gd").height(cell.x,cell.y),cell.y)
		var distance := position.distance_to(point)
		if distance>=closest:
			continue
		var ray := PhysicsRayQueryParameters3D.create(point+Vector3.UP*1.24,memory+Vector3.UP,1,[get_rid()])
		if space.intersect_ray(ray).get("collider") is StaticBody3D:
			closest = distance
			hideout = point
	if closest<INF:
		shelter = 1.35+closest/4
		refresh = 0
	recovery = randf_range(5.,8.)

func waypoint(goal: Vector3) -> Vector3:
	if refresh<=0:
		path = routes.path(position,goal)
		refresh = randf_range(.65,1.1)
	var here := Vector2(position.x,position.z)
	while path.size() and here.distance_to(path[0])<.52:
		path.remove_at(0)
	if path.is_empty():
		return goal
	return Vector3(path[0].x,0,path[0].y)

func _physics_process(delta):
	if health<=0:
		return
	clock += delta
	refresh -= delta
	recovery -= delta
	shelter -= delta
	scan -= delta
	shield -= delta
	cooldown -= delta
	if scan<=0:
		scan = randf_range(.13,.21)
		var seen = choose_target()
		if seen!=null:
			memory = seen.position
			lost = 0
			if target==null:
				state = State.ALERT
				cooldown = maxf(cooldown,.52 if arena else 1.1)
				if veteran:
					cooldown = .3
			elif cooldown<=0 and shelter<=0:
				state = State.ENGAGE
				model.fire()
				sound.play("report",position+Vector3.UP)
				if randf()<(.76 if veteran else (.57 if arena else .53)):
					seen.damage(26 if arena else 9,self)
				cooldown = randf_range(.42,.76) if arena else randf_range(.95,1.55)
		else:
			lost += scan
			state = State.SEARCH if target!=null or (state==State.SEARCH and lost<3.) else State.PATROL
		target = seen
	var goal := home+Vector3(sin(clock*.6)*2.6,0,0)
	if arena:
		if Vector2(destination.x-position.x,destination.z-position.z).length()<2.1:
			leg += 1
			destination = Vector3(randf_range(-13,13),0,(-1 if team==0 else 1)*(24 if leg%2 else -18))
			refresh = 0
		goal = destination
	if state==State.SEARCH:
		goal = memory
	elif target!=null:
		goal = position+Vector3(sin(clock*1.6)*1.6,0,cos(clock)*.56)
	if arena:
		if shelter>0:
			goal = waypoint(hideout)
		elif target==null:
			goal = waypoint(goal)
	var offset := (goal-position)*Vector3(1,0,1)
	var facing := offset if target==null else (memory-position)*Vector3(1,0,1)
	if facing.length()>.05:
		rotation.y = lerp_angle(rotation.y,atan2(-facing.x,-facing.z),minf(1,delta*10))
	var motion := (offset*5.5).limit_length(4.35 if veteran else 3.9) if arena else offset.limit_length(1.65)
	if is_on_wall():
		motion.x += -2.7 if position.x>0 else 2.7
	velocity = Vector3(motion.x,velocity.y-delta*16,motion.z)
	move_and_slide()
	model.animate(delta,Vector2(velocity.x,velocity.z).length())

func damage(amount: int,attacker=null):
	if health<=0 or shield>0 or (attacker!=null and attacker.team==team):
		return
	health = maxi(0,health-amount)
	if arena and health>0 and recovery<=0 and attacker!=null and (veteran or health<60):
		memory = attacker.position
		seek_shelter()
	model.hit(health==0)
	if health==0:
		state = State.FALLEN
		collision_layer = 0
		defeated.emit(attacker)
	elif state==State.PATROL and attacker!=null:
		memory = attacker.position
		state = State.SEARCH
		lost = 0
