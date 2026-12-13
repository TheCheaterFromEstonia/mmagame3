extends Control

enum Screen { CAREER, FIGHT, RESULT }

const TRAINING_COST := 50
const PLAYER_START := Vector2(430.0, 478.0)
const OPPONENT_START := Vector2(850.0, 478.0)
const BG := Color("#101721")
const PANEL := Color("#19232e")
const PANEL_LIGHT := Color("#222f3c")
const ACCENT := Color("#d6f36a")
const MUTED := Color("#95a5b4")
const TEXT := Color("#edf2f5")
const RED := Color("#ff5e63")
const GREEN := Color("#81df9a")

var screen := Screen.CAREER
var stats := {"technique": 2, "power": 2, "conditioning": 2}
var cash := 250
var wins := 0
var losses := 0
var draws := 0
var player_health := 100.0
var opponent_health := 100.0
var player_stamina := 100.0
var bout_time := 90.0
var player_cooldown := 0.0
var player_recovery := 0.0
var opponent_cooldown := 0.0
var opponent_windup := 0.0
var attack_flash := 0.0
var player_position := PLAYER_START
var opponent_position := OPPONENT_START
var guarding := false

var career_panel: Panel
var fight_hud: Panel
var result_panel: Panel
var career_summary: Label
var training_message: Label
var fight_message: Label
var fight_timer_label: Label
var result_title: Label
var result_details: Label
var player_health_fill: ColorRect
var opponent_health_fill: ColorRect
var player_stamina_fill: ColorRect


func _ready() -> void:
	set_process_unhandled_key_input(true)
	_load_career()
	_create_ui()
	_update_ui()
	queue_redraw()


func _process(delta: float) -> void:
	if screen != Screen.FIGHT:
		return

	bout_time = maxf(0.0, bout_time - delta)
	player_cooldown = maxf(0.0, player_cooldown - delta)
	player_recovery = maxf(0.0, player_recovery - delta)
	opponent_cooldown = maxf(0.0, opponent_cooldown - delta)
	var opponent_was_winding_up := opponent_windup > 0.0
	opponent_windup = maxf(0.0, opponent_windup - delta)
	attack_flash = maxf(0.0, attack_flash - delta)
	guarding = Input.is_key_pressed(KEY_L) and player_stamina > 0.0
	if guarding:
		player_stamina = maxf(0.0, player_stamina - 22.0 * delta)
	else:
		player_stamina = minf(_max_stamina(), player_stamina + _stamina_regen() * delta)
	if player_stamina <= 0.0:
		guarding = false

	var movement := Vector2.ZERO
	if Input.is_key_pressed(KEY_A) or Input.is_key_pressed(KEY_LEFT):
		movement.x -= 1.0
	if Input.is_key_pressed(KEY_D) or Input.is_key_pressed(KEY_RIGHT):
		movement.x += 1.0
	if Input.is_key_pressed(KEY_W) or Input.is_key_pressed(KEY_UP):
		movement.y -= 1.0
	if Input.is_key_pressed(KEY_S) or Input.is_key_pressed(KEY_DOWN):
		movement.y += 1.0
	if movement.length_squared() > 0.0:
		var movement_scale := 0.48 if player_recovery > 0.0 else 1.0
		player_position += movement.normalized() * 260.0 * movement_scale * delta
	player_position.x = clampf(player_position.x, 190.0, 1090.0)
	player_position.y = clampf(player_position.y, 410.0, 570.0)

	var distance := player_position.distance_to(opponent_position)
	if opponent_was_winding_up and opponent_windup <= 0.0:
		if distance <= 112.0:
			var incoming := 8.0 + float(wins) * 0.45 + float(randi_range(0, 2))
			if guarding:
				incoming *= 0.28
			player_health = maxf(0.0, player_health - incoming)
			fight_message.text = "You read the shot and block." if guarding else "Leo lands a counter."
			if player_health <= 0.0:
				_finish_bout()
		else:
			fight_message.text = "Leo misses. Take the opening!"
		opponent_cooldown = 0.95
	elif not opponent_was_winding_up and opponent_cooldown <= 0.0 and distance <= 112.0:
		opponent_windup = 0.34
		fight_message.text = "Leo loads a shot - move or guard!"
	elif opponent_windup <= 0.0 and distance > 112.0:
		var approach := (player_position - opponent_position).normalized()
		opponent_position += approach * 118.0 * delta
		opponent_position.x = clampf(opponent_position.x, 190.0, 1090.0)
		opponent_position.y = clampf(opponent_position.y, 410.0, 570.0)

	if bout_time <= 0.0:
		_finish_bout()
	_update_fight_hud()
	queue_redraw()


