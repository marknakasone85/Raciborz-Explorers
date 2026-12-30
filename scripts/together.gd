extends Node
## Playing together. Everybody sends where they are 20 times a second and the host
## passes it on. Lives at /root/Town/Together on every computer.

const Person := preload("res://scripts/person.gd")

var town: Node3D
var people := {}          # peer id -> Person (everybody but me)
var _moves := {}          # the host: peer id -> [place, yaw, pitch, arm, pace]
var _here := {}           # the host: friends whose town is built and listening
var _welcomed := false
var _t := 0.0
var _asked := {}          # the host: friend -> when they last said hello (ms)
var _spent := {}          # the host: [who, what] -> [how much is left, when (ms)]
var _hello_t := 0.0


func _ready() -> void:
	Net.player_left.connect(_left)


## 0 for the host, then 1, 2, 3 as friends come: where they stand at first, and the colour of their coat
func seat(id: int) -> int:
	return maxi(0, Net.players.keys().find(id))          # (in the order they came: everybody has the same list)


## What I'm riding, as one number: 0 on foot, 1000 + n a horse, 2000 a wagon, 3000 + n car n
func riding_code() -> int:
	var w: Node3D = town.walker
	return {"": 0, "bike": 501 if town.bikes.own_now else 500, "horse": 1000, "cart": 2000, "car": 3000, "maluch": 4000}.get(w.ride, 0)


func _me() -> Array:
	var w: Node3D = town.walker
	return [w.global_position, w.rotation.y, w.cam.rotation.x, 0, w.pace(), riding_code()]


func _physics_process(dt: float) -> void:
	if not Net.is_online():
		return
	_t += dt
	if not multiplayer.is_server() and not _welcomed:          # keep knocking until the host answers
		_hello_t -= dt
		if _hello_t <= 0.0:
			_hello_t = 0.7
			_c_hello.rpc_id(1)
	if _t < 0.05:
		return
	_t = 0.0
	_company(0.05)
	if multiplayer.is_server():
		_moves[1] = _me()
		for id: int in _here:
			_s_moves.rpc_id(id, _moves)
		_show(_moves)
	elif _welcomed:
		var m := _me()
		_c_move.rpc_id(1, m[0], m[1], m[2], m[3], m[4], m[5])


func _show(all: Dictionary) -> void:
	var mine := multiplayer.get_unique_id()
	for id: Variant in all:
		if typeof(id) != TYPE_INT or id == mine or typeof(all[id]) != TYPE_ARRAY or all[id].size() != 6 or people.size() > 8 or typeof(all[id][0]) != TYPE_VECTOR3 or not all[id][0].is_finite():
			continue
		var m: Array = all[id]
		if not people.has(id):
			var p := Person.new()
			p.town = town
			p.setup(Net.player_name(id), seat(id))
			add_child(p)
			p.position = m[0]
			people[id] = p
			if looks.has(id):                          # (what they wear may have come before they did)
				p.dress(looks[id][0], looks[id][1])
		var q: Person = people[id]
		q.goal = m[0]
		q.yaw = m[1]
		q.pitch = m[2]
		q.pace = m[4]
		q.ride(int(m[5]))
	for id: int in people.keys():
		if not all.has(id):
			people[id].queue_free()
			people.erase(id)


## The host: may they do this again already? `most` at once, `each` more every second (a friend's bad Wi-Fi delivers a few seconds' worth together)
func often(who: int, what: String, most: float, each: float) -> bool:
	var now := Time.get_ticks_msec()
	var s: Array = _spent.get([who, what], [most, now])
	var left := minf(most, float(s[0]) + float(now - int(s[1])) * 0.001 * each)
	_spent[[who, what]] = [left - 1.0 if left >= 1.0 else left, now]
	return left >= 1.0


func _left(id: int) -> void:
	if is_inside_tree() and multiplayer.is_server():
		for i: int in _drivers.keys():          # the car they were driving is left where they were
			if _drivers[i] == id:
				var m: Array = _moves.get(id, [])
				var s: Node = town.get_node_or_null("Street")
				if s:
					_car_news(0, i, Transform3D(Basis(Vector3.UP, m[1]), m[0]) if not m.is_empty() else s.parked[i]["t"], false)
				_drivers.erase(i)
	_asked.erase(id)
	for k: Array in _spent.keys():
		if k[0] == id:
			_spent.erase(k)
	looks.erase(id)
	pong_gone(id)
	_moves.erase(id)
	_here.erase(id)
	if people.has(id):
		people[id].queue_free()
		people.erase(id)


