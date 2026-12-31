extends Node
## What a picture of the Rynek costs (--test=rynekcost, a window, --disable-vsync before the --): from four places, the graphics card's and the processor's milliseconds (the middle one of 90 pictures). Run it in turns with an older copy of the game to compare
var town: Node3D
func _ready() -> void:
	await get_tree().create_timer(2.5).timeout
	Settings.choose("high")
	town.life.day = 14
	await get_tree().create_timer(1.0).timeout
	town.life.minute = 690.0
	town.life.paint_sky()
	town.life.set_process(false)
	var w: CharacterBody3D = town.walker
	w.frozen = true
	var v := get_viewport().get_viewport_rid()
	RenderingServer.viewport_set_measure_render_time(v, true)
	var l := ""
	for q: Array in [[-6, 44, 0.0], [0, -50, PI], [20, 0, PI * 0.5], [-252, 690, 0.0]]:
		w.look_from(Vector3(q[0], town.floor_at(q[0], q[1]) + 1.7, q[1]), q[2], 0.0)
		await get_tree().create_timer(0.8).timeout
		var g := []
		var c := []
		for i in 90:
			await get_tree().process_frame
			g.append(RenderingServer.viewport_get_measured_render_time_gpu(v))
			c.append(RenderingServer.viewport_get_measured_render_time_cpu(v))
		g.sort()
		c.sort()
		l += "  %.1f/%.1f" % [g[45], c[45]]
	print("COST", l, "  draws ", RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_DRAW_CALLS_IN_FRAME))
	print("RESULT ALL GOOD")
	get_tree().quit()
