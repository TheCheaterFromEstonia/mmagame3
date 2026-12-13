extends Control

enum Screen { MAIN_MENU, CAREER, SETTINGS, FIGHT, PAUSED, RESULT }

const TRAINING_COST := 50
const PLAYER_START := Vector2(430.0, 478.0)
const OPPONENT_START := Vector2(850.0, 478.0)
const ROUND_LENGTH := 60.0
const ROUND_COUNT := 3
const ROUND_BREAK_LENGTH := 3.0
const PROMOTION_NAMES := ["Harbor Fight League", "Northstar Combat", "Apex Championship"]
const PROMOTION_UNLOCK_WINS := [0, 2, 5]
const PROMOTION_OPPONENTS := ["Leo Varga", "Daria Volkov", "Tomas Rook"]
const PROMOTION_WIN_PURSES := [180, 280, 450]
const PROMOTION_LOSS_PURSES := [80, 120, 180]
const PROMOTION_DRAW_PURSES := [100, 150, 225]
const PROMOTION_STORIES := [
	"Small hall. Hard lesson. The local circuit is where your name starts.",
	"Two wins got Northstar's attention. Now make the scouts remember you.",
	"Five wins opened the Apex door. One more statement earns a title shot."
]
const PROMOTION_NEWS := [
	"HARBOR: A new name joins the card. The local crowd wants a show.",
	"NORTHSTAR: Scouts want a composed prospect, not a reckless brawler.",
	"APEX: A contender slot is open. Make a statement."
]
const EXHIBITION_OPPONENTS := ["Rico Santos", "Nadia Petrov", "Caleb Stone"]
const EXHIBITION_STYLES := ["Pressure boxer", "Counter striker", "Kick-heavy martial artist"]
const BG := Color("#08090c")
const PANEL := Color("#151519")
const PANEL_LIGHT := Color("#25252a")
const ACCENT := Color("#e52d3a")
const MUTED := Color("#aaa7ac")
const TEXT := Color("#f5f4f5")
const RED := Color("#f42e3e")
const HEALTH := Color("#f2f2f4")

var screen := Screen.MAIN_MENU
var stats := {"technique": 2, "power": 2, "conditioning": 2}
var cash := 250
var wins := 0
var losses := 0
var draws := 0
var selected_promotion := 0
var career_news := "CAMP REPORT: Coaches booked your Harbor debut."
var is_career_bout := false
var ai_vs_ai_mode := false
var current_opponent_name := "Leo Varga"
var current_opponent_style := "MMA striker"
var opponent_damage_bonus := 0.0
var opponent_kick_chance := 0.25
var opponent_attack_chance := 0.34
var opponent_attack_is_kick := false
var opponent_attack_startup := 0.52
var player_health := 100.0
var opponent_health := 100.0
var player_stamina := 100.0
var bout_time := ROUND_LENGTH
var bout_round := 1
var round_break_timer := 0.0
var player_cooldown := 0.0
var player_recovery := 0.0
var player_attack_windup := 0.0
var pending_attack_damage := 0.0
var pending_attack_heavy := false
var pending_attack_range := 112.0
var pending_attack_name := "JAB"
var pending_attack_is_kick := false
var pending_attack_startup := 0.12
var player_strike_animation_timer := 0.0
var opponent_strike_animation_timer := 0.0
var player_hitstun := 0.0
var opponent_hitstun := 0.0
var player_hit_flash := 0.0
var opponent_hit_flash := 0.0
var player_face_swelling := 0.0
var opponent_face_swelling := 0.0
var player_cut_count := 0
var opponent_cut_count := 0
var player_flash_color := Color("#ffffff")
var opponent_flash_color := Color("#ffffff")
var opponent_cooldown := 0.0
var opponent_windup := 0.0
var hitstop_timer := 0.0
var screen_shake_timer := 0.0
var screen_shake_strength := 0.0
var feedback_timer := 0.0
var feedback_text := ""
var feedback_position := Vector2.ZERO
var feedback_color := Color("#ffffff")
var fps_update_timer := 0.0
var player_position := PLAYER_START
var opponent_position := OPPONENT_START
var player_velocity := Vector2.ZERO
var opponent_velocity := Vector2.ZERO
var player_motion_phase := 0.0
var opponent_motion_phase := 0.0
var opponent_strafe_direction := 1.0
var opponent_strafe_timer := 0.0
var player_ai_decision_timer := 0.0
var player_ai_move_direction := 0.0
var player_ai_guard_timer := 0.0
var hit_particles: Array[Dictionary] = []
var guarding := false
var screen_shake_enabled := true
var show_fps := true
var sound_enabled := true
var is_fullscreen := false
var settings_return_screen := Screen.MAIN_MENU
var audio_players: Array[AudioStreamPlayer] = []
var next_audio_player := 0
var jab_sound: AudioStreamWAV
var cross_sound: AudioStreamWAV
var kick_sound: AudioStreamWAV
var impact_sound: AudioStreamWAV
var block_sound: AudioStreamWAV

var main_menu_panel: Panel
var main_menu_board: Panel
var career_panel: Panel
var career_board: Panel
var settings_panel: Panel
var pause_panel: Panel
var fight_hud: Panel
var result_panel: Panel
var career_summary: Label
var career_story_label: Label
var career_news_label: Label
var selected_promotion_label: Label
var promotion_buttons: Array[Button] = []
var training_message: Label
var fight_message: Label
var fight_timer_label: Label
var player_name_label: Label
var opponent_name_label: Label
var fps_label: Label
var build_label: Label
var result_title: Label
var result_details: Label
var result_button: Button
var fullscreen_button: Button
var screen_shake_button: Button
var show_fps_button: Button
var sound_button: Button
var player_health_fill: ColorRect
var opponent_health_fill: ColorRect
var player_stamina_fill: ColorRect


func _ready() -> void:
	set_process_unhandled_key_input(true)
	set_process_unhandled_input(true)
	_load_career()
	_load_settings()
	_setup_audio()
	_create_ui()
	_update_ui()
	queue_redraw()


func _setup_audio() -> void:
	for index in range(3):
		var player := AudioStreamPlayer.new()
		player.volume_db = -7.0
		add_child(player)
		audio_players.append(player)
	jab_sound = _synthesize_sfx(720.0, 250.0, 0.11, 0.22, 0.52)
	cross_sound = _synthesize_sfx(460.0, 95.0, 0.15, 0.34, 0.7)
	kick_sound = _synthesize_sfx(340.0, 70.0, 0.18, 0.46, 0.78)
	impact_sound = _synthesize_sfx(145.0, 42.0, 0.12, 0.82, 0.9)
	block_sound = _synthesize_sfx(980.0, 380.0, 0.07, 0.3, 0.5)


func _synthesize_sfx(start_frequency: float, end_frequency: float, duration: float, noise_mix: float, volume: float) -> AudioStreamWAV:
	var sample_rate := 22050
	var sample_count := maxi(1, int(float(sample_rate) * duration))
	var samples := PackedByteArray()
	samples.resize(sample_count * 2)
	for index in range(sample_count):
		var progress := float(index) / float(sample_count)
		var time := float(index) / float(sample_rate)
		var phase := TAU * (start_frequency * time + (end_frequency - start_frequency) * time * progress * 0.5)
		var tone := sin(phase) + sin(phase * 2.0) * 0.18
		var noise := randf_range(-1.0, 1.0) * noise_mix
		var envelope := (1.0 - progress) * minf(1.0, progress * 35.0 + 0.2)
		var value := clampf((tone * (1.0 - noise_mix) + noise) * envelope * volume, -1.0, 1.0)
		samples.encode_s16(index * 2, int(round(value * 32767.0)))
	var stream := AudioStreamWAV.new()
	stream.format = AudioStreamWAV.FORMAT_16_BITS
	stream.mix_rate = sample_rate
	stream.stereo = false
	stream.data = samples
	return stream


func _play_sound(stream: AudioStreamWAV, pitch := 1.0) -> void:
	if not sound_enabled or audio_players.is_empty() or stream == null:
		return
	var player := audio_players[next_audio_player]
	next_audio_player = (next_audio_player + 1) % audio_players.size()
	player.stream = stream
	player.pitch_scale = pitch
	player.play()


