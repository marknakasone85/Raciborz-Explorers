extends Node3D
## Figa, Pan Walenty's little monkey (asked), in a red waistcoat and a small hat. dance(k): how lively she is, 0 to 1; she sits, sways, claps, hops and turns round; sad(): a moment of "hm?".

const Kit := preload("res://scripts/kit.gd")
const FUR := Color(0.46, 0.30, 0.18)
const FACE := Color(0.88, 0.70, 0.54)
var lively := 0.0
var _now := 0.0
var _body := Node3D.new()
var _head := Node3D.new()
var _arms: Array[Node3D] = []
var _legs: Array[Node3D] = []
var _tail := Node3D.new()
var _t := 0.0
var _hm := 0.0


func _ready() -> void:
	add_child(_body)
	_body.position.y = 0.20
	var k := Kit.new()
	k.ball(Vector3(0, 0.12, 0), Vector3(0.095, 0.135, 0.085), FUR, Kit.CLOTH, 20)
	k.ball(Vector3(0, 0.12, 0.004), Vector3(0.101, 0.105, 0.090), Color(0.76, 0.12, 0.13), Kit.CLOTH, 20)          # the waistcoat, open over a pale tummy
	k.ball(Vector3(0, 0.105, -0.045), Vector3(0.052, 0.095, 0.052), FACE, Kit.CLOTH, 16)
	for y: float in [0.09, 0.13]:
		for s: float in [-1.0, 1.0]:
			k.ball(Vector3(s * 0.062, y, -0.074), Vector3.ONE * 0.008, Color(0.95, 0.78, 0.28), Kit.METAL, 9)
	k.put(_body)
	_head.position = Vector3(0, 0.27, -0.005)
	_body.add_child(_head)
	k = Kit.new()
	k.ball(Vector3(0, 0.065, 0), Vector3(0.082, 0.080, 0.076), FUR, Kit.CLOTH, 22)
	for s: float in [-1.0, 1.0]:
		k.ball(Vector3(s * 0.088, 0.070, 0.005), Vector3(0.032, 0.036, 0.013), FUR, Kit.CLOTH, 14)
		k.ball(Vector3(s * 0.090, 0.070, -0.005), Vector3(0.021, 0.025, 0.010), FACE, Kit.SOFT, 12)
		k.ball(Vector3(s * 0.028, 0.080, -0.060), Vector3(0.033, 0.035, 0.022), FACE, Kit.SOFT, 14)
		k.ball(Vector3(s * 0.029, 0.080, -0.079), Vector3(0.013, 0.015, 0.009), Color(0.10, 0.06, 0.04), Kit.GLAZE, 12)
		k.ball(Vector3(s * 0.026, 0.086, -0.0875), Vector3(0.004, 0.004, 0.003), Color(1, 1, 1), Kit.GLOW, 7)
		k.ball(Vector3(s * 0.009, 0.047, -0.094), Vector3(0.004, 0.003, 0.003), Color(0.25, 0.14, 0.10), Kit.SOFT, 7)
	k.ball(Vector3(0, 0.040, -0.064), Vector3(0.042, 0.031, 0.033), FACE.lightened(0.08), Kit.SOFT, 16)
	k.tube([Vector3(-0.024, 0.033, -0.088), Vector3(-0.012, 0.026, -0.0945), Vector3(0.012, 0.026, -0.0945), Vector3(0.024, 0.033, -0.088)], 0.0025, Color(0.42, 0.18, 0.14), Kit.SOFT, 6)
	k.turn(Vector3(0, 0.132, 0.0), [[0.048, 0.0], [0.046, 0.045], [0.0001, 0.048]], Color(0.16, 0.30, 0.60), Kit.CLOTH, 20)          # a little round hat with a tassel
	k.turn(Vector3(0, 0.134, 0.0), [[0.0485, 0.0], [0.050, 0.006], [0.0485, 0.012]], Color(0.95, 0.78, 0.28), Kit.CLOTH, 20)
	k.tube([Vector3(0, 0.180, 0), Vector3(0.030, 0.186, 0), Vector3(0.052, 0.166, 0)], 0.003, Color(0.95, 0.78, 0.28), Kit.CLOTH, 6)
	k.ball(Vector3(0.053, 0.155, 0), Vector3(0.009, 0.014, 0.009), Color(0.95, 0.78, 0.28), Kit.CLOTH, 9)
	k.put(_head)
	for s: float in [1.0, -1.0]:
		var a := Node3D.new()
		a.position = Vector3(s * 0.085, 0.20, 0)
		_body.add_child(a)
		k = Kit.new()
		k.tube([Vector3.ZERO, Vector3(s * 0.020, -0.085, -0.010), Vector3(s * 0.012, -0.165, -0.030)], [0.026, 0.021, 0.018], FUR, Kit.CLOTH, 12)
		k.ball(Vector3(s * 0.012, -0.180, -0.034), Vector3(0.020, 0.023, 0.014), FACE, Kit.SOFT, 12)
		k.put(a)
		_arms.append(a)
		var l := Node3D.new()
		l.position = Vector3(s * 0.050, 0.02, 0)
		_body.add_child(l)
		k = Kit.new()
		k.tube([Vector3.ZERO, Vector3(s * 0.022, -0.085, -0.035), Vector3(s * 0.018, -0.170, -0.005)], [0.036, 0.027, 0.019], FUR, Kit.CLOTH, 12)
		k.ball(Vector3(s * 0.020, -0.182, -0.028), Vector3(0.022, 0.014, 0.042), FACE, Kit.SOFT, 12)
		k.put(l)
		_legs.append(l)
	_tail.position = Vector3(0, 0.03, 0.075)
	_body.add_child(_tail)
	k = Kit.new()
	var pts: Array = []
	for i in 14:
		var f := i / 13.0
		pts.append(Vector3(sin(f * 7.0) * 0.05 * f, 0.04 * f + 0.22 * f * f, 0.05 + 0.17 * sin(f * 2.4)))
	k.tube(pts, 0.013, FUR, Kit.CLOTH, 9)
	k.put(_tail)


func dance(k: float) -> void:
	lively = clampf(k, 0.0, 1.0)


func sad() -> void:
	_hm = 0.7


func _process(dt: float) -> void:
	_now = lerpf(_now, lively, minf(1.0, dt * 3.0))
	_hm = maxf(0.0, _hm - dt)
	_t += dt * (2.2 + 6.5 * _now)
	var b := sin(_t)
	var hop := absf(sin(_t)) * 0.13 * smoothstep(0.45, 1.0, _now)
	_body.position.y = 0.20 + hop + 0.006 * b
	_body.rotation = Vector3(0, 0, b * (0.04 + 0.16 * _now))
	_body.rotation.y = (_t * 0.5 if _now > 0.85 else 0.0) + 0.25 * sin(_t * 0.5) * _now
	_head.rotation = Vector3(0.10 * sin(_t * 2.0) * _now, 0.35 * sin(_t * 0.31), -b * 0.12 * _now + (0.38 if _hm > 0.0 else 0.0))
	for i in 2:
		var s := 1.0 if i == 0 else -1.0
		var up := lerpf(0.10, 2.5, smoothstep(0.25, 0.9, _now))
		_arms[i].rotation = Vector3(-0.35 * (1.0 - _now) + 0.9 * _now, 0, s * (up + 0.35 * sin(_t * 2.0 + i * PI * float(_now < 0.7)) * _now))
		_legs[i].rotation = Vector3(-0.5 * sin(_t + i * PI) * _now, 0, s * 0.06)
	_tail.rotation = Vector3(0, 0.4 * sin(_t * 0.7), 0.5 * b * (0.3 + _now))
