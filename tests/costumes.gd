extends SceneTree
## Every outfit, on two of your looks: godot --path . --resolution 1700x1000 --position 3200,2200 -s tests/costumes.gd -> shots/costumes.jpg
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
	var near := ""                                          # -- --kinds=nun,nun,kacper,melchior,baltazar: these kinds of folk.gd instead, nearer; kings with their crowns
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--kinds="):
			near = a.trim_prefix("--kinds=")
	for k: String in near.split(",", false):
		var f: Node3D = load("res://scripts/folk.gd").new()
		f.setup(k, i)
		w.add_child(f)
		f.position = Vector3(-1.75 + i * 0.86, -0.9, 0)
		f.rotation.y = PI + [0.35, 2.6, -0.2, 0.3, -0.3][i % 5]
		if k in ["kacper", "melchior", "baltazar"]:
			var c: RefCounted = load("res://scripts/kit.gd").new()
			load("res://scripts/parade.gd")._crown(c)
			c.put(f._head)
		i += 1
	if "--heads" in OS.get_cmdline_user_args():
		for j in 18:
			var f: Node3D = load("res://scripts/folk.gd").new()
			var n: int = [1, 2, 5, 7, 8, 10, 13, 14, 16][j % 9] + (0 if j < 9 else 20)
			f.setup("today" if j < 9 else "today_w", n)
			w.add_child(f)
			f.position = Vector3(-3.9 + (j % 9) * 0.98, 0 if j < 9 else -2.15, 0)
			f.rotation.y = PI
			print(j, " ", n)
	for id: String in (D.ORDER if not "--heads" in OS.get_cmdline_user_args() and near == "" else []):
		for k in 2:
			var f: Node3D = C.figure(k, id)
			w.add_child(f)
			f.position = Vector3(-3.9 + i * 0.98, 0 if k == 0 else -2.15, 0)
			f.rotation.y = PI + (0.35 if k == 0 else -0.3)
			f.pace = 0.0 if i % 2 == 0 else 1.2
		i += 1
	var cam := Camera3D.new()
	cam.fov = 34 if near == "" else 17
	cam.position = Vector3(0, 0.1, 7.9)
	w.add_child(cam)
	cam.look_at(Vector3(0, -0.10, 0))
	await create_timer(1.2).timeout
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_jpg("res://shots/%s.jpg" % ("heads" if "--heads" in OS.get_cmdline_user_args() else ("kinds" if near != "" else "costumes")), 0.92)
	print("RESULT ALL GOOD")
	quit()
