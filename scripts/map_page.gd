extends Control
## The map you click on (M; asked: "a good map and a description about what to do"): the town on the left, the country to the east on the right. A click on a pin says what's there: "Show me the way" puts
## the golden light on it, "Take me there" goes at once. Places you've been to are green, new ones red, shops yellow, people blue.
## Once you've been there, or met somebody, it tells you what there is to do (asked, 30 December 2026: data/doings.gd, and people's games from data/how.gd). The wheel, + and - make one map big: the pins spread apart and get names (asked: "spots overlay with everything"); drag it about;
## a click on the colours below leaves that kind of pin out.

const Words := preload("res://scripts/data/words.gd")
const Places := preload("res://scripts/data/places.gd")
const Foods := preload("res://scripts/data/foods.gd")
const UI := preload("res://scripts/ui.gd")
const Doings := preload("res://scripts/data/doings.gd")
const How := preload("res://scripts/data/how.gd")
const Paint := preload("res://scripts/minimap.gd")
const BIG := Rect2(40, 96, 1520, 788)          # the big map
const ZOOMS := [1.0, 1.95, 3.1, 4.9, 7.2]
const SMALL := {"person": 7.0, "shop": 9.0, "been": 11.0, "new": 11.0, "home": 12.0}          # on the four maps they're small: there's a town under them
const HALF := {"centre": 1200.0, "east": 2000.0, "north": 600.0, "south": 549.0}
const AT := {"centre": Rect2(40, 96, 700, 700), "east": Rect2(780, 96, 480, 480), "north": Rect2(1314, 96, 228, 228), "south": Rect2(1314, 358, 228, 228)}
var hud: CanvasLayer
var town: Node3D
var _pins: Array = []                 # [map, [English, Polish], x, z, way, [line, line], kind]
var _spots: Array[Vector2] = []
var _on := -1
var _over := -1
var _box: PanelContainer
var _hide := {}                       # kinds of pins left out
var _big: Big                         # one map by itself, or null
var _plus: Button
var _minus: Button


var _sheets: Array[TextureRect] = []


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
		_sheets.append(t)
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
		_pins.append([town.map, [d["name"], d["name"]], d["at"].x, d["at"].y, null, [d["where"][0], d["where"][1]], "person", who])
	for q: Array in _pins:
		var r: Rect2 = AT[q[0]]
		_spots.append(r.position + (Vector2(q[2], q[3]) / (HALF[q[0]] * 2.0) + Vector2.ONE * 0.5) * r.size)
	for turn in 80:                                                      # those too close together move apart
		for a in _spots.size():
			for b in range(a + 1, _spots.size()):
				var d := _spots[b] - _spots[a]
				var room: float = SMALL[_pins[a][6]] + SMALL[_pins[b][6]] + 3.0
				if d.length() < room:
					var push := (d.normalized() if d.length() > 0.1 else Vector2.from_angle(a)) * (room + 0.5 - d.length()) * 0.5
					_spots[a] -= push
					_spots[b] += push
		for a in _spots.size():
			var r: Rect2 = AT[_pins[a][0]]
			_spots[a] = _spots[a].clamp(r.position + Vector2.ONE * 15.0, r.end - Vector2.ONE * 15.0)
	var x := UI.button("×", hud.close, UI.RED, 32, 54)
	x.name = "Close"
	add_child(x)
	x.position = Vector2(1506, 2)
	_plus = UI.button("+", zoom.bind(1), UI.SKY, 32, 54)
	_plus.name = "Plus"
	_plus.position = Vector2(1370, 2)
	add_child(_plus)
	_minus = UI.button("−", zoom.bind(-1), UI.SKY, 32, 54)
	_minus.name = "Minus"
	_minus.position = Vector2(1438, 2)
	_minus.disabled = true
	add_child(_minus)
	choose(-1)


