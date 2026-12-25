extends "res://scripts/puzzle.gd"
## The night sky at the observatory (asked: "you do stuff at night as well"): join the stars of a constellation in the order of the little picture. 1: the Plough, 2: Cassiopeia and the Swan, 3: Orion, among many more stars. With the meta "first": only find the first star on Christmas Eve.
const SKY := {
	"plough": {"name": ["The Plough", "Wielki Wóz"], "pts": [[-1.0, -0.15], [-0.62, -0.30], [-0.32, -0.18], [0.0, -0.06], [0.10, 0.28], [0.62, 0.34], [0.66, -0.06], [0.0, -0.06]], "fact": ["Seven bright stars of the Great Bear. Take the last two and go on five times as far: there's the Pole Star, and it always stands in the north.", "Siedem jasnych gwiazd Wielkiej Niedźwiedzicy. Przedłuż pięć razy odcinek między dwiema ostatnimi, a trafisz na Gwiazdę Polarną, która zawsze wskazuje północ."]},
	"cassiopeia": {"name": ["Cassiopeia", "Kasjopeja"], "pts": [[-0.9, -0.2], [-0.45, 0.28], [0.0, -0.05], [0.42, 0.32], [0.9, -0.28]], "fact": ["A big W, or an M, depending on how it's turned. You can see it from Poland on every clear night of the year.", "Wielkie W albo M, zależnie od tego, jak jest obrócona. W Polsce widać ją w każdą pogodną noc roku."]},
	"swan": {"name": ["The Swan", "Łabędź"], "pts": [[0.0, -0.8], [0.0, -0.25], [0.0, 0.8], [0.0, -0.25], [-0.75, 0.0], [0.0, -0.25], [0.75, -0.05]], "fact": ["It flies along the Milky Way all summer. Its tail, Deneb, shines tens of thousands of times brighter than the Sun, but it's terribly far away.", "Przez całe lato leci wzdłuż Drogi Mlecznej. Gwiazda w jego ogonie, Deneb, świeci dziesiątki tysięcy razy mocniej niż Słońce, tylko jest okropnie daleko."]},
	"orion": {"name": ["Orion", "Orion"], "pts": [[-0.45, -0.7], [0.40, -0.62], [0.14, 0.02], [0.44, 0.72], [-0.40, 0.66], [-0.14, 0.10], [0.0, 0.06], [0.14, 0.02], [-0.14, 0.10], [-0.45, -0.7]], "fact": ["The hunter with three stars in his belt: he only comes in winter. His red shoulder, Betelgeuse, is so big that the Earth's whole path would fit inside.", "Myśliwy z trzema gwiazdami w pasie przychodzi tylko zimą. Jego czerwone ramię, Betelgeza, jest tak wielkie, że zmieściłaby się w nim cała droga Ziemi wokół Słońca."]}}
var which := "plough"
var stars: Array = []                       # [where, how big, blinks]
var path: Array = []                        # which star comes when
var at_ := 0
var _bad := 0.0
var _done_t := -1.0
var _todo: Array = []


func fresh() -> void:
	id = "jerzy_sky" if not has_meta("feast") else "feast:star"
	_todo = [["plough"], ["plough"], ["cassiopeia", "swan"], ["orion"]][level].duplicate()
	_new(_todo.pop_front())


func first_() -> bool:
	return has_meta("first")


func _new(k: String) -> void:
	which = k
	stars.clear()
	path.clear()
	at_ = 0
	_done_t = -1.0
	var c := Vector2(400, 330) + Vector2(rng.randf_range(-60, 60), rng.randf_range(-20, 40))
	var s := rng.randf_range(210, 250)
	var turn := rng.randf_range(-0.35, 0.35) if level > 1 else 0.0
	if first_():
		stars.append([Vector2(rng.randf_range(160, 820), rng.randf_range(80, 330)), 9.0, 0.0])
		path = [0]
		task = ["Somewhere the first star's coming out. Click it!", "Gdzieś wschodzi pierwsza gwiazdka. Kliknij ją!"]
		return
	for q: Array in SKY[k]["pts"]:
		var p := c + Vector2(q[0], q[1]).rotated(turn) * s
		var here := stars.find_custom(func(z: Array) -> bool: return z[0].distance_to(p) < 6.0)
		if here < 0:
			stars.append([p, 6.5, rng.randf() * 6.0])
			here = stars.size() - 1
		path.append(here)
	for i in [0, 26, 44, 60][level]:
		var p := Vector2(rng.randf_range(40, wide - 260), rng.randf_range(40, high - 60))
		if stars.all(func(z: Array) -> bool: return z[0].distance_to(p) > 38.0):
			stars.append([p, rng.randf_range(2.0, 4.6), rng.randf() * 6.0])
	task = ["%s: join its stars in the order of the picture." % SKY[k]["name"][0], "%s: połącz gwiazdy w kolejności z obrazka." % SKY[k]["name"][1]]


