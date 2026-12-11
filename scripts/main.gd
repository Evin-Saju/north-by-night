extends Node3D

const DEFAULT_LST := 5.0

@onready var sky: SkyDome = $SkyDome
@onready var lesson: LessonManager = $LessonManager
@onready var panel: InstructionPanel = $InstructionPanel
@onready var feedback: Feedback = $Feedback
@onready var desktop_player: DesktopPlayer = $DesktopPlayer
@onready var xr_player: XRPlayer = $XRPlayer

var xr_mode := false
var passthrough := false
var _hovered: Star = null


func _ready() -> void:
	xr_mode = _try_start_xr()
	_build_environment()
	_build_floor()

	if xr_mode:
		desktop_player.enabled = false
		desktop_player.current = false
		xr_player.activate()
		xr_player.select_requested.connect(_on_xr_select)
		xr_player.confirm_requested.connect(lesson.on_confirm)
		xr_player.time_input.connect(lesson.on_time_input)
		lesson.haptic_requested.connect(xr_player.pulse)
		panel.setup(true, xr_player.camera)
	else:
		xr_player.process_mode = Node.PROCESS_MODE_DISABLED
		xr_player.visible = false
		desktop_player.make_current()
		panel.setup(false, desktop_player)

	sky.lst_hours = DEFAULT_LST
	lesson.sky = sky
	lesson.panel = panel
	lesson.feedback = feedback
	lesson.default_lst = DEFAULT_LST
	lesson.facing_provider = _get_facing
	lesson.start()


func _process(delta: float) -> void:
	var star: Star = null
	if xr_mode:
		star = _pick_star(xr_player.get_pointer_origin(), xr_player.get_pointer_direction())
	else:
		var mouse := get_viewport().get_mouse_position()
		star = _pick_star(desktop_player.project_ray_origin(mouse), desktop_player.project_ray_normal(mouse))
		var time_direction := 0.0
		if Input.is_key_pressed(KEY_E):
			time_direction += 1.0
		if Input.is_key_pressed(KEY_Q):
			time_direction -= 1.0
		if time_direction != 0.0:
			lesson.on_time_input(time_direction * delta * 3.0)

	if star != _hovered:
		if is_instance_valid(_hovered):
			_hovered.set_hover(false)
		_hovered = star
		if star:
			star.set_hover(true)


func _unhandled_input(event: InputEvent) -> void:
	if xr_mode:
		return
	var button := event as InputEventMouseButton
	if button and button.pressed and button.button_index == MOUSE_BUTTON_LEFT:
		var star := _pick_star(desktop_player.project_ray_origin(button.position),
				desktop_player.project_ray_normal(button.position))
		if star:
			lesson.on_star_selected(star.star_name)
		return
	var key := event as InputEventKey
	if key and key.pressed and not key.echo:
		match key.keycode:
			KEY_SPACE, KEY_ENTER:
				lesson.on_confirm()
			KEY_H:
				lesson.show_hint()
			KEY_N:
				lesson.skip_step()
			KEY_R:
				lesson.restart()
			KEY_F11:
				var fullscreen := DisplayServer.window_get_mode() == DisplayServer.WINDOW_MODE_FULLSCREEN
				DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_WINDOWED if fullscreen else DisplayServer.WINDOW_MODE_FULLSCREEN)
			KEY_ESCAPE:
				get_tree().quit()


func _on_xr_select(origin: Vector3, direction: Vector3) -> void:
	var star := _pick_star(origin, direction)
	if star:
		lesson.on_star_selected(star.star_name)


func _pick_star(origin: Vector3, direction: Vector3) -> Star:
	var query := PhysicsRayQueryParameters3D.create(origin, origin + direction * 50.0)
	query.collide_with_areas = true
	query.collide_with_bodies = false
	var hit := get_world_3d().direct_space_state.intersect_ray(query)
	if hit.is_empty():
		return null
	var star := hit["collider"] as Star
	if star and star.visible:
		return star
	return null


func _get_facing() -> Vector3:
	if xr_mode:
		return xr_player.get_forward()
	return desktop_player.get_forward()


func _try_start_xr() -> bool:
	var xr_interface := XRServer.find_interface("OpenXR")
	if xr_interface == null or not xr_interface.is_initialized():
		print("No headset found - running in desktop mode.")
		return false
	print("Headset found - running in XR mode.")
	DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED)
	get_viewport().use_xr = true

	var modes: Array = xr_interface.get_supported_environment_blend_modes()
	if XRInterface.XR_ENV_BLEND_MODE_ALPHA_BLEND in modes:
		xr_interface.set_environment_blend_mode(XRInterface.XR_ENV_BLEND_MODE_ALPHA_BLEND)
		get_viewport().transparent_bg = true
		passthrough = true
	return true


func _build_environment() -> void:
	var env := Environment.new()
	env.background_mode = Environment.BG_COLOR
	env.background_color = Color(0, 0, 0, 0) if passthrough else Color(0.008, 0.012, 0.035)
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color(0.15, 0.18, 0.3)
	env.ambient_light_energy = 0.4
	env.glow_enabled = true
	env.glow_intensity = 1.0
	env.glow_bloom = 0.05
	env.glow_hdr_threshold = 0.9
	env.glow_blend_mode = Environment.GLOW_BLEND_MODE_ADDITIVE
	var world_environment := WorldEnvironment.new()
	world_environment.environment = env
	add_child(world_environment)


func _build_floor() -> void:
	if not passthrough:
		var ground_material := StandardMaterial3D.new()
		ground_material.albedo_color = Color(0.02, 0.03, 0.035)
		ground_material.roughness = 1.0
		var disc := CylinderMesh.new()
		disc.top_radius = 40.0
		disc.bottom_radius = 40.0
		disc.height = 0.02
		disc.radial_segments = 64
		disc.material = ground_material
		var ground := MeshInstance3D.new()
		ground.mesh = disc
		ground.position.y = -0.01
		add_child(ground)

	var directions := {"N": 0.0, "E": -90.0, "S": 180.0, "W": 90.0}
	for letter: String in directions:
		var yaw: float = directions[letter]
		var label := Label3D.new()
		label.text = letter
		label.font_size = 160 if letter == "N" else 110
		label.pixel_size = 0.003
		label.modulate = Color(1.0, 0.8, 0.35) if letter == "N" else Color(0.6, 0.7, 0.85, 0.7)
		label.rotation_degrees = Vector3(-90.0, yaw, 0.0)
		label.position = Vector3(-sin(deg_to_rad(yaw)), 0.0, -cos(deg_to_rad(yaw))) * 2.0 + Vector3(0.0, 0.01, 0.0)
		add_child(label)
