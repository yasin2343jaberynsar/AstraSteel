extends Node3D

const Kit = preload("res://models/kit.gd")
const Land = preload("res://world/land.gd")
const NAMES := ["IRON VALLEY","PORT MERIDIAN","FROST MILL","AMBER CROSSING","SLATE WORKS"]
const NOTES := ["Village road, relay tower and scattered cottages.","Cargo lanes beneath a dockside gantry.","Snowy logging camp with open timber sheds.","Explore cottages between rows of wooden fences.","Explore the concrete yard and its twin cooling stacks."]
var variant := 0

func _ready():
	for side in [-1,1]:
		for depth in [-27,-7,13,32]:
			var corner := site(side*(3.9 if depth<0 else 4.7),depth+side*3)
			Kit.part(corner,Vector3(0,.82,0),Vector3(3.8,2.4,.54),"74736b","box",true)
			Kit.part(corner,Vector3(side*1.65,.82,side*1.3),Vector3(.51,2.4,3),"74736b","box",true)
			Kit.part(corner,Vector3(0,2.04,0),Vector3(3.96,.13,.65),"535952")
	if variant!=0:
		for depth in [-19,4,24]:
			var screen := site(0,depth)
			Kit.part(screen,Vector3(0,1.04,0),Vector3(3.45,2.75,.66),"69685f","box",true)
			Kit.part(screen,Vector3(0,2.42,0),Vector3(3.6,.13,.78),"494d4a")
	if variant==0:
		add_child(preload("res://world/station.gd").new())
		return
	for side in [-1,1]:
		Kit.block(self,Vector3(side*32,4,0),Vector3(1,32,110))
		Kit.block(self,Vector3(0,4,side*54),Vector3(66,32,1))
		for depth in [-42,41]:
			var depot := site(side*10,depth)
			Kit.part(depot,Vector3(0,1.35,0),Vector3(5,3.7,6),"575950","box",true)
			Kit.part(depot,Vector3(0,3.28,0),Vector3(5.6,.21,6.5),"373f44")
		if variant==1:
			port(side)
		elif variant==2:
			mill(side)
		elif variant==3:
			village(side)
		else:
			works(side)

func village(side: int):
	var builder := preload("res://world/station.gd").new()
	for depth in [-30,-13,4,21]:
		var house := site(side*10.5,depth+side*4)
		builder.cottage(house)
		for index in 9:
			Kit.part(house,Vector3(index*.41-1.65,.48,5.5),Vector3(.34,1.53,.11),"664535")
		Kit.block(house,Vector3(0,.45,5.5),Vector3(3.7,1.52,.16))
	builder.free()

func works(side: int):
	for depth in [-27,-8,12,29]:
		var yard := site(side*11,depth)
		for edge in [-1,1]:
			Kit.part(yard,Vector3(edge*3,2,0),Vector3(1,6,5.4),"757773","box",true)
			Kit.part(yard,Vector3(edge*3,3,0),Vector3(1.05,.4,5.44),"b58439")
		Kit.part(yard,Vector3(0,5,0),Vector3(7.5,.65,5.7),"545857","box",true)
	var tower := site(side*15,side*20)
	Kit.part(tower,Vector3(0,9,0),Vector3(4,20,4),"747471","tube",true)
	for tier in 4:
		Kit.part(tower,Vector3(0,11+tier*2,0),Vector3(4.12,.94,4.12),"894331","tube")

func site(horizontal: float,depth: float) -> Node3D:
	var group := Node3D.new()
	add_child(group)
	group.position = Vector3(horizontal,Land.height(horizontal,depth),depth)
	return group

func port(side: int):
	var colors := ["864d3c","345565","76795c","b38343"]
	for index in 7:
		var bay := site(side*(7.2 if index%2 else 12.),(index-3)*8.)
		for layer in (2 if index%3==0 else 1):
			var tint: String = colors[(index+layer+side+4)%4]
			var level := 1.1+layer*2.65
			Kit.part(bay,Vector3(0,level,0),Vector3(3,2.65,6.6),tint,"box",true)
			for rib in 18:
				Kit.part(bay,Vector3(-side*1.51,level,rib*.36-3.06),Vector3(.1,2.54,.11),tint)
			for edge in [-1,1]:
				Kit.part(bay,Vector3(0,level+edge*1.24,0),Vector3(3.15,.14,6.71),"353d42")
				for latch in [-1,1]:
					Kit.part(bay,Vector3(latch*.66,level,edge*3.33),Vector3(.055,2.48,.08),"b7b4a8")
	var pillar := site(side*8,0)
	for depth in [-2,2]:
		Kit.part(pillar,Vector3(0,5,depth),Vector3(.75,12,.75),"bd7e35","box",true)
		Kit.part(pillar,Vector3(-side*8,11,depth),Vector3(18,1,.8),"bd7e35")
	for index in 3:
		var crate := site(side*(3.2+index*.32),side*(index*8-6))
		Kit.part(crate,Vector3(0,.61,0),Vector3(1.65,1.5,1.7),"836548","box",true)
		for edge in [-1,1]:
			Kit.part(crate,Vector3(edge*.6,.61,0),Vector3(.1,1.54,1.75),"434947")

func mill(side: int):
	for depth in [-15,2,17]:
		var shed := site(side*10,depth)
		for edge in [-1,1]:
			for end in [-1,1]:
				Kit.part(shed,Vector3(edge*3,1.9,end*4),Vector3(.33,5,.33),"513b2c","box",true)
			Kit.part(shed,Vector3(edge*1.78,4.98,0),Vector3(3.94,.26,9.6),"c5cdd1").rotation.z = -edge*.4
			Kit.part(shed,Vector3(0,4.15,edge*4),Vector3(7,.34,.4),"4d3927")
		Kit.part(shed,Vector3(side*3,1.88,0),Vector3(.21,4.6,8),"694939","box",true)
	for depth in [-10,0,10]:
		var pile := site(side*4.3,depth+side*2)
		Kit.block(pile,Vector3(0,.55,0),Vector3(2,1.5,4.1))
		for row in 3:
			for column in 4-row:
				var center := Vector3((column-1.5+row*.5)*.49,.13+row*.43,0)
				Kit.part(pile,center,Vector3(.51,4.2,.51),"594335","tube").rotation.x = PI/2
				for end in [-1,1]:
					Kit.part(pile,center+Vector3(0,0,end*2.11),Vector3(.41,.03,.41),"c6a378","tube").rotation.x = PI/2
		Kit.part(pile,Vector3(0,1.22,0),Vector3(1.25,.17,4.22),"dde1de","round")
