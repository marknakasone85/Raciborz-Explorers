extends "res://scripts/puzzle.gd"
## St Andrew's Eve: what does the shadow of the wax look like? Five shadows, four must be right. The higher the level, the more they've run.
const SHAPES := {"key": ["A key: a new home, or a secret", "Klucz: nowy dom albo tajemnica"], "ship": ["A ship: a journey", "Statek: podróż"], "heart": ["A heart: love", "Serce: miłość"], "house": ["A house: a warm winter", "Dom: ciepła zima"], "fish": ["A fish: plenty to eat", "Ryba: dostatek"], "bird": ["A bird: good news", "Ptak: dobra wiadomość"], "crown": ["A crown: you'll win something", "Korona: wygrana"], "tree": ["A tree: you'll grow", "Drzewo: urośniesz"], "cat": ["A cat: somebody's fond of you", "Kot: ktoś cię lubi"]}
const PTS := {
	"key": [[-90, -20], [-70, -52], [-35, -52], [-14, -24], [90, -22], [90, 30], [72, 30], [72, 2], [52, 2], [52, 24], [36, 24], [36, 2], [-14, 4], [-36, 34], [-70, 34], [-90, 4]],
	"ship": [[-96, 22], [-8, 22], [-8, 10], [-72, 10], [-8, -88], [0, -88], [66, 10], [6, 10], [6, 22], [96, 22], [64, 68], [-64, 68]],
	"heart": [[0, 80], [-78, 6], [-86, -36], [-58, -68], [-22, -64], [0, -34], [22, -64], [58, -68], [86, -36], [78, 6]],
	"house": [[-70, 76], [-70, -6], [-92, -6], [0, -84], [34, -54], [34, -78], [54, -78], [54, -38], [92, -6], [70, -6], [70, 76], [16, 76], [16, 28], [-16, 28], [-16, 76]],
	"fish": [[-96, -42], [-58, -8], [-20, -46], [30, -50], [72, -26], [94, 0], [72, 26], [30, 50], [-20, 46], [-58, 8], [-96, 42], [-80, 0]],
	"bird": [[-96, -14], [-40, -8], [-34, -70], [6, -20], [44, -30], [62, -46], [78, -34], [98, -28], [78, -18], [54, 20], [10, 40], [-6, 74], [-14, 42], [-52, 26]],
	"crown": [[-82, 60], [-92, -46], [-46, 4], [0, -72], [46, 4], [92, -46], [82, 60]],
	"tree": [[-14, 84], [-14, 34], [-60, 34], [-84, 4], [-62, -26], [-60, -62], [-18, -84], [30, -80], [62, -52], [66, -18], [84, 8], [56, 36], [14, 34], [14, 84]],
	"cat": [[-60, 80], [-70, 10], [-44, -26], [-52, -86], [-22, -62], [10, -62], [40, -86], [34, -26], [48, 20], [54, 60], [84, 48], [94, 10], [104, 14], [98, 62], [56, 82]]}
var now := ""
var ways: Array = []
var round_ := 0
var right := 0
var picked := -1
var _told_t := 0.0
var _order: Array = []
var wob: Array = []


func fresh() -> void:
	id = "feast:wax"
	round_ = 0
	right = 0
	_order = mix(SHAPES.keys())
	_next()


func _next() -> void:
	now = _order[round_]
	picked = -1
	var others: Array = SHAPES.keys().filter(func(k: String) -> bool: return k != now)
	ways = mix([now] + mix(others).slice(0, 2))
	var far: float = [0.0, 4.0, 8.0, 13.0][level]
	for n in 30:                                                     # (never so far that its edges cross: that can't be drawn)
		wob.clear()
		for i in 30:
			wob.append(Vector2(rng.randf_range(-1, 1), rng.randf_range(-1, 1)) * far)
		if not Geometry2D.triangulate_polygon(shape(now)).is_empty():
			break
		far *= 0.85
	task = ["What does the shadow look like?", "Co przypomina ten cień?"]


func shape(k: String) -> PackedVector2Array:                         # its corners, run and rounded like wax
	var l: Array = PTS[k]
	var p := PackedVector2Array()
	for i in l.size():
		p.append(Vector2(l[i][0], l[i][1]) + wob[i % wob.size()])
	for n in 2:
		var q := PackedVector2Array()
		for i in p.size():
			var a := p[i]
			var b := p[(i + 1) % p.size()]
			q.append(a.lerp(b, 0.22))
			q.append(a.lerp(b, 0.78))
		p = q
	return p


func _spot(i: int) -> Rect2:
	return Rect2(Vector2(40, 416 + i * 58), Vector2(wide - 80, 50))


func click(p: Vector2, _right: bool) -> void:
	for i in 3:
		if _spot(i).has_point(p):
			answer(i)


func _input(e: InputEvent) -> void:
	if not over and e is InputEventKey and e.pressed and not e.echo and e.physical_keycode >= KEY_1 and e.physical_keycode <= KEY_3:
		get_viewport().set_input_as_handled()
		answer(e.physical_keycode - KEY_1)


func answer(i: int) -> void:
	if picked >= 0:
		return
	picked = i
	var ok: bool = ways[i] == now
	right += int(ok)
	_told_t = 1.8
	Sfx.near("coin" if ok else "thunk")


func tip() -> void:
	for i in 3:
		if ways[i] != now:
			task = ["Certainly not number %d." % (i + 1), "Na pewno nie numer %d." % (i + 1)]
			return


func step(dt: float) -> void:
	if picked >= 0:
		_told_t -= dt
		if _told_t <= 0.0:
			round_ += 1
			if round_ < 5:
				_next()
			elif right >= 4:
				win(["You see things in the wax!", "Masz oko do wosku!"], ["Our brain looks for things it knows: faces in the clouds, a man in the Moon. It's a very useful habit, only not for telling the future.", "Nasz mózg wszędzie szuka znanych kształtów: twarzy w chmurach, Pana Twardowskiego na Księżycu. To bardzo pożyteczne, tylko nie do wróżenia."])
			else:
				lose(["%d of 5" % right, "%d z 5" % right], ["Four would do. Half close your eyes: that helps!", "Wystarczą cztery. Zmruż oczy, to pomaga!"])


func paint(r: Rect2) -> void:
	var o := r.position
	draw_rect(Rect2(o + Vector2(12, 12), Vector2(wide - 24, 388)), Color("e8b468"))
	var c := o + Vector2(wide * 0.5, 206)
	for i in 6:                                                       # candle light on the wall
		draw_circle(c, 186 - i * 26, Color(1.0, 0.86, 0.55, 0.10 + 0.02 * sin(t * 6.0 + i)))
	var s := 1.75 + 0.03 * sin(t * 5.0)
	var p := shape(now)
	for i in p.size():
		p[i] = c + p[i] * s
	if not Geometry2D.triangulate_polygon(p).is_empty():
		draw_colored_polygon(p, Color(0.22, 0.12, 0.06, 0.88))
	for i in 3:
		var q := _spot(i)
		q.position += o
		var col := UI.SKY
		if picked >= 0:
			col = UI.GREEN if ways[i] == now else (UI.RED if i == picked else Color(0.6, 0.62, 0.66))
		draw_style_box(UI.style(col, 14, 0.0), q)
		label(q.get_center(), "%d.  %s" % [i + 1, Words.pick(SHAPES[ways[i]])], 24, Color.WHITE, q.size.x - 30)
	label(o + Vector2(wide - 100, 40), "✓ %d   %d / 5" % [right, mini(5, round_ + 1)], 22, UI.INK, 170)
