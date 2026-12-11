class_name XRPlayer
extends XROrigin3D

signal select_requested(origin: Vector3, direction: Vector3)
signal confirm_requested
signal time_input(hours: float)

@onready var camera: XRCamera3D = $XRCamera
@onready var left_hand: XRController3D = $LeftHand
@onready var right_hand: XRController3D = $RightHand

var _active_hand: XRController3D


func activate() -> void:
	camera.current = true
	_active_hand = right_hand
	for hand: XRController3D in [left_hand, right_hand]:
		hand.button_pressed.connect(_on_button_pressed.bind(hand))
		_add_laser(hand)


func _process(delta: float) -> void:
	if _active_hand == null:
		return
	var amount := 0.0
	for hand: XRController3D in [left_hand, right_hand]:
		var stick := hand.get_vector2("primary")
		if absf(stick.x) > 0.2:
			amount += stick.x
	if amount != 0.0:
		time_input.emit(amount * delta * 3.0)


func get_pointer_origin() -> Vector3:
	return _active_hand.global_position


func get_pointer_direction() -> Vector3:
	return -_active_hand.global_basis.z


func get_forward() -> Vector3:
	return -camera.global_basis.z


func pulse(strength: float) -> void:
	if _active_hand:
		_active_hand.trigger_haptic_pulse("haptic", 0.0, strength, 0.12, 0.0)


func _on_button_pressed(action_name: String, hand: XRController3D) -> void:
	match action_name:
		"trigger_click":
			_active_hand = hand
			select_requested.emit(get_pointer_origin(), get_pointer_direction())
		"ax_button":
			confirm_requested.emit()


func _add_laser(hand: XRController3D) -> void:
	var material := StandardMaterial3D.new()
	material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	material.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	material.albedo_color = Color(0.5, 0.85, 1.0, 0.45)

	var box := BoxMesh.new()
	box.size = Vector3(0.003, 0.003, 4.0)
	box.material = material

	var laser := MeshInstance3D.new()
	laser.name = "Laser"
	laser.mesh = box
	laser.position = Vector3(0.0, 0.0, -2.0)
	hand.add_child(laser)
