extends Node3D
## Your camera (/root/Town/Snaps; asked: "you walk around with a camera, and if you take a good picture of an animal or a landscape at sunset, there's a shop where you can sell it"). C or the right button: up to your eye;
## click, Space or F: a picture; the wheel or Q and E: nearer. judge() says what's on it and how good it is; the pictures are kept in user://photos, what's on them in Profile (life.gd "photos").
## Pan Edek on the Rynek lends you the camera and buys five pictures a day (photo_pages.gd). Up to four hang in your flat (flat.gd).
##   A picture: {id, key, stars, gold, many, day, sold, hung}; key: "animal:goat", "place:The Rynek", "sunset", "sunrise", "view", or "" for anything else

const Kit := preload("res://scripts/kit.gd")
const Memories := preload("res://scripts/memories.gd")
const Animals := preload("res://scripts/data/animals.gd")
const Places := preload("res://scripts/data/places.gd")
const Words := preload("res://scripts/data/words.gd")
const MOST := 24                       # so many fit into the album
const A_DAY := 5                       # and so many he buys in a day
const FRAMES := 4
const NEAR := 6.0                      # as near as the lens brings it
const HIDE := 1 << 18                  # names, golden arrows and the like: not on pictures
const TALL := {"goat": 0.95, "sheep": 0.85, "pony": 1.40, "donkey": 1.50, "deer": 1.40, "dog": 0.65, "cat": 0.36, "rabbit": 0.26, "squirrel": 0.27, "hedgehog": 0.17, "pigeon": 0.26, "mallard": 0.32, "peacock": 1.10, "heron": 0.98, "stork": 1.05, "swan": 0.95, "beaver": 0.42, "hare": 0.45, "lapwing": 0.30, "roe": 1.15, "bison": 1.75}
const OTHER := {"sunset": ["Sunset", "Zachód słońca"], "sunrise": ["Sunrise", "Wschód słońca"], "view": ["The town from above", "Miasto z góry"]}
const ORDERS := ["animal:pigeon", "animal:goat", "animal:mallard", "animal:peacock", "animal:pony", "animal:squirrel", "animal:deer", "animal:rabbit", "animal:heron", "animal:hedgehog", "animal:donkey", "animal:sheep"]
const SIGHTS := ["place:The Rynek", "sunset", "place:The Piast castle", "place:Park Roth", "view", "place:The prison tower", "place:The Church of the Assumption", "place:The Zamkowy bridge", "place:The museum", "place:The station"]

var town: Node3D
var up := false
var zoom := 1.0
var album: Array = []
var sold := {}                         # today: key -> the stars of the best he's bought
var bought := 0                        # how many today
var best := {}                         # ever: key -> stars
var now := {}                          # what the picture would be, looked at a few times a second
var _day := 0
var _next := 1
var _busy := false
var _t := 0.0
var _model: Node3D
var _finder: Control
var _have := {}                        # id -> texture


static func folder() -> String:
	return "user://photos" + ("_" + str(Settings.arg("profile")) if Settings.has_arg("profile") else ("_test" if Settings.has_arg("test") else ""))


# ------------------------------------------------------------------ keeping them
func pack() -> Dictionary:
	return {"album": album, "sold": sold, "bought": bought, "best": best, "day": _day, "next": _next}


func unpack(d: Variant) -> void:
	album.clear()
	sold = {}
	best = {}
	bought = 0
	_day = 0
	_next = 1
	_have.clear()
	if not d is Dictionary:
		return
	for q: Variant in d.get("album", []):
		if q is Dictionary and album.size() < MOST and (str(q.get("key", "")) == "" or known(str(q["key"]))):
			album.append({"id": maxi(1, int(q.get("id", 1))), "key": str(q.get("key", "")), "stars": clampi(int(q.get("stars", 0)), 0, 3), "gold": bool(q.get("gold", false)), "many": bool(q.get("many", false)), "day": int(q.get("day", 1)), "sold": bool(q.get("sold", false)), "hung": bool(q.get("hung", false))})
			_next = maxi(_next, int(album[-1]["id"]) + 1)
	for n: String in ["sold", "best"]:
		if d.get(n) is Dictionary:
			for k: Variant in d[n]:
				if known(str(k)):
					(sold if n == "sold" else best)[str(k)] = clampi(int(d[n][k]), 0, 3)
	bought = clampi(int(d.get("bought", 0)), 0, A_DAY)
	_day = int(d.get("day", 0))
	_next = maxi(_next, int(d.get("next", 1)))
	for id: int in Memories.pictures():                              # (never the number of a picture that a save point still has)
		_next = maxi(_next, id + 1)


