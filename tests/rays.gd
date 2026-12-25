extends Node
## A wall felt with rays (--test=rays --from=x,z --to=x,z --deep=20 --high=1.5,6 --step=0.5): along the line from-to, to its left; how far to the first wall
var town: Node3D
func _ready() -> void:
	await get_tree().create_timer(0.5).timeout
	var a := Vector2(float(Settings.arg("from").get_slice(",", 0)), float(Settings.arg("from").get_slice(",", 1)))
	var b := Vector2(float(Settings.arg("to").get_slice(",", 0)), float(Settings.arg("to").get_slice(",", 1)))
	var al := (b - a).normalized()
	var n := Vector2(al.y, -al.x)
	var deep := float(Settings.arg("deep", "20"))
	var s := 0.0
	while s <= a.distance_to(b):
		var p := a + al * s
		var l := "%5.1f (%.1f, %.1f) ground %.1f " % [s, p.x, p.y, town.height(p.x, p.y)]
		for h: String in str(Settings.arg("high", "1.5,6")).split(","):
			var y: float = town.height(p.x, p.y) + float(h)
			var q := PhysicsRayQueryParameters3D.create(Vector3(p.x, y, p.y), Vector3(p.x + n.x * deep, y, p.y + n.y * deep))
			q.hit_back_faces = true
			var r: Dictionary = town.get_world_3d().direct_space_state.intersect_ray(q)
			l += "  %s: %s" % [h, "-" if r.is_empty() else "%.2f" % Vector2(r["position"].x - p.x, r["position"].z - p.y).length()]
		print("RAY ", l)
		s += float(Settings.arg("step", "0.5"))
	print("RESULT ALL GOOD")
	get_tree().quit()
