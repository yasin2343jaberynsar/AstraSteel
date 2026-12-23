extends Node

var clips := {}

func _ready():
	if DisplayServer.get_name()=="headless":
		return
	for kind in ["wind","report","click","step","impact","boom"]:
		var sound := AudioStreamWAV.new()
		sound.mix_rate = 22050
		sound.format = AudioStreamWAV.FORMAT_16_BITS
		var samples := int(22050*float({"wind":4,"report":.65,"click":.13,"step":.28,"impact":.23,"boom":2}[kind]))
		var bytes := PackedByteArray()
		bytes.resize(samples*2)
		var low := 0.
		var rumble := 0.
		for index in samples:
			var time := index/22050.
			var noise := randf_range(-1,1)
			low = lerpf(low,noise,.16)
			rumble = lerpf(rumble,low,.026)
			var value := 0.
			match kind:
				"wind": value = rumble*(.44+.14*sin(time*PI))
				"report": value = noise*exp(-time*75)+low*2.4*exp(-time*9)+sin(470*time)*exp(-time*19)*.55
				"boom": value = rumble*6*exp(-time*2.6)
				"click": value = (noise*.35+sin(6200*time)*.22)*exp(-fmod(time,.072)*87)
				"step": value = (low*.55+rumble)*exp(-time*15)
				"impact": value = (noise*.52+sin(time*2350)*.24)*exp(-time*26)
			bytes.encode_s16(index*2,int(clampf(value,-1,1)*32000))
		sound.data = bytes
		clips[kind] = sound
		if kind=="wind":
			sound.loop_mode = AudioStreamWAV.LOOP_FORWARD
			sound.loop_end = samples
			var bed := AudioStreamPlayer.new()
			add_child(bed)
			bed.stream = sound
			bed.play()

func play(kind: String, point: Vector3):
	if not clips.has(kind):
		return
	var source := AudioStreamPlayer3D.new()
	add_child(source)
	source.global_position = point
	source.stream = clips[kind]
	source.unit_size = 6
	source.pitch_scale = randf_range(.91,1.07)
	source.finished.connect(source.queue_free)
	source.play()

func clear_sources():
	for source in get_children():
		if source is AudioStreamPlayer3D:
			source.stop()
			source.queue_free()

func _exit_tree():
	for source in get_children():
		source.stop()
