extends Node
## What light costs (--test=light --disable-vsync before the --, a window, nothing else running): milliseconds of the graphics card in the flat with each trick, and a picture of each -> shots/light_*.jpg
var town: Node3D
func _ready() -> void:
	await get_tree().create_timer(1.5).timeout
	var l: Node = town.life
	l.set_process(false)
	l.minute = 1000
	l.paint_sky()
	l.home = l.Foods.ready()
	town.hud.refresh()
	town.hud.visible = false
	var f: Node3D = town.flat
	town.walker.look_from(f.to_global(Vector3(2.2 * f.s, 1.62, -1.6)), f.global_rotation.y + 0.30 * f.s, -0.16)
	await get_tree().create_timer(1.0).timeout
	var rid := get_tree().root.get_viewport_rid()
	RenderingServer.viewport_set_measure_render_time(rid, true)
	var env := func() -> Environment: return town.walker.cam.environment if town.walker.cam.environment else town._env.environment
	var probe := ReflectionProbe.new()
	probe.size = Vector3(10.4, 3.6, 10.6)
	probe.interior = true
	probe.box_projection = true
	probe.update_mode = ReflectionProbe.UPDATE_ONCE
	var tricks := {
		"plain": [func() -> void: pass, func() -> void: pass],
		"lamp_shadow": [func() -> void: f.lamps[0].shadow_enabled = true, func() -> void: f.lamps[0].shadow_enabled = false],
		"three_shadows": [func() -> void:
			for o in f.lamps: o.shadow_enabled = true, func() -> void:
			for o in f.lamps: o.shadow_enabled = false],
		"bounce_ssil": [func() -> void: env.call().ssil_enabled = true, func() -> void: env.call().ssil_enabled = false],
		"mirror_ssr": [func() -> void: env.call().ssr_enabled = true, func() -> void: env.call().ssr_enabled = false],
		"probe": [func() -> void:
			f.add_child(probe)
			probe.position = Vector3(0, 1.8, -5.2), func() -> void: f.remove_child(probe)],
	}
	for k: String in tricks:
		tricks[k][0].call()
		await get_tree().create_timer(1.2).timeout
		var t := 0.0
		for i in 60:
			await get_tree().process_frame
			t += RenderingServer.viewport_get_measured_render_time_gpu(rid)
		print("%-14s %.2f ms" % [k, t / 60.0])
		await RenderingServer.frame_post_draw
		get_viewport().get_texture().get_image().save_jpg("res://shots/light_%s.jpg" % k, 0.9)
		tricks[k][1].call()
		await get_tree().create_timer(0.3).timeout
	town.walker.look_from(Vector3(-6, town.floor_at(-6, 44) + 1.6, 44), 0.15, 0.06)
	await get_tree().create_timer(1.2).timeout
	var t := 0.0
	for i in 60:
		await get_tree().process_frame
		t += RenderingServer.viewport_get_measured_render_time_gpu(rid)
	print("on the Rynek   %.2f ms, %d frames a second" % [t / 60.0, Engine.get_frames_per_second()])
	print("RESULT ALL GOOD")
	get_tree().quit()