func _process(delta: float) -> void:
	fps_update_timer -= delta
	if fps_update_timer <= 0.0 and show_fps and is_instance_valid(fps_label):
		fps_label.text = "%d FPS" % Engine.get_frames_per_second()
		fps_update_timer = 0.25
	if screen != Screen.FIGHT:
		return
	if round_break_timer > 0.0:
		round_break_timer = maxf(0.0, round_break_timer - delta)
		if round_break_timer <= 0.0:
			fight_message.text = "ROUND %d  /  FIGHT" % bout_round
		_update_fight_hud()
		queue_redraw()
		return
	screen_shake_timer = maxf(0.0, screen_shake_timer - delta)
	if screen_shake_timer <= 0.0:
		screen_shake_strength = 0.0
	if hitstop_timer > 0.0:
		hitstop_timer = maxf(0.0, hitstop_timer - delta)
		queue_redraw()
		return

	bout_time = maxf(0.0, bout_time - delta)
	player_cooldown = maxf(0.0, player_cooldown - delta)
	player_recovery = maxf(0.0, player_recovery - delta)
	player_hitstun = maxf(0.0, player_hitstun - delta)
	opponent_hitstun = maxf(0.0, opponent_hitstun - delta)
	player_hit_flash = maxf(0.0, player_hit_flash - delta)
	opponent_hit_flash = maxf(0.0, opponent_hit_flash - delta)
	opponent_cooldown = maxf(0.0, opponent_cooldown - delta)
	player_strike_animation_timer = maxf(0.0, player_strike_animation_timer - delta)
	opponent_strike_animation_timer = maxf(0.0, opponent_strike_animation_timer - delta)
	var player_was_winding_up := player_attack_windup > 0.0
	player_attack_windup = maxf(0.0, player_attack_windup - delta)
	var opponent_was_winding_up := opponent_windup > 0.0
	opponent_windup = maxf(0.0, opponent_windup - delta)
	feedback_timer = maxf(0.0, feedback_timer - delta)
	if feedback_timer > 0.0:
		feedback_position.y -= 34.0 * delta
	_update_particles(delta)
	opponent_strafe_timer -= delta
	if opponent_strafe_timer <= 0.0:
		opponent_strafe_direction = -1.0 if randf() < 0.58 else 1.0
		opponent_strafe_timer = randf_range(1.25, 2.0)
	var movement := _update_showcase_player_ai(delta) if ai_vs_ai_mode else Vector2.ZERO
	if not ai_vs_ai_mode:
		guarding = Input.is_key_pressed(KEY_W) and player_stamina > 0.0 and player_recovery <= 0.0 and player_hitstun <= 0.0
	if guarding:
		player_stamina = maxf(0.0, player_stamina - 22.0 * delta)
	else:
		player_stamina = minf(_max_stamina(), player_stamina + _stamina_regen() * delta)
	if player_stamina <= 0.0:
		guarding = false

	if not ai_vs_ai_mode:
		if Input.is_key_pressed(KEY_A):
			movement.x -= 1.0
		if Input.is_key_pressed(KEY_D):
			movement.x += 1.0
	var movement_scale := 0.2 if player_hitstun > 0.0 else (0.48 if player_recovery > 0.0 else 1.0)
	var player_target_velocity := Vector2.ZERO
	if movement.length_squared() > 0.0 and player_hitstun <= 0.0:
		player_target_velocity = movement.normalized() * 240.0 * movement_scale
	var player_acceleration := 1100.0 if player_target_velocity.length_squared() > 0.0 else 950.0
	player_velocity = player_velocity.move_toward(player_target_velocity, player_acceleration * delta)
	player_position += player_velocity * delta
	_constrain_player_to_cage()
	player_motion_phase += delta * (2.5 + player_velocity.length() * 0.02)

	var distance := player_position.distance_to(opponent_position)
	if opponent_hitstun <= 0.0:
		if opponent_was_winding_up and opponent_windup <= 0.0:
			opponent_strike_animation_timer = 0.28
			var opponent_punch_direction := (player_position - opponent_position).normalized()
			var opponent_attack_origin := opponent_position + Vector2(opponent_punch_direction.x * 47.0, -39.0 if not opponent_attack_is_kick else 20.0)
			_spawn_particles(opponent_attack_origin, opponent_punch_direction, RED, 5, 0.65)
			var opponent_attack_range := 154.0 if opponent_attack_is_kick else 112.0
			if distance <= opponent_attack_range:
				var incoming := (4.4 if opponent_attack_is_kick else 3.4) + opponent_damage_bonus + float(wins) * 0.12 + float(randi_range(0, 1))
				if guarding:
					incoming *= 0.28
					player_stamina = maxf(0.0, player_stamina - 7.0)
					player_hitstun = 0.06
					player_flash_color = Color("#82d9ff")
					_play_sound(block_sound, randf_range(0.92, 1.08))
					fight_message.text = "BLOCK"
					_show_combat_feedback("BLOCK", player_position + Vector2(0.0, -104.0), Color("#82d9ff"))
				else:
					player_hitstun = 0.24
					player_flash_color = RED
					_play_sound(impact_sound, randf_range(0.88, 1.05))
					fight_message.text = "KICK" if opponent_attack_is_kick else "CLEAN HIT"
					_show_combat_feedback("CLEAN HIT", player_position + Vector2(0.0, -100.0), RED)
					if not opponent_attack_is_kick:
						_apply_face_damage(true, incoming, 0.28)
					if player_attack_windup > 0.0:
						player_attack_windup = 0.0
				player_hit_flash = 0.22
				player_position += (player_position - opponent_position).normalized() * (7.0 if guarding else 18.0)
				hitstop_timer = 0.045
				_trigger_screen_shake(4.0 if not guarding else 1.5)
				player_velocity += (player_position - opponent_position).normalized() * (80.0 if guarding else 220.0)
				_constrain_player_to_cage()
				player_health = maxf(0.0, player_health - incoming)
				if player_health <= 0.0:
					_finish_bout()
				var impact_color := Color("#82d9ff") if guarding else RED
				_spawn_particles((player_position + opponent_position) * 0.5 + Vector2(0.0, -42.0), (player_position - opponent_position).normalized(), impact_color, 9, 1.0)
			else:
				fight_message.text = "%s  WHIFF" % current_opponent_name.to_upper()
				_show_combat_feedback("WHIFF", opponent_position + Vector2(0.0, -100.0), ACCENT)
			opponent_cooldown = 1.75 if opponent_attack_is_kick else 1.45
		elif not opponent_was_winding_up and opponent_cooldown <= 0.0 and distance <= 138.0:
			var attack_chance := opponent_attack_chance
			if current_opponent_style.to_lower().contains("counter") and player_strike_animation_timer > 0.0:
				attack_chance = maxf(attack_chance, 0.68)
			if randf() < attack_chance:
				opponent_attack_is_kick = distance > 88.0 and randf() < opponent_kick_chance
				opponent_windup = 0.64 if opponent_attack_is_kick else 0.52
				opponent_attack_startup = opponent_windup
				_play_sound(kick_sound if opponent_attack_is_kick else cross_sound, randf_range(0.9, 1.08))
				fight_message.text = "%s WIND-UP  /  EVADE OR GUARD" % ("KICK" if opponent_attack_is_kick else "CROSS")
			else:
				opponent_cooldown = randf_range(0.4, 0.75)

	if screen != Screen.FIGHT:
		queue_redraw()
		return
	_update_opponent_footwork(delta)
	_resolve_fighter_spacing()
	if player_was_winding_up and player_attack_windup <= 0.0 and player_hitstun <= 0.0:
		_resolve_player_attack()
	if bout_time <= 0.0:
		if bout_round < ROUND_COUNT:
			_begin_next_round()
		else:
			_finish_bout()
	_update_fight_hud()
	queue_redraw()


func _update_opponent_footwork(delta: float) -> void:
	var target_velocity := Vector2.ZERO
	if opponent_hitstun <= 0.0 and opponent_windup <= 0.0:
		var to_player := player_position - opponent_position
		var distance := absf(to_player.x)
		if distance > 0.0:
			var toward_player := signf(to_player.x)
			if distance > 180.0:
				target_velocity.x = toward_player * 98.0
			elif distance < 88.0:
				target_velocity.x = -toward_player * 92.0
			else:
				target_velocity.x = toward_player * (14.0 if opponent_strafe_direction > 0.0 else -54.0)
			if player_stamina < 20.0:
				target_velocity.x = toward_player * 112.0
			elif player_attack_windup > 0.0 and distance < 155.0:
				target_velocity.x = -toward_player * (105.0 if pending_attack_heavy else 74.0)
	target_velocity = target_velocity.limit_length(145.0)
	opponent_velocity = opponent_velocity.move_toward(target_velocity, 480.0 * delta)
	opponent_position += opponent_velocity * delta
	_constrain_opponent_to_cage()
	opponent_motion_phase += delta * (2.5 + opponent_velocity.length() * 0.02)


func _update_showcase_player_ai(delta: float) -> Vector2:
	var distance := absf(player_position.x - opponent_position.x)
	var toward_opponent := signf(opponent_position.x - player_position.x)
	player_ai_guard_timer = maxf(0.0, player_ai_guard_timer - delta)
	if opponent_windup > 0.0 and distance < 158.0 and player_ai_guard_timer <= 0.0 and randf() < 0.48:
		player_ai_guard_timer = randf_range(0.24, 0.38)
	guarding = player_ai_guard_timer > 0.0 and player_stamina > 0.0 and player_recovery <= 0.0 and player_hitstun <= 0.0
	player_ai_decision_timer -= delta
	if player_ai_decision_timer <= 0.0:
		if distance > 170.0:
			player_ai_move_direction = toward_opponent
		elif distance < 84.0:
			player_ai_move_direction = -toward_opponent
		else:
			player_ai_move_direction = toward_opponent if randf() < 0.42 else -toward_opponent
		if player_cooldown <= 0.0 and player_attack_windup <= 0.0 and player_hitstun <= 0.0:
			var choice := randf()
			if distance <= 118.0 and choice < 0.34:
				_player_jab()
			elif distance <= 122.0 and choice < 0.58:
				_player_cross()
			elif distance <= 154.0 and choice < 0.78:
				_player_front_kick()
			elif distance <= 164.0 and choice < 0.9:
				_player_rear_kick()
		player_ai_decision_timer = randf_range(0.32, 0.62)
	return Vector2(player_ai_move_direction, 0.0)


func _resolve_fighter_spacing() -> void:
	var offset := player_position - opponent_position
	var distance := offset.length()
	if distance >= 58.0:
		return
	var separation := offset.normalized()
	if separation == Vector2.ZERO:
		separation = Vector2.LEFT
	var overlap := (58.0 - distance) * 0.5
	player_position += separation * overlap
	opponent_position -= separation * overlap
	var closing_speed := (player_velocity - opponent_velocity).dot(separation)
	if closing_speed < 0.0:
		player_velocity += separation * (-closing_speed * 0.5)
		opponent_velocity -= separation * (-closing_speed * 0.5)
	_constrain_player_to_cage()
	_constrain_opponent_to_cage()


func _constrain_player_to_cage() -> void:
	player_position.y = PLAYER_START.y
	player_velocity.y = 0.0
	if player_position.x < 190.0:
		player_position.x = 190.0
		player_velocity.x = maxf(0.0, player_velocity.x)
	elif player_position.x > 1090.0:
		player_position.x = 1090.0
		player_velocity.x = minf(0.0, player_velocity.x)


func _constrain_opponent_to_cage() -> void:
	opponent_position.y = OPPONENT_START.y
	opponent_velocity.y = 0.0
	if opponent_position.x < 190.0:
		opponent_position.x = 190.0
		opponent_velocity.x = maxf(0.0, opponent_velocity.x)
	elif opponent_position.x > 1090.0:
		opponent_position.x = 1090.0
		opponent_velocity.x = minf(0.0, opponent_velocity.x)


func _unhandled_key_input(event: InputEvent) -> void:
	if not (event is InputEventKey):
		return
	var key_event := event as InputEventKey
	if not key_event.pressed or key_event.echo:
		return
	if key_event.keycode == KEY_ESCAPE:
		match screen:
			Screen.FIGHT:
				screen = Screen.PAUSED
			Screen.PAUSED:
				screen = Screen.FIGHT
			Screen.CAREER, Screen.SETTINGS, Screen.RESULT:
				screen = Screen.MAIN_MENU
			_:
				return
		_update_ui()
		queue_redraw()
		return
	if screen != Screen.FIGHT or ai_vs_ai_mode:
		return
	match key_event.keycode:
		KEY_Q:
			_player_left_hook()
		KEY_E:
			_player_right_hook()
		KEY_R:
			_player_front_kick()
		KEY_F:
			_player_rear_kick()


