extends Node

const PORT := 27944
const Grounds = preload("res://world/grounds.gd")
const Gun = preload("res://actors/rifle.gd")
var game
var peer: ENetMultiplayerPeer
var hosting := false
var active := false
var rival
var side := 0
var score := [0,0]
var hp := [100,100]
var waits := [0.,0.]
var cooling := [0.,0.]
var tick := 0.
var timeout := 0.
var address := ""

func _ready():
	game = get_parent()
	multiplayer.peer_connected.connect(connected)
	multiplayer.peer_disconnected.connect(disconnected)
	multiplayer.connection_failed.connect(failed)
	multiplayer.server_disconnected.connect(failed)

func lobby(message := ""):
	close()
	game.overlay("LAN DUEL")
	var menu = game.menu
	menu.condense()
	menu.line("HOST     /     Choose a world, then open your lobby.",22)
	menu.option(Grounds.NAMES[game.selected]+"    ›",cycle)
	menu.option("HOST  1 VS 1",host)
	menu.line("JOIN     /     Enter the host’s local IPv4 address.",22)
	var input := LineEdit.new()
	input.placeholder_text = "192.168.1.10"
	input.text = address
	input.custom_minimum_size = Vector2(550,62)
	input.add_theme_font_size_override("font_size",26)
	input.text_changed.connect(func(value): address = value.strip_edges())
	input.text_submitted.connect(func(_value): join_game())
	menu.stack.add_child(input)
	menu.option("JOIN GAME",join_game)
	menu.option("BACK",game.home)
	menu.line(message,22,menu.AMBER)

func cycle():
	game.selected = (game.selected+1)%Grounds.NAMES.size()
	game.load_map(game.selected)
	lobby()

func host():
	peer = ENetMultiplayerPeer.new()
	if peer.create_server(PORT,1)!=OK:
		lobby("Cannot open UDP 27944. Close any other hosted game.")
		return
	hosting = true
	multiplayer.multiplayer_peer = peer
	game.overlay("WAITING FOR PLAYER")
	game.menu.line(Grounds.NAMES[game.selected]+"    /    UDP 27944",24)
	var ips := PackedStringArray()
	for ip in IP.get_local_addresses():
		if "." in ip and not ":" in ip and not ip.begins_with("127."):
			ips.append(ip)
	game.menu.line("Host IPv4:  "+",  ".join(ips) if ips.size() else "Use this PC’s local IPv4 address.",26)
	game.menu.option("CANCEL",lobby)

func join_game():
	if not address.is_valid_ip_address() or ":" in address:
		lobby("Enter a valid IPv4 address.")
		return
	peer = ENetMultiplayerPeer.new()
	if peer.create_client(address,PORT)!=OK:
		lobby("Could not start a connection.")
		return
	multiplayer.multiplayer_peer = peer
	timeout = 12.
	game.overlay("CONNECTING")
	game.menu.line(address,26)
	game.menu.option("CANCEL",lobby)

func close():
	active = false
	hosting = false
	timeout = 0.
	if peer:
		multiplayer.multiplayer_peer = OfflineMultiplayerPeer.new()
		peer.close()
		peer = null

func failed():
	if peer:
		close()
		game.home()
		lobby("Connection ended. Check the address and local network.")

func disconnected(_id: int):
	failed()

func connected(id: int):
	if hosting:
		begin.rpc_id(id,game.selected)
		begin(game.selected)

func spawn(index: int) -> Vector3:
	return game.spawn_point(Vector2(0,39 if index==0 else -39))

@rpc("authority","call_remote","reliable")
func begin(index: int):
	timeout = 0.
	side = 0 if hosting else 1
	game.selected = index
	score = [0,0]
	hp = [100,100]
	waits = [0.,0.]
	cooling = [0.,0.]
	active = true
	game.deploy(false,true)

func create_rival():
	rival = preload("res://actors/rival.gd").new()
	rival.duel = self
	rival.position = spawn(1-side)
	game.field.add_child(rival)
	game.guards.append(rival)
	game.player.position = spawn(side)
	game.player.rotation.y = PI*side
	game.hud.duel = self
	for gun in game.player.inventory:
		gun.fired.connect(report)

func report():
	if active:
		sound_effect.rpc()