## In or out by one step. at_: round this point of the screen; from the four maps it's the one under the mouse, or yours
func zoom(way: int, at_ := Vector2.INF) -> void:
	if _big == null:
		if way < 0:
			return
		var m: String = town.map
		var c := Vector2(town.walker.global_position.x, town.walker.global_position.z)
		for k: String in AT:
			if at_ != Vector2.INF and AT[k].has_point(at_):
				m = k
				c = ((at_ - AT[k].position) / AT[k].size - Vector2.ONE * 0.5) * HALF[k] * 2.0
		if _on >= 0 and at_ == Vector2.INF:                              # (what you're looking at, first)
			m = _pins[_on][0]
			c = Vector2(_pins[_on][2], _pins[_on][3])
		_big = Big.new()
		_big.owner_ = self
		_big.map = m
		_big.middle = c
		_big.step = 1
		_big.position = BIG.position
		_big.size = BIG.size
		add_child(_big)
		move_child(_big, _box.get_index())
	else:
		_big.zoom(way, at_ - BIG.position if at_ != Vector2.INF else BIG.size * 0.5)
		if _big.step == 0:
			_big.queue_free()
			_big = null
	for t: TextureRect in _sheets:
		t.visible = _big == null
	_minus.disabled = _big == null
	_plus.disabled = _big != null and _big.step == ZOOMS.size() - 1
	queue_redraw()


func _unhandled_key_input(e: InputEvent) -> void:
	if e.is_pressed() and not e.is_echo() and e is InputEventKey:
		for q: Array in [[[KEY_EQUAL, KEY_PLUS, KEY_KP_ADD], 1], [[KEY_MINUS, KEY_KP_SUBTRACT], -1]]:
			if e.physical_keycode in q[0]:
				zoom(q[1])
				get_viewport().set_input_as_handled()


# ------------------------------------------------------------------ what a pin says once you know it
func met(who: String) -> bool:
	var l: Node = town.life
	return int(l.stars.get(who, 0)) > 0 or who in (l.told.get("met", []) if l.told.get("met") is Array else []) or int(l._tired().get(who, 0)) > 0


static func _stars(n: int) -> String:
	return "★".repeat(n) + "☆".repeat(3 - n)


## [the main line, more lines, whose instructions there are or ""]
func about(q: Array) -> Array:
	var l: Node = town.life
	var P: GDScript = l.People
	match str(q[6]):
		"person":
			var who: String = q[7]
			var d: Dictionary = P.LIST[who]
			if not met(who):
				return [[_cap(d["where"][0]) + ". You haven't met yet: go up and press F!", _cap(d["where"][1]) + ". Jeszcze się nie znacie: podejdź i naciśnij F!"], [], ""]
			var more: Array = []
			for id: String in (How.OF.get(who, []) as Array).slice(0, 3):
				var h: Dictionary = How.LIST[id]
				more.append(["%s: %s" % [h["name"][0], h["goal"][0]], "%s: %s" % [h["name"][1], h["goal"][1]]])
			more.append_array(Doings.PEOPLE.get(who, []))
			if d.has("loaf"):
				more.append(["Likes fresh bread from Pani Krysia: %d zł for whoever brings it." % d["loaf"], "Lubi świeży chleb od pani Krysi: %d zł dla tego, kto przyniesie." % d["loaf"]])
			if not d.has("does"):
				more.append(["\"%s\"" % d["hi"][0], "„%s”" % d["hi"][1]])
			var star := "  " + _stars(int(l.stars.get(who, 0))) if who in P.FRIENDS else ""
			return [[_cap(d["where"][0]) + (". %s." % _cap(d["does"][0]) if d.has("does") else ".") + star, _cap(d["where"][1]) + (". %s." % _cap(d["does"][1]) if d.has("does") else ".") + star], more, who if How.OF.has(who) else ""]
		"been":
			var o: Array = Doings.LIST.get(q[1][0], [[], []])
			var more: Array = []
			var here: Array = (o[0] as Array).filter(func(w: String) -> bool: return not (l.folk.has(w) and not l.folk[w].visible))
			for i in 2:                                                  # everybody here, in one or two lines
				var some := here.slice(i * 3, i * 3 + 3) if i == 0 else here.slice(3)
				if not some.is_empty():
					more.append([", ".join(some.map(func(w: String) -> String: return _one(P, w, 0))), ", ".join(some.map(func(w: String) -> String: return _one(P, w, 1)))])
			more.append_array(o[1])
			if town.stars and town.stars.Data.LIST.has(q[1][0]):
				more.append(["The sign with the golden star: you've got its stamp." if q[1][0] in town.stars.stamps() else "A sign with a golden star: a story, and a stamp for your book (J).", "Tablica ze złotą gwiazdą: ten znaczek już masz." if q[1][0] in town.stars.stamps() else "Tablica ze złotą gwiazdą: historia i znaczek do klasera (J)."])
			return [q[5], more, ""]
		"new": return [q[5], [["Go there once, and the map will tell you what there is to do.", "Zajrzyj tam raz, a mapa powie ci, co można tam robić."]], ""]
		"shop":
			for k: String in Foods.SHOPS:
				if Foods.SHOPS[k]["name"] == q[1]:
					var need: Array = Foods.sold(k).filter(func(f: String) -> bool: return not l.has(f))
					var name := func(i: int) -> String: return ", ".join(need.map(func(f: String) -> String: return "%s (%d zł)" % [(Foods.LIST[f]["name"][i] as String).to_lower(), Foods.LIST[f]["price"]]))
					return [["%s. %s" % [Foods.SHOPS[k]["who"][0], "Work here, too: take bread to people." if k == "bakery" else "Good things for your shelves."], "%s. %s" % [Foods.SHOPS[k]["who"][1], "Tu też zarobisz: zanieś ludziom chleb." if k == "bakery" else "Pyszności na twoje półki."]], [["Still missing at home: %s." % name.call(0), "Tego jeszcze nie masz: %s." % name.call(1)] if not need.is_empty() else ["You've got everything they sell!", "Masz już wszystko, co tu sprzedają!"]], ""]
	return [q[5], [], ""]


