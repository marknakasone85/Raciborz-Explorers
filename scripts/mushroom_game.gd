extends Control
## Pani Hela looks into your basket (asked: "you can harvest mushrooms"): for each one you say whether it stays in the basket or not, and she says what it is and how to know it. On the first two levels what to look at
## is written beside it; on the third it isn't. She ends with the two rules every time.

const Words := preload("res://scripts/data/words.gd")
const UI := preload("res://scripts/ui.gd")
const Mushrooms := preload("res://scripts/data/mushrooms.gd")
var hud: CanvasLayer
var town: Node3D
var caps: Array = []
var at := 0
var right := 0
var good: Array = []
var level := 1
var _page: Control


func _ready() -> void:
	set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	caps = town.forest.basket.slice(0, 8)
	level = town.forest.level
	_show()


func _sheet(title: String) -> VBoxContainer:
	if _page:
		_page.queue_free()
	var c := CenterContainer.new()
	c.set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	add_child(c)
	_page = c
	var p := PanelContainer.new()
	p.add_theme_stylebox_override("panel", UI.style(UI.PAPER, 28, 30.0, UI.GOLD, 6))
	p.custom_minimum_size.x = 900
	c.add_child(p)
	var v := UI.column(14)
	p.add_child(v)
	v.add_child(UI.text(title, 34))
	return v


func _show() -> void:
	var q: Dictionary = Mushrooms.LIST[caps[at]]
	var v := _sheet(Words.two("Pani Hela: and this one?  (%d of %d)" % [at + 1, caps.size()], "Pani Hela: a ten?  (%d z %d)" % [at + 1, caps.size()]))
	var h := UI.row(26)
	v.add_child(h)
	h.add_child(UI.picture(hud.pics.mushroom(caps[at]), 300))
	var c := UI.column(12)
	h.add_child(UI.stretch(c))
	c.add_child(UI.text(Words.pick(q["look"]) if level < 3 else Words.two("Have a good look: the cap, underneath, the stem, the foot.", "Przyjrzyj się dobrze: kapelusz, spód, trzon, podstawa."), 25, UI.INK, 520))
	if level < 3:
		c.add_child(UI.text(Words.other(q["look"]), 16, Color(UI.INK, 0.5), 520))
		Sfx.read(Words.pick(q["look"]))
	var r := UI.row(14)
	v.add_child(r)
	var a := UI.button(Words.two("Into the basket", "Do koszyka"), choose.bind(true), UI.GREEN, 28, 74)
	a.name = "Keep"
	r.add_child(UI.stretch(a))
	var b := UI.button(Words.two("No, leave it", "Nie bierzemy"), choose.bind(false), UI.RED, 28, 74)
	b.name = "Leave"
	r.add_child(UI.stretch(b))


func choose(keep: bool) -> void:
	var q: Dictionary = Mushrooms.LIST[caps[at]]
	var ok: bool = keep == (q["kind"] == "good")
	right += int(ok)
	if ok and keep:
		good.append(caps[at])
	Sfx.near("coin" if ok else "thunk")
	var what: String = {"good": Words.two("A good one!", "Dobry grzyb!"), "no": Words.two("Not poisonous, but not for the pot.", "Nie jest trujący, ale do garnka się nie nadaje."), "poison": Words.two("Poisonous!", "Trujący!")}[q["kind"]]
	var v := _sheet(Words.two("You knew it! ", "Zgadza się! ") + what if ok else Words.two("Careful! ", "Uwaga! ") + what)
	var h := UI.row(26)
	v.add_child(h)
	h.add_child(UI.picture(hud.pics.mushroom(caps[at]), 300))
	var c := UI.column(10)
	h.add_child(UI.stretch(c))
	c.add_child(UI.text(Words.pick(q["name"]), 34, UI.GREEN if q["kind"] == "good" else UI.RED, 520))
	c.add_child(UI.text(Words.other(q["name"]), 18, Color(UI.INK, 0.55)))
	c.add_child(UI.text(Words.pick(q["look"]), 24, UI.INK, 520))
	var b := UI.button(Words.two("Next", "Dalej"), _next, UI.SKY, 28, 66)
	b.name = "Next"
	v.add_child(b)
	Sfx.read("%s. %s" % [Words.pick(q["name"]), what])


func _next() -> void:
	at += 1
	if at < caps.size():
		_show()
		return
	var got: int = town.forest.judged(right, caps.size(), good)
	Sfx.near("clap")
	var v := _sheet(Words.two("You knew %d of %d!  +%d zł" % [right, caps.size(), got], "Dobrych odpowiedzi: %d z %d!  +%d zł" % [right, caps.size(), got]))
	for r: Array in Mushrooms.RULES:
		v.add_child(UI.text(Words.pick(r), 26, UI.INK, 830))
	var b := UI.button(Words.two("I'll remember!", "Zapamiętam!"), hud.close, UI.GREEN, 28, 70)
	b.name = "Bye"
	v.add_child(b)
	Sfx.read(Words.pick(Mushrooms.RULES[0]) + " " + Words.pick(Mushrooms.RULES[1]))
