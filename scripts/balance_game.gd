extends "res://scripts/puzzle.gd"
## The great scales in the science centre: how do you weigh something with only four weights? Three things to weigh. 1: weights of 1, 2, 4, 8. 2: the same, up to 15, and no trying: the scales only move when you press "Weigh".
## 3: weights of 1, 3, 9, 27 which may lie on both sides.

const THINGS := [["a hedgehog", "jeż"], ["a watermelon", "arbuz"], ["a goose", "gęś"], ["a school bag", "plecak"], ["a dog", "pies"], ["a sack of flour", "worek mąki"], ["a cat", "kot"], ["a bicycle", "rower"], ["a pumpkin", "dynia"]]
var weights: Array = []
var where: Array = []                     # 0 on the table, 1 right, -1 left (with the thing)
var thing := 0
var name_ := 0
var round_ := 0
var angle := 0.0
var speed := 0.0
var weighed := true
var _done_t := -1.0
var _go: Button


func fresh() -> void:
	id = "ex:balance"
	task = [["", ""], ["Put weights on the right until the scales are level. A click moves a weight.", "Kładź odważniki po prawej, aż waga się wyrówna. Kliknięcie przenosi odważnik."], ["This time work it out first: then press \"Weigh\".", "Tym razem najpierw policz, a potem naciśnij „Ważę”."], ["Now a weight may go on either side: click again to move it to the left.", "Teraz odważnik może leżeć po obu stronach: kliknij drugi raz, a przejdzie na lewo."]][level]
	weights = [1, 2, 4, 8] if level < 3 else [1, 3, 9, 27]
	round_ = 0
	_next()
	if _go == null:
		_go = UI.button(Words.two("Weigh", "Ważę"), weigh, UI.GREEN, 26, 60)
		_go.name = "Weigh"
		_buttons.add_child(_go)
	_go.visible = level == 2


func _next() -> void:
	where = [0, 0, 0, 0]
	name_ = rng.randi() % THINGS.size()
	var was := thing
	while thing == was:
		thing = rng.randi_range(3, 15) if level < 3 else rng.randi_range(5, 38)
		if level == 3 and round_ == 0:
			thing = [2, 6, 8, 5, 7][rng.randi() % 5]                       # (needs one on the left)
	weighed = level != 2
	_done_t = -1.0


func sum() -> int:                                                  # right minus left
	var s := -thing
	for i in 4:
		s += weights[i] * where[i]
	return s


func _spot(i: int) -> Rect2:
	var s := 62.0 + 8.0 * i
	var turn_ := angle * 300.0
	match where[i]:
		1: return Rect2(Vector2(wide * 0.5 + 226 + (i % 2) * 88 - 60, 232 + turn_ + (0 if i < 2 else -70) + (70 - s)), Vector2(s, s))
		-1: return Rect2(Vector2(wide * 0.5 - 230 + (i % 2) * 70 + 34, 232 - turn_ + (0 if i < 2 else -70) + (70 - s)), Vector2(s, s))
	return Rect2(Vector2(wide * 0.5 - 220 + i * 115, high - 30 - s), Vector2(s, s))


func click(p: Vector2, _right: bool) -> void:
	if _done_t >= 0.0:
		return
	for i in 4:
		if _spot(i).grow(8.0).has_point(p):
			move(i)
			return


func move(i: int) -> void:
	where[i] = {0: 1, 1: (-1 if level == 3 else 0), -1: 0}[where[i]]
	Sfx.near("thunk", -8.0)
	if level == 2:
		weighed = false
	elif sum() == 0:
		_done_t = 1.6


func weigh() -> void:
	weighed = true
	Sfx.near("thunk")
	if sum() == 0:
		_done_t = 1.6


func tip() -> void:                                                # says how heavy it is; or which way to go
	task = ["It weighs %d kg. Which weights make %d?" % [thing, thing], "Waży %d kg. Które odważniki dają razem %d?" % [thing, thing]]


func answer() -> Array:
	var best: Array = []
	for a in 81:
		var w := [a % 3 - 1, a / 3 % 3 - 1, a / 9 % 3 - 1, a / 27 - 1]
		if level < 3 and -1 in w:
			continue
		var s := 0
		for i in 4:
			s += weights[i] * w[i]
		if s == thing:
			best = w
	return best


