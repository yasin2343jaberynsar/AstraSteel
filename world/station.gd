extends Node3D

const Land = preload("res://world/land.gd")
const Kit = preload("res://models/kit.gd")
const WOOD := "493c32"
const IRON := "424a46"

func _ready():
	for site in [Vector2(10,34),Vector2(-12,47),Vector2(11,-48),Vector2(-9,-54)]:
		cottage(anchor(site))
	for depth in [16,-56]:
		var station := anchor(Vector2(0,depth))
		Kit.part(station,Vector3(0,.73,0),Vector3(1.5,1.55,.7),IRON,"box",true)
		Kit.part(station,Vector3(0,1.21,.36),Vector3(1.32,.24,.04),"ffbc55")
		Kit.part(station,Vector3(.52,2.26,0),Vector3(.07,4.6,.07),IRON,"tube")
		Kit.part(station,Vector3(1,4,0),Vector3(1,.73,.05),"c89442")
	for site in [Vector2(-10,10),Vector2(10,-4),Vector2(-11,-17),Vector2(13,-29),Vector2(-8,-35)]:
		cottage(anchor(site))
	for site in [Vector2(3,15),Vector2(-3,3),Vector2(3,-11),Vector2(-4,-24)]:
		var wall := anchor(site)
		Kit.block(wall,Vector3(0,.43,0),Vector3(4,1.16,.72))
		for row in 4:
			for column in 5:
				var bag := Kit.part(wall,Vector3(column*.8-1.7+row%2*.23,.06+row*.27,0),Vector3(1.12,.43,.81),"80775a","round")
				bag.rotation.y = sin(row*column)*.13
	var relay := anchor(Vector2(0,-27))
	for side in [-1,1]:
		Kit.part(relay,Vector3(side*.65,6,0),Vector3(.14,12,.14),IRON,"tube",true)
		for level in 8:
			Kit.part(relay,Vector3(0,level*1.5+.75,0),Vector3(.08,2,.08),IRON).rotation.z = side*.71
	Kit.part(relay,Vector3(0,11,.3),Vector3(2,2,.46),"ddd8c3","round")
	Kit.part(relay,Vector3(0,1,.25),Vector3(1.6,2,.9),"505748","box",true)
	Kit.part(relay,Vector3(0,1.5,.72),Vector3(1.5,.26,.04),"f6ac47")
	for side in [-1,1]:
		Kit.block(self,Vector3(side*32,4,0),Vector3(.5,32,132))
		Kit.block(self,Vector3(0,4,side*64),Vector3(66,32,.5))
		for index in 6:
			var post := anchor(Vector2(side*5,index*12-31))
			Kit.part(post,Vector3(0,3,0),Vector3(.19,6.5,.19),WOOD,"tube",true)
			Kit.part(post,Vector3(0,5.8,0),Vector3(1.6,.13,.13),WOOD)
			if index<5:
				for section in 8:
					var depth := section*1.5+.75
					var cable := Kit.part(post,Vector3(0,5.92-.65*sin(depth*PI/12),depth),Vector3(.026,.026,1.54),"222322")
					cable.rotation.x = .17*cos(depth*PI/12)

func anchor(site: Vector2) -> Node3D:
	var root := Node3D.new()
	add_child(root)
	root.position = Vector3(site.x,Land.height(site.x,site.y),site.y)
	return root

func cottage(root: Node3D):
	var plaster := "b7ad95" if root.position.x>0 else "918776"
	Kit.part(root,Vector3(0,3.27,0),Vector3(7,.19,6),WOOD,"box",true)
	for edge in [-1,1]:
		Kit.part(root,Vector3(edge*3.4,1.22,0),Vector3(.2,4.3,6),plaster,"box",true)
		Kit.part(root,Vector3(0,2.81,edge*3),Vector3(7,1.1,.22),plaster,"box",true)
		for section in [-1,1]:
			Kit.part(root,Vector3(section*2.14,1.22,edge*3),Vector3(2.72,4.3,.22),plaster,"box",true)
			Kit.part(root,Vector3(section*.8,1.04,edge*3),Vector3(.1,2.51,.31),WOOD)
		Kit.part(root,Vector3(edge*2.46,.42,0),Vector3(1.28,.18,2),WOOD,"box",true)
		for leg in [-1,1]:
			Kit.part(root,Vector3(edge*2.46,-.05,leg*.72),Vector3(.92,.91,.14),WOOD)
		Kit.part(root,Vector3(edge*1.7,2.95,0),Vector3(.18,.4,6),WOOD)
	for side in [-1,1]:
		var roof := Kit.part(root,Vector3(side*1.87,4,0),Vector3(4.32,.24,7),"683e32")
		roof.rotation.z = -side*.43
		for index in 13:
			Kit.part(root,Vector3(side*1.87,4.13,index*.54-3.24),Vector3(4.3,.055,.07),"865446").rotation.z = roof.rotation.z
		for index in [-1,1]:
			var window := Node3D.new()
			root.add_child(window)
			window.position = Vector3(index*2,1.88,side*3.04)
			Kit.part(window,Vector3.ZERO,Vector3(1.44,1.6,.12),"2c3738")
			for offset in [-1,0,1]:
				Kit.part(window,Vector3(offset*.7,0,0),Vector3(.08,1.66,.21),WOOD)
				Kit.part(window,Vector3(0,offset*.77,0),Vector3(1.6,.09,.23),WOOD)
			Kit.part(root,Vector3(side*3.52,1.9,index*1.55),Vector3(.1,1.4,1.3),"343b39")
	for tier in 14:
		Kit.part(root,Vector3(0,3.36+tier*.11,0),Vector3(7.2-tier*.5,.115,6.02),"695444")
	Kit.part(root,Vector3(1.7,4.4,-1),Vector3(.65,2.5,.65),"785144")
