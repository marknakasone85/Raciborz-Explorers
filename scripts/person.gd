extends Node3D
## A friend on the Wi-Fi, as you see them: somebody of today who walks where they walk, with their name over their head.

var town: Node3D
var folk: Node3D
var riding := 0                   # as together.riding_code()
var _car: Node3D
var goal := Vector3.ZERO
var yaw := 0.0
var pitch := 0.0
var pace := 0.0
var _label := Label3D.new()


func setup(nm: String, i: int) -> void:
	folk = load("res://scripts/folk.gd").new()
	folk.setup("today" if i % 2 == 0 else "today_w", 3 + i * 7)
	folk.hold("")
	add_child(folk)
	_label.text = nm
	_label.position.y = 2.15
	_label.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	_label.font_size = 40
	_label.pixel_size = 0.005
	_label.outline_size = 10
	_label.no_depth_test = true
	add_child(_label)


var _wears := ""
## In what they're wearing (costume.gd)
func dress(look: int, outfit: String) -> void:
	var key := "%d%s" % [look, outfit]
	if key == _wears:
		return
	_wears = key
	folk.queue_free()
	folk = load("res://scripts/costume.gd").figure(look, outfit)
	add_child(folk)
	folk.visible = riding < 3000


var _wave_t := 0.0
func wave() -> void:
	_wave_t = 2.2


## On foot, on a bicycle, on a horse, in the Maluch
func ride(code: int) -> void:
	if code == riding:
		return
	riding = code
	if _car:
		_car.queue_free()
		_car = null
	folk.visible = code < 3000
	_label.position.y = 2.15
	folk.position.y = 0.0
	match code:
		500, 501:
			var B := preload("res://scripts/bikes.gd")
			_car = B.model(B.BLUE if code == 501 else B.RED)
			folk.position = Vector3(0, 0.12, 0.10)
		4000:
			_car = preload("res://scripts/maluch.gd").model()
	if _car:
		add_child(_car)


func _process(dt: float) -> void:
	if position.distance_to(goal) > 8.0:
		position = goal
	position = position.lerp(goal, minf(1.0, dt * 12.0))
	rotation.y = lerp_angle(rotation.y, yaw, minf(1.0, dt * 14.0))
	folk.pace = pace if riding == 0 else (minf(pace, 1.6) if riding in [500, 501] else 0.0)
	_wave_t = maxf(0.0, _wave_t - dt)
	folk.state = "cheer" if _wave_t > 0.0 else ""
	folk.aim = clampf(pitch, -0.7, 0.7)
