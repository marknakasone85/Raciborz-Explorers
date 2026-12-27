extends SceneTree
## Children, warm and cold weather: godot --path . --resolution 1700x1000 --position 3200,2200 -s tests/kids.gd -> shots/kids.jpg
func _init() -> void:
	_go.call_deferred()
func _go() -> void:
	await process_frame
	var C := load("res://scripts/costume.gd")
	var D := load("res://scripts/data/clothes.gd")
	var w := Node3D.new()
	root.add_child(w)
	var env := WorldEnvironment.new()
	env.environment = Environment.new()
	env.environment.background_mode = Environment.BG_COLOR
	env.environment.background_color = Color(0.62, 0.66, 0.68)
	env.environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.environment.ambient_light_color = Color(0.85, 0.88, 1.0)
	env.environment.ambient_light_energy = 0.6
	env.environment.tonemap_mode = Environment.TONE_MAPPER_AGX
	w.add_child(env)
	var sun := DirectionalLight3D.new()
	sun.rotation = Vector3(-0.7, 0.5, 0)
	sun.shadow_enabled = true
	sun.light_energy = 1.7
	w.add_child(sun)
	var i := 0
	var P := load("res://scripts/playground.gd")
	var ns := [1, 2, 3, 6, 7, 8, 11, 12, 13, 16, 17, 18]
	for j in 24:
		var f: Node3D = load("res://scripts/folk.gd").new()
		f.setup("today" if j < 12 else "today_w", ns[j % 12])
		f.hold("")
		w.add_child(f)
		P.small(f)
		P.dress(f, j % 12, j >= 12, j % 3 != 2)
		f.position = Vector3(-3.0 + (j % 12) * 0.5, 0.15 if j < 12 else -1.55, 0)
		f.rotation.y = PI + (0.3 if j % 2 == 0 else -0.35)
	var cam := Camera3D.new()
	cam.fov = 29
	cam.position = Vector3(0, 0.1, 7.9)
	w.add_child(cam)
	cam.look_at(Vector3(0, -0.10, 0))
	await create_timer(1.2).timeout
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_jpg("res://shots/kids.jpg", 0.92)
	print("RESULT ALL GOOD")
	quit()
