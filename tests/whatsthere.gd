extends Node
## What can you bump into near a place? (--test=whatsthere --at=x,z [--r=2.5] [--day=N]): a player-sized body looks into sixteen directions, 0.5 m a time, and says who's in the way
var town: Node3D
func _ready() -> void:
	while not town.ways.ready_:
		await get_tree().create_timer(0.1).timeout
	await get_tree().create_timer(1.0).timeout
	var a := str(Settings.arg("at")).split(",")
	var o := Vector3(float(a[0]), 0, float(a[1]))
	var space := town.get_world_3d().direct_space_state
	var cap := CapsuleShape3D.new()
	cap.radius = 0.34
	cap.height = 1.5
	var q := PhysicsShapeQueryParameters3D.new()
	q.shape = cap
	q.collision_mask = town.walker.collision_mask
	q.exclude = [town.walker.get_rid()]
	var seen := {}
	for i in 16:
		for k in range(0, int(float(Settings.arg("r", "2.5")) / 0.25) + 1):
			var d := Vector3(cos(TAU * i / 16.0), 0, sin(TAU * i / 16.0)) * k * 0.25
			var p := o + d
			p.y = town.floor_at(p.x, p.z) + 1.25
			q.transform.origin = p
			for h: Dictionary in space.intersect_shape(q, 4):
				var c: Node = h["collider"]
				var id := "%s shape %d" % [c.get_path(), h["shape"]]
				if not seen.has(id) or seen[id][0] > d.length():
					var b := ""
					var ow: Variant = c.shape_owner_get_owner(c.shape_find_owner(h["shape"])) if c is CollisionObject3D else null
					if ow is Node3D:
						b = "%s at %s" % [ow.get_class(), ow.global_position]
						if ow is CollisionShape3D and ow.shape is BoxShape3D:
							b += " box %s" % ow.shape.size
						elif ow is CollisionShape3D:
							b += " " + ow.shape.get_class()
					seen[id] = [d.length(), rad_to_deg(TAU * i / 16.0), b]
	for id: String in seen:
		print("near %.2f m, %3d deg: %s  %s" % [seen[id][0], seen[id][1], id, seen[id][2]])
	print("here: ", town.ways.grid.is_point_solid(town.ways.cell(o.x, o.z)), " floor ", town.floor_at(o.x, o.z))
	print("RESULT ALL GOOD")
	get_tree().quit()
