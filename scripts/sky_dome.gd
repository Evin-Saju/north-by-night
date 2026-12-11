class_name SkyDome
extends Node3D

const STAR_SCENE := preload("res://scenes/star.tscn")
const LINE_SHADER := preload("res://shaders/line.gdshader")
const BACKGROUND_SHADER := preload("res://shaders/background_stars.gdshader")

const LINE_COLOR := Color(0.45, 0.75, 1.0)
const CONTEXT_COLOR := Color(0.35, 0.45, 0.7)
const LEARNED_COLOR := Color(0.55, 0.65, 0.95)

@export var radius := 6.0
@export var latitude := 53.35

var lst_hours := 5.0: set = set_lst

var stars := {}

var _tilt: Node3D
var _spin: Node3D
var _lines_root: Node3D


func _ready() -> void:
	_tilt = Node3D.new()
	_tilt.name = "Tilt"
	add_child(_tilt)
	_tilt.rotation.x = deg_to_rad(latitude - 90.0)

	_spin = Node3D.new()
	_spin.name = "Spin"
	_tilt.add_child(_spin)

	_lines_root = Node3D.new()
	_lines_root.name = "Lines"
	_spin.add_child(_lines_root)

	_build_background()
	_build_named_stars()
	set_lst(lst_hours)


func set_lst(value: float) -> void:
	lst_hours = fposmod(value, 24.0)
	if _spin == null:
		return
	_spin.rotation.y = -lst_hours * TAU / 24.0
	_update_horizon()


func get_star(star_name: String) -> Star:
	return stars.get(star_name) as Star


func equatorial_to_local(ra_hours: float, dec_degrees: float) -> Vector3:
	var phi := -ra_hours * TAU / 24.0
	var dec := deg_to_rad(dec_degrees)
	return Vector3(-cos(dec) * sin(phi), sin(dec), cos(dec) * cos(phi)) * radius


func set_labels_visible(on: bool) -> void:
	for star: Star in stars.values():
		star.set_label_visible(on)


func draw_line(from_name: String, to_name: String, color := LINE_COLOR,
		animate := true, group := "trace") -> MeshInstance3D:
	var a := get_star(from_name)
	var b := get_star(to_name)
	if a == null or b == null:
		return null
	return draw_segment(a.position, b.position, color, animate, group)


func draw_constellation(key: String, color := LEARNED_COLOR, animate := false, group := "learned") -> void:
	for pair: Array in StarData.CONSTELLATIONS[key]:
		var a := get_star(pair[0])
		var b := get_star(pair[1])
		if a and b and a.visible and b.visible:
			draw_segment(a.position, b.position, color, animate, group)


func draw_segment(from: Vector3, to: Vector3, color := LINE_COLOR,
		animate := true, group := "trace") -> MeshInstance3D:
	var dir := to - from
	var length := dir.length()
	if length < 0.001:
		return null

	var cylinder := CylinderMesh.new()
	cylinder.top_radius = 0.012
	cylinder.bottom_radius = 0.012
	cylinder.height = 1.0
	cylinder.radial_segments = 6
	cylinder.rings = 1

	var material := ShaderMaterial.new()
	material.shader = LINE_SHADER
	material.set_shader_parameter("line_color", color)

	var line := MeshInstance3D.new()
	line.mesh = cylinder
	line.material_override = material
	line.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	line.set_meta("group", group)
	_lines_root.add_child(line)

	var y_axis := dir / length
	var x_axis := y_axis.cross(Vector3.UP)
	if x_axis.length() < 0.01:
		x_axis = y_axis.cross(Vector3.RIGHT)
	x_axis = x_axis.normalized()
	var z_axis := x_axis.cross(y_axis).normalized()

	var set_progress := func(t: float) -> void:
		var stretch := maxf(t, 0.001)
		line.transform = Transform3D(Basis(x_axis, y_axis * length * stretch, z_axis), from + dir * 0.5 * t)

	if animate:
		set_progress.call(0.0)
		line.create_tween().tween_method(set_progress, 0.0, 1.0, 0.35) \
			.set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	else:
		set_progress.call(1.0)
	return line


func clear_lines(group := "") -> void:
	for line: Node in _lines_root.get_children():
		if not line.has_meta("group"):
			continue
		if group != "" and line.get_meta("group") != group:
			continue
		line.remove_meta("group")
		var mesh_instance := line as MeshInstance3D
		var material := mesh_instance.material_override as ShaderMaterial
		var fade := line.create_tween()
		fade.tween_method(func(v: float) -> void: material.set_shader_parameter("alpha", v), 1.0, 0.0, 0.5)
		fade.tween_callback(line.queue_free)


func retag_lines(from_group: String, to_group: String) -> void:
	for line: Node in _lines_root.get_children():
		if line.has_meta("group") and line.get_meta("group") == from_group:
			line.set_meta("group", to_group)


func _build_named_stars() -> void:
	for star_name: String in StarData.STARS:
		var data: Dictionary = StarData.STARS[star_name]
		var star := STAR_SCENE.instantiate() as Star
		star.setup(star_name, data["mag"], StarData.get_color(star_name))
		_spin.add_child(star)
		star.position = equatorial_to_local(data["ra"], data["dec"])
		stars[star_name] = star


func _build_background() -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 1337
	var vertices := PackedVector3Array()
	var colors := PackedColorArray()
	for i in 900:
		var z := rng.randf_range(-1.0, 1.0)
		var angle := rng.randf_range(0.0, TAU)
		var r := sqrt(1.0 - z * z)
		vertices.append(Vector3(r * cos(angle), z, r * sin(angle)) * (radius + 0.5))
		var bright := pow(rng.randf(), 3.0)
		colors.append(Color(rng.randf(), rng.randf(), bright, bright))

	var arrays := []
	arrays.resize(Mesh.ARRAY_MAX)
	arrays[Mesh.ARRAY_VERTEX] = vertices
	arrays[Mesh.ARRAY_COLOR] = colors
	var mesh := ArrayMesh.new()
	mesh.add_surface_from_arrays(Mesh.PRIMITIVE_POINTS, arrays)

	var material := ShaderMaterial.new()
	material.shader = BACKGROUND_SHADER
	material.set_shader_parameter("horizon_y", global_position.y)
	mesh.surface_set_material(0, material)

	var points := MeshInstance3D.new()
	points.name = "BackgroundStars"
	points.mesh = mesh
	points.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_spin.add_child(points)


func _update_horizon() -> void:
	var horizon := global_position.y
	for star: Star in stars.values():
		star.set_above_horizon(star.global_position.y > horizon + 0.05)