static func _cap(s: String) -> String:
	return s.left(1).to_upper() + s.substr(1)


func _one(P: GDScript, w: String, i: int) -> String:
	var d: Dictionary = P.LIST[w]
	return "%s%s%s" % [d["name"], " (%s)" % d["does"][i] if d.has("does") else "", " " + _stars(int(town.life.stars.get(w, 0))) if w in P.FRIENDS else ""]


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
			d.off = _hide.has(q[0])
			d.name = "Show_" + q[0]
			d.pressed.connect(func() -> void:
				if _hide.has(q[0]):
					_hide.erase(q[0])
				else:
					_hide[q[0]] = true
				choose(-1)
				queue_redraw())
			h.add_child(d)
			h.add_child(UI.text(Words.two(q[1], q[2]), 18, Color(UI.INK, 0.4 if _hide.has(q[0]) else 1.0)))
		v.add_child(UI.text(Words.two("Zoom in with the wheel, or + and −. Drag the big map. Click a colour to hide those pins.", "Przybliż kółkiem myszy albo + i −. Dużą mapę można przeciągać. Kliknij kolor, żeby ukryć te pinezki."), 17, Color(UI.INK, 0.65), 740))
		return
	var q: Array = _pins[i]
	v.add_theme_constant_override("separation", 5)
	v.add_child(UI.text(Words.pick(q[1]), 30))
	var what := about(q)
	var says: Array = what[0]
	v.add_child(UI.text(Words.pick(says), 20, UI.INK, 740))
	for m: Array in what[1]:
		v.add_child(UI.text("•  " + Words.pick(m), 17, Color(UI.INK, 0.85), 740))
	Sfx.read(Words.pick(q[1]) + ". " + Words.pick(says) + " " + " ".join((what[1] as Array).map(func(m: Array) -> String: return Words.pick(m))))
	_fit.call_deferred(_box)
	var h := UI.row(14)
	v.add_child(h)
	if q[0] == town.map:
		var b := UI.button(Words.two("Show me the way", "Pokaż drogę"), func() -> void:
			hud.close()
			town.life.lead([q[1], Vector3(q[2], town.floor_at(q[2], q[3]), q[3])]), UI.GOLD, 22, 52)
		b.name = "Way"
		h.add_child(b)
	if q[4] != null and (q[0] == town.map or not Net.is_online()):
		var b := UI.button(Words.two("Take me there", "Zabierz mnie tam"), go.bind(i), UI.GREEN, 22, 52)
		b.name = "Go"
		h.add_child(b)
	elif q[6] == "home":
		h.add_child(UI.button(Words.two("Take me home", "Zabierz mnie do domu"), hud.go_home, UI.GREEN, 22, 52))
	if what[2] != "":
		var b := UI.button(Words.two("How do you play it?", "Jak w to grać?"), func() -> void:
			hud.close()
			hud.how_of(what[2]), UI.SKY, 22, 52)
		b.name = "How"
		h.add_child(b)


