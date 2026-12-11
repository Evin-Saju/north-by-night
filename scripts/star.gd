class_name Star
extends Area3D

const STAR_SHADER := preload("res://shaders/star.gdshader")

const COLOR_CORRECT := Color(0.45, 0.95, 1.0)
const COLOR_WRONG := Color(1.0, 0.3, 0.25)
const COLOR_HINT := Color(1.0, 0.85, 0.3)
const COLOR_HOVER := Color(1.0, 1.0, 1.0)

var star_name := ""
var magnitude := 2.0

var _mesh: MeshInstance3D
var _material: ShaderMaterial
var _label: Label3D
var _collision: CollisionShape3D
var _flash_tween: Tween
var _hovered := false


func setup(p_name: String, p_magnitude: float, p_color: Color) -> void:
	star_name = p_name
	magnitude = p_magnitude
	name = p_name

	var size := clampf(0.1 - 0.02 * p_magnitude, 0.035, 0.13)
	var brightness := clampf(3.2 - 0.45 * p_magnitude, 1.4, 4.0)

	_material = ShaderMaterial.new()
	_material.shader = STAR_SHADER
	_material.set_shader_parameter("star_color", p_color)
	_material.set_shader_parameter("brightness", brightness)
	_material.set_shader_parameter("phase", randf() * TAU)

	var sphere := SphereMesh.new()
	sphere.radius = size
	sphere.height = size * 2.0
	sphere.radial_segments = 12
	sphere.rings = 6

	_mesh = MeshInstance3D.new()
	_mesh.mesh = sphere
	_mesh.material_override = _material
	_mesh.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(_mesh)

	var shape := SphereShape3D.new()
	shape.radius = maxf(size * 3.0, 0.25)
	_collision = CollisionShape3D.new()
	_collision.shape = shape
	add_child(_collision)

	_label = Label3D.new()
	_label.text = p_name
	_label.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	_label.font_size = 36
	_label.pixel_size = 0.006
	_label.offset = Vector2(0, 34)
	_label.modulate = Color(0.75, 0.85, 1.0, 0.85)
	_label.outline_size = 8
	_label.outline_modulate = Color(0.0, 0.0, 0.05, 0.8)
	add_child(_label)


func pulse_correct() -> void:
	_flash(COLOR_CORRECT, 1, 0.8)
	_mesh.scale = Vector3.ONE * 2.2
	var pop := create_tween()
	pop.tween_property(_mesh, "scale", Vector3.ONE * _hover_scale(), 0.6) \
		.set_trans(Tween.TRANS_ELASTIC).set_ease(Tween.EASE_OUT)


func flash_wrong() -> void:
	_flash(COLOR_WRONG, 1, 0.5)


func flash_hint() -> void:
	_flash(COLOR_HINT, 3, 0.45)


func pulse_demo() -> void:
	_flash(COLOR_HINT, 1, 0.6)


func set_hover(on: bool) -> void:
	_hovered = on
	_mesh.scale = Vector3.ONE * _hover_scale()
	if _flash_tween == null or not _flash_tween.is_running():
		_material.set_shader_parameter("highlight_color", COLOR_HOVER)
		_set_highlight(0.25 if on else 0.0)


func set_label_visible(on: bool) -> void:
	_label.visible = on


func set_above_horizon(on: bool) -> void:
	if visible == on:
		return
	visible = on
	_collision.set_deferred("disabled", not on)


func _flash(color: Color, times: int, duration: float) -> void:
	if _flash_tween:
		_flash_tween.kill()
	_material.set_shader_parameter("highlight_color", color)
	_flash_tween = create_tween()
	for i in times:
		_flash_tween.tween_method(_set_highlight, 1.0, 0.0, duration)
	_flash_tween.tween_callback(_restore_hover)


func _restore_hover() -> void:
	set_hover(_hovered)


func _set_highlight(value: float) -> void:
	_material.set_shader_parameter("highlight", value)


func _hover_scale() -> float:
	return 1.5 if _hovered else 1.0