func new_day() -> void:
	if _day != town.life.day:
		_day = town.life.day
		sold = {}
		bought = 0


static func known(key: String) -> bool:
	return OTHER.has(key) or not name_of(key).is_empty()


static func name_of(key: String) -> Array:
	if OTHER.has(key):
		return OTHER[key]
	var what := key.get_slice(":", 0)
	var which := key.substr(what.length() + 1)
	if what == "animal" and Animals.LIST.has(which):
		return Animals.LIST[which]["name"]
	if what == "place":
		for q: Array in Places.LIST:
			if q[1][0] == which:
				return q[1]
	return []


func title(q: Dictionary) -> String:
	return Words.pick(name_of(q["key"])) if q["key"] != "" else Words.two("A keepsake", "Na pamiątkę")


func file(id: int) -> String:
	return "%s/%d.jpg" % [folder(), id]


func texture(id: int) -> Texture2D:
	if not _have.has(id):
		if not FileAccess.file_exists(file(id)):
			return null
		var im := Image.load_from_file(file(id))
		if im == null or im.is_empty():
			return null
		im.generate_mipmaps()
		_have[id] = ImageTexture.create_from_image(im)
	return _have[id]


func of(id: int) -> Dictionary:
	for q: Dictionary in album:
		if q["id"] == id:
			return q
	return {}


func throw_away(id: int) -> void:
	album = album.filter(func(q: Dictionary) -> bool: return q["id"] != id)
	_have.erase(id)
	if FileAccess.file_exists(file(id)) and not Memories.pictures().has(id):          # (a save point may still have it)
		DirAccess.remove_absolute(file(id))
	town.life.save()
	if town.flat:
		town.flat.photos()


static func forget_all() -> void:
	var d := DirAccess.open(folder())
	if d:
		for f in d.get_files():
			if f.get_extension() == "jpg" and f.get_basename().is_valid_int() and not Memories.pictures().has(int(f.get_basename())):
				d.remove(f)


## Room for one more: what's been sold and doesn't hang anywhere goes first, then what nobody wants
func _room() -> bool:
	if album.size() < MOST:
		return true
	for test: Callable in [func(q: Dictionary) -> bool: return q["sold"] and not q["hung"], func(q: Dictionary) -> bool: return q["key"] == "" and not q["hung"]]:
		for q: Dictionary in album:
			if test.call(q):
				throw_away(q["id"])
				return true
	return false


# ------------------------------------------------------------------ up to your eye
func toggle() -> void:
	if up:
		lower()
	elif town.gear.owned("camera") and not town.gear.with_me("camera"):
		town.hud.tell("Your camera's in the chest in your flat.", "Twój aparat leży w skrzyni w mieszkaniu.")
	elif not town.life.told.has("camera"):
		town.hud.tell("Pan Edek in the photo shop on the Rynek sells cameras.", "Pan Edek z zakładu fotograficznego przy Rynku sprzedaje aparaty.")
		town.life.lead([["The photo shop", "Zakład fotograficzny"], town.life.shop_at("photo")])
	elif town.walker.ride != "" or town.walker.flying or town.walker.frozen or town.hud.paused():
		if town.walker.ride != "":
			town.hud.tell("Get off first: you need both hands.", "Najpierw zsiądź: potrzebujesz obu rąk.")
	else:
		up = true
		zoom = 1.0
		town.walker.hands.visible = false
		_raise()