func _unhandled_key_input(event: InputEvent) -> void:
	if screen != Screen.FIGHT or not (event is InputEventKey):
		return
	var key_event := event as InputEventKey
	if not key_event.pressed or key_event.echo:
		return
	match key_event.keycode:
		KEY_J:
			_player_attack(7.0, 0.38, 15.0, 0.20)
		KEY_K:
			_player_attack(12.0, 0.82, 34.0, 0.48)


func _draw() -> void:
	draw_rect(Rect2(Vector2.ZERO, size), BG)
	if screen == Screen.CAREER:
		_draw_career_backdrop()
	elif screen == Screen.FIGHT:
		_draw_arena()


func _draw_career_backdrop() -> void:
	draw_rect(Rect2(Vector2(650.0, 0.0), Vector2(630.0, 720.0)), Color("#141d27"))
	for i in range(10):
		var x := 690.0 + float(i) * 78.0
		draw_line(Vector2(x, 0.0), Vector2(x - 250.0, 720.0), Color("#1a2631"), 1.0)
	draw_circle(Vector2(1000.0, 380.0), 180.0, Color("#19242e"))
	draw_circle(Vector2(1000.0, 380.0), 142.0, Color("#1d2b35"))
	draw_arc(Vector2(1000.0, 380.0), 175.0, 0.0, TAU, 96, ACCENT, 2.0)
	draw_circle(Vector2(1000.0, 380.0), 48.0, Color("#263740"))
	draw_circle(Vector2(1000.0, 380.0), 28.0, Color("#d88968"))
	draw_line(Vector2(1000.0, 415.0), Vector2(1000.0, 515.0), Color("#d6f36a"), 18.0)
	draw_line(Vector2(1000.0, 445.0), Vector2(950.0, 490.0), Color("#d88968"), 12.0)
	draw_line(Vector2(1000.0, 445.0), Vector2(1050.0, 490.0), Color("#d88968"), 12.0)
	draw_line(Vector2(1000.0, 510.0), Vector2(970.0, 575.0), Color("#313e4a"), 16.0)
	draw_line(Vector2(1000.0, 510.0), Vector2(1030.0, 575.0), Color("#313e4a"), 16.0)
	draw_string(ThemeDB.fallback_font, Vector2(726.0, 620.0), "EARN YOUR PLACE", HORIZONTAL_ALIGNMENT_LEFT, -1.0, 13, MUTED)


