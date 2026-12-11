class_name LessonManager
extends Node

signal step_changed(index: int, total: int)
signal lesson_finished(score: int)
signal haptic_requested(strength: float)

enum Phase { SHOW, TRY, DONE }

var sky: SkyDome
var panel: InstructionPanel
var feedback: Feedback
var facing_provider: Callable
var default_lst := 5.0

var steps: Array[Dictionary] = []
var step_index := -1
var phase := Phase.SHOW

var _expected := 0
var _wrong_streak := 0
var _total_mistakes := 0
var _stage := 0
var _spun_hours := 0.0
var _final_start_ms := 0
var _finished := false
var _run_id := 0


func _ready() -> void:
	_build_steps()


func _process(_delta: float) -> void:
	if phase == Phase.TRY and _current_type() == "final":
		var seconds := (Time.get_ticks_msec() - _final_start_ms) / 1000.0
		var task := "Find Polaris" if _stage == 0 else "Face north, then confirm"
		panel.set_status("%s    Time: %.1f s    Mistakes: %d" % [task, seconds, _total_mistakes])


func start() -> void:
	_total_mistakes = 0
	_finished = false
	_go_to(0)


func restart() -> void:
	sky.clear_lines()
	sky.set_labels_visible(true)
	sky.lst_hours = default_lst
	start()


func skip_step() -> void:
	if step_index < steps.size() - 1:
		_go_to(step_index + 1)


func on_star_selected(star_name: String) -> void:
	var star := sky.get_star(star_name)
	if star == null:
		return
	if _finished:
		star.pulse_correct()
		feedback.play("tick", star.global_position)
		panel.set_status("That's %s." % star_name)
		return
	if phase != Phase.TRY:
		feedback.play("tick", star.global_position, -6.0)
		return

	match _current_type():
		"intro":
			_answer_correct(star)
			_complete_step([star_name])
		"trace":
			_handle_trace(star)
		"spin":
			if _stage == 1:
				_handle_single_answer(star, "Polaris")
		"final":
			if _stage == 0:
				_handle_final_polaris(star)


func on_confirm() -> void:
	if phase == Phase.TRY and _current_type() == "final" and _stage == 1:
		_check_facing_north()


func on_time_input(hours: float) -> void:
	var allowed := _finished or (_current_type() == "spin" and phase == Phase.TRY and _stage == 0)
	if not allowed:
		return
	sky.lst_hours += hours
	if _finished:
		return
	_spun_hours += absf(hours)
	panel.set_status("Time travelled: %.1f / 6 hours" % minf(_spun_hours, 6.0))
	if _spun_hours >= 6.0:
		_stage = 1
		feedback.play("hint", sky.global_position + Vector3(0, 2, 0))
		panel.show_step(steps[step_index]["title"], steps[step_index]["quiz"], "Select the star that stayed still")


func show_hint() -> void:
	if phase != Phase.TRY:
		return
	match _current_type():
		"trace":
			var sequence: Array = steps[step_index]["sequence"]
			_hint_star(sequence[_expected])
		"spin":
			if _stage == 1:
				_hint_star("Polaris")
		"final":
			_total_mistakes += 1
			_hint_star("Merak")
			_hint_star("Dubhe")


