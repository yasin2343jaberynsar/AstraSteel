extends Control

var player
var remaining := 0
var hold := 0.
var pulse := 0.
var target: Vector3
var arena
var duel
var stage := 0
var dead_time := 0.
var scores
var show_fps := false
var streak := 0
var celebration := 0.
var victim_name := ""

func eliminated(attacker,victim):
	if attacker==player and player.health>0:
		streak += 1
		celebration = 1.85
		victim_name = victim.callsign if arena!=null else "HOSTILE"

func reset_streak(_attacker):
	streak = 0
	celebration = 0.

func _ready():
	process_mode = Node.PROCESS_MODE_PAUSABLE
	player.defeated.connect(reset_streak)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	player.hurt.connect(func(): pulse = .38)
	if arena!=null:
		scores = preload("res://ui/scores.gd").new()
		scores.arena = arena
		scores.position = size*.5-Vector2(405,86+arena.roster.size()*23)
		scores.hide()
		add_child(scores)

func _process(delta):
	celebration = maxf(0,celebration-delta)
	if scores!=null:
		scores.visible = Input.is_key_pressed(KEY_TAB)
		if scores.visible:
			scores.queue_redraw()
	pulse = maxf(0,pulse-delta)
	queue_redraw()

func caption(at: Vector2, words: String, size_px := 23, tint := Color.WHITE):
	draw_string(ThemeDB.fallback_font,at+Vector2(2,2),words,HORIZONTAL_ALIGNMENT_LEFT,-1,size_px,Color.BLACK)
	draw_string(ThemeDB.fallback_font,at,words,HORIZONTAL_ALIGNMENT_LEFT,-1,size_px,tint)

func _draw():
	var center := size*.5
	var gold := Color("ffd991")
	var gun = player.item
	if show_fps:
		draw_rect(Rect2(size.x-154,14,134,40),Color(.02,.04,.05,.85))
		caption(Vector2(size.x-138,43),"%3d FPS" % Engine.get_frames_per_second(),22,Color("bfe5bb"))
	if celebration>0:
		var age := 1.85-celebration
		var fade := minf(1,celebration*2.6)
		var zoom := 1.+.42*sin(minf(age*10,PI))
		var anchor := center-Vector2(0,136+age*42)
		var tint := Color("ffd07a") if streak<3 else Color("ff985b")
		tint.a = fade
		draw_set_transform(anchor,0,Vector2.ONE*zoom)
		var words := "%d×" % streak
		var offset := -ThemeDB.fallback_font.get_string_size(words,HORIZONTAL_ALIGNMENT_LEFT,-1,90).x*.5
		draw_string_outline(ThemeDB.fallback_font,Vector2(offset,0),words,HORIZONTAL_ALIGNMENT_LEFT,-1,90,10,Color(0,0,0,fade*.65))
		draw_string(ThemeDB.fallback_font,Vector2(offset,0),words,HORIZONTAL_ALIGNMENT_LEFT,-1,90,tint)
		draw_set_transform(Vector2.ZERO)
		var detail := victim_name+"   /   "+("+100 PTS" if arena!=null else "DOWN")
		draw_string(ThemeDB.fallback_font,anchor+Vector2(-190,37),detail,HORIZONTAL_ALIGNMENT_CENTER,380,23,Color(1,1,1,fade))
	if pulse>0:
		draw_rect(Rect2(Vector2.ZERO,size),Color(.65,.06,.02,pulse))
	var goal := "CLEAR SECTOR    /    %d HOSTILES" % remaining if remaining else "HOLD E AT MARKER    /    %d%%" % int(hold*50)
	var title := "%02d / 03     %s" % [stage+1,["CHECKPOINT","RELAY","NORTH POST"][stage]]
	if arena!=null:
		title = "BLUE   %02d     /     %02d   RED       ENDLESS" % arena.totals
		var kind: int = player.selected_bomb
		caption(Vector2(55,size.y-117),"G   %s × %d    /    Q   CYCLE    ·    %d OF 3" % [arena.BOMBS[kind],player.stock[kind],player.charges],21,gold)
		goal = "%d K   /   %d D      B   BUY  •  %d PTS" % [arena.kills[player],arena.deaths[player],arena.balance()]
		if arena.feed_time>0:
			caption(Vector2(size.x-340,75),arena.feed,24,gold)
		if player.health==0:
			caption(center+Vector2(-135,90),"RESPAWN   /   %.1f" % arena.waiting.get(player,0.),30,gold)
		elif player.shield>0:
			caption(center+Vector2(-100,90),"PROTECTED",19,gold)
	if duel!=null:
		title = "LAN DUEL     /     HOST  %d   :   %d  GUEST" % duel.score
		goal = ("HOST" if duel.hosting else "GUEST")+"    /    ESC   LEAVE GAME"
		if player.health==0:
			caption(center+Vector2(-135,90),"RESPAWN   /   %.1f" % duel.waits[duel.side],30,gold)
	draw_rect(Rect2(39,37,480,87),Color(.025,.041,.05,.69))
	draw_rect(Rect2(39,37,4,87),gold)
	draw_rect(Rect2(size-Vector2(304,143),Vector2(254,100)),Color(.025,.041,.05,.61))
	caption(Vector2(55,70),title,20,gold)
	caption(Vector2(55,106),goal)
	caption(Vector2(55,size.y-65),"+   %03d" % player.health,34)
	caption(size-Vector2(284,65),"%02d   /   %03d" % [gun.ammo,gun.reserve],34)
	caption(size-Vector2(284,114),"RELOADING" if gun.loading>0 else "%s   /   0%d" % [gun.LABELS[gun.slot],gun.slot+1],20,gold)
	for direction in [Vector2.LEFT,Vector2.RIGHT,Vector2.UP,Vector2.DOWN]:
		var axis: Vector2 = direction.rotated(PI/4 if gun.mark>0 else 0.)
		draw_line(center+axis*5,center+axis*13,gold if gun.mark>0 else Color.WHITE,2)
	if arena==null and duel==null and not player.eye.is_position_behind(target):
		var pin: Vector2 = player.eye.unproject_position(target)
		pin.y -= 60
		draw_arc(pin,12,0,TAU,4,gold,3)
		caption(pin+Vector2(20,7),"%d m" % int(player.position.distance_to(target)),18,gold)