# ---------------------------------------------------------------- today's cars, driven by anybody
var _drivers := {}                   # the host: car -> who's in it


func _cars_known() -> int:
	var s: Node = town.get_node_or_null("Street")
	return s.parked.size() if s else 0


## I've got into car i (on), or left it at t
func car(i: int, t: Transform3D, on: bool) -> void:
	if not Net.is_online():
		return
	if multiplayer.is_server():
		_car_news(1, i, t, on)
	else:
		_c_car.rpc_id(1, i, t, on)


@rpc("any_peer", "call_remote", "reliable")
func _c_car(i: int, t: Transform3D, on: bool) -> void:
	if not is_inside_tree() or not multiplayer.is_server():
		return
	var id := multiplayer.get_remote_sender_id()
	if not _here.has(id) or not _moves.has(id) or i < 0 or i >= _cars_known() or not t.is_finite() or (_drivers.has(i) and _drivers[i] != id):
		return
	var p: Dictionary = town.get_node("Street").parked[i]
	var me: Vector3 = _moves[id][0]
	if on and (me.distance_to(p["t"].origin) > 15.0 or _drivers.values().has(id)):          # (beside it, and one car at a time)
		return
	if not on and (_drivers.get(i, 0) != id or me.distance_to(t.origin) > 40.0):
		return
	if on and not often(id, "car", 12.0, 0.5):
		return
	# (only where it stands and which way it points: a car of any size, on its head or in the sky, isn't one)
	_car_news(id, i, Transform3D(Basis(Vector3.UP, atan2(t.basis.z.x, t.basis.z.z)), t.origin.clamp(Vector3(-town.half, -20, -town.half), Vector3(town.half, 400, town.half))), on)


func _car_news(who: int, i: int, t: Transform3D, on: bool) -> void:
	if on:
		_drivers[i] = who
	else:
		_drivers.erase(i)
	if who != 1:
		_seen_car(i, t, on)
	for id: int in _here:
		if id != who:
			_s_car.rpc_id(id, i, t, on)


@rpc("authority", "call_remote", "reliable")
func _s_car(i: int, t: Transform3D, on: bool) -> void:
	if is_inside_tree() and t.is_finite():
		_seen_car(i, t, on)


func _seen_car(i: int, t: Transform3D, on: bool) -> void:
	var s: Node = town.get_node_or_null("Street")
	if s == null or i < 0 or i >= s.parked.size():
		return
	if on:
		s.take(i)
	else:
		s.leave(i, t)


# ---------------------------------------------------------------- from friends to the host
@rpc("any_peer", "call_remote", "reliable")
func _c_hello() -> void:
	if not is_inside_tree() or not multiplayer.is_server():
		return
	var id := multiplayer.get_remote_sender_id()
	if not Net.players.has(id) or Time.get_ticks_msec() - int(_asked.get(id, -9999)) < 2000:          # (they knock until they're answered: once is enough)
		return
	_asked[id] = Time.get_ticks_msec()
	_here[id] = true
	_s_welcome.rpc_id(id)
	_s_day.rpc_id(id, town.life.day, town.life.minute, town.life.Year.slot(town.life.day), town.life.Year.spare(town.life.day))
	_tell_looks()
	Net.settled(id)
	var s: Node = town.get_node_or_null("Street")
	if s:                              # cars somebody has moved, or is driving
		for i in s.parked.size():
			if s.parked[i].has("node") or s.parked[i].get("taken", false):
				_s_car.rpc_id(id, i, s.parked[i]["t"], s.parked[i].get("taken", false))