func step(dt: float) -> void:
	var want := clampf(sum() * (0.05 if level < 3 else 0.03), -0.24, 0.24) if weighed else 0.0
	speed += ((want - angle) * 40.0 - speed * 5.0) * dt
	angle += speed * dt
	if _done_t >= 0.0:
		_done_t -= dt
		if _done_t < 0.0:
			round_ += 1
			if round_ < 3:
				Sfx.near("coin")
				_next()
			else:
				win(["Perfectly balanced!", "Idealna równowaga!"], [["", ""], ["With 1, 2, 4 and 8 you can make every number up to 15. Computers count just like that.", "Z 1, 2, 4 i 8 złożysz każdą liczbę do 15. Dokładnie tak liczą komputery."], ["You worked it out in your head, before the scales moved. That's what a prediction is!", "Wynik był w twojej głowie, zanim waga drgnęła. Tak naukowcy sprawdzają swoje przewidywania!"], ["With 1, 3, 9 and 27 on both sides you can weigh everything up to 40: four weights are enough!", "Mając 1, 3, 9 i 27 i dwie szalki, zważysz wszystko do 40 kg. Wystarczą cztery odważniki!"]][level])


func paint(r: Rect2) -> void:
	var a := r.position
	var c := a + Vector2(wide * 0.5, 130)
	draw_style_box(UI.style(Color("7d5a36"), 10, 0.0), Rect2(a + Vector2(wide * 0.5 - 16, 130), Vector2(32, 330)))
	draw_style_box(UI.style(Color("5e4226"), 14, 0.0), Rect2(a + Vector2(wide * 0.5 - 140, 440), Vector2(280, 30)))
	var v := Vector2.from_angle(angle) * 260.0
	draw_line(c - v, c + v, Color("8a6a43").darkened(0.2), 22.0, true)
	draw_line(c - v, c + v, Color("d8b36a"), 13.0, true)
	draw_circle(c, 24, Color("d8b36a"))
	draw_colored_polygon(PackedVector2Array([c + Vector2(0, 62).rotated(angle * 2.0), c + Vector2(-9, 0), c + Vector2(9, 0)]), Color("b5432f"))
	for s: float in [-1.0, 1.0]:
		var p := c + v * s
		var pan := p + Vector2(0, 180)
		draw_line(p, pan + Vector2(-110, 0), Color("6b5232"), 3.0, true)
		draw_line(p, pan + Vector2(110, 0), Color("6b5232"), 3.0, true)
		draw_style_box(UI.style(Color("c9a35c"), 12, 0.0, Color("8a6a43"), 3), Rect2(pan - Vector2(130, 0), Vector2(260, 20)))
	var l := c - v + Vector2(-46, 180)
	draw_style_box(UI.style(Color("7fb3d5"), 22, 0.0, UI.INK, 3), Rect2(l - Vector2(70, 92), Vector2(116, 92)))
	label(l - Vector2(12, 58), "?", 44, UI.INK, 100)
	label(l - Vector2(12, 18), Words.pick(THINGS[name_]), 17, UI.INK, 130)
	for i in 4:
		var q := _spot(i)
		q.position += a
		draw_style_box(UI.style(Color("5b6472"), 12, 0.0, Color("333a45"), 4), q)
		draw_rect(Rect2(q.position + Vector2(q.size.x * 0.32, -11), Vector2(q.size.x * 0.36, 13)), Color("333a45"))
		label(q.get_center(), "%d" % weights[i], 30, Color.WHITE, 90)
	label(a + Vector2(110, 40), Words.two("Weighed: %d of 3" % round_, "Zważone: %d z 3" % round_), 24, UI.INK, 260)
	if _done_t >= 0.0:
		label(a + Vector2(wide * 0.5, 60), "%d kg!" % thing, 46, UI.GREEN, 400)
	elif level > 1:
		var s := 0
		for i in 4:
			s += weights[i] * where[i]
		label(a + Vector2(wide - 150, 40), Words.two("Your weights: %d" % s, "Twoje odważniki: %d" % s), 24, UI.INK, 320)