@rpc("any_peer","call_remote","unreliable")
func sound_effect():
	if active and rival.health>0:
		rival.model.fire()
		game.sound.play("report",rival.position+Vector3.UP)

func _process(delta):
	if timeout>0:
		timeout -= delta
		if timeout<=0:
			failed()
	if not active:
		return
	tick -= delta
	if tick<=0:
		tick = .033
		var actor = game.player
		update_pose.rpc(actor.position,actor.rotation.y,actor.hitbox.shape.height<1.5)
	for index in 2:
		cooling[index] -= delta
		if waits[index]>0:
			waits[index] = maxf(0,waits[index]-delta)
			if hosting and waits[index]==0:
				hp[index] = 100
				revive.rpc(index)

@rpc("any_peer","call_remote","unreliable_ordered")
func update_pose(point: Vector3,yaw: float,duck: bool):
	if active and point.is_finite() and is_finite(yaw) and point.length()<110:
		rival.pose(point,yaw,duck)


func explosive_hit(origin: Vector3, kind: int):
	if not active or kind < 0 or kind >= 3:
		return

	if hosting:
		resolve_explosive(0, origin, kind)
	else:
		request_explosive.rpc_id(1, origin, kind)


@rpc("any_peer", "call_remote", "reliable")
func request_explosive(origin: Vector3, kind: int):
	if not hosting or not active or kind < 0 or kind >= 3:
		return

	if multiplayer.get_remote_sender_id() != 2:
		return

	resolve_explosive(1, origin, kind)


func resolve_explosive(attacker: int, origin: Vector3, kind: int):
	if not hosting or not active:
		return

	var victim := 1 - attacker
	if hp[attacker] <= 0 or hp[victim] <= 0:
		return

	var thrower = game.player if attacker == 0 else rival
	var target = game.player if victim == 0 else rival

	if not is_instance_valid(thrower) or not is_instance_valid(target):
		return

	if not origin.is_finite() or origin.distance_to(thrower.global_position) > 35.0:
		return

	var point: Vector3 = target.global_position + Vector3.UP
	if origin.distance_to(point) > [6.0, 6.5, 9.0][kind]:
		return

	var ray := PhysicsRayQueryParameters3D.create(
		origin, point, 1, [thrower.get_rid()]
	)
	var contact = game.player.get_world_3d().direct_space_state.intersect_ray(ray)

	if contact.is_empty() or contact.get("collider") != target:
		return

	hp[victim] = maxi(0, hp[victim] - [110, 70, 105][kind])

	if hp[victim] == 0:
		score[attacker] += 1

	apply_hit.rpc(victim, hp[victim], score[attacker])


func hit(slot: int):
	if hosting:
		resolve(0,slot)
	else:
		request_hit.rpc_id(1,slot)

@rpc("any_peer","call_remote","reliable")
func request_hit(slot: int):
	if hosting and active:
		resolve(1,slot)

func resolve(index: int,slot: int):
	var victim := 1-index
	if slot<0 or slot>=Gun.POWER.size() or hp[index]<=0 or hp[victim]<=0 or cooling[index]>0:
		return
	cooling[index] = Gun.INTERVAL[slot]*.65
	hp[victim] = maxi(0,hp[victim]-Gun.POWER[slot])
	if hp[victim]==0:
		score[index] += 1
	apply_hit.rpc(victim,hp[victim],score[index])

@rpc("authority","call_local","reliable")
func apply_hit(victim: int,remaining: int,points: int):
	if not active:
		return
	hp[victim] = remaining
	score[1-victim] = points
	if remaining==0:
		waits[victim] = 3.
		if 1-victim == side and game.arena != null:
			game.arena.kills[game.player] += 1
			
	if victim==side:
		game.player.damage(game.player.health-remaining,rival)
	else:
		rival.health = remaining
		rival.model.hit(remaining==0)
		if remaining==0:
			rival.collision_layer = 0
			game.hud.eliminated(game.player,rival)
	

@rpc("authority","call_local","reliable")
func revive(index: int):
	if not active:
		return
	waits[index] = 0.
	hp[index] = 100
	if index==side:
		game.player.respawn(spawn(index))
		game.player.shield = 0.
		game.player.rotation.y = PI*side
	else:
		rival.health = 100
		rival.collision_layer = 1
		rival.position = spawn(index)
		rival.destination = rival.position
		rival.model.reset_pose()