func click(p: Vector2, _right: bool) -> void:
	if _done_t >= 0.0:
		return
	var best := -1
	var d := 30.0
	for i in stars.size():
		if stars[i][0].distance_to(p) < d:
			d = stars[i][0].distance_to(p)
			best = i
	if best < 0:
		return
	if best == path[at_]:
		at_ += 1
		while at_ < path.size() and path[at_] in path.slice(0, at_):          # (back to one that's been clicked: that line draws itself)
			at_ += 1
		Sfx.near("tick")
		if at_ >= path.size():
			_done_t = 1.6
			Sfx.near("coin")
	else:
		_bad = 0.4
		Sfx.near("thunk", -8.0)


func tip() -> void:
	set_meta("show", t + 2.5)


func step(dt: float) -> void:
	_bad = maxf(0.0, _bad - dt)
	if _done_t >= 0.0:
		_done_t -= dt
		if _done_t < 0.0:
			if not _todo.is_empty():
				_new(_todo.pop_front())
			elif first_():
				win(["The first star!", "Pierwsza gwiazdka!"], ["In the old days children stood at the window and called it out, and only then did supper begin. It's often not a star at all, but Venus or Jupiter.", "Dawniej dzieci stały przy oknie i wołały, że już jest, a dopiero wtedy zaczynała się wieczerza. Często to wcale nie gwiazda, tylko Wenus albo Jowisz."])
			else:
				win([SKY[which]["name"][0] + "!", SKY[which]["name"][1] + "!"], SKY[which]["fact"])


func paint(r: Rect2) -> void:
	var o := r.position
	for i in 12:
		draw_rect(Rect2(o + Vector2(12, 12 + i * (high - 24) / 12.0), Vector2(wide - 24, (high - 24) / 12.0 + 1)), Color("0a1230").lerp(Color("2a3a6a") if not first_() else Color("8a5a6a"), i / 11.0))
	for i in 24:                                                      # the roofs of the town
		draw_rect(Rect2(o + Vector2(12 + i * 39.8, high - 50 - 16 * (absi(hash(i)) % 3)), Vector2(40, 38 + 16 * (absi(hash(i)) % 3))), Color("05080f"))
	for i in stars.size():
		var s: Array = stars[i]
		var k := 0.75 + 0.25 * sin(t * 2.5 + s[2])
		if first_():
			k = clampf((t - 1.5) * 0.25, 0.0, 1.0)
		draw_circle(o + s[0], s[1] * 2.2, Color(0.7, 0.8, 1.0, 0.14 * k))
		draw_circle(o + s[0], s[1] * k, Color(1.0, 0.97, 0.86))
	for i in range(1, at_):
		draw_line(o + stars[path[i - 1]][0], o + stars[path[i]][0], Color(1.0, 0.86, 0.4, 0.9), 4.0, true)
	if at_ > 0 and at_ < path.size():
		draw_arc(o + stars[path[at_ - 1]][0], 18, 0, TAU, 24, UI.GOLD, 3.0, true)
	if not first_():
		var b := Rect2(o + Vector2(wide - 232, 30), Vector2(204, 224))          # the little picture, with numbers
		draw_style_box(UI.style(Color("f4ead0"), 14, 0.0, UI.GOLD, 3), b)
		label(b.position + Vector2(102, 22), Words.pick(SKY[which]["name"]), 21, UI.RED, 190)
		var l: Array = SKY[which]["pts"]
		var c := b.position + Vector2(102, 130)
		for i in range(1, l.size()):
			draw_line(c + Vector2(l[i - 1][0], l[i - 1][1]) * 80, c + Vector2(l[i][0], l[i][1]) * 80, Color("9a8a6a"), 2.5, true)
		var said := {}
		for i in l.size():
			var p := Vector2(l[i][0], l[i][1])
			draw_circle(c + p * 80, 6 if i != at_ else 9, UI.INK if i != at_ else UI.RED)
			if not said.has(p):
				said[p] = true
				label(c + p * 80 + Vector2(13, -11), str(said.size()), 15, UI.INK, 30)
	if (_bad > 0.0 or has_meta("show") and float(get_meta("show")) > t) and at_ < path.size() and has_meta("show"):
		draw_arc(o + stars[path[at_]][0], 26 + 4 * sin(t * 9.0), 0, TAU, 30, UI.GREEN, 4.0, true)
