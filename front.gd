extends Node

const Land = preload("res://world/land.gd")
const Grounds = preload("res://world/grounds.gd")
const MatchRules = preload("res://modes/deathmatch.gd")
var grounds
var selected := 0
var enemies := 4
var allies := 3
var show_fps := false
var routes
var landscape := Land.new()
var grove := preload("res://world/grove.gd").new()
var field := Node3D.new()
var sound := preload("res://audio/field.gd").new()
var player
var guards := []
var menu
var hud
var mode := "STEEL FRONT"
var vista := Camera3D.new()
var quality := 2
var volume := 8
var distant := 7.
var arena
var duel := preload("res://modes/duel.gd").new()
var stage := 0
const SITES := [Vector2(0,16),Vector2(0,-27),Vector2(0,-56)]
const WAVES := [
	[Vector2(-2,32),Vector2(4,24),Vector2(-3,13)],
	[Vector2(-1,6),Vector2(4,-4),Vector2(-4,-12),Vector2(2,-21)],
	[Vector2(-3,-36),Vector2(4,-42),Vector2(-1,-49),Vector2(3,-55)]]

func _ready():
	process_mode = Node.PROCESS_MODE_ALWAYS
	duel.name = "Duel"
	if OS.has_feature("lite"):
		quality = 0
		print("Steel Front Lite: ",RenderingServer.get_current_rendering_method())
	add_child(duel)
	var keys := {"left":KEY_A,"right":KEY_D,"forward":KEY_W,"back":KEY_S,"run":KEY_SHIFT,"duck":KEY_CTRL,"jump":KEY_SPACE,"use":KEY_E}
	for action in keys:
		var key := InputEventKey.new()
		key.physical_keycode = keys[action]
		bind(action,key)
	for action in ["fire","focus"]:
		var mouse := InputEventMouseButton.new()
		mouse.button_index = MOUSE_BUTTON_LEFT if action=="fire" else MOUSE_BUTTON_RIGHT
		bind(action,mouse)
	field.process_mode = Node.PROCESS_MODE_PAUSABLE
	add_child(field)
	field.add_child(landscape)
	field.add_child(grove)
	load_map(0)
	field.add_child(sound)
	field.add_child(vista)
	vista.position = Vector3(4,5,19)
	vista.look_at(Vector3(-6,1,-12))
	show_menu(mode)
	if OS.has_feature("lite"):
		print("Steel Front Lite: menu ready")

func bind(action: String,event: InputEvent):
	if not InputMap.has_action(action):
		InputMap.add_action(action)
		InputMap.action_add_event(action,event)

func load_map(index: int):
	if is_instance_valid(grounds):
		if grounds.variant==index:
			return
		field.remove_child(grounds)
		grounds.queue_free()
	grounds = Grounds.new()
	grounds.variant = index
	field.add_child(grounds)
	landscape.get_child(0).material_override.set_shader_parameter("arena_id",index)
	landscape.sky_mat.set_shader_parameter("coverage",[.43,.48,.31,.46,.37][index])
	landscape.get_child(1).environment.fog_density = [.009,.006,.016,.012,.014][index]
	landscape.get_child(2).light_color = Color(["ffdda8","ffe5c8","cce1ff","ffc688","d3deef"][index])
	for cluster in grove.get_children():
		if cluster is MultiMeshInstance3D:
			cluster.multimesh.mesh.surface_get_material(0).set_shader_parameter("frost",.94 if index==2 else 0.)
		if cluster is MultiMeshInstance3D and cluster.cast_shadow==GeometryInstance3D.SHADOW_CASTING_SETTING_OFF:
			cluster.visible = index in [0,3]

func overlay(title: String):
	mode = title
	get_tree().paused = true
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	if is_instance_valid(hud):
		hud.hide()
	if is_instance_valid(menu):
		menu.hide()
		menu.queue_free()
	menu = preload("res://ui/overlay.gd").new()
	add_child(menu)
	menu.line("SF    /    "+Grounds.NAMES[grounds.variant]+"     +     SECTOR  01",22,menu.AMBER)
	menu.line(title,84)

