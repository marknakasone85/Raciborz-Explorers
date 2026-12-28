extends CharacterBody3D
## You, on foot, on a horse, on a wagon or in a car. W A S D, Shift to run, Space to jump, F to fly about and look.

const AtHand := preload("res://scripts/at_hand.gd")

var town: Node3D
var hands: Node3D                # at_hand.gd
var cam := Camera3D.new()
var flying := false
var frozen := false
var drive := Vector3.INF         # a test's own player walks with this instead of the keys
var lying := false
var _pitch := 0.0
var _bob := 0.0
var _shake := 0.0
## Riding and driving: "" on foot, "horse", "cart" (a wagon with its horse) or "car". look: which one, for the others to see
var ride := ""
var look := 0
var seat: Node3D                 # what you sit on, as you see it
var steer := 0.0                 # on the bicycle: how hard you're turning, -1 to 1 (and the mouse turns it too)
var _swung := 0.0
var speed := 0.0                 # forward, when riding or driving
var auto := Vector2.INF          # a test's steering (x) and throttle (y) instead of the keys
var _shape: CollisionShape3D
var _foot: Shape3D
const RIDES := {                  # top speed, with Shift, how quick to pick up, where your eyes are, the shape that bumps into things
	"horse": {"top": 7.0, "fast": 11.5, "pick": 4.0, "eye": Vector3(0, 2.14, 0.28), "box": Vector3(0.9, 1.9, 2.3), "mid": Vector3(0, 0.95, -0.05)},
	"cart": {"top": 5.5, "fast": 7.5, "pick": 2.2, "eye": Vector3(0, 2.25, 1.35), "box": Vector3(2.0, 1.8, 5.6), "mid": Vector3(0, 0.9, 1.3)},
	"bike": {"top": 5.6, "fast": 8.6, "pick": 3.2, "eye": Vector3(0, 1.56, 0.50), "box": Vector3.ZERO, "mid": Vector3.ZERO},
	"maluch": {"top": 7.5, "fast": 12.0, "pick": 3.0, "eye": Vector3(0, 2.5, 5.2), "box": Vector3(1.38, 1.10, 3.05), "mid": Vector3(0, 0.75, 0)},
	"car": {"top": 15.0, "fast": 24.0, "pick": 6.0, "eye": Vector3(-0.36, 1.2, 0.12), "box": Vector3(1.8, 1.25, 4.2), "mid": Vector3(0, 0.625, 0)},
}


func _ready() -> void:
	var cs := CollisionShape3D.new()
	var cap := CapsuleShape3D.new()
	cap.radius = 0.32
	cap.height = 1.75
	cs.shape = cap
	cs.position.y = 0.875
	add_child(cs)
	_shape = cs
	_foot = cap
	cam.position.y = 1.66
	cam.fov = Settings.fov
	cam.far = 3500.0
	cam.near = 0.06
	add_child(cam)
	cam.current = true
	hands = AtHand.new()
	hands.town = town
	hands.cam = cam
	cam.add_child(hands)
	floor_max_angle = deg_to_rad(66)          # (a river bank or a ditch, on hands and knees: everybody else walks up them too, and nobody's left at the bottom)
	floor_snap_length = 0.45
	if Settings.args.has("shots") or Settings.args.has("test"):
		set_process_unhandled_input(false)      # checks and pictures never touch the real mouse
	else:
		Input.mouse_mode = Input.MOUSE_MODE_CAPTURED


func _exit_tree() -> void:
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE


func place(p: Vector3, yaw: float) -> void:
	global_position = p
	_was = Vector3.INF
	velocity = Vector3.ZERO
	rotation.y = yaw
	_pitch = 0.0
	cam.rotation.x = 0.0


func look_from(p: Vector3, yaw: float, pitch: float) -> void:
	frozen = true
	global_position = p - Vector3.UP * cam.position.y
	rotation.y = yaw
	cam.rotation.x = pitch