func _draw_arena() -> void:
	draw_rect(Rect2(Vector2(0.0, 0.0), Vector2(1280.0, 720.0)), Color("#101820"))
	for i in range(14):
		var x := 22.0 + float(i) * 94.0
		draw_circle(Vector2(x, 232.0 + float(i % 3) * 13.0), 13.0, Color("#34414a"))
		draw_circle(Vector2(x, 232.0 + float(i % 3) * 13.0), 5.0, Color("#d88968"))
	draw_rect(Rect2(Vector2(85.0, 330.0), Vector2(1110.0, 300.0)), Color("#293946"))
	var ring := PackedVector2Array([
		Vector2(145.0, 365.0), Vector2(1135.0, 365.0), Vector2(1185.0, 415.0),
		Vector2(1185.0, 565.0), Vector2(1135.0, 615.0), Vector2(145.0, 615.0),
		Vector2(95.0, 565.0), Vector2(95.0, 415.0)
	])
	draw_colored_polygon(ring, Color("#405353"))
	draw_polyline(PackedVector2Array([
		Vector2(95.0, 415.0), Vector2(145.0, 365.0), Vector2(1135.0, 365.0),
		Vector2(1185.0, 415.0), Vector2(1185.0, 565.0), Vector2(1135.0, 615.0),
		Vector2(145.0, 615.0), Vector2(95.0, 565.0), Vector2(95.0, 415.0)
	]), Color("#8fa29a"), 5.0, true)
	for y in [390.0, 410.0, 590.0]:
		draw_line(Vector2(115.0, y), Vector2(1165.0, y), Color("#a8444a"), 3.0)
	draw_circle(Vector2(640.0, 490.0), 72.0, Color("#405353"))
	draw_arc(Vector2(640.0, 490.0), 72.0, 0.0, TAU, 64, Color("#62796f"), 2.0)
	_draw_fighter(player_position, Color("#d6f36a"), Color("#405773"), Color("#d99a76"), 1.0, guarding, attack_flash > 0.0)
	_draw_fighter(opponent_position, Color("#ef6568"), Color("#4c303e"), Color("#be8066"), -1.0, false, false)
	if opponent_windup > 0.0:
		draw_arc(opponent_position + Vector2(0.0, -43.0), 30.0, PI, TAU, 32, ACCENT, 3.0)
	draw_string(ThemeDB.fallback_font, Vector2(35.0, 680.0), "MOVE  WASD / ARROWS      J  JAB      K  HEAVY      L  GUARD", HORIZONTAL_ALIGNMENT_LEFT, -1.0, 14, TEXT)


func _draw_fighter(center: Vector2, shirt: Color, shorts: Color, skin: Color, facing: float, is_guarding: bool, is_attacking: bool) -> void:
	var shoulder := center + Vector2(0.0, -4.0)
	var hip := center + Vector2(0.0, 43.0)
	var front_arm := Vector2(facing * (42.0 if is_attacking else (31.0 if is_guarding else 24.0)), 4.0 if is_attacking else 21.0)
	var back_arm := Vector2(-facing * 26.0, 25.0)
	if is_guarding:
		front_arm = Vector2(facing * 18.0, -24.0)
		back_arm = Vector2(-facing * 13.0, -28.0)
	draw_line(hip, center + Vector2(-13.0, 80.0), shorts, 17.0)
	draw_line(hip, center + Vector2(17.0, 80.0), shorts, 17.0)
	draw_line(center + Vector2(-13.0, 80.0), center + Vector2(-20.0, 92.0), skin, 11.0)
	draw_line(center + Vector2(17.0, 80.0), center + Vector2(23.0, 92.0), skin, 11.0)
	draw_colored_polygon(PackedVector2Array([
		center + Vector2(-24.0, -18.0), center + Vector2(24.0, -18.0),
		center + Vector2(18.0, 49.0), center + Vector2(-18.0, 49.0)
	]), shirt)
	draw_line(shoulder, shoulder + front_arm, skin, 13.0)
	draw_line(shoulder + Vector2(0.0, 2.0), shoulder + back_arm, skin, 12.0)
	draw_circle(shoulder + front_arm, 9.0, Color("#f6f1e7"))
	draw_circle(shoulder + back_arm, 8.0, Color("#f6f1e7"))
	draw_circle(center + Vector2(0.0, -43.0), 22.0, skin)
	draw_arc(center + Vector2(0.0, -43.0), 22.0, PI, TAU, 24, Color("#382c2a"), 7.0)
	draw_line(center + Vector2(-8.0, -6.0), center + Vector2(8.0, -6.0), Color("#f0c3a2"), 2.0)


