extends "res://scripts/puzzle.gd"
## The old plan (walls.gd): from peg to peg right round the town, and the wall's there again. From the prison tower, whichever way you like. The wrong pegs say why they're wrong. Not a level game: once done, it's on your map for good, and the third star for the wall is yours.

const Walls := preload("res://scripts/walls.gd")
const BOX := Rect2(-400, -345, 720, 720)             # this much of the town
const SIDE := 580.0
## Pegs on the wall: indices of Walls.RING, all the way round
const ON := [15, 17, 19, 21, 23, 25, 27, 30, 31, 33, 0, 2, 4, 6, 8, 10, 12]
## The wrong ones: where, and why not
const OFF := [[Vector2(24, -300), ["That's the river! The Oder guarded this side, the wall stood behind it.", "Tam jest rzeka! Od tej strony broniła Odra, a mur stał za nią."]], [Vector2(150, -285), ["That's the river! The Oder guarded this side, the wall stood behind it.", "Tam jest rzeka! Od tej strony broniła Odra, a mur stał za nią."]],
	[Vector2(-6, 22), ["Right across the Rynek? Then half the market would be left outside!", "Przez sam Rynek? Wtedy pół targu zostałoby za murem!"]], [Vector2(45, 130), ["Then the parish church would be outside. It was well guarded inside!", "Wtedy fara byłaby za murem. A stała bezpiecznie w środku!"]],
	[Vector2(282, 60), ["Too far out: that's where the marshes were. Nobody attacked from there.", "Za daleko: tam były mokradła. Stamtąd nikt nie atakował."]], [Vector2(-372, 90), ["Too far out: outside the wall was a deep ditch, the moat.", "Za daleko: przed murem był głęboki rów, czyli fosa."]],
	[Vector2(-150, 345), ["Too far out: outside the wall was a deep ditch, the moat.", "Za daleko: przed murem był głęboki rów, czyli fosa."]], [Vector2(-130, -60), ["Then the nuns' convent would be outside!", "Wtedy klasztor sióstr byłby za murem!"]]]
var way: Array = [0]                                # which of ON you've been to, in order
var _map: Texture2D
var _msg: Array = ["", ""]
var _msg_t := 0.0
var _miss := -1
var _won_t := -1.0


func _init() -> void:
	free_tips = true
	level = 3


func fresh() -> void:
	task = ["From peg to peg: draw the wall right round the old town!", "Od kołka do kołka: obrysuj murem całe stare miasto!"]
	way = [0]
	_won_t = -1.0
	_map = load("res://art/atlas_centre.jpg")


func at(p: Vector2) -> Vector2:
	return Vector2(10, 10) + (p - BOX.position) / BOX.size * SIDE


func peg(i: int) -> Vector2:
	return at(Walls.RING[ON[i]])


## Which way round you're going: 1, -1, or 0 before the second peg
func turn_() -> int:
	return 0 if way.size() < 2 else (1 if posmod(way[1] - way[0], ON.size()) == 1 else -1)


func go(i: int) -> void:
	if _won_t >= 0.0 or over:
		return
	var here: int = way[-1]
	var d := posmod(i - here, ON.size())
	var near_ := d == 1 or d == ON.size() - 1
	if way.size() == ON.size() and i == 0:
		way.append(0)
		_won_t = 2.4
		_msg_t = 0.0
		Sfx.near("clap")
		return
	if i in way:
		return
	if not near_ or turn_() != 0 and d != posmod(turn_(), ON.size()):
		_miss = -1
		_say(["You've left a bit out. The wall went from one peg to the very next one.", "Brakuje kawałka. Mur biegł od jednego kołka do najbliższego następnego."])
		return
	way.append(i)
	_msg_t = 0.0
	Sfx.near("tick")


func click(p: Vector2, _right: bool) -> void:
	for i in ON.size():
		if peg(i).distance_to(p) < 19.0:
			go(i)
			return
	for i in OFF.size():
		if at(OFF[i][0]).distance_to(p) < 19.0:
			_miss = i
			_say(OFF[i][1])
			return


func _say(l: Array) -> void:
	_msg = l
	_msg_t = 5.0
	Sfx.near("tick")
	Sfx.read(Words.pick(l))


func tip() -> void:
	go(posmod(way[-1] + (turn_() if turn_() != 0 else 1), ON.size()))


func step(dt: float) -> void:
	_msg_t -= dt
	if _won_t >= 0.0:
		_won_t -= dt
		if _won_t < 0.0:
			_won_t = -1.0
			town.walls.ring_done()
			win(["That's the wall!", "Oto mur!"], ["About 1750 metres, seven metres high, three gates and eleven towers. When it wasn't needed any more, people built their houses right up against what was left. So bits of it are still hidden inside the walls of houses!", "Około 1750 metrów, siedem metrów wysokości, trzy bramy i jedenaście baszt. Kiedy mur przestał być potrzebny, do jego resztek dostawiano domy. Dlatego niektóre kawałki do dziś kryją się w ich ścianach!"])


