extends RefCounted

const PRICES := [0,300,500,700,900,1100,1400,1800]
const BOMBS := ["PULSE","ECHO","NOVA"]
const COSTS := [200,300,400]
const REWARD := 100
const SAVE := "user://arena.cfg"
const CALLSIGNS := ["YOU","FROST","ROOK","KITE","EMBER","WOLF","ASH","LYNX","RAVEN","DUSK","VALE","ECHO","FINCH","SLATE","HAWK","REED","MOSS"]
const MAX_ALLIES := 8
const MAX_ENEMIES := 8
var roster := []
var totals := [0,0]
var kills := {}
var deaths := {}
var waiting := {}
var starts := {}
var best := 0
var feed := ""
var feed_time := 0.
var spent := 0
var map_name := ""

func balance() -> int:
	return kills[roster[0]]*REWARD-spent

func buy_pulse(kind := 0) -> bool:
	var buyer = roster[0]
	if kind<0 or kind>=COSTS.size() or balance()<COSTS[kind] or buyer.charges>=3:
		return false
	spent += COSTS[kind]
	buyer.stock[kind] += 1
	buyer.selected_bomb = kind
	return true

func purchase(slot: int) -> bool:
	var buyer = roster[0]
	if slot<0 or slot>=PRICES.size():
		return false
	if not buyer.unlocked.has(slot):
		if balance()<PRICES[slot]:
			return false
		spent += PRICES[slot]
		buyer.unlocked.append(slot)
	buyer.equip(slot)
	return true

func _init():
	var file := ConfigFile.new()
	if file.load(SAVE)==OK:
		best = file.get_value("arena","best",0)

func register(actor):
	actor.callsign = CALLSIGNS[roster.size()]
	roster.append(actor)
	kills[actor] = 0
	deaths[actor] = 0
	starts[actor] = actor.position
	actor.defeated.connect(record.bind(actor))

func record(attacker,victim):
	if waiting.has(victim):
		return
	deaths[victim] += 1
	waiting[victim] = 3.
	if not kills.has(attacker) or attacker.team==victim.team:
		return
	kills[attacker] += 1
	totals[attacker.team] += 1
	feed = attacker.callsign+"    ›    "+victim.callsign
	feed_time = 2.6
	if attacker==roster[0] and kills[attacker]>best:
		best = kills[attacker]
		var file := ConfigFile.new()
		file.set_value("arena","best",best)
		if file.save(SAVE)!=OK:
			push_warning("Unable to save arena record")

func advance(delta: float):
	feed_time -= delta
	for actor in waiting.keys():
		waiting[actor] -= delta
		if waiting[actor]<=0:
			waiting.erase(actor)
			actor.respawn(starts[actor])

func standings() -> Array:
	var ranking := roster.duplicate()
	ranking.sort_custom(func(first,second):
		if kills[first]==kills[second]:
			if deaths[first]==deaths[second]:
				return first.callsign<second.callsign
			return deaths[first]<deaths[second]
		return kills[first]>kills[second])
	return ranking
