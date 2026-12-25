extends "res://scripts/puzzle.gd"
## Easter Monday: they pop up behind the windows. Splash whoever's got a bucket; don't splash Grandma in her best hat, or the priest. Level 1: the sponge game on Children's Day, a little slower. 40 seconds.
const SECS := 40.0
const NEED := [0, 14, 17, 20]
var clock := -1.5
var heads: Array = []                       # for nine windows: [what: 0 nobody, 1 a child with a bucket, 2 Grandma, how long yet, wet for]
var hits := 0
var oops := 0
var _next := 0.0
var _deck: Array = []


func fresh() -> void:
	id = "feast:splash"
	clock = -1.5
	hits = 0
	oops = 0
	_next = 0.0
	heads.clear()
	for i in 9:
		heads.append([0, 0.0, 0.0])
	task = ["Click everybody with a bucket. But never Grandma in her hat!", "Klikaj każdego, kto ma wiaderko. Ale nigdy babci w kapeluszu!"]


func _spot(i: int) -> Vector2:
	return Vector2(200 + (i % 3) * 290, 130 + (i / 3) * 162)


func click(p: Vector2, _right: bool) -> void:
	for i in 9:
		if Rect2(_spot(i) - Vector2(100, 68), Vector2(200, 136)).has_point(p):
			splash(i)
			return


func splash(i: int) -> void:
	var h: Array = heads[i]
	if h[0] == 0 or h[2] > 0.0 or clock < 0.0:
		return
	h[2] = 0.55
	h[1] = 0.5
	Sfx.near("splash", -6.0)
	if h[0] == 1:
		hits += 1
	else:
		oops += 1
		hits = maxi(0, hits - 2)
		Sfx.near("thunk")


func step(dt: float) -> void:
	clock += dt
	if clock < 0.0:
		return
	for h: Array in heads:
		h[1] -= dt
		h[2] = maxf(0.0, h[2] - dt)
		if h[1] <= 0.0:
			h[0] = 0
	_next -= dt
	if _next <= 0.0 and clock < SECS - 1.0:
		_next = [0.0, 1.15, 0.95, 0.8][level] * rng.randf_range(0.8, 1.1)
		var free: Array = range(9).filter(func(i: int) -> bool: return heads[i][0] == 0)
		if not free.is_empty():
			if _deck.is_empty():
				_deck = mix([1, 1, 1, 2] if level < 3 else [1, 1, 2])
			heads[free[rng.randi() % free.size()]] = [_deck.pop_back(), [0.0, 2.0, 1.6, 1.3][level], 0.0]
	if clock >= SECS:
		if hits >= NEED[level]:
			win(["%d wet heads!" % hits, "Mokrych głów: %d!" % hits], ["Water on Easter Monday brings health and luck, they say. In Silesia the girls who stayed dry used to be quite offended!", "Podobno woda w lany poniedziałek przynosi zdrowie i szczęście. Dawniej dziewczyny, których nikt nie oblał, bardzo się obrażały!"] if level > 1 else ["What a game! You've been splashed, too, of course.", "Ale zabawa! Ciebie oczywiście też ktoś oblał."])
		else:
			lose(["%d splashed" % hits, "Oblanych: %d" % hits], ["You need %d. Watch for the blue buckets!" % NEED[level], "Potrzeba %d. Wypatruj niebieskich wiaderek!" % NEED[level]])


func tip() -> void:
	task = ["Grandma has a purple hat. Everybody else gets wet!", "Babcia ma fioletowy kapelusz. Cała reszta ma być mokra!"]


func paint(r: Rect2) -> void:
	var o := r.position
	draw_rect(Rect2(o + Vector2(12, 12), Vector2(wide - 24, high - 24)), Color("e8c890"))
	for i in 9:
		var c := o + _spot(i)
		var w := Rect2(c - Vector2(100, 68), Vector2(200, 136))
		draw_rect(w.grow(9), Color("f7f1e2"))
		draw_rect(w, Color("3a4a5e"))
		var h: Array = heads[i]
		if h[0] > 0:
			var skin := Color("eebd98")
			draw_circle(c + Vector2(0, 84), 62, Color("c8402c") if h[0] == 1 else Color("6a4a8a"))
			draw_rect(Rect2(c + Vector2(-100, 68), Vector2(200, 80)), Color("f7f1e2"))
			draw_circle(c + Vector2(0, 0), 40, skin)
			for e: float in [-14.0, 14.0]:
				draw_circle(c + Vector2(e, -4), 5, UI.INK)
			if h[0] == 1:
				draw_arc(c + Vector2(0, -8), 42, PI + 0.2, TAU - 0.2, 20, [Color("5a3a20"), Color("d8a040"), Color("2a2420")][i % 3], 18.0, true)
				draw_arc(c + Vector2(0, 8), 16, 0.2, PI - 0.2, 14, UI.RED, 5.0, true)
				draw_colored_polygon(PackedVector2Array([c + Vector2(48, 6), c + Vector2(94, 6), c + Vector2(86, 54), c + Vector2(56, 54)]), UI.SKY)
			else:
				draw_arc(c + Vector2(0, -2), 44, PI, TAU, 20, Color("d8d8d8"), 12.0, true)
				draw_rect(Rect2(c + Vector2(-60, -40), Vector2(120, 12)), Color("7a3a9a"))
				draw_rect(Rect2(c + Vector2(-34, -66), Vector2(68, 30)), Color("7a3a9a"))
				draw_circle(c + Vector2(26, -52), 9, Color("f0c040"))
				draw_line(c + Vector2(-9, 16), c + Vector2(9, 16), UI.RED, 4.0)
				for e: float in [-14.0, 14.0]:
					draw_arc(c + Vector2(e, -4), 11, 0, TAU, 18, UI.INK, 2.5, true)
			if h[2] > 0.0:
				for q in 16:
					var a := q * 2.4
					draw_circle(c + Vector2(cos(a), sin(a)) * (30 + 110 * (0.55 - h[2])) , 9.0 * (h[2] / 0.55) + 3.0, Color(0.35, 0.65, 0.95, 0.85))
	label(o + Vector2(130, 34), Words.two("Wet: %d of %d" % [hits, NEED[level]], "Mokrzy: %d z %d" % [hits, NEED[level]]), 26, UI.INK, 240)
	label(o + Vector2(wide - 90, 34), "%d s" % maxi(0, ceili(SECS - maxf(0.0, clock))), 28, UI.RED, 120)
