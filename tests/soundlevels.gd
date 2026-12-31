extends SceneTree
## How loud each recording is beside the sound made in code that it takes the place of (the loudest tenth of a second, dB; both are played equally loud): godot --headless --path . -s tests/soundlevels.gd [-- dog splash]
func _init() -> void:
	var S := load("res://scripts/audio/sounds_town.gd")
	load("res://scripts/audio/synth.gd").init_noise()
	var only := OS.get_cmdline_user_args()
	for k: String in S.LIST:
		if not only.is_empty() and not k in only:
			continue
		var l := "%-10s" % k
		if not k in S.OPTIONAL:
			l += " code %6.1f" % loud(S.make(k, 0))
		for v in 12:                                                    # (the file itself: Godot packs a recording smaller)
			var f := FileAccess.open("res://data/sounds/%s_%d.wav" % [k, v], FileAccess.READ)
			if f:
				var w := AudioStreamWAV.new()
				w.data = f.get_buffer(f.get_length()).slice(44)
				w.mix_rate = 32000
				l += " %6.1f" % loud(w)
		print(l)
	quit()
func loud(w: AudioStreamWAV) -> float:
	var d := w.data
	var n := d.size() / 2
	var win := maxi(1, w.mix_rate / 10)
	var best := 0.0
	var i := 0
	while i < n:
		var s := 0.0
		for j in range(i, mini(n, i + win)):
			var x := d.decode_s16(j * 2) / 32768.0
			s += x * x
		best = maxf(best, s / win)
		i += win / 2
	return 10.0 * log(best + 1e-12) / log(10.0)
