extends "res://scripts/puzzle.gd"
## The bees' dance with Pan Stach: a bee that's found flowers dances a figure of eight on the comb. Straight up on the comb means "towards the sun"; as far as she leans from it, so far from the sun lie the flowers (true: Karl von Frisch found it out and got the Nobel Prize
## for it in 1973). The longer she waggles, the further it is. Click the flowers she means. Level 1: the sun's at the top of the map; 2: anywhere; 3: and there are near ones and far ones.
const N := 5
var suns := 0.0                            # which way the sun is on the map (0: up, clockwise)
var lean := 0.0                            # how the bee leans
var far := 1
var flowers: Array = []                    # [direction from the hive, 1 near or 2 far, colour]
var target := 0
var done_ := 0
var good := 0
var shown := -1
var _wait := 0.0
var _phase := 0.0


func fresh() -> void:
	id = "stach"
	done_ = 0
	good = 0
	_new()


func again() -> void:
	fresh()


func _new() -> void:
	shown = -1
	_phase = 0.0
	suns = 0.0 if level == 1 else TAU * float(1 + rng.randi() % 7) / 8.0
	flowers.clear()
	var dirs: Array = mix(range(8))
	for i in ([4, 5, 4][level - 1] as int):
		flowers.append([TAU * float(dirs[i]) / 8.0, 1 + rng.randi() % 2, rng.randi() % 4])
	if level == 3:                                                        # each way both a near and a far one: only the waggle tells which
		for q: Array in flowers.duplicate():
			flowers.append([q[0], 3 - int(q[1]), (int(q[2]) + 1) % 4])
	target = rng.randi() % flowers.size()
	lean = wrapf(flowers[target][0] - suns, 0.0, TAU)
	far = flowers[target][1]
	task = [["The bee dances. Straight up means: fly towards the sun! Which flowers does she mean?", "Pszczoła tańczy. Prosto w górę znaczy: leć w stronę słońca! O których kwiatach mówi?"], ["Where's the sun now? As far as she leans from \"up\", so far from the sun you fly.", "Gdzie jest teraz słońce? O ile odchyla się od góry, o tyle trzeba odbić od słońca."],
		["Now the length counts too: a short waggle is near, a long one is far!", "Teraz liczy się też długość: krótkie kręcenie to blisko, długie to daleko!"]][level - 1]


func spot(i: int) -> Vector2:                                             # on the meadow
	var q: Array = flowers[i]
	return Vector2(690, 300) + Vector2(sin(q[0]), -cos(q[0])) * (112.0 if q[1] == 1 else 212.0)


func click(p: Vector2, _right: bool) -> void:
	if shown >= 0:
		return
	for i in flowers.size():
		if spot(i).distance_to(p) < 42.0:
			choose(i)
			return


func choose(i: int) -> void:
	shown = i
	var yes := i == target
	good += int(yes)
	_wait = 1.5 if yes else 2.6
	Sfx.near("coin" if yes else "thunk")


func tip() -> void:
	if shown < 0 and flowers.size() > 2:
		for i in flowers.size():
			if i != target:
				flowers.remove_at(i)
				if i < target:
					target -= 1
				return


func step(dt: float) -> void:
	_phase = fmod(_phase + dt / (2.2 if far == 1 else 3.2), 2.0)
	if shown < 0:
		return
	_wait -= dt
	if _wait <= 0.0:
		done_ += 1
		if done_ < N:
			_new()
		elif good >= 4:
			win(["%d of 5: you speak bee!" % good, "%d z 5: znasz język pszczół!" % good], ["It took people thousands of years to understand this dance. Karl von Frisch got the Nobel Prize for it in 1973. Bees tell each other which way the food is, and about how far.", "Ludzie przez tysiące lat nie rozumieli tego tańca. Karl von Frisch dostał za to w 1973 roku Nagrodę Nobla. Pszczoły mówią sobie, w którą stronę jest jedzenie i mniej więcej jak daleko."])
		else:
			lose(["%d of 5" % good, "%d z 5" % good], ["Look at the bee, turn your head as far as she leans, and then find the sun.", "Popatrz na pszczołę, przechyl głowę tak jak ona, a potem znajdź słońce."])


## Where she is in her dance: along the straight line waggling, then round to the left; again, then to the right. [where, which way, waggling?]
func bee() -> Array:
	var l := 62.0 if far == 1 else 124.0
	var k := fmod(_phase, 1.0)
	var side := 1.0 if _phase < 1.0 else -1.0
	var run_ := 0.55
	var up := Vector2(sin(lean), -cos(lean))
	var right_ := up.orthogonal() * -1.0
	if k < run_:
		var a := k / run_
		return [up * lerpf(-l * 0.5, l * 0.5, a) + right_ * sin(t * 44.0) * 7.0, lean + 0.16 * sin(t * 44.0), true]
	var g := (k - run_) / (1.0 - run_) * PI
	return [up * cos(g) * l * 0.5 + right_ * side * sin(g) * l * 0.42, lean + side * (g if g < PI else PI), false]


