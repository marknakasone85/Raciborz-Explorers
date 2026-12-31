extends Node
## What the place sounds like when nothing's happening: birds where there are trees, crickets at night, water by the river, a murmur where people stand together,
## a cock and a dog in the villages, crows in winter. /root/Town/Ambience, on every computer for itself.

var town: Node3D
var _woods := {}                     # squares of 32 m -> how many trees
var _t := 0.0
var _next := {"bird": 2.0, "crow": 12.0, "owl": 9.0, "dog": 20.0, "cock": 14.0, "clock": 90.0, "farm": 8.0, "duck": 6.0, "pigeon": 5.0}
var _wet := 0.0
var _minute := 0.0
const TABLES := Vector2(-16.0, 22.0)      # the café tables on the Rynek
const FARM := {"east": [["sheep", 407.0, -1650.0, 60.0], ["sheep", 420.0, -1640.0, 60.0], ["cow", 388.0, 778.0, 260.0], ["neigh", 1893.0, 74.0, 90.0]], "south": [["cow", 160.0, 260.0, 260.0]]}


func _ready() -> void:
	if not Sfx.on:
		set_process(false)
		return
	Sfx.prepare()
	for t: Array in (town.head if town.old_book == "" else town.old)["trees"]:
		var k := Vector2i(int(floorf(float(t[0]) / 32.0)), int(floorf(float(t[1]) / 32.0)))
		_woods[k] = int(_woods.get(k, 0)) + 1
	if town.arboretum:
		var w: Rect2 = town.arboretum.WOOD
		for i in range(int(w.position.x / 32.0), int(w.end.x / 32.0)):
			for j in range(int(w.position.y / 32.0) - 1, int(w.end.y / 32.0)):
				_woods[Vector2i(i, j)] = 12


func _hour() -> String:
	return town.life.part_of_day()


func _cold() -> bool:
	return town.season in ["winter", "bare"]


## How wooded it is just here, 0 to 1
func _leafy(p: Vector3) -> float:
	var n := 0
	var c := Vector2i(int(floorf(p.x / 32.0)), int(floorf(p.z / 32.0)))
	for i in range(-1, 2):
		for j in range(-1, 2):
			n += int(_woods.get(c + Vector2i(i, j), 0))
	return clampf(n / 22.0, 0.0, 1.0)


## How near the river is, 0 to 1
func _water(p: Vector3) -> float:
	for r: float in [3.0, 10.0, 20.0, 32.0, 46.0]:
		for k in 8:
			var a := TAU * k / 8.0
			if town.height(p.x + cos(a) * r, p.z + sin(a) * r) < town.river + 0.1:
				return 1.0 - r / 50.0
	return 0.0


## How many people are standing about near you
func _folk(p: Vector3) -> int:
	var n := 0
	var st: Node = town.get_node_or_null("Street")
	if st:
		for q: Array in st._strollers:
			if q[0].global_position.distance_to(p) < 24.0:
				n += 1
	return n


func _some(p: Vector3, near_: float, far: float, up: float) -> Vector3:
	var a := randf() * TAU
	var r := randf_range(near_, far)
	return p + Vector3(cos(a) * r, up, sin(a) * r)


