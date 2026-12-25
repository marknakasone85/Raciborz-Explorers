extends RefCounted
## What each mushroom looks like (data/mushrooms.gd), about 18 cm high: mesh(kind), standing on 0,0,0.

const Kit := preload("res://scripts/kit.gd")
static var _kept := {}


static func mesh(kind: String) -> ArrayMesh:
	if _kept.has(kind):
		return _kept[kind]
	var k := Kit.new()
	match kind:
		"cep", "bay", "bitter":
			var cap: Color = {"cep": Color(0.52, 0.31, 0.15), "bay": Color(0.40, 0.20, 0.09), "bitter": Color(0.64, 0.45, 0.24)}[kind]
			var stem: Color = {"cep": Color(0.92, 0.86, 0.72), "bay": Color(0.74, 0.54, 0.32), "bitter": Color(0.82, 0.68, 0.42)}[kind]
			var pore: Color = {"cep": Color(0.94, 0.90, 0.70), "bay": Color(0.84, 0.82, 0.46), "bitter": Color(0.92, 0.72, 0.68)}[kind]
			var fat := 1.0 if kind != "bay" else 0.62
			k.turn(Vector3.ZERO, [[0.030 * fat, 0.0], [0.046 * fat, 0.018], [0.044 * fat, 0.045], [0.034 * fat, 0.085], [0.030 * fat, 0.110]], stem, Kit.BAKED, 20)
			if kind != "bay":                                    # the net on the stem: pale, or dark
				var net := Color(1.0, 0.98, 0.92) if kind == "cep" else Color(0.36, 0.22, 0.12)
				for i in 9:
					for way: float in [1.0, -1.0]:
						var pts: Array = []
						for j in 6:
							var y := lerpf(0.030, 0.104, j / 5.0)
							var a := TAU * i / 9.0 + way * j * 0.20
							var r := lerpf(0.0462, 0.0318, clampf((y - 0.03) / 0.07, 0.0, 1.0))
							pts.append(Vector3(cos(a) * r, y, sin(a) * r))
						k.tube(pts, 0.0011, net, Kit.BAKED, 4)
			k.turn(Vector3(0, 0.104, 0), [[0.0001, 0.004], [0.060, 0.000], [0.080, 0.008]], pore, Kit.BAKED, 26)
			k.turn(Vector3(0, 0.104, 0), [[0.080, 0.006], [0.089, 0.014], [0.086, 0.030], [0.066, 0.052], [0.034, 0.064], [0.0001, 0.067]], cap, Kit.SOFT, 28, Vector2.ONE, 0.012)
			if kind == "bay":                                    # where somebody's pressed it
				k.ball(Vector3(0.045, 0.1035, 0.030), Vector3(0.014, 0.002, 0.010), Color(0.20, 0.36, 0.52), Kit.SOFT, 10)
		"chanterelle", "false":
			var c := Color(0.97, 0.74, 0.16) if kind == "chanterelle" else Color(0.92, 0.46, 0.10)
			for q: Array in [[Vector3.ZERO, 1.0], [Vector3(0.062, 0, 0.030), 0.66], [Vector3(-0.045, 0, 0.052), 0.55]]:
				var o: Vector3 = q[0]
				var s: float = q[1]
				k.turn(o, [[0.014 * s, 0.0], [0.016 * s, 0.030 * s], [0.026 * s, 0.065 * s], [0.052 * s, 0.098 * s], [0.068 * s, 0.108 * s], [0.070 * s, 0.113 * s], [0.052 * s, 0.112 * s], [0.024 * s, 0.098 * s], [0.0001, 0.092 * s]], c if kind == "chanterelle" else c.lightened(0.05), Kit.SOFT, 24, Vector2.ONE, 0.05)
				var many := 12 if kind == "chanterelle" else 30
				for i in many:
					var a := TAU * i / many
					var d := Vector3(cos(a), 0, sin(a))
					k.tube([o + d * 0.0165 * s + Vector3(0, (0.026 if kind == "chanterelle" else 0.060) * s, 0), o + d * 0.027 * s + Vector3(0, 0.064 * s, 0), o + d * 0.053 * s + Vector3(0, 0.0965 * s, 0), o + d * 0.066 * s + Vector3(0, 0.106 * s, 0)], 0.0030 * s if kind == "chanterelle" else 0.0014 * s, c.darkened(0.10), Kit.SOFT, 5)
		"butter":
			k.turn(Vector3.ZERO, [[0.018, 0.0], [0.022, 0.015], [0.019, 0.090]], Color(0.94, 0.88, 0.60), Kit.BAKED, 18)
			k.turn(Vector3(0, 0.066, 0), [[0.020, 0.008], [0.031, 0.0], [0.030, -0.004], [0.020, 0.0]], Color(0.62, 0.48, 0.42), Kit.SOFT, 20, Vector2.ONE, 0.08)
			k.turn(Vector3(0, 0.086, 0), [[0.0001, 0.003], [0.050, 0.000], [0.064, 0.006]], Color(0.96, 0.84, 0.36), Kit.BAKED, 24)
			k.turn(Vector3(0, 0.086, 0), [[0.064, 0.004], [0.071, 0.011], [0.066, 0.028], [0.042, 0.043], [0.0001, 0.049]], Color(0.50, 0.27, 0.10), Kit.GLAZE, 26)
		"fly", "death":
			var white := Color(0.96, 0.95, 0.90)
			var tall := 0.135
			if kind == "fly":
				k.turn(Vector3.ZERO, [[0.020, 0.0], [0.029, 0.010], [0.027, 0.026], [0.018, 0.045], [0.015, tall]], white, Kit.BAKED, 18)
			else:                                                # the bag round its foot, torn at the top
				k.turn(Vector3.ZERO, [[0.018, 0.0], [0.034, 0.008], [0.036, 0.030], [0.031, 0.046], [0.027, 0.044], [0.018, 0.020]], white, Kit.SOFT, 20, Vector2.ONE, 0.07)
				k.turn(Vector3(0, 0.015, 0), [[0.017, 0.0], [0.013, tall - 0.015]], Color(0.90, 0.92, 0.80), Kit.BAKED, 16)
			k.turn(Vector3(0, tall * 0.74, 0), [[0.015, 0.012], [0.034, 0.000], [0.036, -0.012], [0.032, -0.010], [0.016, 0.004]], white, Kit.SOFT, 20, Vector2.ONE, 0.06)
			k.turn(Vector3(0, tall, 0), [[0.0001, 0.004], [0.052, -0.004], [0.074, 0.000]], white, Kit.SOFT, 28)
			for i in 40:                                         # gills
				var a := TAU * i / 40.0
				k.tube([Vector3(cos(a) * 0.016, tall - 0.001, sin(a) * 0.016), Vector3(cos(a) * 0.070, tall - 0.004, sin(a) * 0.070)], 0.0014, Color(0.99, 0.98, 0.94), Kit.SOFT, 4)
			k.turn(Vector3(0, tall, 0), [[0.074, -0.002], [0.080, 0.005], [0.073, 0.022], [0.048, 0.039], [0.0001, 0.046]], Color(0.86, 0.10, 0.07) if kind == "fly" else Color(0.62, 0.68, 0.36), Kit.GLAZE if kind == "fly" else Kit.SOFT, 30)
			if kind == "fly":
				for i in 24:
					var f := (i + 0.5) / 24.0
					var a := i * 2.39996
					var r := 0.074 * sqrt(f)
					k.ball(Vector3(cos(a) * r, tall + 0.0465 - pow(r / 0.079, 2.4) * 0.036, sin(a) * r), Vector3(0.0062, 0.0036, 0.0062) * (0.7 + 0.5 * float(i % 3) * 0.5), white, Kit.BAKED, 8)
	_kept[kind] = k.mesh()
	return _kept[kind]
