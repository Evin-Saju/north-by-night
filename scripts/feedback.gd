class_name Feedback
extends Node3D

const MIX_RATE := 22050

var _sounds := {}
var _ambient: AudioStreamPlayer


func _ready() -> void:
	_sounds["correct"] = _make_tone([880.0, 1318.5], 0.6, 6.0)
	_sounds["wrong"] = _make_tone([196.0, 207.7], 0.35, 9.0)
	_sounds["tick"] = _make_tone([1760.0], 0.08, 35.0)
	_sounds["hint"] = _make_tone([660.0, 990.0], 0.4, 5.0)
	_sounds["complete"] = _make_arpeggio([523.25, 659.25, 783.99, 1046.5], 0.11, 1.4)

	_ambient = AudioStreamPlayer.new()
	_ambient.stream = _make_ambient()
	_ambient.volume_db = -20.0
	add_child(_ambient)
	_ambient.play()


func play(sound_name: String, at: Vector3, volume_db := 0.0) -> void:
	if not _sounds.has(sound_name):
		return
	var player := AudioStreamPlayer3D.new()
	player.stream = _sounds[sound_name]
	player.volume_db = volume_db
	player.unit_size = 6.0
	add_child(player)
	player.global_position = at
	player.play()
	player.finished.connect(player.queue_free)


func burst(at: Vector3, color := Color(0.5, 0.9, 1.0)) -> void:
	var process := ParticleProcessMaterial.new()
	process.spread = 180.0
	process.initial_velocity_min = 0.3
	process.initial_velocity_max = 1.1
	process.gravity = Vector3.ZERO
	process.damping_min = 0.8
	process.damping_max = 1.4
	process.scale_min = 0.5
	process.scale_max = 1.2
	process.color = color

	var draw_material := StandardMaterial3D.new()
	draw_material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	draw_material.vertex_color_use_as_albedo = true
	draw_material.albedo_color = Color(1.6, 1.6, 1.6)

	var mesh := SphereMesh.new()
	mesh.radius = 0.02
	mesh.height = 0.04
	mesh.radial_segments = 6
	mesh.rings = 3
	mesh.material = draw_material

	var particles := GPUParticles3D.new()
	particles.amount = 36
	particles.lifetime = 1.0
	particles.one_shot = true
	particles.explosiveness = 0.95
	particles.process_material = process
	particles.draw_pass_1 = mesh
	add_child(particles)
	particles.global_position = at
	particles.emitting = true
	get_tree().create_timer(2.5).timeout.connect(particles.queue_free)


func _make_tone(freqs: Array, duration: float, decay: float) -> AudioStreamWAV:
	var count := int(duration * MIX_RATE)
	var data := PackedByteArray()
	data.resize(count * 2)
	for i in count:
		var t := float(i) / MIX_RATE
		var envelope := exp(-t * decay) * minf(1.0, t * 300.0)
		var sample := 0.0
		for f: float in freqs:
			sample += sin(TAU * f * t)
		sample = sample / freqs.size() * envelope * 0.6
		data.encode_s16(i * 2, int(clampf(sample, -1.0, 1.0) * 32767.0))
	return _to_wav(data)


func _make_arpeggio(freqs: Array, gap: float, ring: float) -> AudioStreamWAV:
	var count := int((freqs.size() * gap + ring) * MIX_RATE)
	var data := PackedByteArray()
	data.resize(count * 2)
	for i in count:
		var t := float(i) / MIX_RATE
		var sample := 0.0
		for n in freqs.size():
			var start := n * gap
			if t >= start:
				var local := t - start
				var f: float = freqs[n]
				sample += sin(TAU * f * local) * exp(-local * 4.0) * minf(1.0, local * 300.0)
		data.encode_s16(i * 2, int(clampf(sample * 0.3, -1.0, 1.0) * 32767.0))
	return _to_wav(data)


func _make_ambient() -> AudioStreamWAV:
	var seconds := 6.0
	var count := int(seconds * MIX_RATE)
	var data := PackedByteArray()
	data.resize(count * 2)
	for i in count:
		var t := float(i) / MIX_RATE
		var swell := 0.6 + 0.4 * sin(TAU * 0.5 * t)
		var sample := sin(TAU * 110.0 * t) * 0.5 + sin(TAU * 165.0 * t) * 0.3 + sin(TAU * 220.5 * t) * 0.2
		data.encode_s16(i * 2, int(clampf(sample * swell * 0.5, -1.0, 1.0) * 32767.0))
	var wav := _to_wav(data)
	wav.loop_mode = AudioStreamWAV.LOOP_FORWARD
	wav.loop_begin = 0
	wav.loop_end = count
	return wav


func _to_wav(data: PackedByteArray) -> AudioStreamWAV:
	var wav := AudioStreamWAV.new()
	wav.format = AudioStreamWAV.FORMAT_16_BITS
	wav.mix_rate = MIX_RATE
	wav.stereo = false
	wav.data = data
	return wav
