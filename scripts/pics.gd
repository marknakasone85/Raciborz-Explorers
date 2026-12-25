extends Node
## Pictures of the foods for the screens, taken from the models themselves: of(id) -> a texture (made the first time it's asked for). They stay on the graphics card: nothing is read back
## (reading back while a town loads once lost letters in the original game).

const Food := preload("res://scripts/food.gd")
var _have := {}


## A chessman, for the board on the screen
func man(p: int, white: bool) -> Texture2D:
	if DisplayServer.get_name() == "headless":
		return null
	var key := "man%d%s" % [p, white]
	if not _have.has(key):
		var mi := MeshInstance3D.new()
		mi.mesh = preload("res://scripts/chessmen.gd").mesh(p, white)
		mi.rotation.y = 1.15 if p == 2 else 0.4
		_have[key] = _shoot(mi, 0.43, 0.19, 0.20)
	return (_have[key] as SubViewport).get_texture()


## An animal, for the zoo's quiz and the spotter's book
func animal(kind: String) -> Texture2D:
	if DisplayServer.get_name() == "headless":
		return null
	var key := "animal" + kind
	if not _have.has(key):
		var a: Node3D = preload("res://scripts/animal.gd").new()
		a.setup(kind, 0 if kind != "sheep" else 1)
		a.set_process(false)
		a.rotation.y = -1.95 if kind != "peacock" else PI - 0.25
		var tall: float = {"goat": 1.05, "sheep": 0.95, "pony": 1.62, "donkey": 1.70, "deer": 1.62, "dog": 0.80, "cat": 0.52, "rabbit": 0.32, "squirrel": 0.34, "hedgehog": 0.26, "pigeon": 0.34, "mallard": 0.42, "peacock": 1.75, "heron": 1.18, "stork": 1.20, "swan": 1.15, "beaver": 0.62, "hare": 0.55, "lapwing": 0.38, "roe": 1.40, "bison": 1.95}[kind]
		if kind == "peacock":                                 # with its train open
			a._tail.rotation.x = 0.28
		_have[key] = _shoot(a, tall * 1.12, tall * 0.44, 0.16)
	return (_have[key] as SubViewport).get_texture()


## A mushroom, big, a little from below, so that you see what's under the cap
func mushroom(kind: String) -> Texture2D:
	if DisplayServer.get_name() == "headless":
		return null
	var key := "cap" + kind
	if not _have.has(key):
		var mi := MeshInstance3D.new()
		mi.mesh = preload("res://scripts/mushroom.gd").mesh(kind)
		_have[key] = _shoot(mi, 0.225, 0.088, -0.12)
	return (_have[key] as SubViewport).get_texture()


## Somebody's portrait: head and shoulders
func portrait(kind: String, n: int) -> Texture2D:
	if DisplayServer.get_name() == "headless":
		return null
	var key := "face%s%d" % [kind, n]
	if not _have.has(key):
		var f: Node3D = load("res://scripts/folk.gd").new()
		f.setup(kind, n)
		f.hold("")
		f.rotation.y = PI - 0.32
		_have[key] = _shoot(f, 0.50, 1.56, 0.03, true)
	return (_have[key] as SubViewport).get_texture()


## Something for the flat (decor.gd)
func thing(id: String) -> Texture2D:
	if DisplayServer.get_name() == "headless":
		return null
	var key := "thing" + id
	if not _have.has(key):
		var m: Node3D = preload("res://scripts/decor.gd").model(id)
		var tall: float = {"vase": 0.56, "teapot": 0.34, "cockerel": 0.34, "plates": 1.12, "monstera": 1.35, "armchair": 1.15, "lamp": 1.70, "clock": 2.10, "books": 1.85, "aquarium": 1.35, "rug": 2.0, "gramophone": 1.55, "globe": 0.42, "cuckoo": 0.95, "train": 1.55, "guitar": 1.45}.get(id, 1.0)
		var low: float = {"plates": 0.0, "rug": 0.0, "train": 0.03, "cuckoo": -0.18}.get(id, tall * 0.44)
		m.rotation.y = 0.35 if not id in ["plates", "rug", "train", "cuckoo"] else 0.0
		_have[key] = _shoot(m, tall, low, 0.95 if id in ["rug", "train"] else 0.28)
	return (_have[key] as SubViewport).get_texture()


