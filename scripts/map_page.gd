extends Control
## The map you click on (M; asked: "a good map and a description about what to do"): the town on the left, the country to the east on the right. A click on a pin says what's there: "Show me the way" puts
## the golden light on it, "Take me there" goes at once. Places you've been to are green, new ones red, shops yellow, people blue.

const Words := preload("res://scripts/data/words.gd")
const Places := preload("res://scripts/data/places.gd")
const Foods := preload("res://scripts/data/foods.gd")
const UI := preload("res://scripts/ui.gd")
const HALF := {"centre": 1200.0, "east": 2000.0, "north": 600.0, "south": 549.0}
const AT := {"centre": Rect2(40, 96, 700, 700), "east": Rect2(780, 96, 480, 480), "north": Rect2(1314, 96, 228, 228), "south": Rect2(1314, 358, 228, 228)}
var hud: CanvasLayer
var town: Node3D
var _pins: Array = []                 # [map, [English, Polish], x, z, way, [line, line], kind]
var _spots: Array[Vector2] = []
var _on := -1
var _over := -1
var _box: PanelContainer


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	for m: String in AT:
		var t := TextureRect.new()
		t.texture = load("res://art/atlas_%s.jpg" % m)
		t.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		t.position = AT[m].position
		t.size = AT[m].size
		t.show_behind_parent = true
		t.mouse_filter = Control.MOUSE_FILTER_IGNORE
		add_child(t)
	for q: Array in Places.LIST:
		_pins.append(q + ["been" if q[1][0] in town.life.been else "new"])
	if town.map == "centre":
		for k: String in Foods.SHOPS:
			var p: Vector3 = town.life.shop_at(k)
			_pins.append(["centre", Foods.SHOPS[k]["name"], p.x, p.z, null, Foods.SHOPS[k]["say"], "shop"])
		var ph: Vector3 = town.rooms._counter("photo")
		_pins.append(["centre", ["The photo shop", "Zakład fotograficzny"], ph.x, ph.z, null, ["Pan Edek sells cameras, and buys good pictures.", "Pan Edek sprzedaje aparaty i kupuje dobre zdjęcia."], "shop"])
		var h: Vector3 = town.flat.table()
		_pins.append(["centre", ["Your flat", "Twoje mieszkanie"], h.x, h.z, null, ["Home!", "Tu mieszkasz!"], "home"])
	for who: String in town.life.folk:
		if not town.life.folk[who].visible:                          # (away for the winter)
			continue
		var d: Dictionary = town.life.People.LIST[who]
		_pins.append([town.map, [d["name"], d["name"]], d["at"].x, d["at"].y, null, [d["where"][0], d["where"][1]], "person"])
	for q: Array in _pins:
		var r: Rect2 = AT[q[0]]
		_spots.append(r.position + (Vector2(q[2], q[3]) / (HALF[q[0]] * 2.0) + Vector2.ONE * 0.5) * r.size)
	for turn in 80:                                                      # those too close together move apart
		for a in _spots.size():
			for b in range(a + 1, _spots.size()):
				var d := _spots[b] - _spots[a]
				if d.length() < 31.0:
					var push := (d.normalized() if d.length() > 0.1 else Vector2.from_angle(a)) * (31.5 - d.length()) * 0.5
					_spots[a] -= push
					_spots[b] += push
		for a in _spots.size():
			var r: Rect2 = AT[_pins[a][0]]
			_spots[a] = _spots[a].clamp(r.position + Vector2.ONE * 15.0, r.end - Vector2.ONE * 15.0)
	var x := UI.button("×", hud.close, UI.RED, 32, 54)
	x.name = "Close"
	add_child(x)
	x.position = Vector2(1506, 20)
	choose(-1)