## The box grows upwards when there's more to tell
func _fit(b: PanelContainer) -> void:
	if is_instance_valid(b) and b == _box:
		b.reset_size()
		b.position.y = minf(596.0, 886.0 - b.size.y)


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
		var near := 15.0
		for i in _spots.size():
			if not _hide.has(_pins[i][6]) and e.position.distance_to(_spots[i]) < near:
				near = e.position.distance_to(_spots[i])
				_over = i
		if was != _over:
			queue_redraw()
		if e is InputEventMouseButton and e.pressed and e.button_index == MOUSE_BUTTON_WHEEL_UP:
			zoom(1, e.position)
		elif e is InputEventMouseButton and e.pressed and e.button_index == MOUSE_BUTTON_LEFT:
			choose(_over)
			queue_redraw()


func _draw() -> void:
	var f := get_theme_default_font()
	draw_string(f, Vector2(40, 66), Words.two("The map of Racibórz", "Mapa Raciborza"), HORIZONTAL_ALIGNMENT_LEFT, -1, 38, Color.WHITE)
	if _big != null:                                                     # (the big one covers the rest)
		return
	draw_string(f, Vector2(780, 78), Words.two("East of the town: the forest, Obora, Brzezie", "Na wschód od miasta: las, Obora, Brzezie"), HORIZONTAL_ALIGNMENT_LEFT, 400, 19, Color.WHITE)
	draw_string(f, Vector2(1310, 84), "Łężczok, Rudy", HORIZONTAL_ALIGNMENT_LEFT, 200, 17, Color.WHITE)
	draw_string(f, Vector2(1310, 346), "Tworków", HORIZONTAL_ALIGNMENT_LEFT, 250, 17, Color.WHITE)
	for m: String in AT:
		draw_rect((AT[m] as Rect2).grow(5.0), UI.GOLD if m == town.map else UI.PAPER, false, 6.0)
	_draw_wall()
	for i in _pins.size():
		if not _hide.has(_pins[i][6]):
			pin(self, _pins[i][6], _spots[i], SMALL[_pins[i][6]] + (4.0 if i in [_on, _over] else 0.0))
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


## One pin, on the four maps or on the big one
static func pin(c: Control, kind: String, p: Vector2, r: float) -> void:
	c.draw_circle(p + Vector2(0, 2.5), r + 2.0, Color(0, 0, 0, 0.4))
	c.draw_circle(p, r + 2.0, Color.WHITE)
	c.draw_circle(p, r, colour(kind))
	if kind == "home":
		var h := r * 0.6
		c.draw_colored_polygon(PackedVector2Array([p + Vector2(-h, h), p + Vector2(-h, -h * 0.1), p + Vector2(0, -h * 1.2), p + Vector2(h, -h * 0.1), p + Vector2(h, h)]), UI.RED)
	elif kind == "been":
		c.draw_polyline(PackedVector2Array([p + Vector2(-6, 0) * r / 13.0, p + Vector2(-1.5, 5) * r / 13.0, p + Vector2(6.5, -5) * r / 13.0]), Color.WHITE, 3.0, true)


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


