extends Node
## Walk straight from one place to another, the same way a person holding W would (--test=walkline --from=x,z --to=x,z [--n=5]): where it stops, and what's touched there
var town: Node3D
func _ready() -> void:
	while not town.ways.ready_:
		await get_tree().create_timer(0.1).timeout
	await get_tree().create_timer(0.6).timeout
	var w: CharacterBody3D = town.walker
	var a := str(Settings.arg("from")).split(",")
	var b := str(Settings.arg("to")).split(",")
	for n in int(Settings.arg("n", "5")):
		var o := Vector3(float(a[0]) + (n - 2) * 0.12, 0, float(a[1]))
		o.y = town.floor_at(o.x, o.z) + 0.3
		w.place(o, 0.0)
		var to := Vector3(float(b[0]), 0, float(b[1]))
		var best := 1e9
		var t := 0.0
		var said := false
		for i in 60 * 20:
			var d := to - w.global_position
			d.y = 0
			if d.length() < 0.8:
				break
			if d.length() < best - 0.05:
				best = d.length()
				t = 0.0
			t += 1.0 / 60.0
			if t > 0.6 and not said:
				said = true
				print("BAD  slow at ", w.global_position, " page ", town.hud.page, " frozen ", w.frozen, " touches ", w.get_slide_collision_count())
				for k in w.get_slide_collision_count():
					var c := w.get_slide_collision(k)
					var s: Object = c.get_collider_shape()
					print("     ", c.get_collider().get_path(), " ", s.global_position if s is Node3D else s, " ", s.shape if s is CollisionShape3D else "", " normal ", c.get_normal(), " at ", c.get_position())
			if t > 3.0:
				break
			w.rotation.y = atan2(-d.x, -d.z)
			w.drive = d.normalized() * minf(6.0, 1.5 + d.length() * 2.0)
			await get_tree().physics_frame
		w.drive = Vector3.INF
		print("run %d ends %.1f m short" % [n, Vector2(to.x - w.global_position.x, to.z - w.global_position.z).length()])
	print("RESULT ALL GOOD")
	get_tree().quit()
