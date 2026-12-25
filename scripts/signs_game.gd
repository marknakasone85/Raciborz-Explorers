extends "res://scripts/puzzle.gd"
## Secret signs, in the museum (asked): a word written in hieroglyphs, and a key. Every sign stands for a sound, as the Egyptians really used them. 1: the whole key. 2: some of it is worn away: guess. 3: two words, more worn away.

const LETTERS := "ABDFGIKLMNOPRSTU"
const WORDS_PL := [["NIL", "KOT", "LIS", "ROSA", "TRON", "PALMA", "SMOK", "MAPA"], ["MUMIA", "FARAON", "KORONA", "SKARB", "PAPIRUS", "LAMPA", "SFINKS", "KROKODYL"], ["STARA MAPA", "KORONA FARAONA", "KOT I MUMIA", "PIRAMIDA", "SKARB NAD NILUM", "DUMNA PANI"]]
const WORDS_EN := [["SUN", "LION", "GOLD", "SAND", "KING", "PALM", "MAP", "BOAT"], ["PAPIRUS", "ISLAND", "RABBIT", "SPIRIT", "SKARAB", "PIRAT", "ROMAN", "DRAGON"], ["GOLD MASK", "SUN AND SAND", "MAP OF GOLD", "KING AND LION", "STAR IN SAND", "SALT AND BRONS"]]
var word := ""
var typed: Array = []                     # a letter for each place, or ""
var worn: Array = []                    # letters the key doesn't show
var round_ := 0
var _done_t := -1.0
var _shake := 0.0


func fresh() -> void:
	id = "mus:signs"
	round_ = 0
	_next()


func _next() -> void:
	task = [["", ""], ["What does it say? Look every sign up in the key on the right.", "Co tu jest napisane? Znajdź każdy znak w kluczu po prawej."], ["Some of the key is worn away. Guess what fits!", "Część klucza się zatarła. Zgadnij, co pasuje!"], ["A longer message, and more is worn away.", "Dłuższa wiadomość, a zatarło się jeszcze więcej."]][level]
	var list: Array = ((WORDS_PL if Words.lang() == "pl" else WORDS_EN)[level - 1] as Array).filter(func(w: String) -> bool: return w != word and Array(w.replace(" ", "").split("")).all(func(c: String) -> bool: return c in LETTERS))
	word = list[rng.randi() % list.size()]
	typed = Array(word.split("")).map(func(c: String) -> String: return " " if c == " " else "")
	var own := {}
	for c: String in word.replace(" ", ""):
		own[c] = true
	var pool: Array = own.keys()
	mix(pool)
	worn = pool.slice(0, [0, 0, 2, 3][level])
	_done_t = -1.0


func at_() -> int:                                                  # the next empty place
	return typed.find("")


func put(c: String) -> void:
	var i := at_()
	if i < 0 or _done_t >= 0.0:
		return
	typed[i] = c
	Sfx.near("tick")
	if at_() < 0:
		if "".join(typed) == word:
			_done_t = 1.0
			Sfx.near("coin")
		else:
			_shake = 0.6
			Sfx.near("thunk")
			for k in word.length():                                 # what's wrong goes away again
				if typed[k] != word[k]:
					typed[k] = ""


func back() -> void:
	for i in range(typed.size() - 1, -1, -1):
		if typed[i] != "" and typed[i] != " ":
			typed[i] = ""
			return


func tip() -> void:
	var i := at_()
	if i >= 0:
		put(word[i])


func _input(e: InputEvent) -> void:
	if over or not (e is InputEventKey) or not e.pressed or e.echo:
		return
	var c := OS.get_keycode_string(e.keycode)
	if c.length() == 1 and c in LETTERS:
		get_viewport().set_input_as_handled()
		put(c)
	elif e.keycode == KEY_BACKSPACE:
		get_viewport().set_input_as_handled()
		back()