func _unhandled_input(e: InputEvent) -> void:
	var eye: Node3D = town.snaps
	if eye and eye.up and (Input.mouse_mode == Input.MOUSE_MODE_CAPTURED or not e is InputEventMouseButton) and eye.handle(e):
		return
	var quick: float = Settings.mouse / (eye.zoom if eye and eye.up else 1.0)          # (through a long lens the smallest movement is a big one)
	if e is InputEventMouseMotion and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED and ride in ["cart", "car", "maluch"]:
		cam.rotation.y = clampf(cam.rotation.y - e.relative.x * Settings.mouse, -1.9, 1.9)          # look round; the wheel steers
		_pitch = clampf(_pitch - e.relative.y * Settings.mouse, -1.2, 1.0)
		cam.rotation.x = _pitch
	elif e is InputEventMouseMotion and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
		rotation.y -= e.relative.x * quick
		_swung += -e.relative.x * quick
		_pitch = clampf(_pitch - e.relative.y * quick, -1.5, 1.5)
		cam.rotation.x = _pitch
	elif e is InputEventMouseButton and e.pressed and Input.mouse_mode != Input.MOUSE_MODE_CAPTURED and not town.hud.paused():
		Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	elif e is InputEventMouseButton and e.pressed and e.button_index == MOUSE_BUTTON_RIGHT and eye:
		eye.toggle()
	elif e is InputEventKey and town.hud.paused():             # (a page or a game is up: whatever it doesn't want isn't meant for the town. F on a sheet used to talk to whoever stood behind it)
		return
	elif e is InputEventKey and e.pressed and not e.echo:
		match e.physical_keycode:
			KEY_ESCAPE:
				town.hud.open("menu")
			KEY_TAB, KEY_M:
				town.hud.open("map")
			KEY_N:
				town.hud.open("now")
			KEY_B:
				town.hud.open("bag")
			KEY_P:
				town.hud.open("album")
			KEY_C:
				if not flying:
					eye.toggle()
			KEY_G:
				town.together.wave()
			KEY_J:
				town.hud.open("history")
			KEY_K:
				town.hud.open("book")
			KEY_F, KEY_ENTER:
				if boxed > 1.0:
					get_out()
				elif ride == "car" or town.street_car() >= 0:
					town.car_door()
				elif ride == "maluch":
					town.maluch.get_out()
				elif ride == "horse" and town.ranch:
					town.ranch.dismount()
				else:
					town.life.use()
			KEY_E:
				if ride == "maluch":
					town.maluch.get_out()
				elif ride == "horse" and town.ranch:
					town.ranch.dismount()
				elif ride != "car":
					town.life.use(true)
			KEY_SPACE:
				if ride == "bike":
					town.bikes.bell()
				elif ride == "maluch":
					town.maluch.honk()
			KEY_V:                                      # (for looking at the town while it's being built: a child who found it by accident couldn't get down)
				flying = not flying and (OS.is_debug_build() or Settings.has_arg("fly"))
			KEY_H:
				town.hud.toggle_help()


# ------------------------------------------------------------------ walls: never through one, and always a way out
## (Asked, and the worst kind of bug: somebody was shut up inside a building. Houses are shells, so whoever gets past the wall can't get back.)
var _was := Vector3.INF           # where your middle was a moment ago
var _good := Vector3.INF          # the last place you stood out in the open (the free walk's way out)
var boxed := 0.0                  # for how long you've been shut in
var _look_t := 0.0


func _wall_between(a: Vector3, b: Vector3) -> bool:
	var r := get_world_3d().direct_space_state.intersect_ray(PhysicsRayQueryParameters3D.create(a, b, 1, [get_rid()]))
	return not r.is_empty() and r["collider"] is StaticBody3D and absf(r["normal"].y) < 0.7


## Whatever pushed you (a car, a wagon, a horse's own bulk in a narrow lane), if your middle has gone through a wall you're back where you were
func _keep_out() -> void:
	var mid := global_position + Vector3.UP * 0.9
	if _was != Vector3.INF and _was.distance_to(mid) < 6.0 and not _was.is_equal_approx(mid) and _wall_between(_was, mid):
		global_position = _was - Vector3.UP * 0.9
		velocity = Vector3.ZERO
		speed = 0.0
	_was = global_position + Vector3.UP * 0.9


## Is there room to stand here?
func fits(p: Vector3) -> bool:
	var c := CapsuleShape3D.new()
	c.radius = 0.32
	c.height = 1.3
	var q := PhysicsShapeQueryParameters3D.new()
	q.shape = c
	q.collision_mask = 1
	q.exclude = [get_rid()]
	q.transform = Transform3D(Basis(), p + Vector3.UP * 1.12)
	return get_world_3d().direct_space_state.intersect_shape(q, 1).is_empty()


## Out of the saddle or the driver's door: to the left, or wherever there's room and no wall in between. wide, long: how far you have to go
func step_down(wide: float, long: float) -> void:
	var from := global_position
	for v: Vector3 in [Vector3(-wide, 0, 0), Vector3(wide, 0, 0), Vector3(0, 0, long), Vector3(0, 0, -long), Vector3(-wide, 0, long), Vector3(wide, 0, long)]:
		var to := from + global_basis * v
		to.y = maxf(from.y, town.floor_at(to.x, to.z)) + 0.05
		if fits(to) and not _wall_between(from + Vector3.UP * 0.9, to + Vector3.UP * 0.9):
			place(to, rotation.y)
			return
	place(from + Vector3.UP * (1.5 if long > 2.0 else 0.1), rotation.y)          # (nowhere: on the roof of the car)


