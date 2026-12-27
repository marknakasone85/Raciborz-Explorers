extends SceneTree
## Every head there is, from the front and from the side: godot --path . --resolution 1900x1080 --position 3200,2200 -s tests/headsheet.gd [-- --only=you0,k_you0] -> shots/heads.jpg
func _init() -> void:
	_go.call_deferred()
func _go() -> void:
	await process_frame
	var H: GDScript = load("res://scripts/heads.gd")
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
	var who: Array = []
	var wide := 9
	for f in DirAccess.get_files_at("res://art/heads"):
		if f.ends_with(".res") and not f.ends_with("_pic.res"):
			who.append(f.trim_suffix(".res"))
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--only="):
			who = Array(a.trim_prefix("--only=").split(","))
			wide = mini(9, who.size())
	for i in who.size():
		for j in 2:
			var n := Node3D.new()
			w.add_child(n)
			H.put(n, {"who": who[i], "skin": Color(0.78, 0.58, 0.46), "hair": H.HAIRS[i % H.HAIRS.size()] if not who[i][0] in ["o", "g"] else H.GREYS[i % 5], "bald": false, "hat": 9.0, "beard": 0.0, "tash": false, "bald_top": 9.0}, i)
			n.position = Vector3((i % wide - (wide - 1) * 0.5) * 0.36, -(i / wide) * 0.84 - j * 0.40, 0)
			n.rotation.y = PI + (0.0 if j == 0 else 0.9)
		var l := Label3D.new()
		l.text = who[i]
		l.pixel_size = 0.0006
		l.position = Vector3((i % wide - (wide - 1) * 0.5) * 0.36, -(i / wide) * 0.84 - 0.14, 0.1)
		w.add_child(l)
	var rows := (who.size() + wide - 1) / wide
	var cam := Camera3D.new()
	cam.projection = Camera3D.PROJECTION_ORTHOGONAL
	cam.size = maxf(wide * 0.37 / 1.58, rows * 0.86)
	cam.position = Vector3(0, -(rows - 1) * 0.42 - 0.08, 5.0)
	w.add_child(cam)
	await create_timer(1.5).timeout
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_jpg("res://shots/heads.jpg", 0.92)
	print("RESULT ALL GOOD")
	quit()
