extends RefCounted

const Land = preload("res://world/land.gd")
var grid := AStarGrid2D.new()

func _init(grounds: Node3D):
	grid.region = Rect2i(-16,-48,33,97)
	grid.diagonal_mode = AStarGrid2D.DIAGONAL_MODE_ONLY_IF_NO_OBSTACLES
	grid.update()
	for shape in grounds.find_children("*","CollisionShape3D",true,false):
		if not shape.shape is BoxShape3D:
			continue
		var pos: Vector3 = shape.global_position
		var extent: Vector3 = shape.shape.size*.5
		if pos.y-extent.y>Land.height(pos.x,pos.z)+1.85:
			continue
		var start := Vector2i(ceili(pos.x-extent.x-.42),ceili(pos.z-extent.z-.42))
		var end := Vector2i(floori(pos.x+extent.x+.42),floori(pos.z+extent.z+.42))
		var bounds := Rect2i(start,end-start+Vector2i.ONE).intersection(grid.region)
		if bounds.has_area():
			grid.fill_solid_region(bounds)

func nearest(point: Vector3) -> Vector2i:
	var cell := Vector2i(clampi(roundi(point.x),-16,16),clampi(roundi(point.z),-48,48))
	if not grid.is_point_solid(cell):
		return cell
	for radius in range(1,8):
		for horizontal in range(-radius,radius+1):
			for vertical in range(-radius,radius+1):
				var candidate := cell+Vector2i(horizontal,vertical)
				if grid.is_in_boundsv(candidate) and not grid.is_point_solid(candidate):
					return candidate
	return cell

func path(start: Vector3,finish: Vector3) -> PackedVector2Array:
	return grid.get_point_path(nearest(start),nearest(finish),true)
