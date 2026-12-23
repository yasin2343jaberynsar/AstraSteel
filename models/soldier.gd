extends Node3D

const Kit = preload("res://models/kit.gd")
var team := 1
var chest := Node3D.new()
var legs: Array[Node3D] = []
var knees: Array[Node3D] = []
var flash := OmniLight3D.new()
var phase := 0.
var flinch := 0.
var fall: Tween
var stain: MeshInstance3D

func _ready():
	var fabric := "515d57" if team==0 else "766147"
	var strap := "353b31"
	var patch := "53bafa" if team==0 else "ef633b"
	add_child(chest)
	chest.position.y = .91
	for side in [-1,1]:
		Kit.part(chest,Vector3(side*.147,.436,-.161),Vector3(.079,.32,.058),"555640","round").rotation.z = -side*.16
		Kit.part(chest,Vector3(side*.148,.423,-.198),Vector3(.077,.055,.018),"292a24")
		Kit.part(chest,Vector3(side*.081,.685,-.231),Vector3(.117,.053,.031),"465454","round")
		Kit.part(chest,Vector3(side*.126,.746,-.168),Vector3(.072,.039,.09),fabric,"round")
		Kit.part(chest,Vector3(side*.19,.078,.055),Vector3(.132,.176,.185),strap,"round")
	for row in 4:
		Kit.part(chest,Vector3(0,.205+row*.046,.339),Vector3(.334,.027,.029),"383b30")
	Kit.part(chest,Vector3(0,.782,-.261),Vector3(.086,.08,.032),"353737")
	Kit.part(chest,Vector3(0,.074,0),Vector3(.538,.076,.395),"31332b","tube")
	Kit.part(chest,Vector3(0,.28,0),Vector3(.53,.73,.38),fabric,"round")
	Kit.part(chest,Vector3(0,.31,0),Vector3(.46,.45,.36),strap)
	Kit.part(chest,Vector3(0,.3,.22),Vector3(.42,.55,.24),fabric,"round")
	Kit.part(chest,Vector3(0,.36,.335),Vector3(.25,.085,.023),patch)
	for slot in range(-2,3):
		Kit.part(chest,Vector3(slot*.093,.2,-.202),Vector3(.084,.18,.09),"474b39")
	Kit.part(chest,Vector3(0,.636,-.07),Vector3(.294,.37,.306),"302d27","round")
	Kit.part(chest,Vector3(0,.685,-.2),Vector3(.262,.084,.077),"151e20","round")
	Kit.part(chest,Vector3(0,.796,-.061),Vector3(.368,.252,.41),strap,"round")
	Kit.part(chest,Vector3(0,.767,-.1),Vector3(.386,.057,.43),fabric,"round")
	for side in [-1,1]:
		var hip := Node3D.new()
		add_child(hip)
		hip.position = Vector3(side*.126,.91,0)
		legs.append(hip)
		Kit.part(hip,Vector3(0,-.213,0),Vector3(.244,.54,.275),fabric,"round")
		var knee := Node3D.new()
		hip.add_child(knee)
		knee.position.y = -.43
		knees.append(knee)
		Kit.part(knee,Vector3(0,-.195,0),Vector3(.201,.49,.235),fabric,"round")
		Kit.part(knee,Vector3(0,0,-.093),Vector3(.168,.192,.105),strap,"round")
		Kit.part(knee,Vector3(0,-.384,-.046),Vector3(.217,.207,.354),"28271f","round")
		Kit.part(chest,Vector3(side*.162,.68,-.04),Vector3(.078,.155,.122),strap,"round")
		Kit.part(chest,Vector3(side*.258,.353,-.086),Vector3(.19,.441,.213),fabric,"round").rotation.x = .62
		Kit.part(chest,Vector3(side*.264,.422,-.05),Vector3(.206,.092,.227),patch,"tube").rotation.x = .62
		Kit.part(chest,Vector3(side*.172,.31,-.31),Vector3(.155,.162,.427),fabric,"round").rotation.y = side*.48
		Kit.part(chest,Vector3(side*.098,.32,-.448),Vector3(.14,.163,.155),strap,"round")
	Kit.part(chest,Vector3(.06,.396,-.479),Vector3(.105,.125,.77),"222725")
	chest.add_child(flash)
	flash.position = Vector3(.06,.4,-.91)
	flash.light_color = Color("ffb653")
	flash.omni_range = 2
	stain = Kit.part(self,Vector3(0,.024,0),Vector3.ONE,"591416","round")

func reset_pose():
	if fall:
		fall.kill()
	transform = Transform3D.IDENTITY
	chest.rotation = Vector3.ZERO
	chest.position.y = .91
	flash.light_energy = 0
	stain.hide()
	flinch = 0
	for joint in legs+knees:
		joint.rotation = Vector3.ZERO

func animate(delta: float,speed: float):
	phase += delta*(4.+speed*2.1)
	var weight := minf(speed*.5,1)
	flinch = move_toward(flinch,0,delta*5)
	flash.light_energy = move_toward(flash.light_energy,0,delta*58)
	chest.position.y = .91-.045*absf(sin(phase))*weight
	chest.rotation = Vector3(-.09+flinch*.29,.09*sin(phase)*weight,.035*cos(phase)*weight)
	for index in 2:
		var cycle := phase+PI*index
		legs[index].rotation.x = (.45*sin(cycle)+.16)*weight
		knees[index].rotation.x = -(.14+.62*maxf(0,cos(cycle)))*weight

func fire():
	flash.light_energy = 4

func hit(fatal: bool):
	flinch = 1.
	var burst := CPUParticles3D.new()
	add_child(burst)
	burst.position = Vector3(0,1.24,-.21)
	burst.one_shot = true
	burst.amount = 24 if fatal else 10
	burst.lifetime = .42
	burst.explosiveness = 1.
	burst.direction = Vector3.UP
	burst.spread = 104
	burst.initial_velocity_min = 1.
	burst.initial_velocity_max = 2.7
	burst.mesh = SphereMesh.new()
	burst.mesh.radius = .019
	burst.mesh.height = .061
	burst.mesh.material = stain.material_override
	burst.finished.connect(burst.queue_free)
	burst.emitting = true
	if not fatal:
		return
	flash.light_energy = 0
	var signum := -1. if randf()<.5 else 1.
	fall = create_tween().set_parallel()
	fall.tween_property(chest,"rotation:x",-.48,.21)
	for index in 2:
		fall.tween_property(legs[index],"rotation:x",.52+index*.19,.31)
		fall.tween_property(knees[index],"rotation:x",-1.08,.32)
	fall.tween_property(self,"position:y",-.23,.31)
	fall.chain().tween_property(self,"rotation:z",signum*1.55,.47).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	fall.parallel().tween_property(self,"position:y",.215,.47)
	fall.parallel().tween_property(chest,"rotation:x",-.12,.39)
	fall.chain().tween_property(self,"rotation:z",signum*1.48,.12)
	stain.position = Vector3(-.307,0,0)*signum
	stain.position.y = 1.17
	stain.rotation.z = -signum*1.48
	stain.scale = Vector3.ONE*.01
	fall.chain().tween_callback(stain.show)
	fall.chain().tween_property(stain,"scale",Vector3(.88,.023,.62),1.25)