## Shut in: walls all the way round, and not anywhere people walk
func shut_in() -> bool:
	if town.rooms and town.rooms.inside(global_position) != "" or town.high and town.high.up(global_position):
		return false
	var s := get_world_3d().direct_space_state
	var eye := global_position + Vector3.UP * 1.1
	if s.intersect_ray(PhysicsRayQueryParameters3D.create(eye, eye + Vector3.UP * 60.0, 1, [get_rid()])).is_empty():
		return false                      # (the sky: a yard, not a room)
	for i in 16:
		var d := Vector3.FORWARD.rotated(Vector3.UP, TAU * i / 16.0)
		if s.intersect_ray(PhysicsRayQueryParameters3D.create(eye, eye + d * 40.0, 1, [get_rid()])).is_empty():
			return false
	return true


func _feel_walls(dt: float) -> void:
	_look_t -= dt
	if _look_t > 0.0:
		return
	_look_t = 0.5
	if ride != "" or flying or lying or frozen:
		boxed = 0.0
	elif shut_in():
		boxed += 0.5
	else:
		boxed = 0.0
		if is_on_floor():
			_good = global_position


## Out of there: the nearest place people walk that you can get everywhere from. F when you're shut in, or the button in the menu (Esc)
func get_out() -> void:
	if lying:
		return
	place(way_out(), rotation.y)
	boxed = 0.0


func way_out() -> Vector3:
	return (_good if _good != Vector3.INF and _good.distance_to(global_position) > 0.5 else town.start_place()) + Vector3.UP * 0.2


## A shake of the view (borrowed from Fog Apocalypse's player.shake)
func shake(k: float) -> void:
	_shake = minf(1.0, _shake + k)


func _process(dt: float) -> void:
	_shake = maxf(0.0, _shake - dt * 2.5)
	var t := Time.get_ticks_msec() * 0.001
	cam.h_offset = sin(t * 47.0) * 0.06 * _shake * _shake
	cam.v_offset = sin(t * 61.0 + 1.3) * 0.05 * _shake * _shake


func lie_down(on: bool) -> void:
	lying = on
	velocity = Vector3.ZERO
	var t := create_tween().set_parallel()
	t.tween_property(cam, "position:y", 0.35 if on else 1.66, 0.6)
	t.tween_property(cam, "rotation:z", 0.9 if on else 0.0, 0.6)


func pace() -> float:
	return Vector2(velocity.x, velocity.z).length() if ride == "" else absf(speed)


## Up onto a horse, a wagon's seat, or into a car. model: what you'll see of it
func mount_up(kind: String, which: int, model: Node3D) -> void:
	get_off()
	_was = Vector3.INF
	ride = kind
	look = which
	seat = model
	add_child(model)
	var r: Dictionary = RIDES[kind]
	if kind != "bike":                     # (on a bicycle you're no wider than on foot, and get through everywhere)
		var b := BoxShape3D.new()
		b.size = r["box"]
		_shape.shape = b
		_shape.position = r["mid"]
	cam.position = r["eye"]
	cam.rotation = Vector3.ZERO
	_pitch = 0.0
	speed = 0.0
	flying = false


func get_off() -> void:
	if ride == "":
		return
	ride = ""
	if is_instance_valid(seat):
		seat.queue_free()
	seat = null
	_shape.shape = _foot
	_shape.position = Vector3(0, 0.875, 0)
	cam.position = Vector3(0, 1.66, 0)
	cam.rotation = Vector3(_pitch, 0, 0)
	speed = 0.0


