extends "res://scripts/puzzle.gd"
## Filling doughnuts on Fat Thursday: they come along the belt; hold Space while one's under the nozzle and let go when the jam's up to the line. Too little's sad, too much bursts. Ten of them, seven must be good.
const N := 10
var x := -80.0
var jam := 0.0
var line := 0.7
var good := 0
var n := 0
var stopped := false
var told_ := ""
var _told_t := 0.0
var on := false


func fresh() -> void:
	id = "feast:doughnuts"
	good = 0
	n = 0
	_new()
	task = ["Hold Space (or the button) to fill. Let go at the line!", "Trzymaj Spację (albo przycisk), żeby nadziewać. Puść przy kresce!"]


func _new() -> void:
	x = -80.0
	jam = 0.0
	stopped = false
	on = false
	line = rng.randf_range(0.45, 0.85)


func _held() -> bool:
	return has_meta("hold") and get_meta("hold") or not has_meta("hold") and (Input.is_physical_key_pressed(KEY_SPACE) or Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT) and board.has_point(get_local_mouse_position()))


func step(dt: float) -> void:
	_told_t -= dt
	var mid := wide * 0.5
	if not stopped:
		x += dt * 330.0
		if x >= mid:
			x = mid
			stopped = true
	elif told_ == "" or _told_t <= 0.0:
		told_ = ""
		if _held():
			on = true
			jam += dt * (0.42 + 0.03 * n)
			if jam > 1.12:
				_judge()
		elif on:
			_judge()
	if stopped and told_ != "" and _told_t < 0.05:
		n += 1
		told_ = ""
		if n >= N:
			if good >= 7:
				win(["%d of 10 just right!" % good, "Idealnych pączków: %d z 10!" % good], ["The best jam for doughnuts is made of rose petals. And the pale ring round the middle shows that the dough was light: it floats in the hot fat.", "Najlepsza jest konfitura z płatków róży. A jasna obrączka dookoła to znak, że ciasto było lekkie: pączek pływa w gorącym tłuszczu."])
			else:
				lose(["%d of 10" % good, "%d z 10" % good], ["Seven would do. Let go a tiny bit before the line!", "Wystarczy siedem. Puść odrobinę przed kreską!"])
		else:
			_new()


func _judge() -> void:
	var d := jam - line
	if absf(d) < 0.085:
		good += 1
		told_ = Words.two("Perfect!", "Idealny!")
		Sfx.near("coin")
	elif d < 0.0:
		told_ = Words.two("Too little", "Za mało")
		Sfx.near("thunk")
	else:
		told_ = Words.two("Too much: splat!", "Za dużo: chlup!")
		Sfx.near("splash")
	_told_t = 0.8


func tip() -> void:
	task = ["Watch the green stripe: let go as soon as the jam is in it.", "Patrz na zielony pasek: puść, gdy tylko nadzienie do niego dojdzie."]


func paint(r: Rect2) -> void:
	var o := r.position
	draw_rect(Rect2(o + Vector2(12, 12), Vector2(wide - 24, high - 24)), Color("fbe9d4"))
	draw_rect(Rect2(o + Vector2(12, 430), Vector2(wide - 24, 60)), Color("7a7f88"))
	for i in 18:
		draw_circle(o + Vector2(40 + i * 54, 492), 17, Color("4a4f58"))
	var m := o + Vector2(wide * 0.5, 0)
	draw_rect(Rect2(m + Vector2(-70, 12), Vector2(140, 110)), Color("c8ccd4"))
	draw_colored_polygon(PackedVector2Array([m + Vector2(-46, 122), m + Vector2(46, 122), m + Vector2(12, 200), m + Vector2(-12, 200)]), Color("a8adb8"))
	draw_rect(Rect2(m + Vector2(-5, 200), Vector2(10, 92)), Color("d8dce2"))
	for i in n:                                                       # those already done
		pass
	var c := o + Vector2(x, 370)
	var fat := 1.0 + 0.10 * minf(jam, 1.0)
	var pts := PackedVector2Array()
	for i in 40:
		var a := TAU * i / 40.0
		pts.append(c + Vector2(cos(a) * 104 * fat, sin(a) * 66 * fat))
	draw_colored_polygon(pts, Color("b8702c"))
	var ring := PackedVector2Array()
	for i in 21:
		ring.append(c + Vector2(-104 * fat + i * 10.4 * fat, 4 + 6 * sin(PI * i / 20.0)))
	draw_polyline(ring, Color("ecc988"), 13.0, true)
	for i in 26:
		draw_circle(c + Vector2(cos(i * 2.4) * 70, -34 + sin(i * 1.7) * 16), 3.0, Color(1, 1, 1, 0.8))
	if jam > 0.0:                                                     # you see the jam inside
		draw_circle(c + Vector2(0, 6), 44.0 * sqrt(minf(jam, 1.0)), Color("a8142c"))
	if on and told_ == "":
		draw_line(m + Vector2(0, 290), c + Vector2(0, 0), Color("a8142c"), 7.0)
	var b := Rect2(o + Vector2(wide - 130, 120), Vector2(54, 280))          # how full
	draw_style_box(UI.style(Color.WHITE, 14, 0.0, UI.INK, 4), b.grow(5))
	draw_rect(Rect2(b.position + Vector2(0, b.size.y * (1.0 - minf(1.0, jam))), Vector2(b.size.x, b.size.y * minf(1.0, jam))), Color("c81e3c"))
	var y := b.position.y + b.size.y * (1.0 - line)
	draw_rect(Rect2(b.position.x - 12, y - b.size.y * 0.075, b.size.x + 24, b.size.y * 0.15), Color(0.3, 0.75, 0.35, 0.45))
	draw_line(Vector2(b.position.x - 16, y), Vector2(b.end.x + 16, y), UI.GREEN, 5.0)
	label(o + Vector2(130, 50), "✓ %d    %d / %d" % [good, mini(n + 1, N), N], 28, UI.INK, 240)
	if told_ != "":
		label(c + Vector2(0, -110), told_, 40, UI.RED, 500)
