extends SceneTree
## All the things for the flat in a row: godot --path . --resolution 1700x900 --position 3200,2200 -s tests/decorsheet.gd -> shots/decor.jpg
func _init() -> void:
	_go.call_deferred()
func _go() -> void:
	await process_frame
	var P: Node = load("res://scripts/pics.gd").new()
	root.add_child(P)
	var g := GridContainer.new()
	g.columns = 6
	root.add_child(g)
	for id: String in load("res://scripts/data/decor.gd").LIST:
		var t := TextureRect.new()
		t.texture = P.thing(id)
		t.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		t.custom_minimum_size = Vector2(276, 290)
		g.add_child(t)
	await create_timer(1.0).timeout
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_jpg("res://shots/decor.jpg", 0.92)
	print("RESULT ALL GOOD")
	quit()
