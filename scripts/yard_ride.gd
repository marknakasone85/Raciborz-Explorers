extends "res://scripts/pool_game.gd"
## The swing, the slides, the roundabout and the seesaw in Park Roth (playground.gd): nothing to win, only to enjoy. mode: "swing", "slide", "spin" or "saw"; F or Esc gets you off.
## The swing is a real pendulum: push (Space) when you're right at the back and it goes higher; at the wrong moment it slows. Your highest is kept: life.told["swing"], in centimetres.

const L := 1.62                          # from the bar to the middle of you
var mode := "swing"
var angle := 0.16                        # the swing: forwards is more
var turn_ := 0.0                         # how fast it goes round
var push := 0.0                          # still to come out of your legs
var best := 0
var top := 0.0
var clock := 0.0
var phase := "climb"
var way := 0.0                           # 0 to 1, up the ladder or down the slide
var speed := 0.0
var turns := 0.0
var _body: Node3D
var _last := -9.0
var _told := 0
var _beep := false
var _at := Vector2.ZERO                  # the slide
var _end := 1.0                          # the seesaw: which end is yours
var _mate: Node3D
var _lean := 0.0                         # how fast it tips
var _down := 0.0                         # how long an end has been on the ground
var ups := 0
var row_ := 0                            # pushed at once, so many times running


func home() -> Node3D:
	return town.playground


func begin() -> void:
	lido.riding = mode
	best = int(town.life.told.get("swing", 0))
	_body = town.wardrobe.me()                                       # (your own knees and shoes)
	lido.small(_body)
	match mode:
		"swing":
			lido.seats[0].add_child(_body)
			things.append(_body)
			_sit()
			lido.on_swing(_body, 0.72)
			leave = lido.w(lido.SWINGS + Vector2(lido.SEATS[0], -2.3))
			leave_way = lido.TURN
		"slide":
			put(_body)
			_body.visible = false
			_at = lido.SLIDES[lido.which]
			leave = lido.w(_at + Vector2(0.75, 4.75))
			leave_way = lido.TURN + PI
			cam.position = town.walker.cam.global_position
			cam.rotation = Vector3(0, town.walker.rotation.y, 0)
			Sfx.near("step_wood")
		"spin":
			lido.disc.add_child(_body)
			things.append(_body)
			_sit()
			_body.position = Vector3(0, 0.26 - 0.575, 0.72)
			leave = lido.w(lido.SPIN + Vector2(-2.3, 0.0))
			leave_way = lido.TURN + PI * 0.5
		"saw":
			var by: Vector2 = lido.into(Vector2(town.walker.global_position.x, town.walker.global_position.z))
			_end = 1.0 if by.x > lido.SAW.x else -1.0
			_mate = lido._child(2)                                    # (Franio, out of the sand)
			lido._others[1].visible = false
			lido.tilt = -_end * LOW
			for i in 2:
				var f: Node3D = [_body, _mate][i]
				var e := _end if i == 0 else -_end
				lido.saw.add_child(f)
				things.append(f)
				Summer.sit_down(f)
				f.position = Vector3(e * lido.ARM, 0.09 - 0.575, 0)
				f.rotation.y = e * PI * 0.5
			_sit()
			leave = lido.w(lido.SAW + Vector2(_end * (lido.ARM - 0.3), 1.2))
			leave_way = lido.TURN
	_look(0.0)


func _sit() -> void:
	Summer.sit_down(_body)
	_body._head.visible = false
	for n: Node3D in [_body._torso, _body._arm[0], _body._arm[1]]:
		n.visible = false


func _exit_tree() -> void:
	lido.riding = ""
	if mode == "saw":
		lido._others[1].visible = lido.task == 0
	if mode == "swing" and int(top) > int(town.life.told.get("swing", 0)):
		town.life.told["swing"] = int(top)
		town.life.save()
	super()


func high() -> float:                                                # centimetres over where you began
	return L * (1.0 - cos(angle)) * 100.0


func _process(dt: float) -> void:
	dt = minf(dt, 0.05)
	clock += dt
	match mode:
		"swing": _swing(dt)
		"slide": _slide(dt)
		"spin": _spin(dt)
		"saw": _saw(dt)
	if over:
		return
	_look(dt)
	queue_redraw()


# ------------------------------------------------------------------ the swing
const W0 := 2.46                                                     # how fast a swing this long goes to and fro
## Where in the swing: 0 right at the back, a quarter turn is the bottom on the way forwards
func where() -> float:
	return atan2(turn_ / W0, -angle)