func _key(i: int) -> Vector2:
	return Vector2(wide - 300 + (i % 4) * 74, 84 + (i / 4) * 106)


func _letter(i: int) -> Vector2:
	return Vector2(66 + (i % 8) * 74, high - 128 + (i / 8) * 68)


func click(p: Vector2, _right: bool) -> void:
	for i in LETTERS.length():
		if _letter(i).distance_to(p) < 34.0:
			put(LETTERS[i])
			return
	for i in word.length():
		if _place(i).distance_to(p) < 40.0 and typed[i] != " " and _done_t < 0.0:
			typed[i] = ""


func _place(i: int) -> Vector2:
	var n := word.length()
	var row := 8
	var cols := mini(n, row)
	return Vector2(330 - (cols - 1) * 37 + (i % row) * 74, (120 if n <= row else 84) + (i / row) * 170)


func step(dt: float) -> void:
	_shake = maxf(0.0, _shake - dt)
	if _done_t >= 0.0:
		_done_t -= dt
		if _done_t < 0.0:
			round_ += 1
			if round_ < 2:
				_next()
			else:
				win(["You can read it!", "Potrafisz to przeczytać!"], [["", ""], ["The Egyptians wrote like this for more than three thousand years. Vowels they mostly left out.", "Egipcjanie pisali tak przez ponad trzy tysiące lat. Samogłoski zwykle opuszczali."], ["For a long time nobody could read hieroglyphs. In 1822 Jean-François Champollion worked them out, with a stone that said the same thing in three scripts.", "Długo nikt nie umiał czytać hieroglifów. W 1822 roku odczytał je Jean-François Champollion dzięki kamieniowi z tym samym tekstem w trzech pismach."], ["The mummy in Racibórz's museum is about 2,800 years old. It came to the town in the nineteenth century.", "Mumia z raciborskiego muzeum ma około 2800 lat. Trafiła do miasta w XIX wieku."]][level])


func paint(r: Rect2) -> void:
	var a := r.position
	draw_style_box(UI.style(Color("e3c98f"), 14, 0.0, Color("a57f3e"), 3), Rect2(a + Vector2(24, 24), Vector2(610, 400)))
	for i in 60:
		draw_circle(a + Vector2(30 + fposmod(i * 97.0, 595.0), 30 + fposmod(i * 61.0, 388.0)), 2.0, Color(0.6, 0.44, 0.2, 0.25))
	for i in word.length():
		if word[i] == " ":
			continue
		var c := a + _place(i) + Vector2(sin(_shake * 50.0) * 6.0 * _shake, 0)
		glyph(word[i], c, 30.0)
		draw_style_box(UI.style(Color(1, 1, 1, 0.75) if i != at_() else Color("ffe9a8"), 8, 0.0, UI.INK, 2), Rect2(c + Vector2(-28, 44), Vector2(56, 52)))
		label(c + Vector2(0, 70), typed[i], 36, UI.GREEN if _done_t >= 0.0 else UI.INK, 60)
	draw_style_box(UI.style(Color("f4ead0"), 14, 0.0, Color("a57f3e"), 3), Rect2(a + Vector2(650, 24), Vector2(wide - 674, 458)))
	label(a + Vector2(wide - 188, 44), Words.two("The key", "Klucz"), 22, UI.RED, 200)
	for i in LETTERS.length():
		var c := a + _key(i)
		var l := LETTERS[i]
		glyph(l, c + Vector2(0, 6), 21.0)
		label(c + Vector2(0, 48), l if not l in worn else "?", 24, UI.INK if not l in worn else UI.RED, 60)
	for i in LETTERS.length():
		var c := a + _letter(i)
		draw_circle(c, 31, UI.SKY)
		label(c, LETTERS[i], 32, Color.WHITE, 60)
	label(a + Vector2(wide - 188, high - 62), Words.two("Click letters, or type them", "Klikaj litery albo pisz"), 20, UI.INK, 300)