@rpc("any_peer", "call_remote", "unreliable_ordered")
func _c_move(p: Vector3, yaw: float, pitch: float, arm: int, pace: float, ride: int) -> void:
	if not is_inside_tree() or not multiplayer.is_server():
		return
	var id := multiplayer.get_remote_sender_id()
	if not _here.has(id) or not p.is_finite() or not is_finite(yaw) or not is_finite(pitch) or not is_finite(pace):
		return
	Net.heard(id)
	_moves[id] = [p.clamp(Vector3(-town.half, -20, -town.half), Vector3(town.half, 400, town.half)), yaw, clampf(pitch, -1.6, 1.6), clampi(arm, 0, 99), clampf(pace, 0.0, 30.0), ride if ride in [500, 501, 4000, 0, 2000] or (ride >= 1000 and ride < 1005) or (ride >= 3000 and ride < 3000 + _cars_known()) else 0]


# ---------------------------------------------------------------- from the host to friends
@rpc("authority", "call_remote", "reliable")
func _s_welcome() -> void:
	if not is_inside_tree():
		return
	_welcomed = true
	_my_look = []
	Net.settled(1)


@rpc("authority", "call_remote", "unreliable_ordered")
func _s_moves(all: Dictionary) -> void:
	if is_inside_tree():
		Net.heard(1)
		_show(all)




# ---------------------------------------------------------------- what friends share here: the day, their clothes, a wave, a game of ping-pong
var looks := {}                      # peer -> [which look, which outfit] (data/clothes.gd)
var _my_look: Array = []
var _slow := 0.0
var game: Control                    # the ping-pong match with a friend that's going on (pong_game.gd)


## Every so often: the host says what time it is, everybody says what they're wearing
func _company(dt: float) -> void:
	_slow -= dt
	if _slow > 0.0:
		return
	_slow = 1.5
	var mine: Array = [town.wardrobe.look(), town.wardrobe.on()]
	if multiplayer.is_server():
		for id: int in _here:
			_s_day.rpc_id(id, town.life.day, town.life.minute, town.life.Year.slot(town.life.day), town.life.Year.spare(town.life.day))
		if mine != _my_look:
			_my_look = mine
			looks[1] = mine
			_tell_looks()
	elif _welcomed and mine != _my_look:
		_my_look = mine
		_c_look.rpc_id(1, mine[0], mine[1])


func _tell_looks() -> void:
	looks[1] = [town.wardrobe.look(), town.wardrobe.on()]
	for id: int in _here:
		_s_looks.rpc_id(id, looks)
	_dress(looks)


func _dress(all: Dictionary) -> void:
	for id: Variant in all:
		var q: Variant = all[id]
		if typeof(id) == TYPE_INT and q is Array and q.size() == 2 and q[0] is int and q[1] is String and town.wardrobe.Clothes.LIST.has(q[1]):
			looks[id] = [posmod(q[0], town.wardrobe.Clothes.LOOKS.size()), q[1]]
	for id: int in people:
		if looks.has(id):
			people[id].dress(looks[id][0], looks[id][1])


@rpc("any_peer", "call_remote", "reliable")
func _c_look(look: int, outfit: String) -> void:
	if not is_inside_tree() or not multiplayer.is_server():
		return
	var id := multiplayer.get_remote_sender_id()
	if _here.has(id) and town.wardrobe.Clothes.LIST.has(outfit) and often(id, "look", 6.0, 0.5):
		looks[id] = [posmod(look, town.wardrobe.Clothes.LOOKS.size()), outfit]
		_tell_looks()


@rpc("authority", "call_remote", "reliable")
func _s_looks(all: Dictionary) -> void:
	if is_inside_tree() and all.size() < 12:
		_dress(all)


@rpc("authority", "call_remote", "reliable")
func _s_day(day: int, minute: float, slot: int, free: int) -> void:
	if is_inside_tree() and is_finite(minute):
		town.life.visit(clampi(day, 1, 100000), clampf(minute, 0.0, town.life.LATE), clampi(slot, 1, 100000), clampi(free, 0, 60))


# a wave (G)
func wave() -> void:
	if not Net.is_online():
		return
	town.hud.tell("You wave.", "Machasz ręką.")
	if multiplayer.is_server():
		_waved(1)
	else:
		_c_wave.rpc_id(1)


@rpc("any_peer", "call_remote", "reliable")
func _c_wave() -> void:
	if is_inside_tree() and multiplayer.is_server():
		var id := multiplayer.get_remote_sender_id()
		if _here.has(id) and often(id, "wave", 4.0, 0.5):
			_waved(id)