func _create_ui() -> void:
	var title := _make_label(self, "CAGEBOUND", Vector2(48.0, 32.0), Vector2(420.0, 54.0), 32, ACCENT)
	title.add_theme_font_size_override("font_size", 32)
	_make_label(self, "MMA CAREER  /  THE LONG ROAD UP", Vector2(50.0, 83.0), Vector2(420.0, 28.0), 13, MUTED)

	career_panel = _make_panel(self, Vector2(48.0, 138.0), Vector2(550.0, 540.0), PANEL)
	_make_label(career_panel, "YOUR CAMP", Vector2(28.0, 24.0), Vector2(240.0, 36.0), 22, TEXT)
	_make_label(career_panel, "FLYWEIGHT  /  AMATEUR", Vector2(30.0, 64.0), Vector2(280.0, 22.0), 12, ACCENT)
	career_summary = _make_label(career_panel, "", Vector2(30.0, 102.0), Vector2(480.0, 92.0), 16, TEXT)
	_make_label(career_panel, "TRAINING  /  $50 PER SESSION", Vector2(30.0, 210.0), Vector2(460.0, 26.0), 13, MUTED)
	_make_button(career_panel, "BOXING  + TECHNIQUE", Vector2(30.0, 248.0), Vector2(490.0, 48.0), _train.bind("technique"))
	_make_button(career_panel, "STRENGTH  + POWER", Vector2(30.0, 308.0), Vector2(490.0, 48.0), _train.bind("power"))
	_make_button(career_panel, "ROADWORK  + CONDITIONING", Vector2(30.0, 368.0), Vector2(490.0, 48.0), _train.bind("conditioning"))
	training_message = _make_label(career_panel, "Pick a camp session to sharpen one stat.", Vector2(30.0, 424.0), Vector2(485.0, 24.0), 12, MUTED)
	_make_button(career_panel, "START NEXT BOUT", Vector2(30.0, 465.0), Vector2(490.0, 50.0), _start_bout, true)

	fight_hud = _make_panel(self, Vector2(28.0, 22.0), Vector2(1224.0, 112.0), Color("#141b22e8"))
	_make_label(fight_hud, "MAYA CRUZ", Vector2(22.0, 12.0), Vector2(350.0, 28.0), 16, TEXT)
	_make_label(fight_hud, "LEO VARGA", Vector2(850.0, 12.0), Vector2(350.0, 28.0), 16, TEXT)
	player_health_fill = _make_health_bar(fight_hud, Vector2(22.0, 52.0), Vector2(430.0, 15.0), GREEN)
	opponent_health_fill = _make_health_bar(fight_hud, Vector2(772.0, 52.0), Vector2(430.0, 15.0), RED)
	player_stamina_fill = _make_health_bar(fight_hud, Vector2(22.0, 78.0), Vector2(430.0, 7.0), ACCENT)
	fight_timer_label = _make_label(fight_hud, "ROUND 1  /  90", Vector2(470.0, 32.0), Vector2(285.0, 26.0), 15, ACCENT)
	fight_timer_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	fight_message = _make_label(fight_hud, "JAB  /  HEAVY  /  GUARD", Vector2(470.0, 66.0), Vector2(285.0, 22.0), 11, MUTED)
	fight_message.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER

	result_panel = _make_panel(self, Vector2(360.0, 220.0), Vector2(560.0, 300.0), PANEL)
	result_title = _make_label(result_panel, "", Vector2(32.0, 32.0), Vector2(496.0, 52.0), 28, ACCENT)
	result_details = _make_label(result_panel, "", Vector2(34.0, 100.0), Vector2(490.0, 90.0), 16, TEXT)
	_make_button(result_panel, "BACK TO CAMP", Vector2(32.0, 218.0), Vector2(496.0, 48.0), _return_to_career, true)
	career_panel.show()
	fight_hud.hide()
	result_panel.hide()


func _make_label(parent: Control, content: String, position: Vector2, label_size: Vector2, font_size: int, color: Color) -> Label:
	var label := Label.new()
	label.text = content
	label.position = position
	label.size = label_size
	label.add_theme_font_size_override("font_size", font_size)
	label.add_theme_color_override("font_color", color)
	parent.add_child(label)
	return label