func _build_steps() -> void:
	steps = [
		{
			"type": "intro",
			"title": "North by Night",
			"show": "Welcome! Long before GPS, sailors and travellers found their way using the stars.\n\nIn the next few minutes you will learn how to find north using nothing but the night sky.",
			"try": "First, get used to the sky. Look all around you, then select any star to begin.\n\nDesktop: right-drag to look, left-click a star.\nQuest: point with your controller and pull the trigger.",
			"done": "Nice! You're ready. Let's start with the most famous star pattern in the northern sky.",
		},
		{
			"type": "trace",
			"title": "Step 1 of 6: Spot the Plough",
			"sequence": ["Alkaid", "Mizar", "Alioth", "Megrez", "Phecda", "Merak", "Dubhe", "Megrez"],
			"show": "Look to the north-east. This is the Plough: seven bright stars shaped like a saucepan. It is part of a bigger constellation, Ursa Major, the Great Bear.\n\nFrom Ireland the Plough never sets, so you can find it on any clear night. Watch how it is drawn...",
			"try": "Your turn! Trace the Plough yourself.\n\nStart at the end of the handle (Alkaid), follow the handle, go round the bowl and finish back at Megrez, where the handle joins the bowl.",
			"done": "Brilliant, that's the Plough! Find this saucepan shape and you are halfway to north.",
		},
		{
			"type": "trace",
			"title": "Step 2 of 6: The Pointer Stars",
			"sequence": ["Merak", "Dubhe", "Polaris"],
			"show": "The two stars at the end of the bowl, Merak and Dubhe, are called the pointer stars.\n\nDraw a line from Merak through Dubhe and keep going for about five times the gap between them. Watch...",
			"try": "Now you: select Merak, then Dubhe, then follow the line to find Polaris, the North Star.",
			"done": "That's Polaris, the North Star! It sits almost directly above the North Pole, so the ground beneath it is always north.\n\nIt is not the brightest star - it is famous because it does not move.",
		},
		{
			"type": "trace",
			"title": "Step 3 of 6: Cassiopeia, the W",
			"sequence": ["Caph", "Schedar", "Navi", "Ruchbah", "Segin"],
			"show": "Look across Polaris from the Plough and you will find Cassiopeia, a bright W shape. In Greek myth she was a queen who boasted about her beauty and was placed in the sky as a punishment.",
			"try": "Trace Cassiopeia's W from one end to the other: Caph, Schedar, Navi, Ruchbah, Segin.\n\nTip: the Plough and Cassiopeia are on opposite sides of Polaris.",
			"done": "Great! If clouds hide the Plough, Cassiopeia is your backup for finding Polaris: it is always on the other side.",
		},
		{
			"type": "trace",
			"title": "Step 4 of 6: Star-hop from Orion",
			"sequence": ["Mintaka", "Alnilam", "Alnitak", "Sirius"],
			"context": "orion",
			"show": "Now turn around to face south. Orion the Hunter is the easiest winter constellation to spot. Look for three stars in a row: his belt.\n\nFollow the belt down and to the left and you reach Sirius, the brightest star in the night sky.",
			"try": "Select the three belt stars from right to left (Mintaka, Alnilam, Alnitak), then hop along the same line to Sirius.",
			"done": "That's star-hopping: using a pattern you know to find another one.\n\nOrion rises in the east and sets in the west, so he can help you find those directions too.",
		},
		{
			"type": "spin",
			"title": "Step 5 of 6: The Moving Sky",
			"show": "The stars seem to move across the sky during the night because the Earth is spinning. Watch six hours pass in a few seconds...",
			"try": "Your turn: move time forward and watch closely.\n\nDesktop: hold E (Q goes back).\nQuest: push the thumbstick right.\n\nTravel through at least 6 hours.",
			"quiz": "Every star circled around one point - except one star that barely moved. Which star was it? Select it.",
			"done": "Correct! Every star circles around Polaris, which stays put above north all night, every night. That is why it is so useful for navigation.",
		},
		{
			"type": "final",
			"title": "Step 6 of 6: Lights Out",
			"show": "Final challenge! The names and lines are switching off, and the sky is moving to a random time of night.\n\nUse what you have learned to find north.",
			"try": "Find Polaris, the North Star, and select it.\n\nRemember: find the Plough, then follow the pointer stars. The clock is running!",
			"face": "Found it! Now turn to face north - the direction directly below Polaris.\n\nDesktop: look towards it, then press Space.\nQuest: turn your body, then press A or X.",
		},
	]


func _go_to(index: int) -> void:
	_run_id += 1
	step_index = index
	phase = Phase.SHOW
	_expected = 0
	_wrong_streak = 0
	_stage = 0
	_spun_hours = 0.0
	step_changed.emit(index, steps.size())
	match _current_type():
		"intro":
			_run_intro()
		"trace":
			_run_trace()
		"spin":
			_run_spin()
		"final":
			_run_final()