func _raise() -> void:
	if _model == null:
		_model = _camera()
		town.walker.cam.add_child(_model)
	_model.visible = true
	_model.position = Vector3(0.10, -0.42, -0.42)
	_model.rotation = Vector3(0.5, 0.2, 0)
	Sfx.near("step_grass", -12.0)
	var t := create_tween().set_parallel().set_trans(Tween.TRANS_SINE)
	t.tween_property(_model, "position", Vector3(0.0, -0.02, -0.24), 0.26)
	t.tween_property(_model, "rotation", Vector3.ZERO, 0.26)
	await t.finished
	if not up:
		return
	_model.visible = false
	_finder = preload("res://scripts/finder.gd").new()
	_finder.town = town
	town.hud.finder(_finder)
	_fov()


func lower() -> void:
	if not up:
		return
	up = false
	zoom = 1.0
	now = {}
	town.walker.cam.fov = Settings.fov
	town.walker.hands.visible = true
	if _model:
		_model.visible = false
	if is_instance_valid(_finder):
		_finder.queue_free()
	_finder = null
	town.hud.finder(null)


func nearer(k: float) -> void:
	zoom = clampf(zoom * k, 1.0, NEAR)
	_fov()


func _fov() -> void:
	town.walker.cam.fov = rad_to_deg(2.0 * atan(tan(deg_to_rad(Settings.fov) * 0.5) / zoom))


## The keys and buttons while it's up. True: that was for the camera
func handle(e: InputEvent) -> bool:
	if e is InputEventMouseButton and e.pressed:
		match e.button_index:
			MOUSE_BUTTON_WHEEL_UP: nearer(1.12)
			MOUSE_BUTTON_WHEEL_DOWN: nearer(1.0 / 1.12)
			MOUSE_BUTTON_LEFT: snap()
			MOUSE_BUTTON_RIGHT: lower()
			_: return false
		return true
	if e is InputEventKey and e.pressed and not e.echo:
		match e.physical_keycode:
			KEY_C, KEY_ESCAPE: lower()
			KEY_SPACE, KEY_F, KEY_ENTER: snap()
			KEY_E, KEY_Q: pass                                    # (nearer, further: _process(); not E in the town)
			_:
				if e.physical_keycode in [KEY_TAB, KEY_M, KEY_N, KEY_B, KEY_K, KEY_P]:
					lower()
				return false
		return true
	return false


func _process(dt: float) -> void:
	if not up or town.life == null:
		return
	if town.hud.paused() or town.walker.ride != "" or town.walker.flying:
		lower()
		return
	for q: Array in [[KEY_E, 1.0], [KEY_Q, -1.0]]:
		if Input.is_physical_key_pressed(q[0]):
			nearer(exp(q[1] * dt * 1.4))
	_t -= dt
	if _t <= 0.0:
		_t = 0.12
		now = judge()


# ------------------------------------------------------------------ what's on it, and how good is it
## Where something is on the picture: (0, 0) the middle, 1 the edge; z: how far in front, or less than nothing behind
func _on(p: Vector3) -> Vector3:
	var c: Camera3D = town.walker.cam
	var q := c.global_transform.affine_inverse() * p
	if q.z > -0.05:
		return Vector3(9, 9, -1)
	var t := tan(deg_to_rad(c.fov) * 0.5)
	return Vector3(q.x / -q.z / (t * 4.0 / 3.0), q.y / -q.z / t, -q.z)


func _seen(p: Vector3, from: Vector3) -> bool:
	var r: Dictionary = get_world_3d().direct_space_state.intersect_ray(PhysicsRayQueryParameters3D.create(from, p, 1, [town.walker.get_rid()]))
	return r.is_empty() or (r["position"] as Vector3).distance_to(p) < 0.7 or town.forest != null and town.forest.is_ancestor_of(r["collider"])          # (you see through the fences)


func golden() -> bool:
	return town.life.sun_minute() >= 1110.0 and town.life.sun_minute() < 1236.0 or town.life.minute < 470.0 and town.life.minute > 330.0