func show_menu(title: String):
	overlay(title)
	if arena!=null:
		menu.add_scores(arena)
		menu.line("BLUE   %02d     /     %02d   RED" % arena.totals,26)
		menu.line("YOU   %d K   /   %d D       BEST   %d K" % [arena.kills[player],arena.deaths[player],arena.best],22)
	else:
		menu.line("CAMPAIGN    /    Secure three stations. Hold E at each marker.",21)
		menu.line("TEAM DEATHMATCH    /    Endless    •    Choose your map and opponents",21)
	if title=="PAUSED":
		menu.option("RESUME",resume)
	if title=="STEEL FRONT":
		menu.option("TEAM DEATHMATCH   /   SETUP",setup_match)
		menu.option("LAN DUEL   /   1 VS 1",duel.lobby)
		menu.option("CAMPAIGN   /   IRON VALLEY",deploy.bind(false))
	else:
		menu.option("RESTART MATCH" if arena!=null else "RESTART MISSION",deploy.bind(arena!=null))
	menu.option("SETTINGS",settings)
	if title!="STEEL FRONT":
		menu.option("MAIN MENU",home)
	menu.option("EXIT",get_tree().quit)

func setup_match():
	overlay("MATCH SETUP")
	menu.condense()
	menu.line("BLUE    /    You + %d bots       RED    /    %d bots       ENDLESS" % [allies,enemies],22)
	menu.option("FRIENDLY BOTS    /    %d     ›" % allies,cycle_allies)
	menu.option("ENEMY BOTS    /    %d     ›" % enemies,cycle_enemies)
	menu.line("CHOOSE A BATTLEGROUND",18,menu.AMBER)
	for index in Grounds.NAMES.size():
		menu.option(("✓    " if index==selected else "      ")+Grounds.NAMES[index],choose_map.bind(index))
	menu.line(Grounds.NOTES[selected],20)
	menu.option("START    /    %d VS %d" % [allies+1,enemies],deploy.bind(true))
	menu.option("BACK",home)

func cycle_allies():
	allies = (allies+1)%(MatchRules.MAX_ALLIES+1)
	setup_match()

func cycle_enemies():
	enemies = enemies%MatchRules.MAX_ENEMIES+1
	setup_match()

func choose_map(index: int):
	selected = index
	load_map(index)
	setup_match()

func shop():
	overlay("BUY MENU")
	menu.condense()
	menu.line("%d POINTS AVAILABLE    /    +%d PER KILL" % [arena.balance(),arena.REWARD],24,menu.AMBER)
	menu.line("Purchases last until you restart or leave this match.",20)
	for slot in player.inventory.size():
		var owned: bool = player.unlocked.has(slot)
		var price: int = arena.PRICES[slot]
		var status := "%d PTS" % price
		if owned:
			status = "EQUIPPED" if player.item.slot==slot else "EQUIP"
		elif price>arena.balance():
			status += "   /   NEED %d" % (price-arena.balance())
		var button = menu.option("%d    %s      •      %s" % [slot+1,player.item.LABELS[slot],status],buy.bind(slot))
		button.disabled = player.item.slot==slot or (not owned and price>arena.balance())
	menu.second_column()
	menu.line("THROWABLES    /    %d OF 3" % player.charges,28,menu.AMBER)
	for kind in arena.BOMBS.size():
		var button = menu.option("%s    •    %d PTS    /    OWNED %d" % [arena.BOMBS[kind],arena.COSTS[kind],player.stock[kind]],buy_pulse.bind(kind))
		button.disabled = player.charges>=3 or arena.balance()<arena.COSTS[kind]
		menu.line(["Single blast","Two consecutive bursts","Wide shockwave"][kind],20)
	menu.line("Q   CYCLE      /      G   THROW",21,menu.AMBER)
	menu.option("RESUME    /    B",resume)

func buy_pulse(kind: int):
	if arena.buy_pulse(kind):
		shop()

func buy(slot: int):
	if arena.purchase(slot):
		shop()

func settings():
	if menu.has_node("Scores"):
		menu.get_node("Scores").hide()
	for control in menu.stack.get_children():
		menu.stack.remove_child(control)
		control.queue_free()
	menu.line("CONFIGURATION",55)
	menu.option("GRAPHICS    /    "+["LOW","BALANCED","HIGH"][quality],cycle_graphics)
	menu.option("MASTER AUDIO    /    %d%%" % (volume*10),cycle_volume)
	menu.option("SHOW FPS    /    "+("ON" if show_fps else "OFF"),toggle_fps)
	menu.option("BACK",show_menu.bind(mode))

func toggle_fps():
	show_fps = not show_fps
	if is_instance_valid(hud):
		hud.show_fps = show_fps
	settings()

func cycle_graphics():
	quality = (quality+1)%3
	get_viewport().scaling_3d_scale = [.67,.84,1.][quality]
	get_viewport().use_taa = quality>0
	field.get_child(0).get_child(1).environment.ssao_enabled = quality==2
	field.get_child(0).get_child(2).directional_shadow_max_distance = [35,60,85][quality]
	settings()