func _run_intro() -> void:
	var id := _run_id
	var step := steps[step_index]
	panel.show_step(step["title"], step["show"])
	await _wait(5.0)
	if id != _run_id:
		return
	phase = Phase.TRY
	panel.show_step(step["title"], step["try"])


func _run_trace() -> void:
	var id := _run_id
	var step := steps[step_index]
	var sequence: Array = step["sequence"]
	panel.show_step(step["title"], step["show"], "Watch...")
	if step.has("context"):
		sky.draw_constellation(step["context"], SkyDome.CONTEXT_COLOR, true, "context")
	await _wait(3.0)
	if id != _run_id:
		return

	for i in sequence.size():
		var star := sky.get_star(sequence[i])
		star.pulse_demo()
		feedback.play("tick", star.global_position)
		if i > 0:
			sky.draw_line(sequence[i - 1], sequence[i])
		await _wait(0.7)
		if id != _run_id:
			return
	await _wait(2.0)
	if id != _run_id:
		return
	sky.clear_lines("trace")
	await _wait(0.6)
	if id != _run_id:
		return

	phase = Phase.TRY
	panel.show_step(step["title"], step["try"], "Stars found: 0 / %d" % sequence.size())


func _run_spin() -> void:
	var id := _run_id
	var step := steps[step_index]
	panel.show_step(step["title"], step["show"], "Watch...")
	sky.clear_lines("learned")
	sky.draw_constellation("plough")
	sky.draw_constellation("cassiopeia")
	await _wait(2.0)
	if id != _run_id:
		return
	var spin := create_tween()
	spin.tween_property(sky, "lst_hours", sky.lst_hours + 6.0, 6.0) \
		.set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	await _wait(7.0)
	if id != _run_id:
		return
	phase = Phase.TRY
	panel.show_step(step["title"], step["try"], "Time travelled: 0.0 / 6 hours")


func _run_final() -> void:
	var id := _run_id
	var step := steps[step_index]
	panel.show_step(step["title"], step["show"], "Get ready...")
	await _wait(3.0)
	if id != _run_id:
		return
	sky.clear_lines()
	sky.set_labels_visible(false)
	var random_time := randf_range(0.0, 24.0)
	var spin := create_tween()
	spin.tween_property(sky, "lst_hours", sky.lst_hours + 12.0 + random_time, 3.0) \
		.set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_IN_OUT)
	await _wait(3.5)
	if id != _run_id:
		return
	phase = Phase.TRY
	_final_start_ms = Time.get_ticks_msec()
	panel.show_step(step["title"], step["try"])


func _handle_trace(star: Star) -> void:
	var sequence: Array = steps[step_index]["sequence"]
	var expected: String = sequence[_expected]
	if star.star_name == expected:
		_answer_correct(star)
		if _expected > 0:
			sky.draw_line(sequence[_expected - 1], expected)
		_expected += 1
		if _expected >= sequence.size():
			_complete_step(sequence)
		else:
			panel.set_status("Stars found: %d / %d" % [_expected, sequence.size()])
	elif _expected > 0 and star.star_name == sequence[_expected - 1]:
		feedback.play("tick", star.global_position, -6.0)
	else:
		_answer_wrong(star, expected, "That's %s. Not that one - try again!" % star.star_name)


func _handle_single_answer(star: Star, answer: String) -> void:
	if star.star_name == answer:
		_answer_correct(star)
		_complete_step([answer])
	else:
		_answer_wrong(star, answer, "That one moved. Try again!")


func _handle_final_polaris(star: Star) -> void:
	if star.star_name == "Polaris":
		_answer_correct(star)
		_stage = 1
		panel.show_step(steps[step_index]["title"], steps[step_index]["face"])
	else:
		_total_mistakes += 1
		_wrong_streak += 1
		star.flash_wrong()
		feedback.play("wrong", star.global_position)
		haptic_requested.emit(0.8)
		if _wrong_streak >= 3:
			_hint_star("Merak")
			_hint_star("Dubhe")
			panel.set_status("Hint: the pointer stars are flashing")