func _make_panel(parent: Control, position: Vector2, panel_size: Vector2, color: Color) -> Panel:
	var panel := Panel.new()
	panel.position = position
	panel.size = panel_size
	var style := StyleBoxFlat.new()
	style.bg_color = color
	style.border_color = Color("#344451")
	style.set_border_width_all(1)
	style.set_corner_radius_all(12)
	panel.add_theme_stylebox_override("panel", style)
	parent.add_child(panel)
	return panel


func _make_button(parent: Control, caption: String, position: Vector2, button_size: Vector2, callback: Callable, primary := false) -> Button:
	var button := Button.new()
	button.text = caption
	button.position = position
	button.size = button_size
	button.focus_mode = Control.FOCUS_NONE
	button.add_theme_font_size_override("font_size", 14)
	button.add_theme_color_override("font_color", Color("#18212a") if primary else TEXT)
	button.add_theme_color_override("font_hover_color", Color("#18212a") if primary else ACCENT)
	var normal := StyleBoxFlat.new()
	normal.bg_color = ACCENT if primary else PANEL_LIGHT
	normal.set_corner_radius_all(8)
	var hover := normal.duplicate() as StyleBoxFlat
	hover.bg_color = Color("#e3ff8c") if primary else Color("#2c3c49")
	button.add_theme_stylebox_override("normal", normal)
	button.add_theme_stylebox_override("hover", hover)
	button.add_theme_stylebox_override("pressed", hover)
	button.pressed.connect(callback)
	parent.add_child(button)
	return button


func _make_health_bar(parent: Control, position: Vector2, bar_size: Vector2, fill_color: Color) -> ColorRect:
	var background := ColorRect.new()
	background.position = position
	background.size = bar_size
	background.color = Color("#33414a")
	parent.add_child(background)
	var fill := ColorRect.new()
	fill.position = position
	fill.size = bar_size
	fill.color = fill_color
	parent.add_child(fill)
	return fill


func _update_ui() -> void:
	career_summary.text = "RECORD   %d - %d - %d\nCASH       $%d\nSTATS      TECH %d   POWER %d   GAS %d" % [
		wins, losses, draws, cash, stats["technique"], stats["power"], stats["conditioning"]
	]
	fight_hud.visible = screen == Screen.FIGHT
	career_panel.visible = screen == Screen.CAREER
	result_panel.visible = screen == Screen.RESULT
	if screen == Screen.FIGHT:
		_update_fight_hud()


func _update_fight_hud() -> void:
	if not is_instance_valid(player_health_fill):
		return
	player_health_fill.size.x = 430.0 * player_health / 100.0
	opponent_health_fill.size.x = 430.0 * opponent_health / 100.0
	player_stamina_fill.size.x = 430.0 * player_stamina / _max_stamina()
	fight_timer_label.text = "ROUND 1  /  %02d" % int(ceil(bout_time)) if bout_time > 0.0 else "TIME"


func _train(attribute: String) -> void:
	if cash < TRAINING_COST:
		training_message.text = "Not enough cash. Win or lose a bout to earn a purse."
		training_message.add_theme_color_override("font_color", RED)
		return
	if int(stats[attribute]) >= 10:
		training_message.text = "That stat is already at its career cap."
		training_message.add_theme_color_override("font_color", RED)
		return
	cash -= TRAINING_COST
	stats[attribute] = int(stats[attribute]) + 1
	training_message.text = "%s improved. Put it to work in the cage." % attribute.capitalize()
	training_message.add_theme_color_override("font_color", ACCENT)
	_save_career()
	_update_ui()


func _start_bout() -> void:
	screen = Screen.FIGHT
	player_health = 100.0
	opponent_health = 100.0
	player_stamina = _max_stamina()
	bout_time = 90.0
	player_cooldown = 0.0
	player_recovery = 0.0
	opponent_cooldown = 0.0
	opponent_windup = 0.0
	attack_flash = 0.0
	player_position = PLAYER_START
	opponent_position = OPPONENT_START
	guarding = false
	fight_timer_label.text = "ROUND 1  /  90"
	fight_message.text = "JAB  /  HEAVY  /  GUARD"
	_update_ui()
	queue_redraw()