func _input(event: InputEvent) -> void:
	if screen != Screen.FIGHT or ai_vs_ai_mode or not (event is InputEventMouseButton):
		return
	var mouse_event := event as InputEventMouseButton
	if not mouse_event.pressed:
		return
	match mouse_event.button_index:
		MOUSE_BUTTON_LEFT:
			_player_jab()
		MOUSE_BUTTON_RIGHT:
			_player_cross()


func _player_jab() -> void:
	_player_attack(2.2, 0.58, 13.0, 0.24, 0.16, false, 112.0, "JAB", false)


func _player_cross() -> void:
	_player_attack(3.6, 1.08, 24.0, 0.5, 0.34, true, 118.0, "CROSS", false)


func _player_left_hook() -> void:
	_player_attack(3.1, 0.98, 21.0, 0.42, 0.3, false, 106.0, "LEFT HOOK", false)


func _player_right_hook() -> void:
	_player_attack(4.0, 1.2, 28.0, 0.56, 0.4, true, 110.0, "RIGHT HOOK", false)


func _player_front_kick() -> void:
	_player_attack(3.2, 1.08, 23.0, 0.48, 0.32, false, 146.0, "FRONT KICK", true)


func _player_rear_kick() -> void:
	_player_attack(4.8, 1.5, 35.0, 0.66, 0.5, true, 158.0, "REAR KICK", true)


func _draw() -> void:
	draw_rect(Rect2(Vector2.ZERO, size), BG)
	if screen == Screen.FIGHT or screen == Screen.PAUSED:
		if screen_shake_enabled and screen_shake_timer > 0.0:
			var shake_offset := Vector2(
				randf_range(-screen_shake_strength, screen_shake_strength),
				randf_range(-screen_shake_strength, screen_shake_strength) * 0.35
			)
			draw_set_transform(shake_offset)
		_draw_arena()
		if screen_shake_enabled and screen_shake_timer > 0.0:
			draw_set_transform(Vector2.ZERO)
	else:
		_draw_career_backdrop()


func _draw_career_backdrop() -> void:
	draw_rect(Rect2(Vector2(650.0, 0.0), Vector2(630.0, 720.0)), Color("#111115"))
	for i in range(10):
		var x := 690.0 + float(i) * 78.0
		draw_line(Vector2(x, 0.0), Vector2(x - 250.0, 720.0), Color("#25252a"), 1.0)
	draw_circle(Vector2(1000.0, 380.0), 220.0, Color(0.8, 0.06, 0.12, 0.08))
	draw_circle(Vector2(1000.0, 380.0), 180.0, Color("#19191e"))
	draw_circle(Vector2(1000.0, 380.0), 142.0, Color("#202025"))
	draw_arc(Vector2(1000.0, 380.0), 175.0, 0.0, TAU, 96, RED, 3.0)
	draw_arc(Vector2(1000.0, 380.0), 202.0, -0.5, 2.4, 48, Color(RED.r, RED.g, RED.b, 0.34), 2.0)
	draw_circle(Vector2(1000.0, 380.0), 48.0, Color("#28282d"))
	draw_circle(Vector2(1000.0, 380.0), 28.0, Color("#bf7867"))
	draw_line(Vector2(1000.0, 415.0), Vector2(1000.0, 515.0), Color("#f0eeee"), 18.0)
	draw_line(Vector2(1000.0, 445.0), Vector2(950.0, 490.0), Color("#bf7867"), 12.0)
	draw_line(Vector2(1000.0, 445.0), Vector2(1050.0, 490.0), Color("#bf7867"), 12.0)
	draw_line(Vector2(1000.0, 510.0), Vector2(970.0, 575.0), Color("#24242a"), 16.0)
	draw_line(Vector2(1000.0, 510.0), Vector2(1030.0, 575.0), Color("#24242a"), 16.0)
	draw_string(ThemeDB.fallback_font, Vector2(726.0, 620.0), "FIGHT NIGHT / NO EASY OUTS", HORIZONTAL_ALIGNMENT_LEFT, -1.0, 13, TEXT)


func _draw_arena() -> void:
	draw_rect(Rect2(Vector2(0.0, 0.0), Vector2(1280.0, 720.0)), Color("#09090c"))
	for i in range(14):
		var x := 22.0 + float(i) * 94.0
		draw_circle(Vector2(x, 232.0 + float(i % 3) * 13.0), 13.0, Color("#303036"))
		draw_circle(Vector2(x, 232.0 + float(i % 3) * 13.0), 5.0, Color("#c48676"))
	draw_rect(Rect2(Vector2(85.0, 280.0), Vector2(1110.0, 350.0)), Color("#17171c"))
	var fence_color := Color(0.78, 0.77, 0.81, 0.28)
	for x in range(145, 1136, 22):
		draw_line(Vector2(x, 290.0), Vector2(x, 365.0), fence_color, 1.0)
	for y in range(296, 366, 12):
		draw_line(Vector2(145.0, y), Vector2(1135.0, y), fence_color, 1.0)
	for x in range(145, 1100, 36):
		draw_line(Vector2(x, 290.0), Vector2(x + 36.0, 365.0), fence_color, 1.0)
		draw_line(Vector2(x + 36.0, 290.0), Vector2(x, 365.0), fence_color, 1.0)
	for step in range(7):
		var side_t := float(step) / 6.0
		draw_line(Vector2(95.0, 340.0).lerp(Vector2(145.0, 290.0), side_t), Vector2(95.0, 415.0).lerp(Vector2(145.0, 365.0), side_t), fence_color, 1.0)
		draw_line(Vector2(1135.0, 290.0).lerp(Vector2(1185.0, 340.0), side_t), Vector2(1135.0, 365.0).lerp(Vector2(1185.0, 415.0), side_t), fence_color, 1.0)
	draw_line(Vector2(145.0, 290.0), Vector2(1135.0, 290.0), Color("#77747a"), 5.0)
	draw_line(Vector2(95.0, 340.0), Vector2(145.0, 290.0), Color("#77747a"), 5.0)
	draw_line(Vector2(1135.0, 290.0), Vector2(1185.0, 340.0), Color("#77747a"), 5.0)
	for x in range(145, 1136, 165):
		draw_line(Vector2(x, 290.0), Vector2(x, 365.0), Color("#55535a"), 4.0)
	draw_line(Vector2(95.0, 415.0), Vector2(145.0, 365.0), Color("#77747a"), 5.0)
	draw_line(Vector2(1135.0, 365.0), Vector2(1185.0, 415.0), Color("#77747a"), 5.0)
	var ring := PackedVector2Array([
		Vector2(145.0, 365.0), Vector2(1135.0, 365.0), Vector2(1185.0, 415.0),
		Vector2(1185.0, 565.0), Vector2(1135.0, 615.0), Vector2(145.0, 615.0),
		Vector2(95.0, 565.0), Vector2(95.0, 415.0)
	])
	draw_colored_polygon(ring, Color("#27272d"))
	draw_polyline(PackedVector2Array([
		Vector2(95.0, 415.0), Vector2(145.0, 365.0), Vector2(1135.0, 365.0),
		Vector2(1185.0, 415.0), Vector2(1185.0, 565.0), Vector2(1135.0, 615.0),
		Vector2(145.0, 615.0), Vector2(95.0, 565.0), Vector2(95.0, 415.0)
	]), Color("#d7d4d7"), 5.0, true)
	draw_circle(Vector2(640.0, 490.0), 72.0, Color("#1c1c21"))
	draw_arc(Vector2(640.0, 490.0), 72.0, 0.0, TAU, 64, Color("#55545a"), 2.0)
	draw_string(ThemeDB.fallback_font, Vector2(150.0, 354.0), "WHITE CORNER", HORIZONTAL_ALIGNMENT_LEFT, -1.0, 10, TEXT)
	draw_string(ThemeDB.fallback_font, Vector2(1020.0, 354.0), "RED CORNER", HORIZONTAL_ALIGNMENT_RIGHT, -1.0, 10, RED)
	var player_facing := 1.0 if opponent_position.x >= player_position.x else -1.0
	var player_windup_progress := _windup_ease(player_attack_windup, pending_attack_startup)
	var player_attack_extension := _attack_motion(player_strike_animation_timer, 0.30) if not pending_attack_is_kick else 0.0
	var player_is_kicking := pending_attack_is_kick and (player_attack_windup > 0.0 or player_strike_animation_timer > 0.0)
	var player_kick_extension := _kick_motion(player_attack_windup, pending_attack_startup, player_strike_animation_timer, 0.34) if player_is_kicking else 0.0
	var player_attack_name := pending_attack_name
	var opponent_windup_progress := _windup_ease(opponent_windup, opponent_attack_startup)
	var opponent_attack_extension := _attack_motion(opponent_strike_animation_timer, 0.28) if not opponent_attack_is_kick else 0.0
	var opponent_is_kicking := opponent_attack_is_kick and (opponent_windup > 0.0 or opponent_strike_animation_timer > 0.0)
	var opponent_kick_extension := _kick_motion(opponent_windup, opponent_attack_startup, opponent_strike_animation_timer, 0.28) if opponent_is_kicking else 0.0
	var opponent_attack_name := "REAR KICK" if opponent_attack_is_kick else "CROSS"
	_draw_fighter(
		player_position, Color("#f0eeee"), Color("#2a2a30"), Color("#d99a76"), Color("#f6f1e7"),
		player_facing, guarding, player_windup_progress, player_attack_extension, player_is_kicking, player_kick_extension, player_attack_name,
		player_hit_flash, player_flash_color, player_motion_phase, player_velocity.length(), player_face_swelling, player_cut_count
	)
	_draw_fighter(
		opponent_position, Color("#d52635"), Color("#242329"), Color("#be8066"), Color("#f6d8d1"),
		-player_facing, false, opponent_windup_progress, opponent_attack_extension, opponent_is_kicking, opponent_kick_extension, opponent_attack_name,
		opponent_hit_flash, opponent_flash_color, opponent_motion_phase, opponent_velocity.length(), opponent_face_swelling, opponent_cut_count
	)
	if opponent_windup > 0.0:
		draw_arc(opponent_position + Vector2(0.0, -43.0), 30.0, PI, TAU, 32, ACCENT, 3.0)
	for particle in hit_particles:
		var particle_position: Vector2 = particle["position"]
		var particle_velocity: Vector2 = particle["velocity"]
		var particle_lifetime: float = particle["lifetime"]
		var particle_max_lifetime: float = particle["max_lifetime"]
		var particle_size: float = particle["size"]
		var particle_color: Color = particle["color"]
		particle_color.a *= clampf(particle_lifetime / particle_max_lifetime, 0.0, 1.0)
		draw_line(
			particle_position, particle_position - particle_velocity.normalized() * particle_size * 2.5,
			particle_color, maxf(1.0, particle_size * 0.6), true
		)
		draw_circle(particle_position, particle_size, particle_color)
	if feedback_timer > 0.0:
		var feedback_tint := feedback_color
		feedback_tint.a = clampf(feedback_timer / 0.65, 0.0, 1.0)
		draw_string(
			ThemeDB.fallback_font, feedback_position, feedback_text, HORIZONTAL_ALIGNMENT_CENTER,
			180.0, 18, feedback_tint
		)
	draw_rect(Rect2(Vector2(24.0, 641.0), Vector2(650.0, 56.0)), Color("#111115d8"))
	draw_rect(Rect2(Vector2(24.0, 641.0), Vector2(3.0, 56.0)), ACCENT)
	draw_string(ThemeDB.fallback_font, Vector2(40.0, 662.0), "MOVE A / D    HOOKS Q / E    JAB LMB    CROSS RMB", HORIZONTAL_ALIGNMENT_LEFT, 620.0, 12, TEXT)
	draw_string(ThemeDB.fallback_font, Vector2(40.0, 683.0), "FRONT KICK R    REAR KICK F    HOLD W TO BLOCK    ESC PAUSE", HORIZONTAL_ALIGNMENT_LEFT, 620.0, 12, MUTED)