func choose(i: int) -> void:
	_on = i
	if _box:
		_box.queue_free()
	_box = PanelContainer.new()
	_box.add_theme_stylebox_override("panel", UI.style(UI.PAPER, 20, 18.0, UI.GOLD, 4))
	_box.position = Vector2(780, 596)
	_box.custom_minimum_size = Vector2(780, 200)
	add_child(_box)
	var v := UI.column(8)
	_box.add_child(v)
	if i < 0:
		var been := 0
		for q: Array in Places.LIST:
			been += int(q[1][0] in town.life.been)
		v.add_child(UI.text(Words.two("Where would you like to go?", "Dokąd chcesz iść?"), 32))
		v.add_child(UI.text(Words.two("Click a pin. You've been to %d of %d places. Every new one pays 3 zł!" % [been, Places.LIST.size()], "Kliknij pinezkę. Miejsca, które już znasz: %d z %d. Za każde nowe dostajesz 3 zł!" % [been, Places.LIST.size()]), 23, UI.INK, 720))
		var h := UI.row(22)
		v.add_child(h)
		for q: Array in [["new", "new", "nowe"], ["been", "been there", "znasz"], ["shop", "shop", "sklep"], ["person", "somebody to talk to", "ktoś do rozmowy"], ["home", "your flat", "twój dom"]]:
			var d := Dot.new()
			d.col = colour(q[0])
			h.add_child(d)
			h.add_child(UI.text(Words.two(q[1], q[2]), 19))
		return
	var q: Array = _pins[i]
	v.add_child(UI.text(Words.pick(q[1]), 32))
	var shut: bool = "H2O" in str(q[1][0]) and not town.life.is_open("pools")
	var says: Array = town.life.Year.SAYS["pools"] if shut else q[5]
	v.add_child(UI.text(Words.pick(says), 23, UI.INK, 720))
	Sfx.read(Words.pick(q[1]) + ". " + Words.pick(says))
	var h := UI.row(14)
	v.add_child(h)
	if q[0] == town.map:
		var b := UI.button(Words.two("Show me the way", "Pokaż drogę"), func() -> void:
			hud.close()
			town.life.lead([q[1], Vector3(q[2], town.floor_at(q[2], q[3]), q[3])]), UI.GOLD, 25, 62)
		b.name = "Way"
		h.add_child(b)
	if q[4] != null and not shut and (q[0] == town.map or not Net.is_online()):
		var b := UI.button(Words.two("Take me there", "Zabierz mnie tam"), go.bind(i), UI.GREEN, 25, 62)
		b.name = "Go"
		h.add_child(b)
	elif q[6] == "home":
		h.add_child(UI.button(Words.two("Take me home", "Zabierz mnie do domu"), hud.go_home, UI.GREEN, 25, 62))


func go(i: int) -> void:
	var q: Array = _pins[i]
	hud.close()
	if q[0] == town.map:
		town.life.put_at(q)
	else:
		Places.arrive = q
		hud.travel(q[0])


static func colour(k: String) -> Color:
	return {"new": UI.RED, "been": UI.GREEN, "shop": UI.GOLD, "person": UI.SKY, "home": Color.WHITE}[k]


func _gui_input(e: InputEvent) -> void:
	if e is InputEventMouse:
		var was := _over
		_over = -1
		for i in _spots.size():
			if e.position.distance_to(_spots[i]) < 17.0:
				_over = i
		if was != _over:
			queue_redraw()
		if e is InputEventMouseButton and e.pressed and e.button_index == MOUSE_BUTTON_LEFT:
			choose(_over)
			queue_redraw()