func _player_attack(base_damage: float, cooldown: float, stamina_cost: float, recovery: float) -> void:
	if Input.is_key_pressed(KEY_L):
		fight_message.text = "Release guard before striking."
		return
	if player_cooldown > 0.0:
		return
	if player_stamina < stamina_cost:
		fight_message.text = "You're gassed. Make space and recover."
		return
	player_stamina -= stamina_cost
	player_cooldown = cooldown
	player_recovery = recovery
	attack_flash = 0.16
	if player_position.distance_to(opponent_position) > 112.0:
		fight_message.text = "Missed. Recover before Leo counters."
		return
	var damage := base_damage + float(stats["technique"]) * 0.8 + float(stats["power"]) * 0.55
	if opponent_windup > 0.0:
		damage *= 1.25
		opponent_windup = 0.0
		opponent_cooldown = 0.72
		fight_message.text = "Timed counter!  -%d" % int(round(damage))
	else:
		fight_message.text = "Clean hit!  -%d" % int(round(damage))
	opponent_health = maxf(0.0, opponent_health - damage)
	if opponent_health <= 0.0:
		_finish_bout()


func _finish_bout() -> void:
	if screen != Screen.FIGHT:
		return
	var is_draw := is_equal_approx(player_health, opponent_health)
	var is_win := player_health > opponent_health
	if is_draw:
		draws += 1
		cash += 100
		result_title.text = "DRAW  /  BACK TO CAMP"
		result_title.add_theme_color_override("font_color", ACCENT)
		result_details.text = "Neither fighter earned the decision. You received $100.\nCareer record: %d - %d - %d\nTrain and look for the opening in your next bout." % [wins, losses, draws]
	elif is_win:
		wins += 1
		cash += 180
		result_title.text = "VICTORY  /  NEXT UP"
		result_title.add_theme_color_override("font_color", ACCENT)
		result_details.text = "You outworked Leo Varga and earned $180.\nCareer record: %d - %d\nSpend your purse on training before the next bout." % [wins, losses]
	else:
		losses += 1
		cash += 80
		result_title.text = "DEFEAT  /  BACK TO CAMP"
		result_title.add_theme_color_override("font_color", RED)
		result_details.text = "Leo Varga took the decision. You still earned $80.\nCareer record: %d - %d\nRegroup, train, and come back sharper." % [wins, losses]
	screen = Screen.RESULT
	_save_career()
	_update_ui()
	queue_redraw()


func _return_to_career() -> void:
	screen = Screen.CAREER
	training_message.text = "Pick a camp session to sharpen one stat."
	training_message.add_theme_color_override("font_color", MUTED)
	_update_ui()
	queue_redraw()


func _load_career() -> void:
	if not FileAccess.file_exists("user://career_save.cfg"):
		return
	var save := ConfigFile.new()
	var error := save.load("user://career_save.cfg")
	if error != OK:
		push_error("Could not load career data: %s" % error_string(error))
		return
	wins = int(save.get_value("career", "wins", 0))
	losses = int(save.get_value("career", "losses", 0))
	draws = int(save.get_value("career", "draws", 0))
	cash = int(save.get_value("career", "cash", 250))
	for attribute in stats:
		stats[attribute] = clampi(int(save.get_value("stats", attribute, stats[attribute])), 1, 10)


func _save_career() -> void:
	var save := ConfigFile.new()
	save.set_value("career", "wins", wins)
	save.set_value("career", "losses", losses)
	save.set_value("career", "draws", draws)
	save.set_value("career", "cash", cash)
	for attribute in stats:
		save.set_value("stats", attribute, stats[attribute])
	var error := save.save("user://career_save.cfg")
	if error != OK:
		push_error("Could not save career data: %s" % error_string(error))


func _max_stamina() -> float:
	return 80.0 + float(stats["conditioning"]) * 10.0


func _stamina_regen() -> float:
	return 8.0 + float(stats["conditioning"]) * 1.8
