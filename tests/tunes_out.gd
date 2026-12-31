extends SceneTree
## The game's own music as files, for the videos: godot --headless --path . -s tests/tunes_out.gd -- <folder>. "town" as it is, and a quick happy waltz of it for a trailer (120 beats a minute, bars of 1.5 s)
func _init() -> void:
	var M := load("res://scripts/audio/music.gd")
	var S := load("res://scripts/audio/synth.gd")
	S.init_noise()
	var out: String = OS.get_cmdline_user_args()[0]
	var w: AudioStreamWAV = M.compose("town", false)
	w.save_to_wav("%s/town.wav" % out)
	for v: Array in [["waltz", "flute", "fiddle", "lute"], ["waltz2", "fiddle", "strings", "piano"]]:
		var th: Dictionary = {"root": 55, "scale": M.MAJOR, "bpm": 120, "meter": 3, "lead": v[1], "second": v[2], "under": "waltz", "on": v[3], "pad": "strings", "drum": "frame", "kit": "snare", "fast": 126}
		var g := RandomNumberGenerator.new()
		g.seed = 44
		var form := [[[0, 5, 3, 4], 0, 0, 0.0], [M.UNDER_A, 1, 0, 0.5], [M.UNDER_B, 2, 1, 0.8], [M.UNDER_A, 3, 0, 1.0], [M.UNDER_B, 3, 1, 1.0], [[5, 3, 4, 0], 1, 0, 1.0]]
		var bars := 0
		for f: Array in form:
			bars += (f[0] as Array).size()
		var b: PackedFloat32Array = S.make(bars * 1.5 + 5.0, M.R)
		var t := 0.0
		for f: Array in form:
			var under: Array = f[0]
			for i in under.size():
				b = M._bar(b, th, under[i], t + i * 1.5, 0.5, "waltz", th["on"], 0.9, g)
				for k: int in [0, 2, 4] if f[3] > 0.0 else []:
					b = M.play(b, "strings", t + i * 1.5, 1.47, M.note(th, under[i] - (7 if under[i] > 3 else 0) + k, under[i] == 4) + (12 if k > 0 else 0), 0.30 * f[3], g)
				b = M._drums(b, "frame", 3, t + i * 1.5, 0.5, 0.6, f[1] == 3, i, g)
			var tune: Array = M.TUNE_B if f[2] == 1 else M.TUNE_A
			if f[1] in [1, 3]:
				b = M._tune(b, th, tune, under, t, 0.5, th["lead"], 1.0, 12, g)
			if f[1] == 2:
				b = M._tune(b, th, tune, under, t, 0.5, th["second"], 1.0, 12, g)
			if f[1] == 3:
				b = M._tune(b, th, tune, under, t, 0.5, th["second"], 0.6, 12, g, -2)
			t += under.size() * 1.5
		b = M._level(b, 0.10)
		var o := PackedByteArray()
		o.resize(b.size() * 2)
		for i in b.size():
			o.encode_s16(i * 2, int(clampf(b[i], -1.0, 1.0) * 32000.0))
		w = AudioStreamWAV.new()
		w.format = AudioStreamWAV.FORMAT_16_BITS
		w.mix_rate = M.R
		w.data = o
		w.save_to_wav("%s/%s.wav" % [out, v[0]])
		print(v[0], " %.1f s" % w.get_length())
	quit()
