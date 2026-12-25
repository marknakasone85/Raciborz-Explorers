extends Node
## What's in the way (--test=what --at="x,z;x,z" [--map=east]): everything solid within 1.2 m, and how the ground lies
var town: Node3D
func _ready() -> void:
	await get_tree().create_timer(0.5).timeout
	for s: String in str(Settings.arg("at")).split(";"):
		var x := float(s.get_slice(",", 0))
		var z := float(s.get_slice(",", 1))
		var q := PhysicsShapeQueryParameters3D.new()
		var c := CylinderShape3D.new()
		c.radius = 1.0
		c.height = 1.4
		q.shape = c
		q.transform.origin = Vector3(x, town.floor_at(x, z) + 1.2, z)
		var l: Array = []
		for h: Dictionary in town.get_world_3d().direct_space_state.intersect_shape(q, 8):
			l.append(str(h["collider"].get_path()).trim_prefix("/root/Town/"))
		print("AT ", s, " floor %.2f, round it %.2f %.2f %.2f %.2f: " % [town.floor_at(x, z), town.floor_at(x + 0.5, z), town.floor_at(x - 0.5, z), town.floor_at(x, z + 0.5), town.floor_at(x, z - 0.5)], l)
	print("RESULT ALL GOOD")
	get_tree().quit()