func _waved(id: int) -> void:
	for k: int in _here:
		if k != id:
			_s_wave.rpc_id(k, id)
	if id != 1:
		_s_wave(id)


@rpc("authority", "call_remote", "reliable")
func _s_wave(id: int) -> void:
	if is_inside_tree() and people.has(id):
		people[id].wave()
		Sfx.near("bikebell", -8.0)
		town.hud.tell("%s is waving at you! (G: wave back)" % Net.player_name(id), "%s do ciebie macha! (G: odmachaj)" % Net.player_name(id))


# ping-pong with a friend: whoever the ball flies to says whether they got it. The host only passes it on
const PONG := ["ask", "yes", "no", "ball", "point", "bat", "bye"]


func friends_near(p: Vector3, far: float) -> Array:
	return people.keys().filter(func(id: int) -> bool: return (people[id] as Node3D).global_position.distance_to(p) < far)


var _pong_asked := []                        # [whom I've asked, when]: only their yes counts, and not an hour later
var _refused := {}                    # who -> when I said no
func pong_ask(id: int) -> void:
	_pong_asked = [id, Time.get_ticks_msec()]
	pong(id, "ask")
	town.hud.tell("Waiting for %s..." % Net.player_name(id), "Czekamy, co powie %s..." % Net.player_name(id))


func pong(to: int, what: String, q := []) -> void:
	if not Net.is_online():
		return
	if multiplayer.is_server():
		if _here.has(to):
			_s_pong.rpc_id(to, 1, what, q)
	else:
		_c_pong.rpc_id(1, to, what, q)


func _pong_ok(what: String, q: Array) -> bool:
	return what in PONG and q.size() <= 3 and q.all(func(v: Variant) -> bool: return (v is float or v is int) and is_finite(v) and absf(v) < 10.0)


@rpc("any_peer", "call_remote", "reliable")
func _c_pong(to: int, what: String, q: Array) -> void:
	if not is_inside_tree() or not multiplayer.is_server():
		return
	var id := multiplayer.get_remote_sender_id()
	if not _here.has(id) or not _pong_ok(what, q) or to == id or not often(id, "pong", 60.0, 25.0):
		return
	if to == 1:
		_s_pong(id, what, q)
	elif _here.has(to):
		_s_pong.rpc_id(to, id, what, q)


@rpc("authority", "call_remote", "reliable")
func _s_pong(from: int, what: String, q: Array) -> void:
	if not is_inside_tree() or not _pong_ok(what, q) or not Net.players.has(from):
		return
	var n := Net.player_name(from)
	match what:
		"ask":
			if town.hud.page != "" or game != null or Time.get_ticks_msec() - int(_refused.get(from, -99999)) < 20000:
				pong(from, "no")
				return
			Sfx.near("tick")
			town.hud.ask(["Ping-pong!", "Ping-pong!"], ["%s wants to play ping-pong with you. First to 7!" % n, "%s chce z tobą zagrać w ping-ponga. Do siedmiu!" % n], [["I'm coming!", "Gram!", func() -> void:
				if not Net.players.has(from):                             # (gone home meanwhile)
					return
				pong(from, "yes")
				_play(from, false)], ["Not now", "Nie teraz", func() -> void:
				_refused[from] = Time.get_ticks_msec()
				pong(from, "no")]])
		"yes":
			var mine: bool = _pong_asked.size() == 2 and _pong_asked[0] == from and Time.get_ticks_msec() - int(_pong_asked[1]) < 40000
			_pong_asked = []
			if mine and town.hud.page == "" and game == null and town.walker.ride == "":
				_play(from, true)
			else:
				pong(from, "bye")
		"no":
			town.hud.tell("%s can't just now." % n, "%s teraz nie może." % n)
		_:
			if game != null and is_instance_valid(game) and game.friend == from:
				game.heard(what, q)


func _play(id: int, first: bool) -> void:
	game = load("res://scripts/pong_game.gd").new()
	game.level = 2
	game.friend = id
	game.first = first
	game.tree_exiting.connect(func() -> void:
		if game != null:
			pong(id, "bye")
		game = null)
	town.hud.play(game, true)


func pong_gone(id: int) -> void:
	if game != null and is_instance_valid(game) and game.friend == id:
		game.heard("bye", [])