## You, in this outfit (costume.gd); big: for the mirror
func you(look: int, id: String, big := false) -> Texture2D:
	if DisplayServer.get_name() == "headless":
		return null
	var key := "you%d%s%s" % [look, id, big]
	if not _have.has(key):
		var f: Node3D = preload("res://scripts/costume.gd").figure(look, id)
		f.rotation.y = PI - 0.4
		var v := _shoot(f, 2.25 if id == "hussar" else 1.98, 1.02 if id == "hussar" else 0.93, 0.10)
		v.size = Vector2i(200, 260) if not big else Vector2i(480, 800)
		_have[key] = v
	return (_have[key] as SubViewport).get_texture()


## What grows on your plot (garden.gd), and the Maluch, for the stamps
func crop(id: String) -> Texture2D:
	if DisplayServer.get_name() == "headless":
		return null
	var key := "crop" + id
	if not _have.has(key):
		var n := Node3D.new()
		var k: RefCounted = preload("res://scripts/kit.gd").new()
		preload("res://scripts/garden.gd").plant(k, id, 1.0)
		k.put(n)
		n.rotation.y = 0.5
		_have[key] = _shoot(n, 2.1 if id == "sunflower" else 1.45, 0.75 if id == "sunflower" else 0.12, 0.55)
	return (_have[key] as SubViewport).get_texture()


func car() -> Texture2D:
	if DisplayServer.get_name() == "headless":
		return null
	if not _have.has("maluch"):
		var n: Node3D = preload("res://scripts/maluch.gd").model()
		n.rotation.y = PI - 0.75
		_have["maluch"] = _shoot(n, 2.9, 0.68, 0.22)
	return (_have["maluch"] as SubViewport).get_texture()


func of(id: String) -> Texture2D:
	if DisplayServer.get_name() == "headless" or not Food.has(id):
		return null
	if not _have.has(id):
		var box: AABB = Food.mesh(id).get_aabb()
		var m: Node3D = Food.model(id)
		m.rotation.y = 0.25
		_have[id] = _shoot(m, maxf(box.size.y, box.size.x) * 1.17 + 0.03, box.size.y * 0.46, 0.42)
	return (_have[id] as SubViewport).get_texture()


## tall: how much of it to see; mid: how high its middle is; from: how much from above
func _shoot(what: Node3D, tall: float, mid: float, from: float, sky := false) -> SubViewport:
	var v := SubViewport.new()
	v.size = Vector2i(224, 224) if not sky else Vector2i(384, 480)
	v.transparent_bg = not sky
	v.own_world_3d = true
	v.msaa_3d = Viewport.MSAA_4X
	v.render_target_update_mode = SubViewport.UPDATE_ONCE
	add_child(v)
	var e := WorldEnvironment.new()
	e.environment = Environment.new()
	e.environment.background_mode = Environment.BG_COLOR
	e.environment.background_color = Color(0, 0, 0, 0) if not sky else Color(0.62, 0.52, 0.34)
	e.environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	e.environment.ambient_light_color = Color(0.95, 0.95, 1.0)
	e.environment.ambient_light_energy = 0.65
	v.add_child(e)
	var sun := DirectionalLight3D.new()
	sun.rotation = Vector3(-0.85, 0.7, 0)
	sun.light_energy = 1.25
	v.add_child(sun)
	v.add_child(what)
	var c := Camera3D.new()
	c.fov = 24
	v.add_child(c)
	var o := Vector3(0, mid, 0)
	c.look_at_from_position(o + Vector3(0, from, 1.0).normalized() * tall * 2.36, o)
	c.current = true
	for secs: float in [0.35, 1.4]:                                     # (once more, and again: the first time the materials may not be ready, and it comes out black)
		get_tree().create_timer(secs).timeout.connect(func() -> void:
			if is_instance_valid(v):
				v.render_target_update_mode = SubViewport.UPDATE_ONCE)
	return v
