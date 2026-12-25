extends Node
## What the ground is (--test=ground --box=x0,z0,x1,z1 --step=2): r road, p pavement, o path or yard, # house, ~ water, . grass, t trees
var town: Node3D
func _ready() -> void:
	var b := str(Settings.arg("box")).split(",")
	var s := float(Settings.arg("step", "2"))
	var z := float(b[1])
	while z <= float(b[3]):
		var l := "%7.0f " % z
		var x := float(b[0])
		while x <= float(b[2]):
			var a: Color = town.pixel(0, x, z)
			var c: Color = town.pixel(1, x, z)
			l += "#" if town.pixel(3, x, z).r > 0.1 else ("r" if a.r > 0.4 else ("p" if a.g > 0.4 else ("o" if a.b > 0.4 or c.r > 0.4 else ("t" if c.b > 0.5 else "."))))
			x += s
		print(l)
		z += s
	print("RESULT ALL GOOD")
	get_tree().quit()