func _process(dt: float) -> void:
	_t -= dt
	var p: Vector3 = town.walker.global_position
	var h := _hour()
	var dark := h in ["night"]
	if _t <= 0.0:
		_t = 0.6
		_wet = _water(p)
		var room: String = town.rooms.inside(p) if town.rooms != null else ""
		var k := 0.25 if room != "" else 1.0
		Sfx.hum("water", _wet * _wet * k)
		Sfx.hum("crickets", (0.75 if dark else (0.35 if h == "dusk" else 0.0)) * k if not _cold() else 0.0)
		var out := 1.0 if room == "" else 0.12
		var day := 1.0 if h == "day" else (0.9 if h == "dawn" else (0.45 if h == "dusk" else 0.0))
		Sfx.hum("birds", clampf(0.12 + 0.88 * _leafy(p), 0.0, 1.0) * day * out if not _cold() else 0.0)
		Sfx.hum("frogs", _wet * (0.9 if dark else (0.5 if h == "dusk" else 0.0)) * k if not _cold() else 0.0)
		if town.map == "centre":
			var play := Vector2(p.x - town.Playground.AT.x, p.z - town.Playground.AT.y).length()
			var wet_ := Vector2(p.x + 50.0, p.z + 690.0).length() if town.life.is_open("pools") else 999.0
			Sfx.hum("kids", maxf(clampf(1.0 - (play - 8.0) / 40.0, 0.0, 0.8), clampf(1.0 - (wet_ - 25.0) / 60.0, 0.0, 1.0)) * out if h in ["day", "dusk"] and not (_cold() and wet_ > 900.0 and play > 60.0) else 0.0)
			Sfx.hum("pool", 1.0 if town.aqua and town.aqua.deck(p) else 0.0)
		Sfx.hum("wind", (0.35 if _cold() else 0.0) * out + (0.4 if room == "" and p.y > town.height(p.x, p.z) + 12.0 else 0.0))
		var tables := Vector2(p.x - TABLES.x, p.z - TABLES.y).length() if town.map == "centre" and town.life.is_open("umbrellas") else 999.0
		Sfx.hum("cafe", clampf(1.0 - tables / 26.0, 0.0, 1.0) * out if not dark else 0.0)
		if town.map == "centre" and int(_minute) < 720 and int(town.life.minute) >= 720 and _minute > 0.0:          # (noon: the parish church)
			Sfx.at("peal", Vector3(60, 50, 120), -5.0)
		_minute = town.life.minute
		Sfx.hum("murmur", clampf((_folk(p) - 3) / 12.0, 0.0, 0.8))
		Sfx.room(1.0 if room.begins_with("church") else (0.3 if room != "" else 0.0))
	for nm: String in _next:
		_next[nm] = float(_next[nm]) - dt
		if _next[nm] > 0.0:
			continue
		var leafy := _leafy(p)
		match nm:
			"bird":
				_next[nm] = randf_range(3.0, 9.0) if leafy > 0.5 else randf_range(5.0, 14.0)          # (one close by now and then; the rest are a recording)
				if not dark and not _cold() and randf() < 0.25 + leafy and Sfx._room.wet < 0.05:
					Sfx.at("bird", _some(p, 9.0, 38.0, 7.0), -4.0 if h == "dusk" else 0.0)
			"crow":
				_next[nm] = randf_range(9.0, 28.0)
				if not dark and _cold():
					Sfx.at("crow", _some(p, 25.0, 70.0, 14.0))
			"owl":
				_next[nm] = randf_range(12.0, 35.0)
				if dark and leafy > 0.25:
					Sfx.at("owl", _some(p, 20.0, 55.0, 8.0))
			"dog":
				_next[nm] = randf_range(25.0, 70.0)
				if leafy < 0.8:
					Sfx.at("dog", _some(p, 60.0, 120.0, 1.0))
			"cock":
				_next[nm] = randf_range(30.0, 80.0)
				if h == "dawn" and town.map == "east":
					Sfx.at("cock", _some(p, 50.0, 110.0, 2.0))
			"farm":
				_next[nm] = randf_range(9.0, 26.0)
				var some: Array = (FARM.get(town.map, []) as Array).filter(func(q: Array) -> bool: return Vector2(p.x - q[1], p.z - q[2]).length() < q[3])
				if not dark and not some.is_empty():
					var q: Array = some.pick_random()
					Sfx.at(q[0], Vector3(q[1], town.floor_at(q[1], q[2]) + 1.0, q[2]) + Vector3(randf_range(-12, 12), 0, randf_range(-12, 12)))
			"duck":
				_next[nm] = randf_range(7.0, 24.0)
				if _wet > 0.25 and not dark:
					Sfx.at("duck", _some(p, 10.0, 40.0, 0.0))
			"pigeon":
				_next[nm] = randf_range(6.0, 18.0)
				if town.map == "centre" and Vector2(p.x, p.z - 8.0).length() < 70.0 and not dark:
					Sfx.at("pigeon", _some(p, 6.0, 25.0, 3.0))
			"clock":                                    # today's walk: the church strikes now and then
				_next[nm] = randf_range(150.0, 260.0)
				if town.map == "centre":
					Sfx.at("bell", Vector3(60, 50, 120), -6.0)