func paint(b: Rect2) -> void:
	var o := b.position
	var s := 1400.0 / 2400.0
	draw_texture_rect_region(_map, Rect2(o + Vector2(10, 10), Vector2(SIDE, SIDE)), Rect2((BOX.position + Vector2(1200, 1200)) * s, BOX.size * s), Color(1.0, 0.95, 0.82))
	draw_rect(Rect2(o + Vector2(10, 10), Vector2(SIDE, SIDE)), Color(0.93, 0.84, 0.62, 0.34))
	for id_: String in Walls.ALL:                                          # what you've found
		var q: Dictionary = Walls.PIECES[id_]
		if q.has("line"):
			draw_polyline(PackedVector2Array((q["line"] as Array).map(func(p: Vector2) -> Vector2: return o + at(p))), UI.RED, 9.0, true)
	var done := PackedVector2Array()                                        # from peg to peg, along the ring itself
	for i in way.size() - 1:
		var a: int = ON[way[i]]
		var e: int = ON[way[i + 1]]
		var n := Walls.RING.size()
		var d := turn_()
		var j := a
		while true:
			done.append(o + at(Walls.RING[j]))
			if j == e:
				break
			j = posmod(j + d, n)
	if done.size() > 1:
		draw_polyline(done, Color("6e2a1c"), 13.0, true)
		draw_polyline(done, Color("c8623e"), 7.0, true)
	for i in OFF.size():
		_peg(o + at(OFF[i][0]), i == _miss and _msg_t > 0.0, false)
	for i in ON.size():
		_peg(o + peg(i), false, i in way)
	if _won_t < 0.0:
		draw_arc(o + peg(way[-1]), 21.0 + 3.0 * sin(t * 5.0), 0, TAU, 30, UI.GOLD, 5.0, true)
	else:
		for g: Array in Walls.GATES:                                        # and the gates
			var p := o + at(g[0])
			draw_style_box(UI.style(UI.GOLD, 5, 0.0, UI.INK, 3), Rect2(p - Vector2(13, 16), Vector2(26, 32)))
			draw_rect(Rect2(p - Vector2(5, 4), Vector2(10, 19)), UI.INK)
	for q: Array in [[Vector2(-2, -26), ["Rynek", "Rynek"]], [Vector2(70, 96), ["Church", "Fara"]], [Vector2(-205, -108), ["Museum", "Muzeum"]], [Vector2(-90, -318), ["The Oder", "Odra"]], [Vector2(-50, 326), ["Prison Tower", "Baszta"]]]:
		var p: Vector2 = o + at(q[0])
		draw_string_outline(font(), p - Vector2(90, -7), Words.pick(q[1]), HORIZONTAL_ALIGNMENT_CENTER, 180, 19, 7, UI.PAPER)
		draw_string(font(), p - Vector2(90, -7), Words.pick(q[1]), HORIZONTAL_ALIGNMENT_CENTER, 180, 19, UI.INK)
	var x := o.x + SIDE + 34.0
	var w := b.end.x - x - 24.0
	var y := o.y + 26.0
	for l: Array in [["Begin at the prison tower, with the golden ring.", "Zacznij od Baszty Więziennej, od złotego kółka."], ["The red bits are the pieces you've found.", "Czerwone kawałki to te, które już masz."], ["Inside: the Rynek, the church, the museum. Outside: the river.", "W środku: Rynek, fara i muzeum. Na zewnątrz: rzeka."]]:
		var h := draw_box(Words.pick(l), Vector2(x, y), w, 23, UI.PAPER, UI.SKY)
		y += h + 14.0
	if _msg_t > 0.0:
		draw_box(Words.pick(_msg), Vector2(x, y + 6.0), w, 24, Color("ffe9d6"), UI.RED)
	label(Vector2(x + w * 0.5, b.end.y - 28.0), "%d / %d" % [mini(way.size(), ON.size()), ON.size()], 30)


func draw_box(s: String, p: Vector2, w: float, fs: int, bg: Color, edge: Color) -> float:
	var h := font().get_multiline_string_size(s, HORIZONTAL_ALIGNMENT_LEFT, w - 32.0, fs).y + 24.0
	draw_style_box(UI.style(bg, 14, 0.0, edge, 3), Rect2(p, Vector2(w, h)))
	draw_multiline_string(font(), p + Vector2(16, 10 + fs), s, HORIZONTAL_ALIGNMENT_LEFT, w - 32.0, fs, -1, UI.INK)
	return h


func _peg(p: Vector2, bad: bool, on: bool) -> void:
	draw_circle(p + Vector2(0, 2), 12.0, Color(0, 0, 0, 0.35))
	draw_circle(p, 12.0, UI.INK)
	draw_circle(p, 9.5, UI.RED if bad else (Color("c8623e") if on else UI.PAPER))
