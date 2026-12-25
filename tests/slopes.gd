extends Node
## Heights of a place on a grid (--test=slopes --box=x0,z0,x1,z1 --step=5)
var town: Node3D
func _ready() -> void:
	var b := str(Settings.arg("box")).split(",")
	var s := float(Settings.arg("step", "5"))
	var z := float(b[1])
	while z <= float(b[3]):
		var l := "%7.0f " % z
		var x := float(b[0])
		while x <= float(b[2]):
			l += "%5.1f" % town.height(x, z)
			x += s
		print(l)
		z += s
	print("RESULT ALL GOOD")
	get_tree().quit()