func _draw_fighter(
	center: Vector2,
	shirt: Color,
	shorts: Color,
	skin: Color,
	gloves: Color,
	facing: float,
	is_guarding: bool,
	windup_progress: float,
	attack_extension: float,
	is_kicking: bool,
	kick_extension: float,
	attack_name: String,
	hit_flash: float,
	flash_color: Color,
	motion_phase: float,
	move_speed: float,
	face_swelling: float,
	cut_count: int
) -> void:
	var hurt := hit_flash > 0.0
	var movement_ratio := clampf(move_speed / 250.0, 0.0, 1.0)
	var breathing := sin(motion_phase * 2.2) * 1.5
	var step_bob := absf(sin(motion_phase * 5.2)) * 2.0 * movement_ratio
	var stride := sin(motion_phase * 5.2) * 7.0 * movement_ratio
	var arm_sway := sin(motion_phase * 5.2) * 5.0 * movement_ratio
	var body_center := center + Vector2(-facing * 7.0 if hurt else 0.0, breathing - step_bob)
	var shirt_color := shirt.lerp(flash_color, 0.82 if hurt else 0.0)
	var skin_color := skin.lerp(flash_color, 0.55 if hurt else 0.0)
	var shorts_color := shorts.lerp(flash_color, 0.55 if hurt else 0.0)
	var glove_color := gloves.lerp(flash_color, 0.4 if hurt else 0.0)
	var hip := body_center + Vector2(0.0, 43.0)
	var lead_shoulder := body_center + Vector2(facing * 14.0, -9.0)
	var rear_shoulder := body_center + Vector2(-facing * 14.0, -9.0)
	var lead_elbow := Vector2(facing * 19.0, -4.0 + arm_sway * 0.2)
	var rear_elbow := Vector2(facing * 23.0, -1.0 - arm_sway * 0.2)
	var lead_hand := Vector2(facing * 12.0, -34.0 + arm_sway * 0.2)
	var rear_hand := Vector2(facing * 39.0, -38.0 - arm_sway * 0.2)
	if is_guarding:
		lead_hand = Vector2(facing * 10.0, -40.0)
		rear_hand = Vector2(facing * 37.0, -46.0)
		lead_elbow = Vector2(facing * 10.0, -19.0)
		rear_elbow = Vector2(facing * 23.0, -19.0)
	elif windup_progress > 0.0:
		lead_hand = Vector2(facing * 12.0, -34.0).lerp(Vector2(facing * 10.0, -40.0), windup_progress)
		rear_hand = Vector2(facing * 39.0, -38.0).lerp(Vector2(facing * 37.0, -46.0), windup_progress)
		lead_elbow = Vector2(facing * 19.0, -4.0).lerp(Vector2(facing * 10.0, -19.0), windup_progress)
		rear_elbow = Vector2(facing * 23.0, -1.0).lerp(Vector2(facing * 23.0, -19.0), windup_progress)
		if attack_name == "CROSS" or attack_name == "RIGHT HOOK":
			lead_hand = Vector2(facing * 10.0, -40.0)
			if attack_name == "CROSS":
				rear_hand = Vector2(facing * 39.0, -38.0).lerp(Vector2(facing * 38.0, -27.0), windup_progress)
				rear_elbow = Vector2(facing * 23.0, -1.0).lerp(Vector2(facing * 28.0, -8.0), windup_progress)
			else:
				rear_hand = Vector2(facing * 39.0, -38.0).lerp(Vector2(facing * 38.0, -28.0), windup_progress)
				rear_elbow = Vector2(facing * 23.0, -1.0).lerp(Vector2(facing * 29.0, -8.0), windup_progress)
		elif attack_name == "LEFT HOOK":
			lead_hand = Vector2(facing * 12.0, -34.0).lerp(Vector2(facing * 15.0, -22.0), windup_progress)
			lead_elbow = Vector2(facing * 19.0, -4.0).lerp(Vector2(facing * 27.0, -11.0), windup_progress)
	elif attack_extension > 0.0:
		if attack_name == "CROSS":
			lead_hand = Vector2(facing * 10.0, -40.0)
			rear_hand = Vector2(facing * (39.0 + 36.0 * attack_extension), -28.0 - 5.0 * attack_extension)
			rear_elbow = Vector2(facing * (23.0 + 13.0 * attack_extension), -1.0 - 6.0 * attack_extension)
		elif attack_name == "LEFT HOOK":
			lead_hand = Vector2(facing * (12.0 + 25.0 * attack_extension), -34.0 - 3.0 * attack_extension)
			lead_elbow = Vector2(facing * (19.0 + 9.0 * attack_extension), -4.0 - 4.0 * attack_extension)
			rear_hand = Vector2(facing * 37.0, -46.0)
		elif attack_name == "RIGHT HOOK":
			lead_hand = Vector2(facing * 10.0, -40.0)
			rear_hand = Vector2(facing * (39.0 + 32.0 * attack_extension), -28.0 - 4.0 * attack_extension)
			rear_elbow = Vector2(facing * (23.0 + 14.0 * attack_extension), -1.0 - 5.0 * attack_extension)
		else:
			lead_hand = Vector2(facing * (12.0 + 34.0 * attack_extension), -34.0 - 2.0 * attack_extension)
			lead_elbow = Vector2(facing * (19.0 + 11.0 * attack_extension), -4.0 - 5.0 * attack_extension)
			rear_hand = Vector2(facing * 37.0, -46.0)

	var shadow_points := PackedVector2Array()
	for i in range(16):
		var angle := TAU * float(i) / 16.0
		shadow_points.append(body_center + Vector2(cos(angle) * 30.0, 94.0 + sin(angle) * 8.0))
	draw_colored_polygon(shadow_points, Color(0.02, 0.03, 0.04, 0.38))
	if hurt:
		draw_circle(body_center + Vector2(0.0, 3.0), 43.0, Color(1.0, 0.22, 0.18, 0.13))

	var rear_foot := body_center + Vector2(-facing * 23.0 + stride, 77.0 - absf(stride) * 0.25)
	var lead_foot := body_center + Vector2(facing * 23.0 - stride, 77.0 - absf(stride) * 0.25)
	var is_rear_kicking := is_kicking and attack_name == "REAR KICK"
	if not is_rear_kicking:
		draw_line(hip + Vector2(-facing * 9.0, 8.0), rear_foot, shorts_color, 16.0)
		draw_line(rear_foot, rear_foot + Vector2(-facing * 9.0, 14.0), skin_color, 11.0)
	if not is_kicking:
		draw_line(hip + Vector2(facing * 9.0, 8.0), lead_foot, shorts_color, 16.0)
		draw_line(lead_foot, lead_foot + Vector2(facing * 9.0, 14.0), skin_color, 11.0)
	draw_colored_polygon(PackedVector2Array([
		body_center + Vector2(-25.0, -23.0), body_center + Vector2(22.0, -23.0),
		body_center + Vector2(27.0, 12.0), body_center + Vector2(18.0, 48.0),
		body_center + Vector2(-19.0, 48.0), body_center + Vector2(-27.0, 9.0)
	]), shirt_color)
	draw_polyline(PackedVector2Array([
		body_center + Vector2(-25.0, -23.0), body_center + Vector2(22.0, -23.0),
		body_center + Vector2(27.0, 12.0), body_center + Vector2(18.0, 48.0),
		body_center + Vector2(-19.0, 48.0), body_center + Vector2(-27.0, 9.0),
		body_center + Vector2(-25.0, -23.0)
	]), Color("#111115"), 3.0, true)
	draw_line(body_center + Vector2(-13.0, -15.0), body_center + Vector2(-10.0, 28.0), Color(1.0, 1.0, 1.0, 0.36), 3.0)
	draw_colored_polygon(PackedVector2Array([
		hip + Vector2(-20.0, -1.0), hip + Vector2(20.0, -1.0),
		hip + Vector2(25.0, 20.0), hip + Vector2(6.0, 24.0),
		hip + Vector2(0.0, 17.0), hip + Vector2(-7.0, 24.0),
		hip + Vector2(-24.0, 20.0)
	]), shorts_color)
	draw_line(hip + Vector2(-18.0, 2.0), hip + Vector2(18.0, 2.0), Color("#f1e8cf"), 4.0)
	if is_kicking:
		var kick_side := -1.0 if is_rear_kicking else 1.0
		var kick_hip := hip + Vector2(facing * 9.0 * kick_side, 8.0)
		var kick_knee := body_center + Vector2(facing * lerpf(23.0, 48.0, kick_extension), lerpf(77.0, 25.0, kick_extension))
		var kick_foot := body_center + Vector2(facing * lerpf(23.0, 82.0, kick_extension), lerpf(77.0, 15.0, kick_extension))
		draw_line(kick_hip, kick_knee, Color("#111115"), 20.0, true)
		draw_line(kick_hip, kick_knee, shorts_color, 14.0, true)
		draw_line(kick_knee, kick_foot, Color("#111115"), 18.0, true)
		draw_line(kick_knee, kick_foot, skin_color, 12.0, true)
		draw_line(kick_foot, kick_foot + Vector2(facing * 14.0, -2.0), glove_color, 12.0, true)
	var head := body_center + Vector2(facing * 2.0, -53.0)
	draw_line(body_center + Vector2(0.0, -24.0), head + Vector2(0.0, 15.0), skin_color, 11.0)
	draw_circle(head, 20.0, skin_color)
	draw_arc(head + Vector2(0.0, -3.0), 19.0, PI, TAU, 24, Color("#282126"), 6.0)
	draw_circle(head + Vector2(facing * 8.0, -2.0), 2.2, Color("#182027"))
	draw_line(head + Vector2(facing * 4.0, -7.0), head + Vector2(facing * 12.0, -7.0), Color("#352a29"), 2.0)
	draw_line(head + Vector2(facing * 8.0, 2.0), head + Vector2(facing * 12.0, 6.0), Color("#8c594d"), 2.0)
	draw_line(head + Vector2(facing * 5.0, 11.0), head + Vector2(facing * 11.0, 10.0), Color("#743f3a"), 2.0)
	if face_swelling > 0.0:
		draw_circle(head + Vector2(facing * 4.0, 5.0), 5.0 + face_swelling * 3.0, Color(0.58, 0.12, 0.15, 0.28 * face_swelling))
	var cut_offsets := [Vector2(7.0, -6.0), Vector2(11.0, 2.0), Vector2(2.0, 8.0)]
	for cut_index in range(cut_count):
		var cut_start: Vector2 = head + Vector2(facing * cut_offsets[cut_index].x, cut_offsets[cut_index].y)
		var cut_end := cut_start + Vector2(facing * 4.0, 3.0)
		draw_line(cut_start, cut_end, Color("#4b1018"), 3.0)
		draw_line(cut_start + Vector2(facing, 0.0), cut_end - Vector2(facing, 0.0), Color("#a8202b"), 1.0)
	_draw_fighter_arm(rear_shoulder, rear_elbow, rear_hand, skin_color, glove_color)
	_draw_fighter_arm(lead_shoulder, lead_elbow, lead_hand, skin_color, glove_color)


