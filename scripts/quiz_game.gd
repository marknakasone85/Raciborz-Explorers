extends Control
## Pani Ania's third game: who eats what? Six animals, three answers each; she says why every time.

const Words := preload("res://scripts/data/words.gd")
const UI := preload("res://scripts/ui.gd")
const Animals := preload("res://scripts/data/animals.gd")
## What else may be offered: only what it surely doesn't eat (a rabbit likes hay, too, and a cat likes fish)
const NEVER := {"hay": ["insects", "fish", "meat"], "greens": ["insects", "fish", "meat"], "grain": ["hay", "fish", "meat"], "nuts": ["hay", "fish", "meat"], "insects": ["hay", "greens", "nuts"], "fish": ["hay", "greens", "nuts"], "meat": ["hay", "greens", "nuts"]}
var hud: CanvasLayer
var town: Node3D
var asked: Array = []
var at := 0
var right := 0
var answers: Array = []
var _page: Control


func _ready() -> void:
	set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	var all: Array = Animals.LIST.keys()
	all.shuffle()
	asked = all.slice(0, 6)
	_ask()


func _sheet(title: String) -> VBoxContainer:
	if _page:
		_page.queue_free()
	var c := CenterContainer.new()
	c.set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	add_child(c)
	_page = c
	var p := PanelContainer.new()
	p.add_theme_stylebox_override("panel", UI.style(UI.PAPER, 28, 30.0, UI.GOLD, 6))
	p.custom_minimum_size.x = 860
	c.add_child(p)
	var v := UI.column(14)
	p.add_child(v)
	v.add_child(UI.text(title, 36))
	return v


func _ask() -> void:
	var k: String = asked[at]
	var q: Dictionary = Animals.LIST[k]
	answers = [q["eats"]]
	var rest: Array = NEVER[q["eats"]].duplicate()
	rest.shuffle()
	answers.append_array(rest.slice(0, 2))
	answers.shuffle()
	var v := _sheet(Words.two("What does it eat?  (%d of 6)" % (at + 1), "Co ono je?  (%d z 6)" % (at + 1)))
	var h := UI.row(26)
	v.add_child(h)
	h.add_child(UI.picture(hud.pics.animal(k), 230))
	var c := UI.column(10)
	h.add_child(UI.stretch(c))
	c.add_child(UI.text(Words.pick(q["name"]), 34))
	c.add_child(UI.text(Words.other(q["name"]), 18, Color(UI.INK, 0.55)))
	for i in 3:
		var b := UI.button(Words.pick(Animals.FOODS[answers[i]]), choose.bind(i), UI.SKY, 25, 62)
		b.name = "Answer%d" % (i + 1)
		c.add_child(b)
	Sfx.read(Words.two("What does it eat? %s" % q["name"][0], "Co je? %s" % q["name"][1]))


func choose(i: int) -> void:
	var q: Dictionary = Animals.LIST[asked[at]]
	var ok: bool = answers[i] == q["eats"]
	right += int(ok)
	Sfx.near("coin" if ok else "thunk")
	var v := _sheet(Words.two("That's right!", "Zgadza się!") if ok else Words.two("Not quite!", "Nie całkiem!"))
	var h := UI.row(26)
	v.add_child(h)
	h.add_child(UI.picture(hud.pics.animal(asked[at]), 230))
	var c := UI.column(10)
	h.add_child(UI.stretch(c))
	c.add_child(UI.text("%s: %s" % [Words.pick(q["name"]), Words.pick(Animals.FOODS[q["eats"]])], 30, UI.GREEN, 540))
	c.add_child(UI.text(Words.pick(q["say"]), 24, UI.INK, 540))
	c.add_child(UI.text(Words.other(q["say"]), 16, Color(UI.INK, 0.5), 540))
	var b := UI.button(Words.two("Next", "Dalej"), _next, UI.GREEN, 28, 66)
	b.name = "Next"
	v.add_child(b)
	Sfx.read(Words.pick(q["say"]))


func _next() -> void:
	at += 1
	if at < asked.size():
		_ask()
		return
	var life: Node = town.life
	var got: int = life.won("ania", 3 if right >= 5 else int(life.stars.get("ania", 0)), 4 + right)
	Sfx.near("clap")
	var v := _sheet(Words.two("%d of 6!" % right, "%d z 6!" % right))
	v.add_child(UI.text(Words.two("You know a lot about animals. +%d zł" % got, "Sporo wiesz o zwierzętach! +%d zł" % got) if right >= 5 else Words.two("Watch them for a while, and try again. +%d zł" % got, "Popatrz na nie chwilę i spróbuj jeszcze raz. +%d zł" % got), 27, UI.INK, 780))
	var b := UI.button(Words.two("All right!", "Dobrze!"), hud.close, UI.GREEN, 28, 66)
	b.name = "Bye"
	v.add_child(b)