## The signs, drawn simply: A vulture, B a foot, D a hand, F a horned viper, G a jar stand, I a reed, K a basket, L a lion, M an owl, N water, O a lasso, P a stool, R a mouth, S folded cloth, T a loaf, U a quail chick
func glyph(l: String, c: Vector2, s: float) -> void:
	draw_sign(self, l, c, s)


static func draw_sign(on: CanvasItem, l: String, c: Vector2, s: float) -> void:
	var ink := Color("4a2c12")
	var w := maxf(2.5, s * 0.11)
	var L := func(pts: Array) -> void: on.draw_polyline(PackedVector2Array(pts.map(func(q: Array) -> Vector2: return c + Vector2(q[0], q[1]) * s)), ink, w, true)
	var F := func(pts: Array, col: Color) -> void: on.draw_colored_polygon(PackedVector2Array(pts.map(func(q: Array) -> Vector2: return c + Vector2(q[0], q[1]) * s)), col)
	match l:
		"A", "U", "M":                                             # three birds
			var fat := 0.34 if l == "A" else (0.44 if l == "U" else 0.40)
			F.call([[-0.7, 0.55], [-0.2, -0.05 - fat * 0.6], [0.3, -0.25], [0.45, 0.2], [0.1, 0.55]], Color("c8752e") if l == "A" else (Color("e0b03c") if l == "U" else Color("8a6a3c")))
			on.draw_circle(c + Vector2(0.36, -0.52) * s, s * (0.22 if l != "M" else 0.32), Color("c8752e") if l == "A" else (Color("e0b03c") if l == "U" else Color("8a6a3c")))
			if l == "M":
				for e: float in [-0.12, 0.14]:
					on.draw_circle(c + Vector2(0.36 + e, -0.54) * s, s * 0.10, Color.WHITE)
					on.draw_circle(c + Vector2(0.36 + e, -0.54) * s, s * 0.05, ink)
				L.call([[0.12, -0.78], [0.22, -0.92]])
				L.call([[0.52, -0.90], [0.62, -0.76]])
			else:
				L.call([[0.55, -0.52], [0.82, -0.44], [0.78, -0.30 if l == "A" else -0.42]])
				on.draw_circle(c + Vector2(0.40, -0.56) * s, s * 0.05, ink)
			L.call([[-0.05, 0.55], [-0.05, 0.92], [0.12, 0.92]])
			L.call([[0.18, 0.52], [0.18, 0.92], [0.35, 0.92]])
			L.call([[-0.7, 0.55], [-0.2, -0.05 - fat * 0.6], [0.3, -0.3]])
		"B":
			F.call([[-0.15, -0.9], [0.2, -0.9], [0.18, 0.35], [0.85, 0.62], [0.85, 0.85], [-0.2, 0.85]], Color("c98d5e"))
			L.call([[-0.15, -0.9], [-0.2, 0.85], [0.85, 0.85], [0.85, 0.62], [0.18, 0.35], [0.2, -0.9]])
		"D":
			F.call([[-0.95, -0.12], [0.1, -0.2], [0.95, -0.12], [0.95, 0.2], [0.1, 0.28], [-0.95, 0.15]], Color("c98d5e"))
			for y: float in [-0.10, 0.02, 0.13]:
				L.call([[0.35, y], [0.95, y]])
			L.call([[0.0, -0.18], [0.35, -0.5], [0.5, -0.42]])
		"F":
			L.call([[-0.95, 0.35], [-0.6, 0.1], [-0.25, 0.35], [0.1, 0.1], [0.45, 0.3], [0.7, -0.1], [0.92, -0.12]])
			L.call([[0.72, -0.12], [0.66, -0.42]])
			L.call([[0.84, -0.14], [0.92, -0.42]])
		"G":
			F.call([[-0.4, -0.55], [0.4, -0.55], [0.7, 0.75], [-0.7, 0.75]], Color("d2683a"))
			L.call([[-0.4, -0.55], [0.4, -0.55], [0.7, 0.75], [-0.7, 0.75], [-0.4, -0.55]])
			L.call([[-0.22, 0.3], [0.0, -0.1], [0.22, 0.3]])
		"I":
			F.call([[0.0, -0.95], [0.32, -0.5], [0.26, 0.05], [0.0, 0.2], [-0.12, -0.3]], Color("6d9a3c"))
			L.call([[0.0, 0.95], [0.0, -0.95], [0.32, -0.5], [0.26, 0.05], [0.0, 0.2]])
		"K":
			F.call([[-0.85, -0.15], [0.7, -0.15], [0.45, 0.45], [-0.5, 0.45]], Color("7fae5a"))
			L.call([[-0.85, -0.15], [0.7, -0.15], [0.45, 0.45], [-0.5, 0.45], [-0.85, -0.15]])
			L.call([[0.7, -0.15], [0.98, 0.0], [0.9, 0.25], [0.58, 0.2]])
		"L":
			F.call([[-0.9, 0.35], [-0.75, -0.15], [0.2, -0.2], [0.35, 0.35]], Color("e0b03c"))
			on.draw_circle(c + Vector2(0.48, -0.32) * s, s * 0.36, Color("b8762a"))
			on.draw_circle(c + Vector2(0.54, -0.28) * s, s * 0.22, Color("e0b03c"))
			on.draw_circle(c + Vector2(0.60, -0.32) * s, s * 0.05, ink)
			L.call([[-0.9, 0.35], [0.95, 0.35], [0.95, 0.2], [0.35, 0.2]])
			L.call([[-0.88, 0.2], [-1.0, -0.2], [-0.86, -0.42]])
		"N":
			for y: float in [-0.3, 0.0, 0.3]:
				var pts: Array = []
				for i in 13:
					pts.append([-0.95 + i * 0.158, y + (0.11 if i % 2 == 0 else -0.11)])
				on.draw_polyline(PackedVector2Array(pts.map(func(q: Array) -> Vector2: return c + Vector2(q[0], q[1]) * s)), Color("2f6fb0"), w, true)
		"O":
			on.draw_arc(c + Vector2(0, -0.3) * s, s * 0.45, 0.6, TAU + 0.2, 28, ink, w, true)
			L.call([[0.36, -0.02], [-0.45, 0.85]])
			L.call([[0.05, 0.14], [0.55, 0.85]])
		"P":
			F.call([[-0.62, -0.62], [0.62, -0.62], [0.62, 0.62], [-0.62, 0.62]], Color("9cc4dc"))
			L.call([[-0.62, -0.62], [0.62, -0.62], [0.62, 0.62], [-0.62, 0.62], [-0.62, -0.62]])
			for y: float in [-0.2, 0.2]:
				L.call([[-0.62, y], [0.62, y]])
		"R":
			var m := PackedVector2Array()
			for i in 13:
				m.append(c + Vector2(-0.95 + i * 0.158, -0.34 * sin(PI * i / 12.0)) * s)
			for i in 13:
				m.append(c + Vector2(0.95 - i * 0.158, 0.34 * sin(PI * i / 12.0) + 0.001) * s)
			on.draw_colored_polygon(m, Color("d2683a"))
			m.append(m[0])
			on.draw_polyline(m, ink, w, true)
		"S":
			L.call([[-0.2, 0.9], [-0.2, -0.75], [0.0, -0.92], [0.25, -0.75], [0.25, 0.25]])
		"T":
			var m := PackedVector2Array([c + Vector2(-0.6, 0.35) * s])
			for i in 13:
				m.append(c + Vector2(-0.6 * cos(PI * i / 12.0), 0.35 - 0.68 * sin(PI * i / 12.0) - 0.001) * s)
			on.draw_colored_polygon(m, Color("c98d5e"))
			m.append(m[0])
			on.draw_polyline(m, ink, w, true)
