extends Control
## Rubbing over a clay tile (walls.gd): hold the button and move the crayon over the paper, and what's on the tile comes through. Space rubs by itself, line by line, for whoever has no mouse. No star of its own: walls.gd counts the pieces.

const Words := preload("res://scripts/data/words.gd")
const UI := preload("res://scripts/ui.gd")
const Walls := preload("res://scripts/walls.gd")
const N := 64                              # the paper in so many squares each way
const ENOUGH := 0.62
const SIDE := 540.0
var hud: CanvasLayer
var town: Node3D
var piece := ""
var over := false
var _im: Image
var _tex: ImageTexture
var _relief := PackedFloat32Array()         # how high the tile is there, 0 to 1
var _ink := PackedFloat32Array()
var _col := Color(0.10, 0.22, 0.52)
var _last := Vector2(-1, -1)
var _self := 0.0                            # Space: where the crayon is by itself
var _done_t := 0.0
var _sound := 0.0


func _ready() -> void:
	set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	mouse_filter = MOUSE_FILTER_STOP
	_ink.resize(N * N)
	_relief.resize(N * N)
	_col = [Color(0.10, 0.22, 0.52), Color(0.52, 0.12, 0.14), Color(0.10, 0.36, 0.22), Color(0.40, 0.18, 0.44)][Walls.ALL.find(piece) % 4]
	var lines: Array = Walls.picture(Walls.PIECES[piece]["mark"])
	for y in N:
		for x in N:
			var p := (Vector2(x + 0.5, y + 0.5) / N * 2.0 - Vector2.ONE) * 1.12
			var d := 9.0
			for l: Array in lines:
				if l.size() == 1:
					d = minf(d, p.distance_to(l[0]) - 0.03)
				for i in l.size() - 1:
					d = minf(d, p.distance_to(Geometry2D.get_closest_point_to_segment(p, l[i], l[i + 1])))
			_relief[y * N + x] = 1.0 - smoothstep(0.035, 0.085, d)
			if absf(p.x) > 1.02 and absf(p.x) < 1.09 and absf(p.y) < 1.09 or absf(p.y) > 1.02 and absf(p.y) < 1.09 and absf(p.x) < 1.09:          # (the tile's rim)
				_relief[y * N + x] = 1.0
	_im = Image.create(N, N, false, Image.FORMAT_RGB8)
	_im.fill(Color(0.97, 0.96, 0.92))
	_tex = ImageTexture.create_from_image(_im)
	Sfx.read(Words.two("Rub the crayon over the paper!", "Pocieraj kredką po papierze!"))


func paper() -> Rect2:
	return Rect2((size.x - SIDE) * 0.5, (size.y - SIDE) * 0.5 + 24.0, SIDE, SIDE)


## The crayon goes from one spot to another (in squares of the paper)
func rub(a: Vector2, b: Vector2) -> void:
	if over:
		return
	var n := maxi(1, ceili(a.distance_to(b) / 1.5))
	for i in n:
		var p := a.lerp(b, float(i + 1) / n)
		for y in range(maxi(0, int(p.y - 5.0)), mini(N, int(p.y + 6.0))):
			for x in range(maxi(0, int(p.x - 5.0)), mini(N, int(p.x + 6.0))):
				var d := Vector2(x + 0.5, y + 0.5).distance_to(p)
				if d > 5.0:
					continue
				var j := y * N + x
				_ink[j] = minf(1.0, _ink[j] + 0.30 * (1.0 - d / 6.5))
				var grain := 0.75 + 0.25 * float(absi(hash(Vector2i(x, y))) % 100) / 100.0
				_im.set_pixel(x, y, Color(0.97, 0.96, 0.92).lerp(_col, _ink[j] * grain * lerpf(0.16, 0.95, _relief[j])))
	_tex.update(_im)
	if _sound <= 0.0:
		_sound = 0.16
		Sfx.near("step_grass", -2.0)
	if part() >= ENOUGH:
		over = true
		_done_t = 1.7
		for y in N:                                                      # (the rest comes by itself)
			for x in N:
				var j := y * N + x
				_ink[j] = maxf(_ink[j], 0.8)
				_im.set_pixel(x, y, Color(0.97, 0.96, 0.92).lerp(_col, _ink[j] * (0.75 + 0.25 * float(absi(hash(Vector2i(x, y))) % 100) / 100.0) * lerpf(0.16, 0.95, _relief[j])))
		_tex.update(_im)
		Sfx.near("clap")