func judge() -> Dictionary:
	var c: Camera3D = town.walker.cam
	var eye := c.global_position
	var out := {"key": "", "stars": 0, "gold": false, "many": false, "tip": ["Nothing special yet. Look for an animal, a famous place, or a sunset.", "Na razie nic szczególnego. Poszukaj zwierzęcia, znanego miejsca albo zachodu słońca."]}
	var beasts: Array = town.critters.beasts.duplicate()
	if town.forest:
		beasts.append_array(town.forest.beasts)
	if town.flat and town.flat._dog:
		beasts.append(town.flat._dog)
	var top := -1.0
	var counts := {}
	for a: Node3D in beasts:
		if not is_instance_valid(a) or not a.is_visible_in_tree() or a.global_position.distance_to(eye) > 60.0:
			continue
		var tall: float = TALL.get(a.kind, 0.5)
		var mid := a.global_position + Vector3.UP * tall * 0.5
		var s := _on(mid)
		var big := tall / maxf(0.1, s.z) / (2.0 * tan(deg_to_rad(c.fov) * 0.5))
		if s.z < 0.0 or absf(s.x) > 0.95 or absf(s.y) > 0.95 or big < 0.06 or not _seen(mid, eye):
			continue
		counts[a.kind] = int(counts.get(a.kind, 0)) + 1
		var near_ := big >= 0.16
		var still: bool = a.pace < 1.4 and not a.doing in ["flee", "fly", "land"]
		var mid_ := absf(s.x) < 0.42 and absf(s.y) < 0.45 and big < 1.0
		var worth_ := 1 + int(near_) + int(near_ and still and mid_)
		if worth_ + big * 0.5 > top:
			top = worth_ + big * 0.5
			out = {"key": "animal:" + a.kind, "stars": worth_, "gold": golden(), "many": false, "at": s, "big": big, "tip":
				["Closer! Zoom in, or walk up quietly.", "Bliżej! Przybliż obraz albo podejdź po cichu."] if not near_ else (["It was moving. Wait till it stands still.", "Ruszało się. Poczekaj, aż stanie spokojnie."] if not still else (["Put it in the middle.", "Ustaw je na środku kadru."] if not mid_ else ["A splendid picture!", "Wspaniałe zdjęcie!"]))}
	if out["key"] != "":
		out["many"] = counts[(out["key"] as String).substr(7)] >= 3
		if out["stars"] >= 2:
			return out
	var p: Vector3 = town.walker.global_position
	if town.rooms and town.rooms.inside(p + Vector3.UP * 0.5) != "":
		return out
	var m: float = town.life.sun_minute()
	var high: bool = town.high != null and town.high.up(p) or town.map == "east" and Vector2(p.x - 1752.0, p.z - 1664.0).length() < 130.0
	if m >= 1110.0 and m < 1236.0 or m > 330.0 and m < 470.0:       # the sun itself, low over the town
		var to: Vector3 = town.sun.global_basis.z
		var s := _on(eye + to * 1000.0)
		if s.z > 0.0 and absf(s.x) < 0.92 and absf(s.y) < 0.98 and get_world_3d().direct_space_state.intersect_ray(PhysicsRayQueryParameters3D.create(eye, eye + to * 900.0, 1, [town.walker.get_rid()])).is_empty():
			var wide := zoom < 2.0
			var land := s.y > -0.35 and s.y < 0.9                        # (some of the town under it, not only sky)
			return {"key": "sunset" if m > 700.0 else "sunrise", "stars": 1 + int(land) + int(land and wide), "gold": true, "many": false, "at": s, "tip": ["Lower: let me see some of the town under the sun.", "Niżej: niech pod słońcem widać trochę miasta."] if not land else (["Zoom out: a sunset needs a lot of sky.", "Oddal obraz: niebo potrzebuje miejsca."] if not wide else ["What a light! Splendid!", "Co za światło! Wspaniałe!"])}
	var tilt := c.global_rotation.x
	if high and tilt > -0.9 and tilt < 0.35:
		return {"key": "view", "stars": 2 + int(golden()), "gold": golden(), "many": false, "tip": ["Everything's there! In the evening light it would be finer still.", "Wszystko widać! W wieczornym świetle byłoby jeszcze piękniej."] if not golden() else ["The whole town in golden light. Splendid!", "Całe miasto w złotym świetle. Wspaniałe!"]}
	var found := {}
	var off := 1e9
	for q: Array in Places.LIST:
		if q[0] != town.map or Vector2(q[2] - p.x, q[3] - p.z).length() > 45.0 or tilt < -0.45 or tilt > 0.8 or zoom > 3.0:
			continue
		var a := deg_to_rad(q[4])
		var t := Vector3(q[2] + sin(a) * 60.0, eye.y, q[3] - cos(a) * 60.0)
		var s := _on(eye + (t - eye).normalized().rotated(c.global_basis.x, tilt) * 50.0)
		if s.z > 0.0 and absf(s.x) < 0.9 and absf(s.x) < off:
			off = absf(s.x)
			var mid_ := off < 0.45
			found = {"key": "place:" + str(q[1][0]), "stars": 1 + int(mid_) + int(mid_ and golden()), "gold": golden(), "many": false, "tip": ["Turn a little: I'd like it in the middle.", "Obróć się trochę: lepiej wygląda na środku."] if not mid_ else (["Good! In the golden light of the evening it would be splendid.", "Dobre! A w złotym świetle wieczoru byłoby wspaniałe."] if not golden() else ["The light's perfect. Splendid!", "Światło jest idealne. Wspaniałe!"])}
	return found if not found.is_empty() and int(found["stars"]) >= int(out["stars"]) else out


