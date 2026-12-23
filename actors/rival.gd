extends CharacterBody3D

var team := 1
var callsign := "RIVAL"
var health := 100
var shield := 0.
var duel
var model := preload("res://models/soldier.gd").new()
var destination: Vector3
var heading := 0.
var shape: CollisionShape3D

func _ready():
	shape = preload("res://models/kit.gd").actor(self)
	model.team = team
	add_child(model)
	model.reset_pose()
	destination = position

func _physics_process(delta):
	if health<=0:
		return
	var prior := position
	position = position.lerp(destination,minf(1,delta*22))
	rotation.y = lerp_angle(rotation.y,heading,minf(1,delta*24))
	model.animate(delta,minf(6,prior.distance_to(position)/delta))

func damage(_amount: int,attacker):
	duel.hit(attacker.item.slot)

func pose(point: Vector3,yaw: float,crouched: bool):
	destination = point
	heading = yaw
	shape.shape.height = 1.2 if crouched else 1.8
	shape.position.y = shape.shape.height*.5
	model.scale.y = .68 if crouched else 1.
