extends SceneTree
## All the animals in a row: godot --path . --resolution 1700x950 --position 3200,2200 -s tests/animalsheet.gd -> shots/animals.jpg
class Flat extends Node3D:
	func floor_at(_x: float, _z: float) -> float: return 0.0
func _init() -> void:
	_go.call_deferred()
func _go() -> void:
	var A := load("res://scripts/animal.gd")
	var w := Flat.new()
	root.add_child(w)
	var env := WorldEnvironment.new()
	env.environment = Environment.new()
	env.environment.background_mode = Environment.BG_COLOR
	env.environment.background_color = Color(0.66, 0.78, 0.88)
	env.environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.environment.ambient_light_color = Color(0.85, 0.90, 1.0)
	env.environment.ambient_light_energy = 0.55
	env.environment.ssao_enabled = true
	env.environment.tonemap_mode = Environment.TONE_MAPPER_AGX
	w.add_child(env)
	var sun := DirectionalLight3D.new()
	sun.rotation = Vector3(-0.8, 0.6, 0)
	sun.shadow_enabled = true
	sun.light_energy = 1.7
	w.add_child(sun)
	var g := MeshInstance3D.new()
	var pm := PlaneMesh.new()
	pm.size = Vector2(30, 30)
	var gm := StandardMaterial3D.new()
	gm.albedo_color = Color(0.36, 0.50, 0.24)
	pm.material = gm
	g.mesh = pm
	w.add_child(g)
	var cam := Camera3D.new()
	w.add_child(cam)
	cam.fov = 38
	cam.current = true
	var rows := [[["pony", 0], ["donkey", 0], ["deer", 0], ["goat", 0], ["goat", 1], ["sheep", 0], ["peacock", 9]], [["dog", 0], ["dog", 2], ["cat", 0], ["cat", 1], ["heron", 0], ["stork", 0], ["mallard", 0], ["mallard", 1], ["pigeon", 0], ["rabbit", 0], ["rabbit", 1], ["squirrel", 0], ["hedgehog", 0]]]
	for r in 2:
		var x := -3.6 if r == 0 else -2.35
		for q: Array in rows[r]:
			var a: Node3D = A.new()
			a.setup(q[0], q[1])
			a.town = w
			a.calm = true
			w.add_child(a)
			a.home = Vector3(x, 0, -1.6 if r == 0 else 0.95)
			a.position = a.home
			a.rotation.y = -1.9 if r == 0 else -2.2
			x += 1.2 if r == 0 else (0.62 if q[0] in ["dog", "stork", "heron"] else 0.40)
	cam.look_at_from_position(Vector3(0, 1.7, 4.6), Vector3(0, 0.42, 0.0))
	for i in 40:
		await process_frame
	root.get_viewport().get_texture().get_image().save_jpg("res://shots/animals.jpg", 0.92)
	cam.fov = 22
	cam.look_at_from_position(Vector3(1.0, 1.1, 4.4), Vector3(1.0, 0.25, 0.9))
	for i in 10:
		await process_frame
	root.get_viewport().get_texture().get_image().save_jpg("res://shots/animals2.jpg", 0.92)
	quit()
