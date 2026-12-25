extends Control
## What you see through the camera (snaps.gd): the frame, lines for thirds, a box round whatever it's found, and the picture you've just taken with its stars and a tip.

const Words := preload("res://scripts/data/words.gd")
const UI := preload("res://scripts/ui.gd")
var town: Node3D
var _shot: PanelContainer
var _shot_t := 0.0
var _flash := 0.0


func _ready() -> void:
	set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	mouse_filter = MOUSE_FILTER_IGNORE


func _process(dt: float) -> void:
	_flash = maxf(0.0, _flash - dt * 4.0)
	if _shot:
		_shot_t -= dt
		_shot.modulate.a = clampf(_shot_t * 2.0, 0.0, 1.0)
		if _shot_t <= 0.0:
			_shot.queue_free()
			_shot = null
	queue_redraw()


func _draw() -> void:
	var f := get_theme_default_font()
	var h := size.y
	var w := h * 4.0 / 3.0
	var r := Rect2((size.x - w) * 0.5, 0, w, h)
	if r.position.x > 0.0:
		draw_rect(Rect2(0, 0, r.position.x, h), Color(0.02, 0.02, 0.04, 0.80))
		draw_rect(Rect2(r.end.x, 0, r.position.x + 1.0, h), Color(0.02, 0.02, 0.04, 0.80))
	for i in [1, 2]:
		draw_line(Vector2(r.position.x + w * i / 3.0, 0), Vector2(r.position.x + w * i / 3.0, h), Color(1, 1, 1, 0.16), 1.5)
		draw_line(Vector2(r.position.x, h * i / 3.0), Vector2(r.end.x, h * i / 3.0), Color(1, 1, 1, 0.16), 1.5)
	var inn := r.grow(-26.0)
	for q: Array in [[inn.position, 1, 1], [Vector2(inn.end.x, inn.position.y), -1, 1], [Vector2(inn.position.x, inn.end.y), 1, -1], [inn.end, -1, -1]]:
		draw_line(q[0], q[0] + Vector2(46 * q[1], 0), Color.WHITE, 4.0)
		draw_line(q[0], q[0] + Vector2(0, 46 * q[2]), Color.WHITE, 4.0)
	var now: Dictionary = town.snaps.now
	if not now.is_empty() and now["key"] != "":
		var col: Color = [Color.WHITE, Color(1, 1, 1), UI.GOLD, Color("5fe08a")][now["stars"]]
		if now.has("at") and (now["key"] as String).begins_with("animal:"):
			var c := r.get_center() + Vector2(now["at"].x * w, -now["at"].y * h) * 0.5
			var s := clampf(float(now["big"]) * h * 0.75, 34.0, h * 0.46)
			for q: Array in [[-1, -1], [1, -1], [-1, 1], [1, 1]]:
				var o := c + Vector2(q[0], q[1]) * s
				draw_line(o, o - Vector2(q[0] * s * 0.4, 0), col, 4.0)
				draw_line(o, o - Vector2(0, q[1] * s * 0.4), col, 4.0)
		var t := "%s   %s" % [Words.pick(town.snaps.name_of(now["key"])), "★".repeat(now["stars"]) + "☆".repeat(3 - now["stars"])]
		draw_string_outline(f, Vector2(0, h - 84), t, HORIZONTAL_ALIGNMENT_CENTER, size.x, 32, 9, UI.INK)
		draw_string(f, Vector2(0, h - 84), t, HORIZONTAL_ALIGNMENT_CENTER, size.x, 32, col)
	var keys := Words.two("Click or Space: take the picture     Wheel or Q, E: zoom     C: put it away", "Klik lub Spacja: zdjęcie     Kółko myszy lub Q, E: zoom     C: schowaj aparat")
	draw_string_outline(f, Vector2(0, h - 42), keys, HORIZONTAL_ALIGNMENT_CENTER, size.x, 20, 7, UI.INK)
	draw_string(f, Vector2(0, h - 42), keys, HORIZONTAL_ALIGNMENT_CENTER, size.x, 20, Color.WHITE)
	var info := "%.1f×     %s     %d / %d" % [town.snaps.zoom, town.life.clock(), town.snaps.album.size(), town.snaps.MOST]
	draw_string_outline(f, Vector2(0, 62), info, HORIZONTAL_ALIGNMENT_CENTER, size.x, 24, 8, UI.INK)
	draw_string(f, Vector2(0, 62), info, HORIZONTAL_ALIGNMENT_CENTER, size.x, 24, Color.WHITE)
	if _flash > 0.0:
		draw_rect(Rect2(Vector2.ZERO, size), Color(0, 0, 0, _flash))


## The picture, like one from an instant camera
func developed(q: Dictionary, t: Texture2D, tip: Array) -> void:
	_flash = 1.0
	if _shot:
		_shot.queue_free()
	_shot = PanelContainer.new()
	_shot.add_theme_stylebox_override("panel", UI.style(Color(0.99, 0.98, 0.95), 6, 14.0))
	_shot.set_anchors_and_offsets_preset(PRESET_TOP_RIGHT)
	_shot.grow_horizontal = GROW_DIRECTION_BEGIN
	_shot.offset_right = -24
	_shot.offset_top = 92
	_shot.mouse_filter = MOUSE_FILTER_IGNORE
	_shot.rotation = 0.03
	add_child(_shot)
	var v := UI.column(4)
	_shot.add_child(v)
	if t:
		var p := UI.picture(t, 280)
		p.custom_minimum_size = Vector2(300, 225)
		v.add_child(p)
	v.add_child(UI.text(town.snaps.title(q), 24, UI.INK, 300))
	if q["key"] != "":
		v.add_child(UI.text("★".repeat(q["stars"]) + "☆".repeat(3 - q["stars"]), 32, Color("e0a010")))
	v.add_child(UI.text(Words.pick(tip), 19, Color(UI.INK, 0.8), 300))
	_shot_t = 5.0
	Sfx.read(Words.pick(tip))
