class_name InstructionPanel
extends Node3D

const TITLE_COLOR := Color(1.0, 0.85, 0.45)
const BODY_COLOR := Color(0.92, 0.95, 1.0)
const STATUS_COLOR := Color(0.5, 0.9, 1.0)

var xr_mode := false
var _target: Node3D

var _title_3d: Label3D
var _body_3d: Label3D
var _status_3d: Label3D
var _follow_target := Vector3.ZERO
var _placed := false

var _box_2d: PanelContainer
var _title_2d: Label
var _body_2d: Label
var _status_2d: Label


func setup(p_xr_mode: bool, target: Node3D) -> void:
	xr_mode = p_xr_mode
	_target = target
	if xr_mode:
		_build_3d()
	else:
		_build_2d()


func show_step(title: String, body: String, status := "") -> void:
	if xr_mode:
		_title_3d.text = title
		_body_3d.text = body
		_status_3d.text = status
		scale = Vector3.ONE * 0.9
		create_tween().tween_property(self, "scale", Vector3.ONE, 0.3) \
			.set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	else:
		_title_2d.text = title
		_body_2d.text = body
		_status_2d.text = status
		_status_2d.visible = status != ""
		_box_2d.reset_size()
		_box_2d.modulate.a = 0.0
		create_tween().tween_property(_box_2d, "modulate:a", 1.0, 0.35)


func set_status(status: String) -> void:
	if xr_mode:
		_status_3d.text = status
	else:
		_status_2d.text = status
		_status_2d.visible = status != ""
		_box_2d.reset_size()


func _process(delta: float) -> void:
	if not xr_mode or _target == null:
		return
	var head := _target.global_position
	var forward := -_target.global_basis.z
	forward.y = 0.0
	if forward.length() < 0.01:
		return
	forward = forward.normalized()
	var desired := head + forward * 1.3 + Vector3(0.0, 0.1, 0.0)

	var to_panel := global_position - head
	to_panel.y = 0.0
	if not _placed:
		global_position = desired
		_follow_target = desired
		_placed = true
	elif to_panel.length() < 0.01 or rad_to_deg(to_panel.normalized().angle_to(forward)) > 35.0:
		_follow_target = desired

	global_position = global_position.lerp(_follow_target, 1.0 - exp(-3.0 * delta))
	look_at(head, Vector3.UP, true)


func _build_3d() -> void:
	var background_material := StandardMaterial3D.new()
	background_material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	background_material.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	background_material.albedo_color = Color(0.02, 0.04, 0.09, 0.8)
	var quad := QuadMesh.new()
	quad.size = Vector2(1.05, 0.6)
	quad.material = background_material
	var background := MeshInstance3D.new()
	background.mesh = quad
	background.position.z = -0.005
	add_child(background)

	_title_3d = _make_label_3d(40, TITLE_COLOR)
	_title_3d.position = Vector3(0.0, 0.24, 0.0)
	_body_3d = _make_label_3d(26, BODY_COLOR)
	_body_3d.position = Vector3(0.0, 0.17, 0.0)
	_body_3d.vertical_alignment = VERTICAL_ALIGNMENT_TOP
	_status_3d = _make_label_3d(26, STATUS_COLOR)
	_status_3d.position = Vector3(0.0, -0.25, 0.0)


func _make_label_3d(size: int, color: Color) -> Label3D:
	var label := Label3D.new()
	label.font_size = size
	label.pixel_size = 0.0011
	label.modulate = color
	label.width = 880.0
	label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	label.outline_size = 4
	add_child(label)
	return label


func _build_2d() -> void:
	var layer := CanvasLayer.new()
	add_child(layer)

	var style := StyleBoxFlat.new()
	style.bg_color = Color(0.02, 0.04, 0.1, 0.8)
	style.border_color = Color(0.4, 0.6, 1.0, 0.35)
	style.set_border_width_all(1)
	style.set_corner_radius_all(12)
	style.set_content_margin_all(18)

	_box_2d = PanelContainer.new()
	_box_2d.add_theme_stylebox_override("panel", style)
	_box_2d.position = Vector2(24, 24)
	layer.add_child(_box_2d)

	var column := VBoxContainer.new()
	column.add_theme_constant_override("separation", 10)
	_box_2d.add_child(column)

	_title_2d = _make_label_2d(28, TITLE_COLOR)
	_body_2d = _make_label_2d(19, BODY_COLOR)
	_status_2d = _make_label_2d(19, STATUS_COLOR)
	for label: Label in [_title_2d, _body_2d, _status_2d]:
		column.add_child(label)

	var controls := Label.new()
	controls.text = "Right-drag / WASD: look    Left-click: select star    Scroll: zoom    Q / E: move time    Space: confirm    H: hint    N: skip step    R: restart"
	controls.add_theme_font_size_override("font_size", 15)
	controls.modulate = Color(1, 1, 1, 0.65)
	layer.add_child(controls)
	controls.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_LEFT, Control.PRESET_MODE_MINSIZE, 16)


func _make_label_2d(size: int, color: Color) -> Label:
	var label := Label.new()
	label.add_theme_font_size_override("font_size", size)
	label.add_theme_color_override("font_color", color)
	label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	label.custom_minimum_size = Vector2(540, 0)
	return label