func _ease_in_out(value: float) -> float:
	var t := clampf(value, 0.0, 1.0)
	return t * t * (3.0 - 2.0 * t)


func _windup_ease(remaining: float, duration: float) -> float:
	if remaining <= 0.0 or duration <= 0.0:
		return 0.0
	return _ease_in_out(1.0 - remaining / duration)


func _attack_motion(remaining: float, duration: float) -> float:
	if remaining <= 0.0 or duration <= 0.0:
		return 0.0
	var progress := clampf(1.0 - remaining / duration, 0.0, 1.0)
	return 0.5 - cos(progress * TAU) * 0.5


func _kick_motion(windup_remaining: float, windup_duration: float, strike_remaining: float, strike_duration: float) -> float:
	if windup_remaining > 0.0 and windup_duration > 0.0:
		return 0.36 * _windup_ease(windup_remaining, windup_duration)
	if strike_remaining <= 0.0 or strike_duration <= 0.0:
		return 0.0
	var progress := clampf(1.0 - strike_remaining / strike_duration, 0.0, 1.0)
	if progress < 0.28:
		return lerpf(0.36, 1.0, _ease_in_out(progress / 0.28))
	return lerpf(1.0, 0.0, _ease_in_out((progress - 0.28) / 0.72))


func _draw_fighter_arm(shoulder: Vector2, elbow_offset: Vector2, wrist_offset: Vector2, skin: Color, glove: Color) -> void:
	var elbow := shoulder + elbow_offset
	var wrist := shoulder + wrist_offset
	var fist := wrist + Vector2(5.0 if wrist_offset.x > 0.0 else -5.0, 2.0)
	draw_line(shoulder, elbow, Color("#111115"), 24.0, true)
	draw_line(shoulder, elbow, skin, 18.0, true)
	draw_circle(elbow, 10.0, skin)
	draw_line(elbow, wrist, Color("#111115"), 20.0, true)
	draw_line(elbow, wrist, skin, 14.0, true)
	draw_line(wrist, fist, Color("#111115"), 22.0, true)
	draw_line(wrist, fist, glove, 18.0, true)
	draw_circle(fist, 10.0, glove)


func _apply_face_damage(player_is_victim: bool, damage: float, cut_chance: float) -> void:
	if player_is_victim:
		player_face_swelling = minf(1.0, player_face_swelling + 0.12 + damage * 0.012)
		if player_cut_count < 3 and randf() < cut_chance:
			player_cut_count += 1
	else:
		opponent_face_swelling = minf(1.0, opponent_face_swelling + 0.12 + damage * 0.012)
		if opponent_cut_count < 3 and randf() < cut_chance:
			opponent_cut_count += 1


