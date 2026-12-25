extends Node3D
## An accordion (kit.gd) that hangs on somebody's chest: open 0 to 1 pulls its bellows out. Folk's "play" state puts his hands on it (folk.gd squeeze).

const Kit := preload("res://scripts/kit.gd")
var open := 0.4
var _l := Node3D.new()
var _r := Node3D.new()
var _folds: Array[MeshInstance3D] = []


func _ready() -> void:
	var red := Color(0.66, 0.08, 0.11)
	for q: Array in [[_r, 1.0], [_l, -1.0]]:
		add_child(q[0])
		var s: float = q[1]
		var k := Kit.new()
		k.box(Vector3(s * 0.045, -0.17, 0), Vector3(0.09, 0.34, 0.19), red, Kit.GLAZE, 0.02)
		k.box(Vector3(s * 0.045, -0.13, -0.093), Vector3(0.060, 0.26, 0.012), Color(0.86, 0.80, 0.64), Kit.METAL, 0.005)
		if s > 0.0:                                          # the keys under his right hand
			k.box(Vector3(0.100, -0.16, -0.045), Vector3(0.05, 0.32, 0.075), Color(0.12, 0.10, 0.10), Kit.GLAZE, 0.008)
			for i in 14:
				k.box(Vector3(0.108, -0.150 + i * 0.0215, -0.082), Vector3(0.040, 0.0195, 0.014), Color(0.96, 0.95, 0.91), Kit.GLAZE, 0.003)
				if i % 7 in [0, 1, 3, 4, 5]:
					k.box(Vector3(0.100, -0.137 + i * 0.0215, -0.091), Vector3(0.024, 0.010, 0.012), Color(0.08, 0.08, 0.08), Kit.GLAZE, 0.002)
		else:                                                # the buttons under his left
			for i in 24:
				k.ball(Vector3(-0.093, -0.10 + (i / 3) * 0.028, -0.05 + (i % 3) * 0.028), Vector3(0.005, 0.008, 0.008), Color(0.96, 0.95, 0.91), Kit.GLAZE, 8)
		k.put(q[0])
	for i in 9:
		var k := Kit.new()
		k.box(Vector3(0, -0.158, 0), Vector3(0.012, 0.316, 0.172), Color(0.10, 0.09, 0.09) if i % 2 == 0 else Color(0.74, 0.16, 0.16), Kit.CLOTH, 0.004)
		_folds.append(k.put(self))


func _process(_dt: float) -> void:
	var w := 0.055 + 0.17 * open
	_r.position.x = w
	_l.position.x = -w
	_r.rotation.z = -0.10 * open
	_l.rotation.z = 0.10 * open
	for i in _folds.size():
		var f := (i + 0.5) / _folds.size() * 2.0 - 1.0
		_folds[i].position = Vector3(w * f, 0.02 * open * (1.0 - f * f), 0)
		_folds[i].rotation.z = -0.10 * open * f
		_folds[i].scale.x = 1.0 + open * 1.3
