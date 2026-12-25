extends SceneTree
## All the foods on a table: godot --path . --resolution 1500x900 --position 3200,2200 -s tests/foodsheet.gd -> shots/foods.jpg
func _init() -> void:
	_go.call_deferred()
func _go() -> void:
	var Foods := load("res://scripts/data/foods.gd")
	var Food := load("res://scripts/food.gd")
	var KitS := load("res://scripts/kit.gd")
	var w := Node3D.new()
	root.add_child(w)
	var env := WorldEnvironment.new()
	env.environment = Environment.new()
	env.environment.background_mode = Environment.BG_COLOR
	env.environment.background_color = Color(0.80, 0.76, 0.68)
	env.environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.environment.ambient_light_color = Color(0.85, 0.88, 1.0)
	env.environment.ambient_light_energy = 0.5
	env.environment.ssao_enabled = true
	env.environment.tonemap_mode = Environment.TONE_MAPPER_AGX
	w.add_child(env)
	var sun := DirectionalLight3D.new()
	sun.rotation = Vector3(-0.9, 0.6, 0)
	sun.shadow_enabled = true
	sun.light_color = Color(1, 0.94, 0.84)
	sun.light_energy = 1.6
	w.add_child(sun)
	var k = KitS.new()
	k.box(Vector3(0, -0.04, 0), Vector3(3.2, 0.04, 2.0), Color(0.52, 0.34, 0.20), KitS.WOOD)
	k.put(w)
	var list: Array = Foods.ready().slice(40 if "--last" in OS.get_cmdline_user_args() else 0)
	for i in list.size():
		for g in 1:
			var m: Node3D = Food.model(list[i], g == 1)
			m.position = Vector3((i % 8 - 3.5) * 0.35, 0, (i / 8 - 1.5) * 0.42)
			w.add_child(m)
	var cam := Camera3D.new()
	w.add_child(cam)
	cam.fov = 40
	cam.look_at_from_position(Vector3(0, 1.75, 2.45), Vector3(0, 0.0, 0.05))
	cam.current = true
	for i in 20:
		await process_frame
	root.get_viewport().get_texture().get_image().save_jpg("res://shots/foods.jpg", 0.92)
	quit()