func _create_ui() -> void:
	var title := _make_label(self, "CAGEBOUND", Vector2(48.0, 32.0), Vector2(420.0, 54.0), 32, ACCENT)
	title.add_theme_font_size_override("font_size", 32)
	_make_label(self, "FIGHT WEEK  /  EARN YOUR SHOT", Vector2(50.0, 83.0), Vector2(500.0, 28.0), 13, MUTED)

	main_menu_panel = _make_panel(self, Vector2(48.0, 138.0), Vector2(530.0, 540.0), PANEL)
	_make_label(main_menu_panel, "YOUR NEXT FIGHT IS PERSONAL", Vector2(28.0, 26.0), Vector2(470.0, 34.0), 19, TEXT)
	_make_label(main_menu_panel, "Train. Take the fight. Settle the score.", Vector2(30.0, 72.0), Vector2(465.0, 42.0), 13, MUTED)
	_make_button(main_menu_panel, "CAREER  /  CAMP & PROMOTIONS", Vector2(30.0, 137.0), Vector2(470.0, 54.0), _open_career, true)
	_make_button(main_menu_panel, "EXHIBITION  /  QUICK FIGHT", Vector2(30.0, 204.0), Vector2(470.0, 54.0), _start_quick_fight)
	_make_button(main_menu_panel, "AI VS AI  /  WATCH A FIGHT", Vector2(30.0, 271.0), Vector2(470.0, 54.0), _start_ai_showcase)
	_make_button(main_menu_panel, "SETTINGS", Vector2(30.0, 338.0), Vector2(470.0, 48.0), _open_settings)
	_make_button(main_menu_panel, "QUIT", Vector2(30.0, 398.0), Vector2(470.0, 42.0), _quit_game)
	_make_label(main_menu_panel, "MOVE A / D    HOOKS Q / E    JAB LMB    CROSS RMB\nFRONT KICK R    REAR KICK F    HOLD W TO BLOCK", Vector2(30.0, 462.0), Vector2(470.0, 68.0), 12, MUTED)

	main_menu_board = _make_panel(self, Vector2(620.0, 138.0), Vector2(612.0, 540.0), Color("#151519e8"))
	_make_label(main_menu_board, "NO SHORTCUTS", Vector2(28.0, 24.0), Vector2(500.0, 34.0), 22, ACCENT)
	_make_label(main_menu_board, "One bad read can change the whole fight.", Vector2(30.0, 77.0), Vector2(540.0, 28.0), 15, TEXT)
	_make_label(main_menu_board, "Fight a career, jump into an exhibition, or watch two adaptive AIs test their styles.", Vector2(30.0, 114.0), Vector2(540.0, 60.0), 13, MUTED)
	_make_label(main_menu_board, "FIGHT WEEK NOTES", Vector2(30.0, 205.0), Vector2(420.0, 28.0), 12, ACCENT)
	_make_label(main_menu_board, "Local cards lead to regional scouts, then a shot at the Apex Championship. Each promotion brings a new opponent, a new crowd, and a new story.", Vector2(30.0, 244.0), Vector2(540.0, 110.0), 16, TEXT)
	_make_label(main_menu_board, "NO EASY WINS. NO SAFE REMATCHES.", Vector2(30.0, 433.0), Vector2(540.0, 44.0), 12, MUTED)

	career_panel = _make_panel(self, Vector2(48.0, 128.0), Vector2(550.0, 550.0), PANEL)
	_make_label(career_panel, "FIGHT CAMP / BUILD YOUR WEAPON", Vector2(24.0, 20.0), Vector2(490.0, 36.0), 19, TEXT)
	career_summary = _make_label(career_panel, "", Vector2(26.0, 64.0), Vector2(490.0, 72.0), 14, TEXT)
	selected_promotion_label = _make_label(career_panel, "", Vector2(26.0, 143.0), Vector2(490.0, 54.0), 13, ACCENT)
	_make_label(career_panel, "CAMP WORK  /  $50 EACH", Vector2(26.0, 207.0), Vector2(460.0, 22.0), 12, MUTED)
	_make_button(career_panel, "MMA DRILLS  + TECHNIQUE", Vector2(26.0, 237.0), Vector2(490.0, 43.0), _train.bind("technique"))
	_make_button(career_panel, "STRENGTH  + POWER", Vector2(26.0, 290.0), Vector2(490.0, 43.0), _train.bind("power"))
	_make_button(career_panel, "ROADWORK  + CONDITIONING", Vector2(26.0, 343.0), Vector2(490.0, 43.0), _train.bind("conditioning"))
	training_message = _make_label(career_panel, "Choose a session, then pick your promotion.", Vector2(26.0, 394.0), Vector2(490.0, 37.0), 12, MUTED)
	_make_button(career_panel, "TAKE THE FIGHT", Vector2(26.0, 442.0), Vector2(490.0, 48.0), _start_career_bout, true)
	_make_button(career_panel, "BACK TO MAIN MENU", Vector2(26.0, 501.0), Vector2(490.0, 36.0), _return_to_main_menu)

	career_board = _make_panel(self, Vector2(620.0, 128.0), Vector2(612.0, 550.0), Color("#151519e8"))
	_make_label(career_board, "PROMOTION DESK / MATCHMAKER", Vector2(26.0, 20.0), Vector2(550.0, 34.0), 18, ACCENT)
	career_story_label = _make_label(career_board, "", Vector2(28.0, 68.0), Vector2(552.0, 86.0), 14, TEXT)
	career_news_label = _make_label(career_board, "", Vector2(28.0, 164.0), Vector2(552.0, 68.0), 12, MUTED)
	_make_label(career_board, "OPEN CONTRACTS", Vector2(28.0, 246.0), Vector2(500.0, 24.0), 12, ACCENT)
	for index in range(PROMOTION_NAMES.size()):
		var promotion_button := _make_button(
			career_board, "", Vector2(28.0, 281.0 + float(index) * 67.0), Vector2(552.0, 55.0),
			_select_promotion.bind(index)
		)
		promotion_buttons.append(promotion_button)
	_make_label(career_board, "Wins open new fight cards. Earlier promotions stay open.", Vector2(28.0, 493.0), Vector2(550.0, 30.0), 12, MUTED)

	settings_panel = _make_panel(self, Vector2(320.0, 132.0), Vector2(640.0, 540.0), PANEL)
	_make_label(settings_panel, "FIGHTER SETTINGS", Vector2(30.0, 24.0), Vector2(500.0, 36.0), 24, TEXT)
	_make_label(settings_panel, "Set your fight-night presentation. Changes save automatically.", Vector2(32.0, 74.0), Vector2(570.0, 30.0), 13, MUTED)
	fullscreen_button = _make_button(settings_panel, "", Vector2(32.0, 120.0), Vector2(576.0, 50.0), _toggle_fullscreen)
	screen_shake_button = _make_button(settings_panel, "", Vector2(32.0, 183.0), Vector2(576.0, 50.0), _toggle_screen_shake)
	show_fps_button = _make_button(settings_panel, "", Vector2(32.0, 246.0), Vector2(576.0, 50.0), _toggle_fps)
	sound_button = _make_button(settings_panel, "", Vector2(32.0, 309.0), Vector2(576.0, 50.0), _toggle_sound)
	_make_label(settings_panel, "A / D MOVE    Q LEFT HOOK    E RIGHT HOOK    LMB JAB    RMB CROSS\nR FRONT KICK    F REAR KICK    HOLD W TO BLOCK    ESC PAUSE", Vector2(32.0, 379.0), Vector2(576.0, 58.0), 12, TEXT)
	_make_button(settings_panel, "BACK TO MAIN MENU", Vector2(32.0, 460.0), Vector2(576.0, 48.0), _close_settings, true)

	pause_panel = _make_panel(self, Vector2(400.0, 204.0), Vector2(480.0, 340.0), PANEL)
	_make_label(pause_panel, "TIME OUT", Vector2(28.0, 26.0), Vector2(420.0, 40.0), 24, TEXT)
	_make_label(pause_panel, "Breathe. The fight is still yours.", Vector2(30.0, 81.0), Vector2(420.0, 26.0), 13, MUTED)
	_make_button(pause_panel, "RESUME  /  ESC", Vector2(28.0, 137.0), Vector2(424.0, 54.0), _resume_bout, true)
	_make_button(pause_panel, "END BOUT  /  MAIN MENU", Vector2(28.0, 209.0), Vector2(424.0, 48.0), _end_bout_to_menu)

	fight_hud = _make_panel(self, Vector2(28.0, 22.0), Vector2(1224.0, 112.0), Color("#111115e8"))
	player_name_label = _make_label(fight_hud, "MAYA CRUZ", Vector2(22.0, 12.0), Vector2(350.0, 28.0), 16, TEXT)
	opponent_name_label = _make_label(fight_hud, "LEO VARGA", Vector2(850.0, 12.0), Vector2(350.0, 28.0), 16, TEXT)
	opponent_name_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	player_health_fill = _make_health_bar(fight_hud, Vector2(22.0, 52.0), Vector2(430.0, 15.0), HEALTH)
	opponent_health_fill = _make_health_bar(fight_hud, Vector2(772.0, 52.0), Vector2(430.0, 15.0), RED)
	player_stamina_fill = _make_health_bar(fight_hud, Vector2(22.0, 78.0), Vector2(430.0, 7.0), ACCENT)
	_make_label(fight_hud, "STAMINA", Vector2(22.0, 88.0), Vector2(80.0, 15.0), 9, MUTED)
	fight_timer_label = _make_label(fight_hud, "ROUND 1 / 3  01:00", Vector2(470.0, 32.0), Vector2(285.0, 26.0), 15, ACCENT)
	fight_timer_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	fight_message = _make_label(fight_hud, "LIVE FIGHT NIGHT", Vector2(470.0, 66.0), Vector2(285.0, 22.0), 11, MUTED)
	fight_message.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER

	result_panel = _make_panel(self, Vector2(320.0, 195.0), Vector2(640.0, 340.0), PANEL)
	result_title = _make_label(result_panel, "", Vector2(32.0, 32.0), Vector2(496.0, 52.0), 28, ACCENT)
	result_details = _make_label(result_panel, "", Vector2(34.0, 100.0), Vector2(570.0, 150.0), 16, TEXT)
	result_button = _make_button(result_panel, "CONTINUE", Vector2(32.0, 260.0), Vector2(576.0, 48.0), _return_from_result, true)
	fps_label = _make_label(self, "FPS --", Vector2(1110.0, 8.0), Vector2(140.0, 22.0), 12, MUTED)
	fps_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	var version := str(ProjectSettings.get_setting("application/config/version", "0.0.7")).trim_prefix("v")
	build_label = _make_label(self, "BUILD v%s" % version, Vector2(1080.0, 683.0), Vector2(170.0, 20.0), 11, MUTED)
	build_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	for hud_label in [player_name_label, opponent_name_label, fight_timer_label, fight_message, fps_label, build_label]:
		hud_label.autowrap_mode = TextServer.AUTOWRAP_OFF
		hud_label.clip_text = true
		hud_label.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	opponent_name_label.add_theme_font_size_override("font_size", 13)
	_update_settings_buttons()


func _make_label(parent: Control, content: String, position: Vector2, label_size: Vector2, font_size: int, color: Color) -> Label:
	var label := Label.new()
	label.text = content
	label.position = position
	label.size = label_size
	label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	label.clip_text = false
	label.text_overrun_behavior = TextServer.OVERRUN_NO_TRIMMING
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
	style.border_color = Color("#4b2b30")
	style.set_border_width_all(1)
	style.set_corner_radius_all(4)
	panel.add_theme_stylebox_override("panel", style)
	var accent_line := ColorRect.new()
	accent_line.position = Vector2(12.0, 0.0)
	accent_line.size = Vector2(maxf(0.0, panel_size.x - 24.0), 2.0)
	accent_line.color = ACCENT
	accent_line.mouse_filter = Control.MOUSE_FILTER_IGNORE
	panel.add_child(accent_line)
	parent.add_child(panel)
	return panel


func _make_button(parent: Control, caption: String, position: Vector2, button_size: Vector2, callback: Callable, primary := false) -> Button:
	var button := Button.new()
	button.text = caption
	button.position = position
	button.size = button_size
	button.focus_mode = Control.FOCUS_ALL
	button.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	button.clip_text = true
	button.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	button.add_theme_font_size_override("font_size", 14)
	button.add_theme_color_override("font_color", TEXT)
	button.add_theme_color_override("font_hover_color", TEXT)
	var normal := StyleBoxFlat.new()
	normal.bg_color = ACCENT if primary else PANEL_LIGHT
	normal.border_color = Color("#713038") if primary else Color("#39393f")
	normal.set_border_width_all(1)
	normal.set_corner_radius_all(4)
	var hover := normal.duplicate() as StyleBoxFlat
	hover.bg_color = Color("#ff4653") if primary else Color("#363136")
	hover.border_color = Color("#ff626c")
	var pressed := hover.duplicate() as StyleBoxFlat
	pressed.bg_color = Color("#bb1e2b")
	button.add_theme_stylebox_override("normal", normal)
	button.add_theme_stylebox_override("hover", hover)
	button.add_theme_stylebox_override("pressed", pressed)
	button.pressed.connect(callback)
	parent.add_child(button)
	return button


func _make_health_bar(parent: Control, position: Vector2, bar_size: Vector2, fill_color: Color) -> ColorRect:
	var background := ColorRect.new()
	background.position = position
	background.size = bar_size
	background.color = Color("#35353b")
	parent.add_child(background)
	var fill := ColorRect.new()
	fill.position = position
	fill.size = bar_size
	fill.color = fill_color
	parent.add_child(fill)
	return fill


func _update_ui() -> void:
	if not is_instance_valid(main_menu_panel):
		return
	var available_promotion := _highest_unlocked_promotion()
	if selected_promotion > available_promotion:
		selected_promotion = available_promotion
	career_summary.text = "RECORD  %d - %d - %d     PURSE  $%d\nTECHNIQUE  %d     POWER  %d     CONDITIONING  %d" % [
		wins, losses, draws, cash, stats["technique"], stats["power"], stats["conditioning"]
	]
	selected_promotion_label.text = "NEXT: %s\nOpponent: %s" % [
		PROMOTION_NAMES[selected_promotion], PROMOTION_OPPONENTS[selected_promotion]
	]
	var career_chapter := "FIRST CARD: Prove your game holds up under pressure."
	if wins == 1:
		career_chapter = "ONE WIN DOWN: One more gets Northstar's attention."
	elif wins >= 5:
		career_chapter = "APEX CONTENDER: Every bout now carries title stakes."
	elif wins >= 2:
		career_chapter = "NORTHSTAR SIGNED: Put together a complete performance."
	career_story_label.text = "%s\n%s" % [PROMOTION_STORIES[selected_promotion], career_chapter]
	career_news_label.text = "LATEST // %s\nNEXT CARD // %s" % [
		career_news, PROMOTION_NEWS[selected_promotion]
	]
	for index in range(promotion_buttons.size()):
		var unlocked: bool = wins >= int(PROMOTION_UNLOCK_WINS[index])
		var selected: bool = selected_promotion == index
		if not unlocked:
			promotion_buttons[index].text = "%s   /   LOCKED AT %d WINS" % [PROMOTION_NAMES[index], PROMOTION_UNLOCK_WINS[index]]
		else:
			promotion_buttons[index].text = "%s   /   %s\nNEXT OPPONENT: %s" % [
				PROMOTION_NAMES[index], "SELECTED" if selected else "AVAILABLE", PROMOTION_OPPONENTS[index]
			]
		promotion_buttons[index].disabled = not unlocked
	main_menu_panel.visible = screen == Screen.MAIN_MENU
	main_menu_board.visible = screen == Screen.MAIN_MENU
	career_panel.visible = screen == Screen.CAREER
	career_board.visible = screen == Screen.CAREER
	settings_panel.visible = screen == Screen.SETTINGS
	pause_panel.visible = screen == Screen.PAUSED
	fight_hud.visible = screen == Screen.FIGHT or screen == Screen.PAUSED
	result_panel.visible = screen == Screen.RESULT
	fps_label.visible = show_fps
	result_button.text = "BACK TO CAREER" if is_career_bout else "BACK TO MAIN MENU"
	_update_settings_buttons()
	if screen == Screen.FIGHT or screen == Screen.PAUSED:
		_update_fight_hud()