func pump() -> void:
	if clock - _last < 0.7:
		return
	_last = clock
	var off := absf(where())
	if off < 1.15:
		push += deg_to_rad(8.0) * (1.0 - off / 1.7)
		say("Super!" if off < 0.5 else "Good!", "Super!" if off < 0.5 else "Dobrze!", 0.6)
		Sfx.near("swing", -4.0)
	else:
		push = 0.0
		turn_ *= 0.88
		say("Too late!" if where() > 0.0 else "Too early!", "Za późno!" if where() > 0.0 else "Za wcześnie!", 0.7)


func _swing(dt: float) -> void:
	for i in 4:
		var h := dt / 4.0
		turn_ += (-W0 * W0 * sin(angle) - 0.050 * turn_) * h
		angle += turn_ * h
	var far := sqrt(angle * angle + turn_ * turn_ / (W0 * W0))
	if push > 0.0 and far > 0.01:
		var more := minf(push, dt * deg_to_rad(12.0))
		push -= more
		if far < 1.22:                                                 # (as high as a swing should go)
			angle *= (far + more) / far
			turn_ *= (far + more) / far
	lido.seats[0].rotation.x = angle
	top = maxf(top, high())
	for q: Array in [[1, 40, "Higher than Tosia!", "Wyżej niż Tosia!"], [2, 70, "You can see the pond!", "Widać już staw!"], [3, 100, "Nearly in the clouds!", "Prawie w chmurach!"]]:
		if _told < int(q[0]) and top > float(q[1]):
			_told = q[0]
			say(q[2], q[3], 1.6)
			Sfx.near("glint")


# ------------------------------------------------------------------ up the ladder and down
func _slide(dt: float) -> void:
	match phase:
		"climb":
			way += dt / 1.5
			if way >= 1.0:
				phase = "top"
				clock = 0.0
		"top":
			if clock > 6.0:
				_go()
		"down":
			speed = minf(4.4, speed + dt * (3.6 if way < 0.75 else -2.2))
			way += dt * maxf(speed, 0.8) / 4.3
			if way >= 1.0:
				over = true
				Sfx.near("thunk", -6.0)
				hud.close.call_deferred()


func _go() -> void:
	phase = "down"
	way = 0.0
	speed = 0.8
	_body.visible = true
	_sit()
	Sfx.near("swing")
	say("Wheee!", "Juhuuu!", 1.0)


# ------------------------------------------------------------------ round and round
func _spin(dt: float) -> void:
	turns += absf(lido.spinning) * dt / TAU
	lido.spinning = move_toward(lido.spinning, 0.0, dt * 0.22)


# ------------------------------------------------------------------ the seesaw: whoever's down pushes off
const LOW := 0.24
func _saw(dt: float) -> void:
	var t: float = lido.tilt
	t = clampf(t + _lean * dt, -LOW, LOW)
	var yours: bool = t * _end <= -LOW + 0.001                          # (tilted that way, your end is on the tyre)
	var theirs: bool = t * _end >= LOW - 0.001
	if yours or theirs:
		if absf(_lean) > 0.05:
			Sfx.near("thunk", -10.0)
			_down = 0.0
		_lean = 0.0
		_down += dt
		if theirs and _down > 0.28:
			_lean = -_end * 0.62
		elif yours and _down > 0.9:
			row_ = 0
	else:
		_lean = move_toward(_lean, signf(_lean) * 0.42, dt * 0.5)
	lido.tilt = t


func shove() -> void:
	if lido.tilt * _end > -LOW + 0.001 or _lean != 0.0:
		return
	_lean = _end * 0.70
	ups += 1
	row_ += 1
	Sfx.near("swing", -5.0)
	if row_ in [5, 10, 20]:
		say("%d in a row, like clockwork!" % row_, "%d razy z rzędu, jak w zegarku!" % row_, 1.6)
		Sfx.near("glint")
	elif _down < 0.9:
		say(["Up!", "Up you go!"][ups % 2], ["Do góry!", "Hop!"][ups % 2], 0.6)


