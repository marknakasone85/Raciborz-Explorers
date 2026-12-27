extends Control
## One stamp, drawn: paper with a toothed edge, the picture, what it says (stamps.gd). id: "place:The Rynek", "kopernik", "pierogi"...; have: false: an empty place in the album.
const Words := preload("res://scripts/data/words.gd")
const UI := preload("res://scripts/ui.gd")
const Data := preload("res://scripts/data/stamps.gd")
var id := ""
var have := true
var town: Node3D
var name_ := ""
var value := 5
var picture: Texture2D
static var _pics := {}


func _init(i := "", h := true, t: Node3D = null, n := "", v := 5) -> void:
	id = i
	have = h
	town = t
	name_ = n
	value = v
	mouse_filter = MOUSE_FILTER_IGNORE


static func file(place: String) -> String:
	return "res://art/stamps/%s.jpg" % place.to_lower().replace("'", "").replace("ó", "o").replace(" ", "_")


func _pic() -> Texture2D:
	if _pics.has(id):
		return _pics[id]
	var out: Texture2D = null
	if id.begins_with("place:"):
		if ResourceLoader.exists(file(id.substr(6))):
			out = load(file(id.substr(6)))
	elif town and DisplayServer.get_name() != "headless":
		var p: Node = town.hud_pics()
		match id:
			"hussar": out = p.you(0, "hussar", true)
			"pierogi": out = p.of("pierogi")
			"folk": out = p.thing("cockerel")
			"bison", "stork": out = p.animal(id)
			"maluch": out = p.car()
			"harvest": out = p.crop("pumpkin")
			"eagle": out = ImageTexture.create_from_image(preload("res://scripts/folk.gd").eagle_picture(Color(0.80, 0.09, 0.16), Color(0.98, 0.98, 0.97)))
	_pics[id] = out
	return out


func _draw() -> void:
	var r := Rect2(Vector2(5, 5), size - Vector2(10, 10))
	if not have:
		draw_style_box(UI.style(Color(0.90, 0.86, 0.76), 4, 0.0, Color(0.70, 0.64, 0.52), 2), r)
		draw_string(get_theme_default_font(), r.position + Vector2(0, r.size.y * 0.62), "?", HORIZONTAL_ALIGNMENT_CENTER, r.size.x, int(r.size.y * 0.42), Color(0.66, 0.60, 0.48))
		return
	draw_rect(Rect2(r.position + Vector2(2, 4), r.size), Color(0, 0, 0, 0.22))
	var paper := Color("fbf7ea")
	draw_rect(r, paper)
	var n := int(r.size.x / 9.0)
	var m := int(r.size.y / 9.0)
	for i in n + 1:                                                      # the teeth
		for y: float in [r.position.y, r.end.y]:
			draw_circle(Vector2(r.position.x + r.size.x * i / n, y), 2.6, Color("efe6cf"))
	for i in m + 1:
		for x: float in [r.position.x, r.end.x]:
			draw_circle(Vector2(x, r.position.y + r.size.y * i / m), 2.6, Color("efe6cf"))
	var q := r.grow(-r.size.x * 0.065)
	q.size.y -= r.size.y * 0.13
	if Data.PEOPLE.has(id):
		_person(q)
	else:
		draw_rect(q, {"eagle": Color(0.80, 0.09, 0.16), "hussar": Color("7f9bb5"), "pierogi": Color("c9574a"), "folk": Color("f1e4c3"), "bison": Color("9ab07a"), "stork": Color("9cc4dc"), "maluch": Color("e8c66a"), "harvest": Color("8fb56a")}.get(id, Color("cbbf9f")))
		var t := _pic()
		if t:
			var s := t.get_size()
			if id.begins_with("place:"):
				var k := maxf(q.size.x / s.x, q.size.y / s.y)
				var w := q.size / k
				draw_texture_rect_region(t, q, Rect2((s - w) * 0.5, w))
			else:
				var k := minf(q.size.x / s.x, q.size.y / s.y) * (0.98 if id != "hussar" else 1.0)
				draw_texture_rect(t, Rect2(q.get_center() - s * k * 0.5, s * k), false)
	draw_rect(q, Color(0.25, 0.20, 0.12, 0.7), false, 1.5)
	var f := get_theme_default_font()
	var fs := int(clampf(r.size.y * 0.085, 7.0, 22.0))
	draw_string_outline(f, q.position + Vector2(5, fs + 3), "POLSKA", HORIZONTAL_ALIGNMENT_LEFT, -1, fs, 5, Color(0.1, 0.1, 0.12, 0.75))
	draw_string(f, q.position + Vector2(5, fs + 3), "POLSKA", HORIZONTAL_ALIGNMENT_LEFT, -1, fs, Color.WHITE)
	var v := "%d zł" % value
	draw_string_outline(f, Vector2(q.position.x, q.end.y - 5), v, HORIZONTAL_ALIGNMENT_RIGHT, q.size.x - 5, int(fs * 1.3), 5, Color(0.1, 0.1, 0.12, 0.75))
	draw_string(f, Vector2(q.position.x, q.end.y - 5), v, HORIZONTAL_ALIGNMENT_RIGHT, q.size.x - 5, int(fs * 1.3), Color.WHITE)
	var ns := fs
	while ns > 6 and f.get_string_size(name_, HORIZONTAL_ALIGNMENT_LEFT, -1, ns).x > r.size.x - 14:
		ns -= 1
	draw_string(f, Vector2(r.position.x, r.end.y - r.size.y * 0.045), name_, HORIZONTAL_ALIGNMENT_CENTER, r.size.x, ns, Color("3a3226"))