# ------------------------------------------------------------------ click
func snap() -> void:
	if _busy or not up or _finder == null:
		return
	if not _room():
		town.hud.tell("Your album's full. Sell some pictures, or throw some away (P).", "Album jest pełny. Sprzedaj kilka zdjęć albo wyrzuć niepotrzebne (P).")
		return
	_busy = true
	var q := judge()
	var id := _next
	_next += 1
	Sfx.near("shutter")
	if DisplayServer.get_name() != "headless":
		await _expose(id)
	album.append({"id": id, "key": q["key"], "stars": q["stars"], "gold": q["gold"] and q["key"] != "", "many": q["many"], "day": town.life.day, "sold": false, "hung": false})
	town.life.save()
	if is_instance_valid(_finder):
		_finder.developed(album[-1], texture(id), q["tip"])
	if q["key"] != "" and q["key"].begins_with("animal:"):
		town.critters.spotted(q["key"].substr(7))
	_busy = false


## The picture: the same place seen once more, 4 to 3, without names, arrows or hands
func _expose(id: int) -> void:
	var c: Camera3D = town.walker.cam
	var v := SubViewport.new()
	v.size = Vector2i(960, 720)
	v.msaa_3d = Viewport.MSAA_4X
	v.render_target_update_mode = SubViewport.UPDATE_ONCE
	v.positional_shadow_atlas_size = 0
	add_child(v)
	var k := Camera3D.new()
	v.add_child(k)
	k.fov = c.fov
	k.near = c.near
	k.far = c.far
	k.cull_mask = c.cull_mask & ~HIDE
	k.global_transform = c.global_transform
	k.current = true
	var flash: OmniLight3D = null
	if town.life.sun_minute() > 1236.0 or town.life.minute < 340.0:       # after dark it flashes
		flash = OmniLight3D.new()
		flash.omni_range = 14.0
		flash.light_energy = 2.2
		flash.omni_attenuation = 0.8
		add_child(flash)
		flash.global_position = c.global_position + c.global_basis.y * 0.15
	await RenderingServer.frame_post_draw
	var im := v.get_texture().get_image()
	if flash:
		flash.queue_free()
	v.queue_free()
	if im == null or im.is_empty():
		return
	im.convert(Image.FORMAT_RGB8)
	DirAccess.make_dir_recursive_absolute(folder())
	im.save_jpg(file(id), 0.88)
	im.generate_mipmaps()
	_have[id] = ImageTexture.create_from_image(im)


# ------------------------------------------------------------------ Pan Edek
## Two pictures he's looking for today
func wanted() -> Array:
	var d: int = town.life.day
	return [ORDERS[(d * 5) % ORDERS.size()], SIGHTS[(d * 3) % SIGHTS.size()]]