func _look(dt: float) -> void:
	var here: Transform3D = lido.global_transform
	match mode:
		"swing":
			var s: Node3D = lido.seats[0]
			cam.global_transform = s.global_transform * Transform3D(Basis(Vector3.RIGHT, -0.10 - angle * 0.35), Vector3(0, -lido.ROPE + 0.66, 0.06))
		"slide":
			var to: Transform3D
			if phase == "climb":
				to = Transform3D(Basis(Vector3.UP, PI) * Basis(Vector3.RIGHT, 0.25 * (1.0 - way)), lido.loc(_at + Vector2(0, -lerpf(1.6, 0.0, way)), lido.DECK * way + 1.25))
			elif phase == "top":
				to = Transform3D(Basis(Vector3.UP, -PI) * Basis(Vector3.RIGHT, -0.35), lido.loc(_at + Vector2(0, 0.25), lido.DECK + 1.05))
			else:
				var a: Vector3 = lido.chute(way, lido.which)
				var b: Vector3 = lido.chute(minf(1.0, way + 0.06), lido.which)
				var tilt := atan2(b.y - a.y, maxf(0.05, b.z - a.z)) if way < 0.94 else 0.0
				_body.transform = Transform3D(Basis(Vector3.UP, PI) * Basis(Vector3.RIGHT, tilt) * Basis.from_scale(Vector3.ONE * 0.72), a + Vector3.DOWN * 0.555)
				to = Transform3D(Basis(Vector3.UP, PI) * Basis(Vector3.RIGHT, tilt * 0.6 - 0.12), a + Vector3.UP * 0.72)
			to = here * to
			cam.global_transform = to if dt == 0.0 and phase != "climb" else cam.global_transform.interpolate_with(to, minf(1.0, maxf(dt, 0.001) * 11.0))
		"spin":
			cam.global_transform = lido.disc.global_transform * Transform3D(Basis(Vector3.RIGHT, -0.14), Vector3(0, 1.02, 0.80))
		"saw":
			cam.global_transform = lido.saw.global_transform * Transform3D(Basis(Vector3.UP, _end * PI * 0.5) * Basis(Vector3.RIGHT, -0.10), Vector3(_end * lido.ARM, 0.72, 0))


func _input(e: InputEvent) -> void:
	if over:
		return
	if pressed(e, [KEY_F, KEY_ENTER, KEY_E]):
		get_viewport().set_input_as_handled()
		if mode == "slide" and phase == "top":
			_go()
		elif mode != "slide" and clock > 0.4:
			if mode == "spin" and lido.spinning > 2.2:
				hud.tell("Whoa, everything's still going round!", "Ojej, świat dalej się kręci!")
			hud.close()
	elif pressed(e, [KEY_SPACE, KEY_W, KEY_UP]) or (e is InputEventMouseButton and e.pressed):
		get_viewport().set_input_as_handled()
		match mode:
			"swing": pump()
			"slide":
				if phase == "top":
					_go()
			"spin":
				lido.spinning = minf(3.4, lido.spinning + 0.55)
				Sfx.near("step_grass")
			"saw": shove()


func _draw() -> void:
	match mode:
		"swing":
			big("%d cm" % int(high()), 74, 44)
			if maxi(best, int(top)) > 0:
				big(Words.two("Your best: %d cm" % maxi(best, int(top)), "Twój rekord: %d cm" % maxi(best, int(top))), 112, 24, UI.GOLD)
			var c := Vector2(size.x * 0.5, size.y - 118)                # when to push: the dot at the back, on the left
			draw_style_box(UI.style(Color(UI.INK, 0.7), 14, 0.0), Rect2(c - Vector2(190, 15), Vector2(380, 30)))
			draw_style_box(UI.style(Color(0.24, 0.66, 0.36), 12, 0.0), Rect2(c - Vector2(184, 11), Vector2(76, 22)))
			var far := maxf(0.05, sqrt(angle * angle + turn_ * turn_ / (W0 * W0)))
			draw_circle(c + Vector2(angle / far * 168.0, 0), 13, UI.GOLD if absf(where()) < 1.0 else Color(0.85, 0.86, 0.9))
			keys_line([[["Space"], Words.two("Push when the dot's on the green", "Odepchnij się, gdy kropka jest na zielonym")], [["F"], Words.two("Get off", "Zejdź")]])
		"slide":
			if phase == "top":
				keys_line([[["Space"], Words.two("Down you go!", "Zjeżdżaj!")]])
		"spin":
			big(Words.two("Times round: %d" % int(turns), "Okrążenia: %d" % int(turns)), 74, 40)
			keys_line([[["Space"], Words.two("Push off with your foot", "Odepchnij się nogą")], [["F"], Words.two("Get off", "Zejdź")]])
		"saw":
			big(Words.two("Up you went: %d" % ups, "W górę: %d" % ups), 74, 40)
			keys_line([[["Space"], Words.two("When you're down: push off", "Na dole: odepchnij się")], [["F"], Words.two("Get off", "Zejdź")]])
	_draw_say(get_process_delta_time())