## How much of the picture can be seen
func part() -> float:
	var a := 0.0
	var b := 0.0
	for j in N * N:
		b += _relief[j]
		a += _relief[j] * minf(1.0, _ink[j] * 1.6)
	return a / b


func _process(dt: float) -> void:
	_sound -= dt
	if over:
		_done_t -= dt
		if _done_t <= 0.0 and _done_t > -50.0:
			_done_t = -100.0
			var id := piece
			var w: Node3D = town.walls
			hud.close()
			w.found(id)
		queue_redraw()
		return
	if Input.is_physical_key_pressed(KEY_SPACE):
		var was := _snake(_self)
		_self += dt * 0.16
		rub(was, _snake(_self))
		_last = _snake(_self)
	queue_redraw()


func _snake(s: float) -> Vector2:
	var rows := 9.0
	var r := fposmod(s, 1.0) * rows
	var f := fposmod(r, 1.0)
	return Vector2(lerpf(2.0, N - 2.0, f if int(r) % 2 == 0 else 1.0 - f), (r + 0.5) / rows * N)


func _gui_input(e: InputEvent) -> void:
	if e is InputEventMouse:
		var p: Vector2 = (e.position - paper().position) / SIDE * N
		var on := Rect2(-6, -6, N + 12, N + 12).has_point(p)
		if e is InputEventMouseMotion and e.button_mask & MOUSE_BUTTON_MASK_LEFT and on:
			rub(_last if _last.x > -7.0 else p, p)
		elif e is InputEventMouseButton and e.pressed and e.button_index == MOUSE_BUTTON_LEFT and on:
			rub(p, p)
		_last = p if on else Vector2(-9, -9)
		accept_event()


func _draw() -> void:
	draw_rect(Rect2(Vector2.ZERO, size), Color(0.05, 0.08, 0.18, 0.72))
	var r := paper()
	var f := get_theme_default_font()
	var s := Words.two("Rub the crayon over the paper!", "Pocieraj kredką po papierze!") if not over else Words.two("There it is!", "Jest!")
	draw_string_outline(f, Vector2(0, r.position.y - 34), s, HORIZONTAL_ALIGNMENT_CENTER, size.x, 40, 12, UI.INK)
	draw_string(f, Vector2(0, r.position.y - 34), s, HORIZONTAL_ALIGNMENT_CENTER, size.x, 40, UI.GOLD if over else Color.WHITE)
	draw_rect(Rect2(r.position + Vector2(8, 12), r.size), Color(0, 0, 0, 0.35))
	draw_texture_rect(_tex, r, false)
	for q: Vector2 in [r.position, r.position + Vector2(r.size.x, 0), r.end, r.position + Vector2(0, r.size.y)]:          # bits of tape
		draw_circle(q, 15.0, Color(0.93, 0.80, 0.42, 0.85))
	if not over:
		var p := r.position + (_last if _last.x > -7.0 else Vector2(N * 0.5, N + 5.0)) / N * SIDE
		var d := Vector2(0.62, -0.78)
		draw_line(p, p + d * 118.0, UI.INK, 34.0)
		draw_line(p + d * 14.0, p + d * 114.0, _col.lightened(0.15), 26.0)
		draw_line(p, p + d * 15.0, _col, 14.0)
	var k := part()
	var b := Rect2(r.position.x, r.end.y + 22.0, r.size.x, 18.0)
	draw_style_box(UI.style(UI.INK, 9), b)
	draw_style_box(UI.style(UI.GREEN, 9), Rect2(b.position, Vector2(maxf(18.0, b.size.x * minf(1.0, k / ENOUGH)), b.size.y)))