func _update_fight_hud() -> void:
	if not is_instance_valid(player_health_fill):
		return
	player_name_label.text = "%s  %03d" % [
		"MAYA CRUZ [AI]" if ai_vs_ai_mode else "MAYA CRUZ", int(ceil(player_health))
	]
	opponent_name_label.text = "%s  /  %s  %03d" % [
		current_opponent_name.to_upper(), current_opponent_style.to_upper(), int(ceil(opponent_health))
	]
	player_health_fill.size.x = 430.0 * player_health / 100.0
	opponent_health_fill.size.x = 430.0 * opponent_health / 100.0
	player_stamina_fill.size.x = 430.0 * player_stamina / _max_stamina()
	var seconds_remaining := int(ceil(bout_time))
	fight_timer_label.text = "ROUND %d / %d  %02d:%02d" % [
		bout_round, ROUND_COUNT, seconds_remaining / 60, seconds_remaining % 60
	]


func _show_combat_feedback(message: String, position: Vector2, color: Color) -> void:
	feedback_text = message
	feedback_position = position
	feedback_color = color
	feedback_timer = 0.65


func _spawn_particles(origin: Vector2, direction: Vector2, tint: Color, amount: int, speed_scale: float) -> void:
	var base_direction := direction.normalized()
	if base_direction == Vector2.ZERO:
		base_direction = Vector2.RIGHT
	for i in range(amount):
		var velocity := base_direction.rotated(randf_range(-1.05, 1.05)) * randf_range(70.0, 170.0) * speed_scale
		var lifetime := randf_range(0.18, 0.42)
		hit_particles.append({
			"position": origin,
			"velocity": velocity,
			"lifetime": lifetime,
			"max_lifetime": lifetime,
			"size": randf_range(2.0, 4.5),
			"color": tint
		})


func _update_particles(delta: float) -> void:
	for index in range(hit_particles.size() - 1, -1, -1):
		var particle: Dictionary = hit_particles[index]
		var lifetime: float = particle["lifetime"] - delta
		if lifetime <= 0.0:
			hit_particles.remove_at(index)
			continue
		var velocity: Vector2 = particle["velocity"]
		velocity.y += 240.0 * delta
		particle["position"] = Vector2(particle["position"]) + velocity * delta
		particle["velocity"] = velocity
		particle["lifetime"] = lifetime
		hit_particles[index] = particle


func _open_career() -> void:
	screen = Screen.CAREER
	_update_ui()


func _open_settings() -> void:
	settings_return_screen = Screen.MAIN_MENU
	screen = Screen.SETTINGS
	_update_ui()


func _close_settings() -> void:
	screen = settings_return_screen
	_update_ui()


func _toggle_fullscreen() -> void:
	is_fullscreen = not is_fullscreen
	DisplayServer.window_set_mode(
		DisplayServer.WINDOW_MODE_FULLSCREEN if is_fullscreen else DisplayServer.WINDOW_MODE_WINDOWED
	)
	_save_settings()
	_update_ui()


func _toggle_screen_shake() -> void:
	screen_shake_enabled = not screen_shake_enabled
	_save_settings()
	_update_settings_buttons()


func _toggle_fps() -> void:
	show_fps = not show_fps
	_save_settings()
	_update_ui()


func _toggle_sound() -> void:
	sound_enabled = not sound_enabled
	_save_settings()
	_update_settings_buttons()


func _update_settings_buttons() -> void:
	if is_instance_valid(fullscreen_button):
		fullscreen_button.text = "DISPLAY MODE: FULLSCREEN" if is_fullscreen else "DISPLAY MODE: WINDOWED"
		screen_shake_button.text = "IMPACT CAMERA SHAKE: ON" if screen_shake_enabled else "IMPACT CAMERA SHAKE: OFF"
		show_fps_button.text = "FPS COUNTER: ON" if show_fps else "FPS COUNTER: OFF"
		sound_button.text = "SOUND EFFECTS: ON" if sound_enabled else "SOUND EFFECTS: OFF"


func _load_settings() -> void:
	if not FileAccess.file_exists("user://settings.cfg"):
		return
	var settings := ConfigFile.new()
	var error := settings.load("user://settings.cfg")
	if error != OK:
		push_error("Could not load settings: %s" % error_string(error))
		return
	is_fullscreen = bool(settings.get_value("display", "fullscreen", false))
	screen_shake_enabled = bool(settings.get_value("combat", "screen_shake", true))
	show_fps = bool(settings.get_value("display", "show_fps", true))
	sound_enabled = bool(settings.get_value("audio", "sound_effects", true))
	if is_fullscreen:
		DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_FULLSCREEN)


func _save_settings() -> void:
	var settings := ConfigFile.new()
	settings.set_value("display", "fullscreen", is_fullscreen)
	settings.set_value("display", "show_fps", show_fps)
	settings.set_value("combat", "screen_shake", screen_shake_enabled)
	settings.set_value("audio", "sound_effects", sound_enabled)
	var error := settings.save("user://settings.cfg")
	if error != OK:
		push_error("Could not save settings: %s" % error_string(error))


func _select_promotion(index: int) -> void:
	if index < 0 or index >= PROMOTION_NAMES.size() or wins < PROMOTION_UNLOCK_WINS[index]:
		return
	selected_promotion = index
	_save_career()
	_update_ui()


func _highest_unlocked_promotion() -> int:
	var highest := 0
	for index in range(PROMOTION_UNLOCK_WINS.size()):
		if wins >= PROMOTION_UNLOCK_WINS[index]:
			highest = index
	return highest


func _start_career_bout() -> void:
	is_career_bout = true
	ai_vs_ai_mode = false
	current_opponent_name = PROMOTION_OPPONENTS[selected_promotion]
	current_opponent_style = ["Technical boxer", "Counter kickboxer", "Pressure striker"][selected_promotion]
	opponent_damage_bonus = float(selected_promotion) * 0.65
	opponent_kick_chance = 0.2 + float(selected_promotion) * 0.12
	opponent_attack_chance = 0.34 + float(selected_promotion) * 0.04
	_start_bout()


func _start_quick_fight() -> void:
	is_career_bout = false
	ai_vs_ai_mode = false
	var opponent_index := randi_range(0, EXHIBITION_OPPONENTS.size() - 1)
	current_opponent_name = EXHIBITION_OPPONENTS[opponent_index]
	current_opponent_style = EXHIBITION_STYLES[opponent_index]
	opponent_damage_bonus = [0.0, 0.3, 0.6][opponent_index]
	opponent_kick_chance = [0.15, 0.28, 0.62][opponent_index]
	opponent_attack_chance = [0.34, 0.42, 0.37][opponent_index]
	_start_bout()


func _start_ai_showcase() -> void:
	is_career_bout = false
	ai_vs_ai_mode = true
	var opponent_index := randi_range(0, EXHIBITION_OPPONENTS.size() - 1)
	current_opponent_name = EXHIBITION_OPPONENTS[opponent_index]
	current_opponent_style = EXHIBITION_STYLES[opponent_index]
	opponent_damage_bonus = [0.0, 0.3, 0.6][opponent_index]
	opponent_kick_chance = [0.15, 0.28, 0.62][opponent_index]
	opponent_attack_chance = [0.34, 0.42, 0.37][opponent_index]
	_start_bout()


func _resume_bout() -> void:
	screen = Screen.FIGHT
	_update_ui()


func _end_bout_to_menu() -> void:
	screen = Screen.MAIN_MENU
	hit_particles.clear()
	_update_ui()
	queue_redraw()


func _return_to_main_menu() -> void:
	screen = Screen.MAIN_MENU
	_update_ui()
	queue_redraw()


func _return_from_result() -> void:
	screen = Screen.CAREER if is_career_bout else Screen.MAIN_MENU
	_update_ui()
	queue_redraw()


func _quit_game() -> void:
	get_tree().quit()


func _trigger_screen_shake(strength: float) -> void:
	if not screen_shake_enabled:
		return
	screen_shake_timer = 0.12
	screen_shake_strength = maxf(screen_shake_strength, strength)


func _train(attribute: String) -> void:
	if cash < TRAINING_COST:
		training_message.text = "Not enough cash. Career bouts earn a purse; exhibitions do not."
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
	career_news = "CAMP: Maya worked on %s. The next bout will test it." % attribute
	_save_career()
	_update_ui()


func _start_bout() -> void:
	screen = Screen.FIGHT
	player_health = 100.0
	opponent_health = 100.0
	player_stamina = _max_stamina()
	bout_time = ROUND_LENGTH
	bout_round = 1
	round_break_timer = 0.0
	player_cooldown = 0.0
	player_recovery = 0.0
	player_attack_windup = 0.0
	pending_attack_damage = 0.0
	pending_attack_heavy = false
	pending_attack_range = 112.0
	pending_attack_name = "JAB"
	pending_attack_is_kick = false
	player_hitstun = 0.0
	opponent_hitstun = 0.0
	player_hit_flash = 0.0
	opponent_hit_flash = 0.0
	player_face_swelling = 0.0
	opponent_face_swelling = 0.0
	player_cut_count = 0
	opponent_cut_count = 0
	opponent_cooldown = 0.0
	opponent_windup = 0.0
	opponent_attack_startup = 0.52
	opponent_attack_is_kick = false
	player_strike_animation_timer = 0.0
	opponent_strike_animation_timer = 0.0
	hitstop_timer = 0.0
	screen_shake_timer = 0.0
	screen_shake_strength = 0.0
	feedback_timer = 0.0
	feedback_text = ""
	player_velocity = Vector2.ZERO
	opponent_velocity = Vector2.ZERO
	player_motion_phase = 0.0
	opponent_motion_phase = 0.0
	opponent_strafe_timer = 0.0
	player_ai_decision_timer = 0.0
	player_ai_move_direction = 0.0
	player_ai_guard_timer = 0.0
	hit_particles.clear()
	player_position = PLAYER_START
	opponent_position = OPPONENT_START
	guarding = false
	fight_timer_label.text = "ROUND 1 / 3  60"
	fight_message.text = "AI VS AI  /  WATCHING" if ai_vs_ai_mode else "3 ROUNDS  /  CLEAN WORK"
	_update_ui()
	queue_redraw()


