extends Node
## What the new looks cost (--test=lookcost --old=FILE, a window, 1600 x 900): one thing switched off and on again in turns, so other programs don't spoil it. FILE: an older walls.gdshader to compare with (git show ...)
var town: Node3D
func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	await get_tree().create_timer(2.0).timeout
	var l: Node = town.life
	l.told["letter"] = true
	l.minute = 660
	l.paint_sky()
	l.set_process(false)
	town.hud.visible = false
	var rid := get_tree().root.get_viewport_rid()
	RenderingServer.viewport_set_measure_render_time(rid, true)
	var sky: ShaderMaterial = town._env.environment.sky.sky_material
	var steps: int = sky.get_shader_parameter("puffs")
	var new_: Shader = town._walls.shader
	var old := Shader.new()
	if Settings.has_arg("old"):
		old.code = FileAccess.get_file_as_string(Settings.arg("old"))
	var parts := {"fronts": func(on: bool) -> void: town.fronts.visible = on, "clouds": func(on: bool) -> void: sky.set_shader_parameter("puffs", steps if on else 0),
		"windows": func(on: bool) -> void: town._walls.shader = new_ if on or old.code == "" else old, "puddles": func(on: bool) -> void: town.set_wet(1.0 if on else 0.0)}
	for q: Array in [["Rynek", 0.0, 20.0, 200.0, 4.0], ["street", -150.0, 120.0, 120.0, 5.0], ["blocks", -260.0, 380.0, 30.0, 8.0]]:
		town.walker.look_from(Vector3(q[1], town.floor_at(q[1], q[2]) + 1.7, q[2]), deg_to_rad(q[3]), deg_to_rad(q[4]))
		await get_tree().create_timer(1.5).timeout
		var says := ""
		for k: String in parts:
			var off: Array = []
			var on: Array = []
			for i in 14:
				parts[k].call(i % 2 == 0)
				for j in 3:
					await RenderingServer.frame_post_draw
				(on if i % 2 == 0 else off).append(RenderingServer.viewport_get_measured_render_time_gpu(rid))
			parts[k].call(k != "puddles")
			on.sort()
			off.sort()
			says += "  %s +%.2f ms (of %.1f)" % [k, on[on.size() / 3] - off[off.size() / 3], on[on.size() / 3]]
		print("COST %s:%s" % [q[0], says])
	print("RESULT ALL GOOD")
	get_tree().quit()