## What he pays. The same thing again on the same day only if it's a better picture
func worth(q: Dictionary) -> int:
	new_day()
	if q["key"] == "" or q["stars"] == 0 or q["sold"]:
		return 0
	if int(sold.get(q["key"], 0)) >= int(q["stars"]):
		return 1
	if int(best.get(q["key"], 0)) >= int(q["stars"]):                  # (he's bought one as good before, some other day: half)
		return ceili(([0, 1, 3, 5][q["stars"]] + 2 * int(q["gold"])) * 0.5)
	return [0, 1, 3, 5][q["stars"]] + 2 * int(q["gold"]) + int(q["many"]) + (3 if q["key"] in wanted() and q["stars"] >= 2 and not sold.has(q["key"]) else 0)


func sell(id: int) -> int:
	var q := of(id)
	if q.is_empty() or bought >= A_DAY:
		return 0
	var pay := worth(q)
	if pay == 0:
		return 0
	q["sold"] = true
	bought += 1
	sold[q["key"]] = maxi(int(sold.get(q["key"], 0)), q["stars"])
	best[q["key"]] = maxi(int(best.get(q["key"], 0)), q["stars"])
	town.life.money += pay
	Sfx.near("coin")
	var good := best.values().filter(func(s: int) -> bool: return s >= 2).size()
	town.life._star("photo", 3 if good >= 15 else (2 if good >= 8 else (1 if good >= 3 else 0)), false)
	town.life.save()
	return pay


## Into a frame at home, or out of it
func hang(id: int) -> bool:
	var q := of(id)
	if q.is_empty():
		return false
	if not q["hung"] and album.filter(func(o: Dictionary) -> bool: return o["hung"]).size() >= FRAMES:
		return false
	q["hung"] = not q["hung"]
	town.life.save()
	if town.flat:
		town.flat.photos()
	return true


# ------------------------------------------------------------------ the camera itself, from behind
func _camera() -> Node3D:
	var n := Node3D.new()
	var k := Kit.new()
	var black := Color(0.09, 0.09, 0.10)
	k.box(Vector3(0, -0.035, 0), Vector3(0.150, 0.075, 0.042), black, Kit.CLOTH, 0.010)
	k.box(Vector3(0, 0.038, 0), Vector3(0.146, 0.018, 0.040), Color(0.78, 0.78, 0.80), Kit.METAL, 0.006)
	k.box(Vector3(0, 0.050, 0), Vector3(0.052, 0.024, 0.040), Color(0.78, 0.78, 0.80), Kit.METAL, 0.008)
	k.box(Vector3(0, 0.054, 0.020), Vector3(0.024, 0.016, 0.004), Color(0.05, 0.06, 0.09), Kit.GLAZE, 0.003)
	k.turn(Vector3(0.050, 0.056, 0), [[0.012, 0.0], [0.012, 0.010], [0.0001, 0.011]], Color(0.70, 0.70, 0.72), Kit.METAL, 20)
	k.turn(Vector3(-0.050, 0.056, 0), [[0.010, 0.0], [0.010, 0.008], [0.0001, 0.009]], Color(0.70, 0.70, 0.72), Kit.METAL, 20)
	k.at_ = Transform3D(Basis(Vector3.RIGHT, -PI * 0.5), Vector3(0, 0.0, -0.020))
	k.turn(Vector3.ZERO, [[0.036, 0.0], [0.036, 0.030], [0.032, 0.032], [0.032, 0.060], [0.026, 0.060], [0.022, 0.050], [0.0001, 0.048]], black, Kit.METAL, 30)
	k.at_ = Transform3D()
	k.limb([Vector3(-0.076, 0.03, 0), Vector3(-0.12, -0.06, 0.05), Vector3(-0.10, -0.20, 0.12)], 0.005, Color(0.44, 0.26, 0.14), Kit.CLOTH, 7)
	k.limb([Vector3(0.076, 0.03, 0), Vector3(0.12, -0.06, 0.05), Vector3(0.10, -0.20, 0.12)], 0.005, Color(0.44, 0.26, 0.14), Kit.CLOTH, 7)
	k.put(n)
	return n