## The bicycle: it goes where you look; A and D, or the arrows, turn it. Up kerbs like on foot. A wall only stops you
func _cycle(dt: float, move: Vector3, fast: bool, still: bool) -> void:
	var r: Dictionary = RIDES["bike"]
	var own: bool = town.bikes.own_now
	var throttle := 0.0 if still else -move.z
	var turn := 0.0 if still else -move.x
	if auto != Vector2.INF:
		turn = auto.x
		throttle = auto.y
	var top: float = (r["fast"] if fast else r["top"]) * (1.2 if own else 1.0)
	var want := throttle * (top if throttle > 0.0 else 1.6)
	speed = move_toward(speed, want, (float(r["pick"]) if absf(want) > absf(speed) else (6.5 if throttle < 0.0 else 1.7)) * dt)          # (it rolls on when you stop pedalling)
	rotation.y += turn * 1.9 * dt * clampf(absf(speed) / 2.5, 0.35, 1.0)
	steer = lerpf(steer, clampf(turn + _swung / maxf(dt, 0.001) * 0.35, -1.0, 1.0), minf(1.0, dt * 8.0))
	_swung = 0.0
	var way := -global_basis.z
	velocity = Vector3(way.x * speed, velocity.y - 18.0 * dt, way.z * speed)
	if is_on_floor() and absf(speed) > 0.3:
		_step_up(way * signf(speed))
	move_and_slide()
	var ahead := way.dot(get_real_velocity())
	if absf(ahead) < absf(speed) - 1.0:
		speed = ahead
	var edge: float = town.half - 25.0
	global_position.x = clampf(global_position.x, -edge, edge)
	global_position.z = clampf(global_position.z, -edge, edge)
	if global_position.y < town.height(global_position.x, global_position.z) - 3.0:
		global_position.y = town.height(global_position.x, global_position.z) + 0.2
	_bob += absf(speed) * dt * 0.9
	_lag = _lag.lerp(Vector3.ZERO, minf(1.0, 11.0 * dt))
	cam.position = Vector3(r["eye"]) + Vector3(sin(_bob) * 0.010, absf(cos(_bob)) * 0.008, 0) * clampf(speed / 3.0, 0.0, 1.0) + global_basis.inverse() * _lag
	cam.rotation.z = lerpf(cam.rotation.z, steer * 0.05 * clampf(speed / 6.0, 0.0, 1.0), minf(1.0, dt * 6.0))


func _ride(dt: float, move: Vector3, fast: bool, still: bool) -> void:
	var r: Dictionary = RIDES[ride]
	var throttle := -move.z
	var steer := -move.x
	if auto != Vector2.INF:
		steer = auto.x
		throttle = auto.y
	if still:
		throttle = 0.0
	var top: float = r["fast"] if fast else r["top"]
	var want := throttle * (top if throttle > 0.0 else top * 0.35)
	var rate: float = r["pick"] if absf(want) > absf(speed) else r["pick"] * 2.2
	if ride == "maluch":                  # (it brakes by itself for people, and round corners)
		var limit: float = town.maluch.limit
		self.steer = lerpf(self.steer, steer, minf(1.0, dt * 6.0))
		if want > limit:
			want = limit
			rate = 14.0 if speed > limit else rate
	speed = move_toward(speed, want, rate * dt)
	if ride == "horse":                   # a horse goes where you look; A and D turn him; Space: he jumps
		rotation.y += steer * dt * clampf(absf(speed) / 2.0, 0.45, 1.0) * lerpf(2.1, 1.5, clampf(absf(speed) / 11.0, 0.0, 1.0))
		if is_on_floor() and not still and Input.is_physical_key_pressed(KEY_SPACE):
			velocity.y = 5.2
		var v := -global_basis.z * speed
		velocity = Vector3(v.x, velocity.y, v.z)
	else:                                 # wheels: turn more the faster you go, up to a point
		var turn := steer * clampf(absf(speed) / 4.0, 0.0, 1.0) * (1.5 if ride == "car" else (1.35 if ride == "maluch" else 0.9)) * signf(speed if absf(speed) > 0.1 else 1.0)
		rotation.y += turn * dt
		var v := -global_basis.z * speed
		velocity = Vector3(v.x, velocity.y, v.z)
	velocity.y -= 18.0 * dt
	move_and_slide()
	var ahead := (-global_basis.z).dot(get_real_velocity())          # a wall takes the speed off you
	if absf(ahead) < absf(speed) - 0.5:
		speed = ahead
	var edge: float = town.half - 25.0
	global_position.x = clampf(global_position.x, -edge, edge)
	global_position.z = clampf(global_position.z, -edge, edge)
	if global_position.y < town.height(global_position.x, global_position.z) - 3.0:
		global_position.y = town.height(global_position.x, global_position.z) + 0.2
	if is_instance_valid(seat) and seat.get("pace") != null:
		seat.pace = absf(speed)
	_bob += absf(speed) * dt * 1.2
	if ride == "horse":
		cam.position.y = 2.14 + absf(sin(_bob * 1.6)) * 0.06 * minf(1.0, absf(speed) / 5.0)


func steps() -> float:
	return _bob