func paint(r: Rect2) -> void:
	var o := r.position
	draw_rect(Rect2(o + Vector2(10, 10), Vector2(400, high - 20)), Color("e0a83a"))          # the comb
	for i in 9:
		for j in 11:
			var c := o + Vector2(28 + i * 48 + (24 if j % 2 == 1 else 0), 28 + j * 54)
			if c.x > o.x + 402:
				continue
			var p := PackedVector2Array()
			for q in 6:
				p.append(c + Vector2.from_angle(PI / 6 + q * PI / 3) * 25)
			draw_colored_polygon(p, Color("f0c25a") if (i * 7 + j * 3) % 5 else Color("d8952a"))
	var mid := o + Vector2(210, 300)
	draw_line(mid + Vector2(0, 210), mid + Vector2(0, -210), Color(1, 1, 1, 0.55), 3.0)
	draw_colored_polygon(PackedVector2Array([mid + Vector2(-10, -200), mid + Vector2(10, -200), mid + Vector2(0, -224)]), Color(1, 1, 1, 0.8))
	draw_circle(mid + Vector2(0, -246), 17, Color("ffe27a"))
	var b := bee()
	for i in 6:                                                              # others who watch
		var a := i * 1.05 + 0.4
		_bee(mid + Vector2.from_angle(a) * 150.0, a - PI * 0.5 + 0.1 * sin(t * 3.0 + i), 0.75, false)
	_bee(mid + b[0], b[1], 1.25, b[2])
	draw_rect(Rect2(o + Vector2(416, 10), Vector2(wide - 426, high - 20)), Color("9cc872"))          # the meadow
	for i in 40:
		var g := o + Vector2(430 + fmod(i * 97.0, wide - 460), 24 + fmod(i * 61.0, high - 60))
		draw_line(g, g + Vector2(3, -9), Color("7fae57"), 2.0)
	var h := o + Vector2(690, 300)
	var s := h + Vector2(sin(suns), -cos(suns)) * 268.0
	s = s.clamp(o + Vector2(452, 46), o + Vector2(wide - 46, high - 46))
	for i in 10:
		draw_line(s + Vector2.from_angle(TAU * i / 10.0 + t * 0.2) * 28, s + Vector2.from_angle(TAU * i / 10.0 + t * 0.2) * 40, Color("ffd23a"), 5.0)
	draw_circle(s, 25, Color("ffe066"))
	for i in flowers.size():
		_flower(o + spot(i), [Color("e8576b"), Color("f7f3ea"), Color("7a63c8"), Color("f2b632")][flowers[i][2]], i)
	draw_style_box(UI.style(Color("c98a4a"), 6, 0.0, Color("6b4424"), 4), Rect2(h - Vector2(30, 22), Vector2(60, 48)))          # the hive
	draw_colored_polygon(PackedVector2Array([h + Vector2(-38, -20), h + Vector2(0, -46), h + Vector2(38, -20)]), Color("8a3a2a"))
	draw_circle(h + Vector2(0, 12), 7, Color("2a1a10"))
	if shown >= 0:
		draw_line(h, o + spot(target), Color.WHITE, 5.0, true)
	for i in N:
		draw_circle(o + Vector2(560 + i * 34, high - 34), 11, UI.GREEN if i < good else (UI.RED if i < done_ + int(shown >= 0 and shown != target) else Color(1, 1, 1, 0.6)))


func _flower(p: Vector2, c: Color, i: int) -> void:
	if shown >= 0 and i == target:
		draw_circle(p, 42, Color(1, 1, 1, 0.75))
	for q: Vector2 in [Vector2(-14, 6), Vector2(13, 9), Vector2(0, -12)]:
		for k in 5:
			draw_circle(p + q + Vector2.from_angle(TAU * k / 5.0) * 8, 6.5, c)
		draw_circle(p + q, 5, Color("f4c430") if c != Color("f2b632") else Color("7a4a1a"))


func _bee(p: Vector2, a: float, s: float, buzz: bool) -> void:
	draw_set_transform(p, a, Vector2.ONE * s)
	for e: float in [-1.0, 1.0]:
		draw_set_transform(p + Vector2(e * 13, 2).rotated(a) * s, a + e * (0.7 + (0.25 * sin(t * 90.0) if buzz else 0.0)), Vector2(0.55, 1.0) * s)
		draw_circle(Vector2.ZERO, 17, Color(1, 1, 1, 0.7))
	draw_set_transform(p, a, Vector2(0.72, 1.0) * s)
	draw_circle(Vector2(0, 14), 19, Color("d99a1e"))
	for i in 3:
		draw_line(Vector2(-17 + i, 7 + i * 9), Vector2(17 - i, 7 + i * 9), Color("2a1c10"), 5.0)
	draw_circle(Vector2(0, -9), 13, Color("8a5a1e"))
	draw_circle(Vector2(0, -24), 10, Color("2a1c10"))
	draw_set_transform(Vector2.ZERO)