func _check_facing_north() -> void:
	var forward: Vector3 = facing_provider.call()
	var flat := Vector2(forward.x, forward.z)
	if flat.length() < 0.05:
		panel.set_status("Look a little lower so you are facing a direction, then confirm.")
		return
	var angle := rad_to_deg(flat.normalized().angle_to(Vector2(0.0, -1.0)))
	if absf(angle) <= 25.0:
		_finish_lesson()
	else:
		_total_mistakes += 1
		feedback.play("wrong", sky.get_star("Polaris").global_position)
		haptic_requested.emit(0.8)
		panel.set_status("Not quite - you are %d degrees off. North is straight below Polaris." % int(absf(angle)))


func _answer_correct(star: Star) -> void:
	_wrong_streak = 0
	star.pulse_correct()
	feedback.play("correct", star.global_position)
	feedback.burst(star.global_position)
	haptic_requested.emit(0.4)


func _answer_wrong(star: Star, expected: String, message: String) -> void:
	_total_mistakes += 1
	_wrong_streak += 1
	star.flash_wrong()
	feedback.play("wrong", star.global_position)
	haptic_requested.emit(0.8)
	if _wrong_streak >= 2:
		_hint_star(expected)
		panel.set_status("Hint: look for the flashing gold star.")
	else:
		panel.set_status(message)


func _hint_star(star_name: String) -> void:
	var star := sky.get_star(star_name)
	if star:
		star.flash_hint()
		feedback.play("hint", star.global_position)


func _complete_step(star_names: Array) -> void:
	var id := _run_id
	phase = Phase.DONE
	var step := steps[step_index]
	sky.retag_lines("trace", "learned")
	sky.retag_lines("context", "learned")
	var last := sky.get_star(star_names[-1])
	feedback.play("complete", last.global_position)
	haptic_requested.emit(1.0)
	for star_name: String in star_names:
		feedback.burst(sky.get_star(star_name).global_position, Color(1.0, 0.85, 0.4))
	panel.show_step(step["title"], step["done"], "Well done!")
	await _wait(6.0)
	if id != _run_id:
		return
	if _current_type() == "spin":
		create_tween().tween_property(sky, "lst_hours", default_lst, 1.5)
	_go_to(step_index + 1)


func _finish_lesson() -> void:
	phase = Phase.DONE
	_finished = true
	var seconds := (Time.get_ticks_msec() - _final_start_ms) / 1000.0
	var score := maxi(0, 1000 - int(seconds * 5.0) - _total_mistakes * 50)
	var rating := 3 if score >= 800 else (2 if score >= 500 else 1)

	var polaris := sky.get_star("Polaris")
	feedback.play("complete", polaris.global_position)
	haptic_requested.emit(1.0)
	sky.set_labels_visible(true)
	for key: String in ["plough", "cassiopeia", "orion"]:
		sky.draw_constellation(key, SkyDome.LINE_COLOR, true)
	for star: Star in sky.stars.values():
		if star.visible:
			feedback.burst(star.global_position, Color(1.0, 0.85, 0.4))

	var body := "You found north in %.1f seconds with %d mistakes.\n\nScore: %d  (%d / 3 stars)\n\n" % [seconds, _total_mistakes, score, rating]
	body += "Next clear night, go outside, find the Plough, follow the pointer stars to Polaris and you will always know which way is north.\n\nPress R (or restart) to play again. You can also keep exploring: select any star to see its name, and move through time with Q / E."
	panel.show_step("You can navigate by the stars!", body, "Lesson complete")
	lesson_finished.emit(score)


func _current_type() -> String:
	if step_index < 0 or step_index >= steps.size():
		return ""
	return steps[step_index]["type"]


func _wait(seconds: float) -> void:
	await get_tree().create_timer(seconds).timeout
