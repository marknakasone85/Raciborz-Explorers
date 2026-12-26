extends Control
## What the three water games share (slide_game.gd, swim_game.gd, surf_game.gd): their own camera, the words on the picture, the sheet at the end, and putting everything back however it's left.

const Words := preload("res://scripts/data/words.gd")
const UI := preload("res://scripts/ui.gd")
const Kit := preload("res://scripts/kit.gd")
const Keys := preload("res://scripts/keys.gd")
const Folk := preload("res://scripts/folk.gd")
const Summer := preload("res://scripts/summer.gd")
var hud: CanvasLayer
var town: Node3D
var level := 1
var lido: Node3D
var cam := Camera3D.new()
var things: Array[Node] = []            # everything that's been put into the town for the game
var over := false
var leave := Vector3.INF                # where you stand afterwards
var leave_way := 0.0
var _page: Control
var _say := ""
var _say_t := 0.0


func _ready() -> void:
	set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	lido = home()
	cam.fov = 70.0
	cam.near = 0.05
	cam.far = 2500.0
	put(cam)
	cam.current = true
	town.walker.frozen = true
	town.walker.velocity = Vector3.ZERO
	begin()


## Whose place it is: its things go in there, and "once more" is asked of it (playground.gd has games like these too)
func home() -> Node3D:
	return town.lido


func begin() -> void:
	pass


func put(n: Node) -> Node:
	lido.add_child(n)
	things.append(n)
	return n


func _exit_tree() -> void:
	for n in things:
		if is_instance_valid(n):
			n.queue_free()
	things.clear()
	var next: Control = hud._page                                 # ("once more": the next game has begun already, and its camera stays)
	if next != self and is_instance_valid(next) and next.get("lido") != null:
		next.cam.current = true
		return
	var w: CharacterBody3D = town.walker
	if is_instance_valid(w) and w.is_inside_tree():
		w.frozen = false
		w.cam.current = true
		if leave != Vector3.INF:
			w.place(leave + Vector3.UP * 0.05, leave_way)


func say(en: String, pl: String, secs := 1.6) -> void:
	_say = Words.two(en, pl)
	_say_t = secs


func _draw_say(dt: float) -> void:
	_say_t -= dt
	if _say_t > 0.0:
		big(_say, size.y * 0.30, 54, UI.GOLD)


func big(t: String, y: float, fs: int, col := Color.WHITE) -> void:
	var f := get_theme_default_font()
	draw_string_outline(f, Vector2(0, y), t, HORIZONTAL_ALIGNMENT_CENTER, size.x, fs, 12, UI.INK)
	draw_string(f, Vector2(0, y), t, HORIZONTAL_ALIGNMENT_CENTER, size.x, fs, col)


## Which keys: [[keys, what for]...] along the bottom
func keys_line(rows: Array) -> void:
	var f := get_theme_default_font()
	var wide := 0.0
	for r: Array in rows:
		wide += Keys.wide(f, r[0], 34.0) + f.get_string_size(r[1], HORIZONTAL_ALIGNMENT_LEFT, -1, 22).x + 46.0
	var x := (size.x - wide) * 0.5
	for r: Array in rows:
		Keys.paint(self, f, Vector2(x, size.y - 56), r[0], 34.0)
		x += Keys.wide(f, r[0], 34.0) + 10.0
		draw_string_outline(f, Vector2(x, size.y - 31), r[1], HORIZONTAL_ALIGNMENT_LEFT, -1, 22, 7, UI.INK)
		draw_string(f, Vector2(x, size.y - 31), r[1], HORIZONTAL_ALIGNMENT_LEFT, -1, 22, Color.WHITE)
		x += f.get_string_size(r[1], HORIZONTAL_ALIGNMENT_LEFT, -1, 22).x + 36.0


static func pressed(e: InputEvent, codes: Array) -> bool:
	return e is InputEventKey and e.pressed and not e.echo and e.physical_keycode in codes


static func held(a: Key, b: Key, c: Key, d: Key) -> float:
	return float(Input.is_physical_key_pressed(b) or Input.is_physical_key_pressed(d)) - float(Input.is_physical_key_pressed(a) or Input.is_physical_key_pressed(c))


## Somebody else, dressed for the pool, on something that moves
func friend(kind: String, n: int, shirt: Color, sitting: bool, top := "shirt") -> Node3D:
	var hold := Node3D.new()
	put(hold)
	var f := Folk.new()
	f.setup(kind, n)
	f.hold("")
	Summer.wear(f, shirt, Color(0.12, 0.18, 0.36), kind == "today_w", top)
	hold.add_child(f)
	if sitting:
		Summer.sit_down(f, true)
	return hold


## How it went: a title, a line, "again" and "all right"
func finish(title: Array, line: Array, win: bool, who: String, pay: int) -> void:
	over = true
	var got := 0
	if who != "":
		var life: Node = town.life
		var had := int(life.stars.get(who, 0))
		got = life.won(who, maxi(had, level) if win else had, pay if win else 3)
	Sfx.near("clap" if win else "coin")
	if not Settings.has_arg("test") or Settings.has_arg("mouse"):
		Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	var c := CenterContainer.new()
	c.set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	add_child(c)
	_page = c
	var p := PanelContainer.new()
	p.add_theme_stylebox_override("panel", UI.style(UI.PAPER, 28, 30.0, UI.GOLD, 6))
	p.custom_minimum_size.x = 760
	c.add_child(p)
	var v := UI.column(14)
	p.add_child(v)
	v.add_child(UI.text(Words.pick(title), 40, UI.GREEN if win else UI.SKY))
	v.add_child(UI.text(Words.pick(line), 26, UI.INK, 700))
	v.add_child(UI.text(Words.other(line), 16, Color(UI.INK, 0.5), 700))
	if got > 0:
		v.add_child(UI.text("+ %d zł" % got, 32, UI.GREEN))
	var r := UI.row(14)
	v.add_child(r)
	var again := UI.button(Words.two("Once more", "Jeszcze raz"), func() -> void:
		var h := hud
		var l := lido
		var g: String = get_script().resource_path.get_file().trim_suffix("_game.gd")
		var lv := level
		h.close()
		l.game(g, lv), UI.SKY, 28, 68)
	again.name = "Again"
	r.add_child(UI.stretch(again))
	var bye := UI.button(Words.two("All right!", "Dobrze!"), hud.close, UI.GREEN, 28, 68)
	bye.name = "Bye"
	r.add_child(UI.stretch(bye))
	Sfx.read(Words.pick(title) + " " + Words.pick(line))
