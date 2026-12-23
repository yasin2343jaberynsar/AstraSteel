extends Control

var arena
const GOLD := Color("ffce80")

func _ready():
	mouse_filter = Control.MOUSE_FILTER_IGNORE

func label(x: float,y: float,words: String,tint := Color.WHITE,font_size := 22):
	draw_string(ThemeDB.fallback_font,Vector2(x,y),words,HORIZONTAL_ALIGNMENT_LEFT,-1,font_size,tint)

func _draw():
	var ranking: Array = arena.standings()
	var leader = ranking[0]
	var leaders := PackedStringArray()
	var height := 173+ranking.size()*46
	draw_rect(Rect2(0,0,810,height),Color(.025,.044,.056,.96))
	draw_rect(Rect2(0,0,810,4),GOLD)
	label(32,48,arena.map_name+"     /     MATCH STANDINGS",GOLD,24)
	label(32,125,"RANK       TEAM           PLAYER",Color.LIGHT_GRAY,18)
	label(483,125,"KILLS        DEATHS        SCORE",Color.LIGHT_GRAY,18)
	for index in ranking.size():
		var actor = ranking[index]
		var is_top: bool = arena.kills[leader]>0 and arena.kills[actor]==arena.kills[leader] and arena.deaths[actor]==arena.deaths[leader]
		if is_top:
			leaders.append(actor.callsign)
		var offset := 165+index*46
		if is_top or index%2==0:
			draw_rect(Rect2(18,offset-30,774,43),Color(.84,.58,.2,.2) if is_top else Color(1,1,1,.045))
		label(36,offset,"%02d" % (index+1))
		label(128,offset,"BLUE" if actor.team==0 else "RED",Color("75cafa") if actor.team==0 else Color("ff936f"))
		label(248,offset,actor.callsign,GOLD if is_top else Color.WHITE)
		label(490,offset,str(arena.kills[actor]))
		label(593,offset,str(arena.deaths[actor]))
		label(705,offset,str(arena.kills[actor]*arena.REWARD))
	var summary := "MVP    /    Waiting for first kill"
	if leaders.size()>0:
		summary = "MVP    /    "+("  +  ".join(leaders) if leaders.size()<5 else "%d players tied" % leaders.size())
	label(32,86,summary,GOLD,21)