const STEP := 0.42                    # as high as you step without thinking about it: kerbs, stairs, the edge of a bridge
var _lag := Vector3.ZERO               # the eyes follow a step a moment later, so it isn't a jolt
var _hit := KinematicCollision3D.new()


## Something low in the way: up onto it, if there's room to stand there. (Without this the smallest kerb, 12 cm, held you like a wall)
func _step_up(way: Vector3) -> void:
	var t := global_transform
	if not test_move(t, way * 0.06) or test_move(t, Vector3.UP * STEP):
		return
	var up := t.translated(Vector3.UP * STEP)
	for far: float in [0.36, 0.55]:       # (at a slant the first isn't over the edge yet)
		if test_move(up, way * far):
			return
		if test_move(up.translated(way * far), Vector3.DOWN * STEP, _hit) and _hit.get_normal().y > 0.7:
			var to := up.origin + way * far + _hit.get_travel()
			if to.y - t.origin.y > 0.03:
				_lag += t.origin - to
				global_position = to
			return


func _physics_process(dt: float) -> void:
	if frozen or lying:
		return
	var still: bool = town.hud.paused()
	var k := func(a: Key, b: Key) -> float: return 0.0 if still else float(Input.is_physical_key_pressed(b)) - float(Input.is_physical_key_pressed(a))
	var move := Vector3(clampf(k.call(KEY_A, KEY_D) + (k.call(KEY_LEFT, KEY_RIGHT) if ride != "" or flying else 0.0), -1.0, 1.0), 0, clampf(k.call(KEY_W, KEY_S) + k.call(KEY_UP, KEY_DOWN), -1.0, 1.0))          # (W A S D, or the arrows: on foot left and right turn you round, so that a child can play without the mouse)
	var fast: bool = Input.is_physical_key_pressed(KEY_SHIFT) and not still
	if ride == "bike":
		_cycle(dt, move, fast, still)
		_keep_out()
		return
	if ride != "":
		_ride(dt, move, fast, still)
		_keep_out()
		return
	if flying:
		var dir: Vector3 = cam.global_basis * move + Vector3.UP * k.call(KEY_C, KEY_SPACE)
		global_position += dir.limit_length() * dt * (90.0 if fast else 22.0)
		velocity = Vector3.ZERO
		_was = Vector3.INF
		return
	var lens: bool = town.snaps != null and town.snaps.up            # (with the camera at your eye you go slowly, and the arrows aim it)
	if lens:
		move.z = 0.0 if still else float(Input.is_physical_key_pressed(KEY_S)) - float(Input.is_physical_key_pressed(KEY_W))
		_pitch = clampf(_pitch - k.call(KEY_UP, KEY_DOWN) * 1.2 * dt / town.snaps.zoom, -1.5, 1.5)
		cam.rotation.x = _pitch
	rotation.y -= k.call(KEY_LEFT, KEY_RIGHT) * (2.1 if not lens else 1.4 / town.snaps.zoom) * dt
	var want: Vector3 = (global_basis * move).limit_length() * (1.6 if lens else (6.8 * (town.wardrobe.legs() if town.wardrobe else 1.0) if fast else 3.2))
	if drive != Vector3.INF:
		want = drive
	if town.lido and town.lido.swim(self, want, fast, dt):
		return
	var grip := 12.0 if is_on_floor() else 2.5
	velocity.x = lerpf(velocity.x, want.x, minf(1.0, grip * dt))
	velocity.z = lerpf(velocity.z, want.z, minf(1.0, grip * dt))
	velocity.y -= 18.0 * dt
	if is_on_floor() and not still and Input.is_physical_key_pressed(KEY_SPACE):
		velocity.y = 5.6
	elif is_on_floor() and want.length() > 0.3:
		_step_up(want.normalized())
	move_and_slide()
	_keep_out()
	_feel_walls(dt)
	var edge: float = town.half - 25.0
	global_position.x = clampf(global_position.x, -edge, edge)
	global_position.z = clampf(global_position.z, -edge, edge)
	if global_position.y < town.height(global_position.x, global_position.z) - 3.0:
		global_position.y = town.height(global_position.x, global_position.z) + 0.2
	var was := int(_bob / PI)
	_bob += pace() * dt * 1.9
	if int(_bob / PI) != was and is_on_floor():
		Sfx.at(town.underfoot(), global_position)
		if town.prints:
			town.prints.stepped()
	_lag = _lag.lerp(Vector3.ZERO, minf(1.0, 11.0 * dt))
	cam.position = Vector3(0, 1.66 + sin(_bob * 2.0) * 0.022 * minf(1.0, pace() / 3.0), 0) + global_basis.inverse() * _lag
