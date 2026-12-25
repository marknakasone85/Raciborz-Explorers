extends Control
## While the bus goes (bus.gd): where it's going, and "skip".

const Words := preload("res://scripts/data/words.gd")
const UI := preload("res://scripts/ui.gd")
var hud: CanvasLayer
var town: Node3D
var _to: Array = []
var _free := false


func _ready() -> void:
	set_anchors_and_offsets_preset(PRESET_FULL_RECT)


func says(to: Array, free: bool) -> void:
	_to = to
	_free = free
	Sfx.read(Words.two("This bus goes to: %s" % to[0], "Kierunek: %s" % to[1]))
	queue_redraw()


func _draw() -> void:
	if _to.is_empty():
		return
	var f := get_theme_default_font()
	var s := Words.pick(_to)
	var w := maxf(360.0, f.get_string_size(s, HORIZONTAL_ALIGNMENT_LEFT, -1, 30).x + 60.0)
	draw_style_box(UI.style(Color(UI.INK, 0.86), 20, 0.0, UI.GOLD, 4), Rect2(size.x * 0.5 - w * 0.5, 28, w, 88))
	draw_string(f, Vector2(size.x * 0.5 - w * 0.5, 58), Words.two("This bus goes to", "Kierunek"), HORIZONTAL_ALIGNMENT_CENTER, w, 18, Color(1, 1, 1, 0.8))
	draw_string(f, Vector2(size.x * 0.5 - w * 0.5, 98), s, HORIZONTAL_ALIGNMENT_CENTER, w, 30, UI.GOLD)
	if _free:
		draw_string_outline(f, Vector2(0, 150), Words.two("The driver smiles: \"Today you ride for nothing.\"", "Kierowca się uśmiecha: „Dziś jedziesz za darmo.”"), HORIZONTAL_ALIGNMENT_CENTER, size.x, 24, 8, UI.INK)
		draw_string(f, Vector2(0, 150), Words.two("The driver smiles: \"Today you ride for nothing.\"", "Kierowca się uśmiecha: „Dziś jedziesz za darmo.”"), HORIZONTAL_ALIGNMENT_CENTER, size.x, 24, Color.WHITE)
	var k := Words.two("Space: get there at once", "Spacja: od razu na miejscu")
	draw_string_outline(f, Vector2(0, size.y - 40), k, HORIZONTAL_ALIGNMENT_CENTER, size.x, 22, 8, UI.INK)
	draw_string(f, Vector2(0, size.y - 40), k, HORIZONTAL_ALIGNMENT_CENTER, size.x, 22, Color.WHITE)


func _input(e: InputEvent) -> void:
	if (e is InputEventKey and e.pressed and not e.echo and e.physical_keycode in [KEY_SPACE, KEY_F, KEY_ENTER, KEY_ESCAPE]) or (e is InputEventMouseButton and e.pressed):
		get_viewport().set_input_as_handled()
		town.bus.arrive()