func _draw() -> void:
	var f := get_theme_default_font()
	draw_string(f, Vector2(40, 66), Words.two("The map of Racibórz", "Mapa Raciborza"), HORIZONTAL_ALIGNMENT_LEFT, -1, 38, Color.WHITE)
	draw_string(f, Vector2(780, 78), Words.two("East of the town: the forest, Obora, Brzezie", "Na wschód od miasta: las, Obora, Brzezie"), HORIZONTAL_ALIGNMENT_LEFT, 400, 19, Color.WHITE)
	draw_string(f, Vector2(1300, 80), "Łężczok, Rudy", HORIZONTAL_ALIGNMENT_LEFT, 200, 17, Color.WHITE)
	draw_string(f, Vector2(1300, 347), "Tworków", HORIZONTAL_ALIGNMENT_LEFT, 250, 17, Color.WHITE)
	for m: String in AT:
		draw_rect((AT[m] as Rect2).grow(5.0), UI.GOLD if m == town.map else UI.PAPER, false, 6.0)
	_draw_wall()
	for i in _pins.size():
		var q: Array = _pins[i]
		var p := _spots[i]
		var r := 17.0 if i in [_on, _over] else 13.0
		draw_circle(p + Vector2(0, 2.5), r + 2.0, Color(0, 0, 0, 0.4))
		draw_circle(p, r + 2.0, Color.WHITE)
		draw_circle(p, r, colour(q[6]))
		if q[6] == "home":
			var h := r * 0.6
			draw_colored_polygon(PackedVector2Array([p + Vector2(-h, h), p + Vector2(-h, -h * 0.1), p + Vector2(0, -h * 1.2), p + Vector2(h, -h * 0.1), p + Vector2(h, h)]), UI.RED)
		elif q[6] == "been":
			draw_polyline(PackedVector2Array([p + Vector2(-6, 0), p + Vector2(-1.5, 5), p + Vector2(6.5, -5)]), Color.WHITE, 3.0, true)
	var w: Node3D = town.walker
	var r: Rect2 = AT[town.map]
	var me: Vector2 = r.position + (Vector2(w.global_position.x, w.global_position.z) / (HALF[town.map] * 2.0) + Vector2.ONE * 0.5) * r.size
	var a := Vector2(-sin(w.rotation.y), -cos(w.rotation.y))
	var s := a.orthogonal()
	draw_colored_polygon(PackedVector2Array([me + a * 19.0, me - a * 12.0 + s * 12.0, me - a * 5.0, me - a * 12.0 - s * 12.0]), UI.GOLD)
	draw_polyline(PackedVector2Array([me + a * 19.0, me - a * 12.0 + s * 12.0, me - a * 5.0, me - a * 12.0 - s * 12.0, me + a * 19.0]), UI.INK, 3.0, true)
	if _over >= 0 and _over != _on:
		var nm := Words.pick(_pins[_over][1])
		var tw := f.get_string_size(nm, HORIZONTAL_ALIGNMENT_LEFT, -1, 22).x + 24.0
		var o := Vector2(clampf(_spots[_over].x - tw * 0.5, 10.0, size.x - tw - 10.0), _spots[_over].y - 58.0)
		draw_style_box(UI.style(UI.PAPER, 12, 0.0, UI.INK, 2), Rect2(o, Vector2(tw, 36)))
		draw_string(f, o + Vector2(12, 26), nm, HORIZONTAL_ALIGNMENT_LEFT, -1, 22, UI.INK)


## The old town wall: the pieces you've found, and once you've drawn it on Pani Cecylia's plan, all of it (walls.gd)
func _draw_wall() -> void:
	var W := preload("res://scripts/walls.gd")
	var r: Rect2 = AT["centre"]
	var on := func(p: Vector2) -> Vector2: return r.position + (p / 2400.0 + Vector2.ONE * 0.5) * r.size
	var told: Dictionary = town.life.told
	if told.has("ring"):
		var l := PackedVector2Array(W.RING.map(on))
		l.append(l[0])
		draw_polyline(l, Color(0.24, 0.07, 0.04, 0.85), 5.0, true)
		draw_polyline(l, Color(0.86, 0.46, 0.30), 2.6, true)
		for g: Array in W.GATES:
			var p: Vector2 = on.call(g[0])
			draw_rect(Rect2(p - Vector2(4, 4), Vector2(8, 8)), UI.INK)
			draw_rect(Rect2(p - Vector2(2.6, 2.6), Vector2(5.2, 5.2)), UI.GOLD)
	for id: String in (told.get("walls", []) if told.get("walls") is Array else []):
		if W.PIECES.get(id, {}).has("line"):
			draw_polyline(PackedVector2Array((W.PIECES[id]["line"] as Array).map(on)), UI.RED, 5.0, true)


class Dot extends Control:
	var col := Color.WHITE
	func _ready() -> void:
		custom_minimum_size = Vector2(26, 26)
	func _draw() -> void:
		draw_circle(size * 0.5, 13.0, Color(0.2, 0.2, 0.3))
		draw_circle(size * 0.5, 11.0, col)
