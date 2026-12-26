extends "res://scripts/pool_game.gd"
## The handcar at Rudy (rails.gd): pump, down and up, down and up: A and D in turn. Too hurried is no good: the lever has to go all the way. 200 metres; nothing to win, but your best time is kept (life.told["handcar"], tenths of a second).

const FAR := 200.0
const BEST_BEAT := 0.52
var v := 0.0
var s := 0.0
var clock := 0.0
var side := 0                                   # which way it was pushed last: -1, 1
var _last := -1.0
var _tilt := 0.0
var _t := 0.0
var _from := 0.0
var going := false


func home() -> Node3D:
	return town.rails


func begin() -> void:
	lido.busy = true
	_from = lido.home_s + 17.0
	leave = lido.at(_from) * Vector3(-2.4, 0, 0)
	leave.y = town.floor_at(leave.x, leave.z)
	cam.near = 0.06
	cam.fov = 70.0
	_cam()


func _exit_tree() -> void:
	var next_: Control = hud._page
	if next_ == self or not is_instance_valid(next_) or next_.get("side") == null:
		lido.park()
	super()


func push(which: int) -> void:
	if over or which == side:
		return
	var gap := _t - _last
	_last = _t
	side = which
	if not going:
		going = true
		gap = BEST_BEAT
	var good := clampf(1.0 - (absf(gap - BEST_BEAT) / 0.42 if gap < BEST_BEAT else (gap - BEST_BEAT) / 1.3), 0.35, 1.0)          # (hurrying is worse than taking your time)
	v += 1.10 * good * (1.0 - v / 8.5)
	Sfx.near("tick" if good > 0.6 else "thunk", -8.0)
	if gap < 0.24:
		say("All the way down!", "Do samego dołu!", 0.8)


func _process(dt: float) -> void:
	dt = minf(dt, 0.05)
	_t += dt
	if over:
		return
	if going:
		clock += dt
	v = maxf(0.0, v - dt * (0.16 + 0.05 * v))
	s += v * dt
	_tilt = lerpf(_tilt, side * 0.42, minf(1.0, dt * 9.0))
	lido.lever.rotation.x = _tilt
	lido.put_trolley(_from + s)
	for w: Node3D in lido._wheels:
		if w.get_parent() == lido.trolley:
			w.rotate_x(-v * dt / 0.20)
	_cam()
	queue_redraw()
	if s >= FAR:
		var life: Node = town.life
		var had := int(life.told.get("handcar", 0))
		var now := int(clock * 10.0)
		if had == 0 or now < had:
			life.told["handcar"] = now
			life.save()
		var t := "%d,%d" % [now / 10, now % 10]
		finish(["A new record: %s s!" % t.replace(",", "."), "Nowy rekord: %s s!" % t] if had == 0 or now < had else ["%s seconds" % t.replace(",", "."), "Czas: %s s" % t], ["Handcars like this took the men who looked after the track to their work, long before there were cars. At Rudy visitors can try one.", "Takimi drezynami ludzie naprawiający tory jeździli do pracy, zanim były samochody. W Rudach można się taką przejechać."], had == 0 or now < had, "", 0)


func _cam() -> void:
	var t: Transform3D = lido.trolley.global_transform
	cam.global_transform = t * Transform3D(Basis(Vector3.RIGHT, -0.16), Vector3(0, 1.95 + 0.05 * absf(_tilt), 1.35))


func _input(e: InputEvent) -> void:
	if over:
		return
	if pressed(e, [KEY_A, KEY_LEFT]):
		get_viewport().set_input_as_handled()
		push(-1)
	elif pressed(e, [KEY_D, KEY_RIGHT]):
		get_viewport().set_input_as_handled()
		push(1)


func _draw() -> void:
	if over:
		return
	big("%d m      %s s" % [maxi(0, int(FAR - s)), ("%.1f" % clock).replace(".", "," if Words.lang() == "pl" else ".")], 70, 40)
	var had := int(town.life.told.get("handcar", 0))
	if had > 0:
		big(Words.two("Your best: %d.%d s" % [had / 10, had % 10], "Twój rekord: %d,%d s" % [had / 10, had % 10]), 108, 24, UI.GOLD)
	big("%d km/h" % int(v * 3.6), size.y - 120, 34)
	_draw_say(get_process_delta_time())
	keys_line([[["A", "D"], Words.two("In turn, steadily: one, two, one, two", "Na zmianę i równo: raz, dwa, raz, dwa")], [["Esc"], Words.two("Leave", "Wyjdź")]])