func _begin_next_round() -> void:
	bout_round += 1
	bout_time = ROUND_LENGTH
	round_break_timer = ROUND_BREAK_LENGTH
	player_stamina = minf(_max_stamina(), player_stamina + _max_stamina() * 0.32)
	player_cooldown = 0.0
	player_recovery = 0.0
	player_attack_windup = 0.0
	opponent_cooldown = 0.8
	opponent_windup = 0.0
	player_hitstun = 0.0
	opponent_hitstun = 0.0
	player_hit_flash = 0.0
	opponent_hit_flash = 0.0
	player_strike_animation_timer = 0.0
	opponent_strike_animation_timer = 0.0
	hitstop_timer = 0.0
	player_velocity = Vector2.ZERO
	opponent_velocity = Vector2.ZERO
	player_position = PLAYER_START
	opponent_position = OPPONENT_START
	guarding = false
	hit_particles.clear()
	feedback_timer = 0.0
	fight_message.text = "ROUND %d  /  CORNER BREAK" % bout_round
	_update_fight_hud()
	queue_redraw()


func _player_attack(
	base_damage: float,
	cooldown: float,
	stamina_cost: float,
	recovery: float,
	startup: float,
	is_heavy: bool,
	attack_range: float,
	attack_name: String,
	is_kick: bool
) -> void:
	if round_break_timer > 0.0:
		return
	if not ai_vs_ai_mode and Input.is_key_pressed(KEY_W):
		fight_message.text = "Release guard before striking."
		return
	if player_hitstun > 0.0:
		fight_message.text = "You're stunned. Recover first."
		return
	if player_cooldown > 0.0 or player_attack_windup > 0.0:
		return
	if player_stamina < stamina_cost:
		fight_message.text = "You're gassed. Make space and recover."
		return
	player_stamina -= stamina_cost
	player_cooldown = cooldown
	player_recovery = startup + recovery
	player_attack_windup = startup
	pending_attack_damage = base_damage
	pending_attack_heavy = is_heavy
	pending_attack_range = attack_range
	pending_attack_name = attack_name
	pending_attack_is_kick = is_kick
	pending_attack_startup = startup
	fight_message.text = "%s WIND-UP" % attack_name
	if is_kick:
		_play_sound(kick_sound, randf_range(0.94, 1.06))
	elif is_heavy:
		_play_sound(cross_sound, randf_range(0.94, 1.06))
	else:
		_play_sound(jab_sound, randf_range(0.94, 1.06))


func _resolve_player_attack() -> void:
	if screen != Screen.FIGHT:
		return
	player_strike_animation_timer = 0.34 if pending_attack_is_kick else 0.30
	var punch_direction := Vector2(1.0 if opponent_position.x >= player_position.x else -1.0, -0.08).normalized()
	var attack_origin := player_position + Vector2(punch_direction.x * 47.0, 20.0 if pending_attack_is_kick else -39.0)
	_spawn_particles(attack_origin, punch_direction, ACCENT, 5, 0.65)
	if absf(player_position.x - opponent_position.x) > pending_attack_range:
		fight_message.text = "%s WHIFF  /  RECOVER" % pending_attack_name
		_show_combat_feedback("WHIFF", player_position + Vector2(0.0, -104.0), RED)
		return
	var damage := pending_attack_damage + float(stats["technique"]) * 0.18 + float(stats["power"]) * 0.12
	var was_counter := opponent_windup > 0.0
	if was_counter:
		damage *= 1.2
		opponent_windup = 0.0
		opponent_cooldown = 0.72
	opponent_health = maxf(0.0, opponent_health - damage)
	_play_sound(impact_sound, randf_range(0.94, 1.06))
	var knockback := (opponent_position - player_position).normalized()
	if knockback == Vector2.ZERO:
		knockback = Vector2(punch_direction.x, 0.0)
	opponent_velocity += knockback * (170.0 if pending_attack_heavy else 110.0)
	opponent_hit_flash = 0.24
	opponent_flash_color = Color("#fff6f5")
	opponent_hitstun = 0.28 if pending_attack_heavy else 0.18
	if not pending_attack_is_kick:
		var cut_chance := 0.42 if pending_attack_name.contains("HOOK") else (0.28 if pending_attack_name == "CROSS" else 0.16)
		_apply_face_damage(false, damage, cut_chance)
	opponent_position += (opponent_position - player_position).normalized() * (16.0 if pending_attack_heavy else 10.0)
	_constrain_opponent_to_cage()
	_spawn_particles((player_position + opponent_position) * 0.5 + Vector2(0.0, -42.0), punch_direction, RED, 11, 1.15)
	fight_message.text = "COUNTER" if was_counter else pending_attack_name
	_show_combat_feedback("COUNTER" if was_counter else "CLEAN HIT", opponent_position + Vector2(0.0, -104.0), RED)
	hitstop_timer = 0.045
	_trigger_screen_shake(4.0)
	if opponent_health <= 0.0:
		_finish_bout()


func _finish_bout() -> void:
	if screen != Screen.FIGHT:
		return
	var is_draw := is_equal_approx(player_health, opponent_health)
	var is_win := player_health > opponent_health
	if is_career_bout:
		var previous_highest_promotion := _highest_unlocked_promotion()
		if is_draw:
			draws += 1
			var draw_purse: int = PROMOTION_DRAW_PURSES[selected_promotion]
			cash += draw_purse
			result_title.text = "DRAW  /  BACK TO CAMP"
			result_title.add_theme_color_override("font_color", ACCENT)
			result_details.text = "Neither fighter earned the decision. You received $%d.\nCareer record: %d - %d - %d\nThe coaches want a rematch camp before the next card." % [draw_purse, wins, losses, draws]
			career_news = "DRAW: Maya and %s split the rounds. The rematch is already being discussed." % current_opponent_name
		elif is_win:
			wins += 1
			var win_purse: int = PROMOTION_WIN_PURSES[selected_promotion]
			cash += win_purse
			result_title.text = "VICTORY  /  NEXT UP"
			result_title.add_theme_color_override("font_color", ACCENT)
			result_details.text = "Maya defeated %s and earned $%d.\nCareer record: %d - %d - %d\nYour performance is changing the conversation." % [current_opponent_name, win_purse, wins, losses, draws]
			career_news = "UPSET: Maya beat %s at %s. The next contract is closer." % [current_opponent_name, PROMOTION_NAMES[selected_promotion]]
		else:
			losses += 1
			var loss_purse: int = PROMOTION_LOSS_PURSES[selected_promotion]
			cash += loss_purse
			result_title.text = "DEFEAT  /  BACK TO CAMP"
			result_title.add_theme_color_override("font_color", RED)
			result_details.text = "%s took the decision. You still earned $%d.\nCareer record: %d - %d - %d\nThe road gets tougher. Regroup and build your game." % [current_opponent_name, loss_purse, wins, losses, draws]
			career_news = "COMEBACK: %s got the decision. Camp starts tomorrow." % current_opponent_name
		var newly_unlocked_promotion := _highest_unlocked_promotion()
		if newly_unlocked_promotion > previous_highest_promotion:
			selected_promotion = newly_unlocked_promotion
			career_news = "BREAKING: %s offered Maya a contract. New opponent next." % PROMOTION_NAMES[newly_unlocked_promotion]
		_save_career()
	else:
		result_title.add_theme_color_override("font_color", ACCENT if is_win or is_draw else RED)
		if ai_vs_ai_mode and is_draw:
			result_title.text = "AI SHOWCASE DRAW"
			result_details.text = "%s and Maya fought to a draw.\nNo career record or purse is affected.\nStart another showcase to watch a new matchup." % current_opponent_name
		elif ai_vs_ai_mode and is_win:
			result_title.text = "AI SHOWCASE  /  MAYA WINS"
			result_details.text = "Maya's AI defeated %s.\nNo career record or purse is affected.\nStart another showcase to watch a new matchup." % current_opponent_name
		elif ai_vs_ai_mode:
			result_title.text = "AI SHOWCASE  /  OPPONENT WINS"
			result_details.text = "%s's AI won the bout.\nNo career record or purse is affected.\nStart another showcase to watch a new matchup." % current_opponent_name
		elif is_draw:
			result_title.text = "EXHIBITION DRAW"
			result_details.text = "%s and Maya fought to a draw.\nExhibitions do not change your career record or purse.\nTry a different opponent and test another approach." % current_opponent_name
		elif is_win:
			result_title.text = "EXHIBITION WIN"
			result_details.text = "Maya defeated %s in the exhibition.\nYour career record and purse are unchanged.\nBring that confidence into the next fight." % current_opponent_name
		else:
			result_title.text = "EXHIBITION LOSS"
			result_details.text = "%s won the exhibition.\nYour career record and purse are unchanged.\nReview the distance, then try again." % current_opponent_name
	screen = Screen.RESULT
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
	selected_promotion = clampi(int(save.get_value("career", "selected_promotion", 0)), 0, PROMOTION_NAMES.size() - 1)
	career_news = str(save.get_value("career", "news", career_news))
	for attribute in stats:
		stats[attribute] = clampi(int(save.get_value("stats", attribute, stats[attribute])), 1, 10)


func _save_career() -> void:
	var save := ConfigFile.new()
	save.set_value("career", "wins", wins)
	save.set_value("career", "losses", losses)
	save.set_value("career", "draws", draws)
	save.set_value("career", "cash", cash)
	save.set_value("career", "selected_promotion", selected_promotion)
	save.set_value("career", "news", career_news)
	for attribute in stats:
		save.set_value("stats", attribute, stats[attribute])
	var error := save.save("user://career_save.cfg")
	if error != OK:
		push_error("Could not save career data: %s" % error_string(error))


func _max_stamina() -> float:
	return 80.0 + float(stats["conditioning"]) * 10.0


func _stamina_regen() -> float:
	return 8.0 + float(stats["conditioning"]) * 1.8