func cycle_volume():
	volume = (volume+1)%11
	AudioServer.set_bus_volume_db(0,linear_to_db(volume*.1))
	settings()

func home():
	duel.close()
	clear_round()
	load_map(0)
	vista.current = true
	show_menu("STEEL FRONT")

func clear_round():
	sound.clear_sources()
	for actor in guards+[player,hud]:
		if is_instance_valid(actor):
			actor.get_parent().remove_child(actor)
			actor.queue_free()
	guards.clear()
	player = null
	hud = null
	arena = null

func deploy(team_mode := false,online := false):
	clear_round()
	load_map(selected if team_mode or online else 0)
	stage = 0
	player = preload("res://actors/player.gd").new()
	player.sound = sound
	player.position = spawn_point(Vector2(0,41 if team_mode else 55))
	field.add_child(player)
	hud = preload("res://ui/hud.gd").new()
	hud.player = player
	hud.show_fps = show_fps
	if online:
		routes = preload("res://world/routes.gd").new(grounds)
		arena = MatchRules.new()
		arena.map_name = Grounds.NAMES[selected]
		player.unlocked = [0]
		arena.register(player)
		hud.arena = arena
		player.duel = duel
		duel.create_rival()
	elif team_mode:
		routes = preload("res://world/routes.gd").new(grounds)
		arena = MatchRules.new()
		arena.map_name = Grounds.NAMES[selected]
		player.unlocked = [0]
		arena.register(player)
		hud.arena = arena
		for index in allies:
			add_bot(Vector2([-6,-2,5,2][index%4],39+5*floori(index/4.)),0)
		for index in enemies:
			add_bot(Vector2([-2,2,-6,6][index%4],-39-4*floori(index/4.)),1)
	else:
		start_stage()
	add_child(hud)
	resume()

func spawn_point(site: Vector2) -> Vector3:
	return Vector3(site.x,Land.height(site.x,site.y)+.15,site.y)

func add_bot(site: Vector2,team: int):
	var guard := preload("res://actors/guard.gd").new()
	guard.team = team
	guard.defeated.connect(hud.eliminated.bind(guard))
	guard.position = spawn_point(site)
	guard.sound = sound
	guard.arena = arena!=null
	if arena!=null:
		guard.routes = routes
		guard.veteran = team==1 and (arena.roster.size()-allies-1)%3==0
		arena.register(guard)
		guard.add_to_group("arena_bots")
		guard.roster = arena.roster
	else:
		guard.roster = [player]
	field.add_child(guard)
	guards.append(guard)

func start_stage():
	hud.hold = 0
	hud.stage = stage
	hud.target = spawn_point(SITES[stage])+Vector3.UP
	player.health = 100
	for gun in player.inventory:
		gun.refill()
	for site in WAVES[stage]:
		add_bot(site,1)

func resume():
	mode = "ACTIVE"
	if is_instance_valid(menu):
		menu.hide()
		menu.queue_free()
	hud.show()
	get_tree().paused = false
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED

func _input(event):
	if event is InputEventKey and event.pressed and not event.echo and event.physical_keycode==KEY_B and arena!=null:
		if mode=="ACTIVE":
			shop()
		elif mode=="BUY MENU":
			resume()
		return
	if event.is_action_pressed("ui_cancel"):
		if duel.active or duel.peer or mode=="LAN DUEL":
			home()
			return
		if mode=="ACTIVE":
			show_menu("PAUSED")
		elif mode=="MATCH SETUP":
			home()
		elif mode in ["PAUSED","BUY MENU"]:
			resume()

func _process(delta):
	if mode!="ACTIVE" or duel.active:
		return
	distant -= delta
	if distant<=0:
		sound.play("boom",Vector3(randf_range(-32,32),5,-36))
		distant = randf_range(6,16)
	if arena!=null:
		arena.advance(delta)
		return
	if player.health==0:
		hud.dead_time += delta
		if hud.dead_time>=1.1:
			show_menu("MISSION FAILED")
		return
	hud.remaining = guards.filter(func(guard): return guard.health>0).size()
	if hud.remaining==0 and player.position.distance_to(hud.target)<3.5 and Input.is_action_pressed("use"):
		hud.hold += delta
		if hud.hold>=2:
			stage += 1
			if stage==SITES.size():
				show_menu("VALLEY SECURED")
			else:
				start_stage()
	else:
		hud.hold = 0
