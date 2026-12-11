class_name DesktopPlayer
extends Camera3D

@export var mouse_sensitivity := 0.2
@export var key_turn_speed := 70.0

var enabled := true
var _yaw := 0.0
var _pitch := 25.0
var _dragging := false


func _ready() -> void:
	fov = 70.0
	_apply()


func _unhandled_input(event: InputEvent) -> void:
	if not enabled:
		return
	var button := event as InputEventMouseButton
	if button:
		if button.button_index == MOUSE_BUTTON_RIGHT:
			_dragging = button.pressed
		elif button.pressed and button.button_index == MOUSE_BUTTON_WHEEL_UP:
			fov = clampf(fov - 3.0, 30.0, 85.0)
		elif button.pressed and button.button_index == MOUSE_BUTTON_WHEEL_DOWN:
			fov = clampf(fov + 3.0, 30.0, 85.0)
		return
	var motion := event as InputEventMouseMotion
	if motion and _dragging:
		_yaw -= motion.relative.x * mouse_sensitivity
		_pitch = clampf(_pitch - motion.relative.y * mouse_sensitivity, -20.0, 89.0)
		_apply()


func _process(delta: float) -> void:
	if not enabled:
		return
	var turn := Vector2.ZERO
	if Input.is_key_pressed(KEY_LEFT) or Input.is_key_pressed(KEY_A):
		turn.x += 1.0
	if Input.is_key_pressed(KEY_RIGHT) or Input.is_key_pressed(KEY_D):
		turn.x -= 1.0
	if Input.is_key_pressed(KEY_UP) or Input.is_key_pressed(KEY_W):
		turn.y += 1.0
	if Input.is_key_pressed(KEY_DOWN) or Input.is_key_pressed(KEY_S):
		turn.y -= 1.0
	if turn != Vector2.ZERO:
		_yaw += turn.x * key_turn_speed * delta
		_pitch = clampf(_pitch + turn.y * key_turn_speed * delta, -20.0, 89.0)
		_apply()


func get_forward() -> Vector3:
	return -global_basis.z


func _apply() -> void:
	rotation_degrees = Vector3(_pitch, _yaw, 0.0)