## One map by itself, as big as the page: the wheel makes it bigger, you drag it about
class Big extends Control:
	var owner_: Control
	var map := "centre"
	var middle := Vector2.ZERO                 # what's in the middle of it (m)
	var step := 1
	var at_: Array[Vector2] = []               # where the pins are now, or INF
	var _down := Vector2.INF
	var _moved := 0.0
	var _over := -1
	var _pic: Control

	func _ready() -> void:
		clip_contents = true
		if map == owner_.town.map:                  # (the town you're in: drawn from the real map, sharp however near)
			var c := ColorRect.new()
			var m := ShaderMaterial.new()
			m.shader = Shader.new()
			m.shader.code = Paint.PAINT
			m.set_shader_parameter("flat_", true)
			m.set_shader_parameter("half_size", owner_.town.half)
			m.set_shader_parameter("snow", 1.0 if owner_.town.season == "winter" else 0.0)
			var tex: Array = owner_.town.map_pictures()
			for i in tex.size():
				m.set_shader_parameter(["p0", "p1", "p2", "solid", "water"][i], tex[i])
			c.material = m
			_pic = c
		else:
			var t := TextureRect.new()
			t.texture = load("res://art/atlas_%s.jpg" % map)
			t.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
			_pic = t
		_pic.mouse_filter = Control.MOUSE_FILTER_IGNORE
		_pic.show_behind_parent = true
		add_child(_pic)
		place()

	func scale_() -> float:                       # pixels to a metre
		return size.y / (HALF[map] * 2.0) * ZOOMS[step]

	func to(p: Vector2) -> Vector2:
		return size * 0.5 + (p - middle) * scale_()

	func zoom(way: int, p: Vector2) -> void:
		var under := middle + (p - size * 0.5) / scale_()
		step = clampi(step + way, 0, ZOOMS.size() - 1)
		middle = under - (p - size * 0.5) / scale_()
		place()

	func place() -> void:
		var see := size * 0.5 / scale_()
		for i in 2:
			var most: float = maxf(0.0, HALF[map] - see[i])
			middle[i] = clampf(middle[i], -most, most)
		if _pic is ColorRect:                       # (its picture is square, round the middle)
			var m: ShaderMaterial = _pic.material
			_pic.size = Vector2.ONE * size.x
			_pic.position = Vector2(0, (size.y - size.x) * 0.5)
			m.set_shader_parameter("at", middle)
			m.set_shader_parameter("turn", 0.0)
			m.set_shader_parameter("reach", size.x * 0.5 / scale_())
		else:
			_pic.size = Vector2.ONE * HALF[map] * 2.0 * scale_()
			_pic.position = to(-Vector2.ONE * HALF[map])
		at_.clear()
		for q: Array in owner_._pins:
			at_.append(to(Vector2(q[2], q[3])) if q[0] == map and not owner_._hide.has(q[6]) else Vector2.INF)
		for turn in 50:                             # those that still touch move apart a little
			for a in at_.size():
				if at_[a] == Vector2.INF:
					continue
				for b in range(a + 1, at_.size()):
					if at_[b] == Vector2.INF:
						continue
					var d := at_[b] - at_[a]
					if d.length() < 33.0:
						var push := (d.normalized() if d.length() > 0.1 else Vector2.from_angle(a)) * (33.5 - d.length()) * 0.5
						at_[a] -= push
						at_[b] += push
		queue_redraw()

	func _gui_input(e: InputEvent) -> void:
		if e is InputEventMouseMotion:
			if _down != Vector2.INF:
				_moved += e.relative.length()
				if _moved > 6.0:
					middle -= e.relative / scale_()
					place()
			var was := _over
			_over = -1
			for i in at_.size():
				if at_[i] != Vector2.INF and e.position.distance_to(at_[i]) < 18.0:
					_over = i
			if was != _over:
				queue_redraw()
		elif e is InputEventMouseButton:
			if e.pressed and e.button_index in [MOUSE_BUTTON_WHEEL_UP, MOUSE_BUTTON_WHEEL_DOWN]:
				owner_.zoom(1 if e.button_index == MOUSE_BUTTON_WHEEL_UP else -1, e.position + position)
			elif e.button_index == MOUSE_BUTTON_LEFT:
				if e.pressed:
					_down = e.position
					_moved = 0.0
				else:
					if _down != Vector2.INF and _moved <= 6.0:
						_over = -1
						for i in at_.size():
							if at_[i] != Vector2.INF and e.position.distance_to(at_[i]) < 18.0:
								_over = i
						owner_.choose(_over)
						queue_redraw()
					_down = Vector2.INF
		accept_event()

	func _draw() -> void:
		draw_rect(Rect2(Vector2.ZERO, size).grow(6.0), Color("1d2b53"), false, 1.0)
		var f := get_theme_default_font()
		if step >= 2 and map == owner_.town.map:     # the names of the streets
			var said := {}
			for nm: String in owner_.town.head.get("streets", {}):
				for line: Array in owner_.town.head["streets"][nm]:
					if said.has(nm) or line.size() < 2:
						continue
					var i := line.size() / 2
					var a := to(Vector2(line[i - 1][0], line[i - 1][1]))
					var b := to(Vector2(line[i][0], line[i][1]))
					var w := f.get_string_size(nm, HORIZONTAL_ALIGNMENT_LEFT, -1, 15).x
					if a.distance_to(b) < w * 0.55 or not Rect2(Vector2.ZERO, size).grow(-20.0).has_point((a + b) * 0.5):
						continue
					said[nm] = true
					nm = nm.replace("ul. Plac", "Plac").replace("pl. Plac", "Plac")
					var turn := (b - a).angle()
					if absf(turn) > PI * 0.5:
						turn += PI
					draw_set_transform((a + b) * 0.5, turn)
					draw_string_outline(f, Vector2(-w * 0.5, 5), nm, HORIZONTAL_ALIGNMENT_LEFT, -1, 15, 5, Color(1, 1, 1, 0.8))
					draw_string(f, Vector2(-w * 0.5, 5), nm, HORIZONTAL_ALIGNMENT_LEFT, -1, 15, Color(0.25, 0.22, 0.20))
			draw_set_transform(Vector2.ZERO)
		var used: Array[Rect2] = []
		for i in at_.size():
			if at_[i] != Vector2.INF:
				used.append(Rect2(at_[i] - Vector2.ONE * 15.0, Vector2.ONE * 30.0))
				owner_.pin(self, owner_._pins[i][6], at_[i], 18.0 if i in [owner_._on, _over] else 14.0)
		for i in at_.size():                        # their names, wherever there's room
			if at_[i] == Vector2.INF or not Rect2(Vector2.ZERO, size).has_point(at_[i]):
				continue
			var nm := Words.pick(owner_._pins[i][1])
			var hot: bool = i in [owner_._on, _over]
			var w := f.get_string_size(nm, HORIZONTAL_ALIGNMENT_LEFT, -1, 16).x + 10.0
			for o: Vector2 in [Vector2(18, -11), Vector2(-18 - w, -11), Vector2(-w * 0.5, 17), Vector2(-w * 0.5, -40)]:
				var r := Rect2(at_[i] + o, Vector2(w, 22))
				if hot or not used.any(func(u: Rect2) -> bool: return u.intersects(r)):
					used.append(r)
					draw_style_box(UI.style(UI.PAPER if hot else Color(UI.PAPER, 0.82), 7, 0.0, UI.INK if hot else Color.TRANSPARENT, 2 if hot else 0), r)
					draw_string(f, r.position + Vector2(5, 17), nm, HORIZONTAL_ALIGNMENT_LEFT, -1, 16, UI.INK)
					break
		if map == owner_.town.map:                  # you
			var wk: Node3D = owner_.town.walker
			var me := to(Vector2(wk.global_position.x, wk.global_position.z))
			var a := Vector2(-sin(wk.rotation.y), -cos(wk.rotation.y))
			var s := a.orthogonal()
			var l := PackedVector2Array([me + a * 21.0, me - a * 13.0 + s * 13.0, me - a * 5.0, me - a * 13.0 - s * 13.0])
			draw_colored_polygon(l, UI.GOLD)
			l.append(l[0])
			draw_polyline(l, UI.INK, 3.0, true)
		draw_rect(Rect2(Vector2.ZERO, size).grow(-3.0), UI.GOLD, false, 6.0)


class Dot extends Button:
	var col := Color.WHITE
	var off := false
	func _ready() -> void:
		flat = true
		focus_mode = Control.FOCUS_NONE
		custom_minimum_size = Vector2(26, 26)
	func _draw() -> void:
		draw_circle(size * 0.5, 13.0, Color(0.2, 0.2, 0.3))
		draw_circle(size * 0.5, 11.0, Color(col, 0.25) if off else col)