## A portrait like an old engraving: head and shoulders, what makes them who they are, one thing beside them
func _person(q: Rect2) -> void:
	var L: Array = {"kopernik": [Color("23395c"), Color("5a3420"), Color("7e2430")], "sklodowska": [Color("4c6a5c"), Color("8a7a66"), Color("1e2024")], "chopin": [Color("6a5a7c"), Color("5a4028"), Color("1e2230")], "janpawel": [Color("d8b34a"), Color("efece4"), Color("f7f5ee")],
		"sobieski": [Color("7c2c2c"), Color("3a2a1e"), Color("8a6a2a")], "szymborska": [Color("c07a4a"), Color("c9c5bd"), Color("3c5a7a")], "rejewski": [Color("5a6a4c"), Color("3a2c20"), Color("4a4a50")], "eichendorff": [Color("5c7a8a"), Color("4a3424"), Color("22283a")]}[id]
	draw_rect(q, L[0])
	for i in 16:                                                          # rays, as on banknotes
		var a := TAU * i / 16.0
		var v := Vector2.from_angle(a)
		var far := minf(q.size.x * 0.5 / maxf(absf(v.x), 0.001), q.size.y * 0.5 / maxf(absf(v.y), 0.001)) - 2.0          # (as far as the edge)
		draw_line(q.get_center(), q.get_center() + v * far, (L[0] as Color).lightened(0.10), 3.0)
	var s := q.size.y / 100.0
	var c := Vector2(q.get_center().x, q.position.y + 46 * s)
	var skin := Color("eac09a")
	var shade := Color("d09c74")
	var hair: Color = L[1]
	var coat: Color = L[2]
	var e := func(at: Vector2, rx: float, ry: float, col: Color) -> void:
		draw_set_transform(c + at * s, 0.0, Vector2(rx, ry) * s)
		draw_circle(Vector2.ZERO, 1.0, col)
		draw_set_transform(Vector2.ZERO)
	var poly := func(pts: Array, col: Color) -> void:
		var all := PackedVector2Array(pts.map(func(p: Vector2) -> Vector2: return Vector2(clampf(c.x + p.x * s, q.position.x, q.end.x), clampf(c.y + p.y * s, q.position.y, q.end.y))))
		if not Geometry2D.triangulate_polygon(all).is_empty():          # (what falls outside the picture isn't drawn)
			draw_colored_polygon(all, col)
	if id in ["kopernik", "eichendorff", "chopin", "sobieski"]:            # long hair behind
		e.call(Vector2(0, 2), 25 if id == "kopernik" else 21, 25 if id == "kopernik" else 21, hair)
	if id == "sklodowska":
		e.call(Vector2(0, -8), 22, 19, hair)
	poly.call([Vector2(-42, 54), Vector2(-36, 34), Vector2(-15, 25), Vector2(15, 25), Vector2(36, 34), Vector2(42, 54)], coat)
	poly.call([Vector2(-8, 14), Vector2(8, 14), Vector2(10, 28), Vector2(-10, 28)], shade)
	e.call(Vector2(0, 0), 16.5, 21, skin)
	e.call(Vector2(-17, 2), 3, 5, shade)
	e.call(Vector2(17, 2), 3, 5, shade)
	for x: float in [-6.5, 6.5]:
		e.call(Vector2(x, -1), 3.2, 1.9, Color.WHITE)
		e.call(Vector2(x, -1), 1.7, 1.8, Color("3a2a1e"))
		draw_line(c + Vector2(x - 4, -6) * s, c + Vector2(x + 4, -6.5) * s, hair.darkened(0.2) if id != "janpawel" else Color("b9b2a6"), 1.6 * s)
	draw_polyline(PackedVector2Array([c + Vector2(-1, 0) * s, c + Vector2(-2.6, 7) * s, c + Vector2(1.5, 7.6) * s]), shade.darkened(0.15), 1.2 * s)
	draw_arc(c + Vector2(0, 9) * s, 4.6 * s, 0.35, PI - 0.35, 10, Color("a04a40"), 1.5 * s)
	match id:
		"kopernik":                                                      # a page's haircut, a red gown, the Sun in the middle
			for x: float in [-15.0, 15.0]:
				e.call(Vector2(x * 1.15, 3), 7, 19, hair)
			e.call(Vector2(0, -16), 18, 8, hair)
			for i in 3:
				draw_arc(c + Vector2(-31, -26) * s, (6.0 + 4.5 * i) * s, 0, TAU, 26, Color(1, 1, 1, 0.7), 0.9 * s)
				draw_circle(c + (Vector2(-31, -26) + Vector2.from_angle(1.0 + i * 2.0) * (6.0 + 4.5 * i)) * s, 1.7 * s, Color("8fc4e8"))
			draw_circle(c + Vector2(-31, -26) * s, 3.4 * s, Color("ffd34a"))
		"sklodowska":                                                    # hair put up, a high collar, a flask that glows
			e.call(Vector2(0, -17), 17.5, 8, hair)
			e.call(Vector2(0, -27), 9, 7, hair)
			poly.call([Vector2(-9, 18), Vector2(9, 18), Vector2(10, 27), Vector2(-10, 27)], coat)
			draw_circle(c + Vector2(31, 30) * s, 9 * s, Color("8ff0c0", 0.35))
			poly.call([Vector2(29, 14), Vector2(33, 14), Vector2(33, 22), Vector2(39, 36), Vector2(23, 36), Vector2(29, 22)], Color("c8f6e0"))
			poly.call([Vector2(26, 30), Vector2(36, 30), Vector2(39, 36), Vector2(23, 36)], Color("4fd08c"))
		"chopin":                                                        # a side parting, a bow tie, keys
			poly.call([Vector2(-17, -4), Vector2(-18, -16), Vector2(-6, -24), Vector2(12, -22), Vector2(18, -10), Vector2(17, -2), Vector2(12, -13), Vector2(-6, -14)], hair)
			poly.call([Vector2(-9, 22), Vector2(9, 28), Vector2(9, 22), Vector2(-9, 28)], Color("f3f0e6"))
			for i in 12:
				poly.call([Vector2(-41 + i * 7, 46), Vector2(-35 + i * 7, 46), Vector2(-35 + i * 7, 54), Vector2(-41 + i * 7, 54)], Color("f8f6ee"))
				if i % 7 in [0, 1, 3, 4, 5]:
					poly.call([Vector2(-37 + i * 7, 46), Vector2(-33 + i * 7, 46), Vector2(-33 + i * 7, 51), Vector2(-37 + i * 7, 51)], Color("1c1a1c"))
		"janpawel":                                                      # a white skullcap and cape, a cross on his chest
			e.call(Vector2(0, -16), 16.5, 7, Color("e9e5da"))
			e.call(Vector2(0, -21), 14, 5.5, Color("ffffff"))
			for x: float in [-15.5, 15.5]:
				e.call(Vector2(x, -5), 3.2, 7, Color("e4dfd3"))
			poly.call([Vector2(-20, 26), Vector2(20, 26), Vector2(26, 42), Vector2(-26, 42)], Color("ffffff"))
			draw_line(c + Vector2(0, 32) * s, c + Vector2(0, 48) * s, Color("c99a2e"), 2.2 * s)
			draw_line(c + Vector2(-5, 37) * s, c + Vector2(5, 37) * s, Color("c99a2e"), 2.2 * s)
		"sobieski":                                                      # a moustache like a sabre, a fur hat with a feather, armour
			e.call(Vector2(0, -19), 20, 8, Color("5a3a22"))
			e.call(Vector2(0, -25), 16, 8, Color("a02430"))
			draw_line(c + Vector2(9, -26) * s, c + Vector2(20, -43) * s, Color("f3f0e6"), 3.0 * s)
			for x: float in [-1.0, 1.0]:
				draw_polyline(PackedVector2Array([c + Vector2(0, 8) * s, c + Vector2(7 * x, 9) * s, c + Vector2(15 * x, 5) * s]), hair, 3.4 * s)
			for i in 3:
				draw_arc(c + Vector2(0, 8 + i * 7) * s, 24 * s, 0.75, PI - 0.75, 18, Color("e6c56a"), 1.4 * s)
		"szymborska":                                                    # short grey hair, a smile, a cat
			e.call(Vector2(0, -15), 19, 11, hair)
			for x: float in [-17.0, 17.0]:
				e.call(Vector2(x, -5), 5.5, 11, hair)
			draw_arc(c + Vector2(0, 8) * s, 6.5 * s, 0.25, PI - 0.25, 12, Color("a04a40"), 1.8 * s)
			e.call(Vector2(30, 40), 9, 11, Color("2c2a2c"))
			e.call(Vector2(30, 27), 6.5, 6, Color("2c2a2c"))
			for x: float in [-1.0, 1.0]:
				poly.call([Vector2(30 + 2 * x, 23), Vector2(30 + 6.5 * x, 25), Vector2(30 + 5.5 * x, 17)], Color("2c2a2c"))
				e.call(Vector2(30 + 2.6 * x, 26.5), 1.3, 1.5, Color("d8e070"))
		"rejewski":                                                      # glasses, a tie, three wheels
			poly.call([Vector2(-17, -6), Vector2(-16, -18), Vector2(-4, -23), Vector2(12, -21), Vector2(17, -8), Vector2(10, -15), Vector2(-10, -14)], hair)
			for x: float in [-6.5, 6.5]:
				draw_arc(c + Vector2(x, -1) * s, 5.4 * s, 0, TAU, 20, Color("22201e"), 1.3 * s)
			draw_line(c + Vector2(-1.5, -1) * s, c + Vector2(1.5, -1) * s, Color("22201e"), 1.3 * s)
			poly.call([Vector2(-9, 25), Vector2(9, 25), Vector2(0, 40)], Color("f3f0e6"))
			poly.call([Vector2(-2.4, 27), Vector2(2.4, 27), Vector2(3.4, 46), Vector2(-3.4, 46)], Color("7e2430"))
			for i in 3:
				draw_circle(c + Vector2(-32, -26 + i * 13) * s, 6 * s, Color("d8d2c0"))
				draw_arc(c + Vector2(-32, -26 + i * 13) * s, 6 * s, 0, TAU, 20, Color("3a3226"), 1.2 * s)
				draw_string(get_theme_default_font(), c + Vector2(-38, -23 + i * 13) * s, ["R", "A", "C"][i], HORIZONTAL_ALIGNMENT_CENTER, 12 * s, int(7.5 * s), Color("3a3226"))
		"eichendorff":                                                   # curls, a high white collar, a forest
			for i in 7:
				e.call(Vector2(-16 + i * 5.4, -17 - 3.0 * sin(i * 0.52)), 5.5, 5.5, hair)
			poly.call([Vector2(-13, 17), Vector2(-3, 27), Vector2(3, 27), Vector2(13, 17), Vector2(12, 28), Vector2(-12, 28)], Color("f3f0e6"))
			for i in 4:
				var x := -40.0 + i * 5.0 if i < 2 else 26.0 + i * 5.0
				for j in 3:
					poly.call([Vector2(x - 7 + j, 30 - j * 9), Vector2(x + 7 - j, 30 - j * 9), Vector2(x, 16 - j * 9)], Color("2c5a3c"))
