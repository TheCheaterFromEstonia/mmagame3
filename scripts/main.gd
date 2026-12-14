extends Control

enum Screen { MAIN_MENU, CAREER, SETTINGS, FIGHT, PAUSED, RESULT }
enum KOPresentationPhase { NONE, IMPACT, FALL, SETTLE }
enum KORagdollJoint {
	HEAD, NECK, LEAD_SHOULDER, LEAD_ELBOW, LEAD_WRIST,
	REAR_SHOULDER, REAR_ELBOW, REAR_WRIST, PELVIS, LEAD_KNEE,
	LEAD_ANKLE, LEAD_TOE, REAR_KNEE, REAR_ANKLE, REAR_TOE
}

const TRAINING_COST := 50
const PLAYER_START := Vector2(430.0, 500.0)
const OPPONENT_START := Vector2(850.0, 500.0)
const AI_CENTER_X := 640.0
const AI_CENTER_SOFT_RADIUS := 130.0
const AI_CENTER_FULL_RADIUS := 340.0
const AI_CENTER_MAX_PULL := 390.0
const ROUND_LENGTH := 60.0
const ROUND_COUNT := 3
const ROUND_BREAK_LENGTH := 3.0
const KO_IMPACT_DURATION := 0.16
const KO_FALL_DURATION := 0.72
const KO_TOTAL_PRESENTATION_DURATION := 5.0
const KO_SETTLE_DURATION := KO_TOTAL_PRESENTATION_DURATION - KO_IMPACT_DURATION - KO_FALL_DURATION
const KO_GROUND_Y := 602.0
const KO_RAGDOLL_GRAVITY := 1450.0
const KO_RAGDOLL_SOLVER_ITERATIONS := 10
const KO_RAGDOLL_JOINT_COUNT := KORagdollJoint.REAR_TOE + 1
const FIGHTER_BAR_WIDTH := 382.0
const MAX_HEALTH := 100.0
const HEALTH_REGEN_PER_SECOND := 0.1
const OPPONENT_MAX_STAMINA := 100.0
const OPPONENT_GUARD_REACTION := 0.12
const OPPONENT_GUARD_COOLDOWN := 1.25
const GUARD_RECOVERY_THRESHOLD := 20.0
const JUDGE_DAMAGE_WEIGHTS := [1.0, 1.08, 0.96]
const JUDGE_VOLUME_WEIGHTS := [0.48, 0.36, 0.56]
const JUDGE_IMPACT_WEIGHTS := [0.65, 0.82, 0.52]
const JUDGE_COUNTER_WEIGHTS := [0.45, 0.58, 0.4]
const SKIN_TONES := [
	Color("#f1c8a9"), Color("#dfa47f"), Color("#c98763"),
	Color("#a9684e"), Color("#80503e"), Color("#5d3c32")
]
const HAIR_TONES := [
	Color("#211a18"), Color("#3d2923"), Color("#6a3d2c"),
	Color("#9a6744"), Color("#c19762")
]
const JUDGE_NAMES := ["JUDGE 1", "JUDGE 2", "JUDGE 3"]
const PROMOTION_NAMES := ["Harbor Fight League", "Northstar Combat", "Apex Championship"]
const PROMOTION_UNLOCK_WINS := [0, 2, 5]
const PROMOTION_OPPONENTS := ["Leo Varga", "Marek Volkov", "Tomas Rook"]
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
const EXHIBITION_OPPONENTS := ["Rico Santos", "Artem Petrov", "Caleb Stone"]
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
var ko_presentation_phase := KOPresentationPhase.NONE
var ko_phase_timer := 0.0
var ko_victim_is_player := false
var ko_fall_direction := 1.0
var ko_face_hit := false
var ko_ragdoll_points: Array[Vector2] = []
var ko_ragdoll_previous: Array[Vector2] = []
var ko_ragdoll_radii: Array[float] = []
var ko_ragdoll_links: Array[Dictionary] = []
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
var opponent_attack_chance := 0.54
var opponent_attack_name := "CROSS"
var opponent_attack_is_kick := false
var opponent_attack_startup := 0.52
var opponent_blitz_timer := 0.0
var opponent_blitz_cooldown := 0.0
var opponent_backstep_timer := 0.0
var opponent_backstep_cooldown := 0.0
var opponent_guarding := false
var opponent_guard_exhausted := false
var opponent_guard_timer := 0.0
var opponent_guard_cooldown := 0.0
var opponent_guard_reaction_timer := 0.0
var opponent_guard_tracking := false
var opponent_guard_attempted := false
var player_health := MAX_HEALTH
var opponent_health := MAX_HEALTH
var player_stamina := 100.0
var opponent_stamina := OPPONENT_MAX_STAMINA
var player_shorts_color := Color("#24262d")
var opponent_shorts_color := Color("#23406b")
var player_skin_color := Color("#d99a76")
var opponent_skin_color := Color("#be8066")
var player_hair_color := Color("#282126")
var opponent_hair_color := Color("#282126")
var player_hair_style := 0
var opponent_hair_style := 1
var player_stamina_recovery_delay := 0.0
var opponent_stamina_recovery_delay := 0.0
var bout_time := ROUND_LENGTH
var bout_round := 1
var round_break_timer := 0.0
var player_cooldown := 0.0
var player_recovery := 0.0
var player_attack_windup := 0.0
var pending_attack_damage := 0.0
var pending_attack_heavy := false
var pending_attack_name := "JAB"
var pending_attack_is_kick := false
var pending_attack_startup := 0.12
var player_strike_animation_timer := 0.0
var opponent_strike_animation_timer := 0.0
var player_attack_hit_checked := false
var opponent_attack_hit_checked := false
var player_hitstun := 0.0
var opponent_hitstun := 0.0
var player_rocked_timer := 0.0
var opponent_rocked_timer := 0.0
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
var player_ai_retreat_timer := 0.0
var hit_particles: Array[Dictionary] = []
var blood_stains: Array[Dictionary] = []
var player_fight_stats: Dictionary = {}
var opponent_fight_stats: Dictionary = {}
var player_round_stats: Dictionary = {}
var opponent_round_stats: Dictionary = {}
var judge_scorecards: Array[Dictionary] = []
var guarding := false
var player_guard_exhausted := false
var screen_shake_enabled := true
var show_fps := true
var sound_enabled := true
var show_hitboxes := false
var is_fullscreen := false
var settings_return_screen := Screen.MAIN_MENU
var audio_players: Array[AudioStreamPlayer] = []
var next_audio_player := 0
var crowd_cheer_player: AudioStreamPlayer
var crowd_cheer_sounds: Array[AudioStreamWAV] = []
var last_crowd_cheer_index := -1
var crowd_cheer_intensity := 0.0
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
var fight_hud: Control
var fight_clock_panel: Panel
var result_panel: Panel
var career_summary: Label
var career_story_label: Label
var career_news_label: Label
var selected_promotion_label: Label
var promotion_buttons: Array[Button] = []
var training_message: Label
var fight_message: Label
var fight_timer_label: Label
var fight_round_label: Label
var player_name_label: Label
var player_status_label: Label
var opponent_name_label: Label
var opponent_style_label: Label
var fps_label: Label
var build_label: Label
var result_title: Label
var result_details: Label
var result_button: Button
var fullscreen_button: Button
var screen_shake_button: Button
var show_fps_button: Button
var sound_button: Button
var hitbox_button: Button
var player_health_fill: ColorRect
var opponent_health_fill: ColorRect
var player_stamina_fill: ColorRect
var opponent_stamina_fill: ColorRect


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
	crowd_cheer_player = AudioStreamPlayer.new()
	crowd_cheer_player.volume_db = -24.0
	add_child(crowd_cheer_player)
	jab_sound = _synthesize_sfx(720.0, 250.0, 0.11, 0.22, 0.52)
	cross_sound = _synthesize_sfx(460.0, 95.0, 0.15, 0.34, 0.7)
	kick_sound = _synthesize_sfx(340.0, 70.0, 0.18, 0.46, 0.78)
	impact_sound = _synthesize_sfx(145.0, 42.0, 0.12, 0.82, 0.9)
	block_sound = _synthesize_sfx(980.0, 380.0, 0.07, 0.3, 0.5)
	for index in range(4):
		crowd_cheer_sounds.append(_synthesize_crowd_cheer())


func _synthesize_crowd_cheer() -> AudioStreamWAV:
	var sample_rate := 22050
	var duration := 2.4
	var sample_count := int(float(sample_rate) * duration)
	var samples := PackedByteArray()
	samples.resize(sample_count * 4)
	var claps := PackedFloat32Array()
	claps.resize(sample_count)
	var voices_left := PackedFloat32Array()
	var voices_right := PackedFloat32Array()
	voices_left.resize(sample_count)
	voices_right.resize(sample_count)
	for clap_index in range(30):
		var clap_start := randi_range(int(sample_rate * 0.12), sample_count - int(sample_rate * 0.12))
		var clap_length := int(float(sample_rate) * randf_range(0.018, 0.045))
		var clap_level := randf_range(0.14, 0.32)
		for clap_sample in range(clap_length):
			var sample_index := clap_start + clap_sample
			if sample_index >= sample_count:
				break
			var decay := exp(-float(clap_sample) / float(sample_rate) * 105.0)
			claps[sample_index] += randf_range(-1.0, 1.0) * decay * clap_level
	for voice_index in range(10):
		var voice_start := randi_range(int(sample_rate * 0.04), int(sample_rate * 1.35))
		var voice_length := int(float(sample_rate) * randf_range(0.42, 0.92))
		var voice_pitch := randf_range(185.0, 430.0)
		var pitch_glide := randf_range(-35.0, 105.0)
		var phase_offset := randf_range(0.0, TAU)
		var pan := randf_range(0.12, 0.88)
		var voice_level := randf_range(0.055, 0.11)
		for voice_sample in range(voice_length):
			var sample_index := voice_start + voice_sample
			if sample_index >= sample_count:
				break
			var voice_progress := float(voice_sample) / float(voice_length)
			var voice_time := float(voice_sample) / float(sample_rate)
			var phase := TAU * (voice_pitch * voice_time + pitch_glide * voice_time * voice_progress * 0.5)
			phase += sin(TAU * 4.1 * voice_time + phase_offset) * 0.018
			var vocal_tone := sin(phase) + sin(phase * 2.0) * 0.36
			vocal_tone += sin(phase * 3.0) * 0.2 + sin(phase * 4.0) * 0.1
			var syllable := pow(maxf(0.0, sin(PI * voice_progress)), 0.7)
			var rasp := randf_range(-1.0, 1.0) * 0.12
			var voice := (vocal_tone + rasp) * syllable * voice_level
			voices_left[sample_index] += voice * sqrt(1.0 - pan)
			voices_right[sample_index] += voice * sqrt(pan)

	var low_alpha := 1.0 - exp(-TAU * 260.0 / float(sample_rate))
	var body_alpha := 1.0 - exp(-TAU * 1350.0 / float(sample_rate))
	var air_alpha := 1.0 - exp(-TAU * 4200.0 / float(sample_rate))
	var low_left := 0.0
	var body_left := 0.0
	var air_left := 0.0
	var low_right := 0.0
	var body_right := 0.0
	var air_right := 0.0
	var crowd_phase := randf_range(0.0, TAU)
	for index in range(sample_count):
		var time := float(index) / float(sample_rate)
		var progress := float(index) / float(sample_count)
		var noise_left := randf_range(-1.0, 1.0)
		var noise_right := randf_range(-1.0, 1.0)
		low_left += (noise_left - low_left) * low_alpha
		body_left += (noise_left - body_left) * body_alpha
		air_left += (noise_left - air_left) * air_alpha
		low_right += (noise_right - low_right) * low_alpha
		body_right += (noise_right - body_right) * body_alpha
		air_right += (noise_right - air_right) * air_alpha
		var rise := smoothstep(0.0, 0.1, progress)
		var crowd_swell := rise * pow(1.0 - progress, 0.22)
		var movement := 0.94 + 0.06 * sin(TAU * 0.83 * time + crowd_phase)
		var left_roar := low_left * 0.7 + (body_left - low_left) * 1.05 + (air_left - body_left) * 0.42
		var right_roar := low_right * 0.7 + (body_right - low_right) * 1.05 + (air_right - body_right) * 0.42
		var clap := claps[index]
		var left_value := clampf((voices_left[index] + left_roar * 0.18 + clap * 0.7) * crowd_swell * movement * 1.7, -1.0, 1.0)
		var right_value := clampf((voices_right[index] + right_roar * 0.18 + clap * 0.3) * crowd_swell * movement * 1.7, -1.0, 1.0)
		samples.encode_s16(index * 4, int(round(left_value * 32767.0)))
		samples.encode_s16(index * 4 + 2, int(round(right_value * 32767.0)))
	var stream := AudioStreamWAV.new()
	stream.format = AudioStreamWAV.FORMAT_16_BITS
	stream.mix_rate = sample_rate
	stream.stereo = true
	stream.data = samples
	return stream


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


func _play_crowd_cheer(intensity: float) -> void:
	if not sound_enabled or crowd_cheer_player == null or crowd_cheer_sounds.is_empty():
		return
	var normalized_intensity := clampf(intensity, 0.0, 1.0)
	if crowd_cheer_player.playing:
		if normalized_intensity > crowd_cheer_intensity:
			crowd_cheer_intensity = normalized_intensity
			crowd_cheer_player.volume_db = lerpf(-24.0, -8.0, crowd_cheer_intensity)
		return
	crowd_cheer_intensity = normalized_intensity
	var cheer_index := randi_range(0, crowd_cheer_sounds.size() - 1)
	if crowd_cheer_sounds.size() > 1 and cheer_index == last_crowd_cheer_index:
		cheer_index = (cheer_index + 1) % crowd_cheer_sounds.size()
	last_crowd_cheer_index = cheer_index
	crowd_cheer_player.stream = crowd_cheer_sounds[cheer_index]
	crowd_cheer_player.volume_db = lerpf(-24.0, -8.0, crowd_cheer_intensity)
	crowd_cheer_player.play()


func _process(delta: float) -> void:
	fps_update_timer -= delta
	if fps_update_timer <= 0.0 and show_fps and is_instance_valid(fps_label):
		fps_label.text = "%d FPS" % Engine.get_frames_per_second()
		fps_update_timer = 0.25
	if screen != Screen.FIGHT:
		return
	if ko_presentation_phase != KOPresentationPhase.NONE:
		if ko_presentation_phase != KOPresentationPhase.IMPACT:
			_update_particles(delta)
		_update_ko_presentation(delta)
		queue_redraw()
		return
	player_health = minf(MAX_HEALTH, player_health + HEALTH_REGEN_PER_SECOND * delta)
	opponent_health = minf(MAX_HEALTH, opponent_health + HEALTH_REGEN_PER_SECOND * delta)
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
	player_rocked_timer = maxf(0.0, player_rocked_timer - delta)
	opponent_rocked_timer = maxf(0.0, opponent_rocked_timer - delta)
	player_hit_flash = maxf(0.0, player_hit_flash - delta)
	opponent_hit_flash = maxf(0.0, opponent_hit_flash - delta)
	opponent_cooldown = maxf(0.0, opponent_cooldown - delta)
	opponent_guard_cooldown = maxf(0.0, opponent_guard_cooldown - delta)
	player_stamina_recovery_delay = maxf(0.0, player_stamina_recovery_delay - delta)
	opponent_stamina_recovery_delay = maxf(0.0, opponent_stamina_recovery_delay - delta)
	var player_was_striking := player_strike_animation_timer > 0.0
	var opponent_was_striking := opponent_strike_animation_timer > 0.0
	player_strike_animation_timer = maxf(0.0, player_strike_animation_timer - delta)
	opponent_strike_animation_timer = maxf(0.0, opponent_strike_animation_timer - delta)
	var player_was_winding_up := player_attack_windup > 0.0
	player_attack_windup = maxf(0.0, player_attack_windup - delta)
	var opponent_was_winding_up := opponent_windup > 0.0
	opponent_windup = maxf(0.0, opponent_windup - delta)
	if opponent_blitz_timer > 0.0:
		opponent_blitz_timer = maxf(0.0, opponent_blitz_timer - delta)
		if opponent_blitz_timer <= 0.0:
			opponent_blitz_cooldown = randf_range(20.0, 40.0)
	else:
		opponent_blitz_cooldown = maxf(0.0, opponent_blitz_cooldown - delta)
		if (
			opponent_blitz_cooldown <= 0.0
			and opponent_windup <= 0.0
			and opponent_strike_animation_timer <= 0.0
			and opponent_hitstun <= 0.0
			and opponent_stamina >= _opponent_attack_stamina_cost("JAB")
		):
			opponent_blitz_timer = 2.0
			opponent_cooldown = minf(opponent_cooldown, 0.25)
			opponent_backstep_timer = 0.0
			fight_message.text = "OPPONENT BLITZ!  /  MOVE OR GUARD"
			_show_combat_feedback("BLITZ!", opponent_position + Vector2(0.0, -138.0), RED)
	opponent_backstep_timer = maxf(0.0, opponent_backstep_timer - delta)
	opponent_backstep_cooldown = maxf(0.0, opponent_backstep_cooldown - delta)
	if (
		opponent_blitz_timer <= 0.0
		and opponent_backstep_timer <= 0.0
		and opponent_backstep_cooldown <= 0.0
		and opponent_windup <= 0.0
		and opponent_strike_animation_timer <= 0.0
		and opponent_hitstun <= 0.0
	):
		opponent_backstep_cooldown = randf_range(3.0, 7.0)
		if randf() < 0.65:
			opponent_backstep_timer = randf_range(0.24, 0.42)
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
		guarding = (
			Input.is_key_pressed(KEY_W) and player_stamina > 0.0 and not player_guard_exhausted
			and player_recovery <= 0.0 and player_hitstun <= 0.0 and player_rocked_timer <= 0.0
		)
	if guarding:
		player_stamina = maxf(0.0, player_stamina - 12.0 * delta)
		if player_stamina <= 0.0:
			guarding = false
			player_guard_exhausted = true
	elif player_stamina_recovery_delay <= 0.0:
		player_stamina = minf(_max_stamina(), player_stamina + _stamina_regen() * delta)
	if opponent_guarding:
		opponent_stamina = maxf(0.0, opponent_stamina - 12.0 * delta)
		if opponent_stamina <= 0.0:
			opponent_guarding = false
			opponent_guard_exhausted = true
	elif opponent_stamina_recovery_delay <= 0.0:
		opponent_stamina = minf(OPPONENT_MAX_STAMINA, opponent_stamina + 8.0 * delta)
	if opponent_guard_exhausted and opponent_stamina >= GUARD_RECOVERY_THRESHOLD:
		opponent_guard_exhausted = false
	if player_guard_exhausted and player_stamina >= GUARD_RECOVERY_THRESHOLD:
		player_guard_exhausted = false

	if not ai_vs_ai_mode:
		if Input.is_key_pressed(KEY_A):
			movement.x -= 1.0
		if Input.is_key_pressed(KEY_D):
			movement.x += 1.0
	var movement_scale := 0.2 if player_hitstun > 0.0 else (0.58 if player_rocked_timer > 0.0 else (0.48 if player_recovery > 0.0 else 1.0))
	var player_target_velocity := Vector2.ZERO
	if movement.length_squared() > 0.0 and player_hitstun <= 0.0:
		var movement_direction := movement if ai_vs_ai_mode else movement.normalized()
		player_target_velocity = movement_direction * 240.0 * movement_scale
	var player_acceleration := 1100.0 if player_target_velocity.length_squared() > 0.0 else 950.0
	player_velocity = player_velocity.move_toward(player_target_velocity, player_acceleration * delta)
	player_position += player_velocity * delta
	_constrain_player_to_cage()
	player_motion_phase += delta * (2.5 + player_velocity.length() * 0.02)

	var distance := player_position.distance_to(opponent_position)
	if opponent_hitstun <= 0.0 and opponent_rocked_timer <= 0.0:
		if opponent_was_winding_up and opponent_windup <= 0.0:
			opponent_strike_animation_timer = _opponent_strike_duration(opponent_attack_name)
			opponent_stamina_recovery_delay = 0.7
			_record_strike_attempt(false)
			opponent_attack_hit_checked = false
			if opponent_blitz_timer > 0.0:
				opponent_cooldown = 0.32
			elif ai_vs_ai_mode:
				opponent_cooldown = 1.05 if opponent_attack_is_kick else 0.8
			else:
				opponent_cooldown = 1.75 if opponent_attack_is_kick else 1.45
		elif (
			not opponent_was_winding_up and opponent_strike_animation_timer <= 0.0
			and opponent_cooldown <= 0.0 and distance >= 104.0 and distance <= 174.0
			and opponent_backstep_timer <= 0.0 and not opponent_guarding
		):
			var attack_chance := opponent_attack_chance
			if ai_vs_ai_mode:
				attack_chance = maxf(attack_chance, 0.82)
			var is_blitzing := opponent_blitz_timer > 0.0
			if is_blitzing:
				attack_chance = 1.0
			if current_opponent_style.to_lower().contains("counter") and player_strike_animation_timer > 0.0:
				attack_chance = maxf(attack_chance, 0.68)
			if randf() < attack_chance:
				opponent_attack_name = _choose_ai_attack(distance, is_blitzing, opponent_kick_chance)
				opponent_attack_is_kick = opponent_attack_name.contains("KICK")
				var strike_cost := _opponent_attack_stamina_cost(opponent_attack_name)
				if is_blitzing and opponent_stamina < strike_cost:
					opponent_attack_name = "JAB"
					opponent_attack_is_kick = false
					strike_cost = _opponent_attack_stamina_cost(opponent_attack_name)
				if opponent_stamina >= strike_cost:
					opponent_stamina -= strike_cost
					opponent_attack_startup = _opponent_attack_startup(opponent_attack_name)
					opponent_windup = opponent_attack_startup
					var attack_sound := kick_sound if opponent_attack_is_kick else (jab_sound if opponent_attack_name == "JAB" else cross_sound)
					_play_sound(attack_sound, randf_range(0.9, 1.08))
					if is_blitzing:
						fight_message.text = "BLITZ!  /  %s" % opponent_attack_name
					else:
						fight_message.text = "%s WIND-UP  /  EVADE OR GUARD" % opponent_attack_name
				else:
					opponent_cooldown = randf_range(0.35, 0.55)
			else:
				opponent_cooldown = randf_range(0.4, 0.75)

	if screen != Screen.FIGHT:
		queue_redraw()
		return
	_update_opponent_footwork(delta)
	_resolve_fighter_spacing()
	if player_was_winding_up and player_attack_windup <= 0.0 and player_hitstun <= 0.0:
		player_strike_animation_timer = 0.34 if pending_attack_is_kick or pending_attack_name == "CROSS" else 0.30
		player_stamina_recovery_delay = 0.7
		_record_strike_attempt(true)
		player_attack_hit_checked = false
	_update_opponent_guard(delta)
	var player_facing := 1.0 if opponent_position.x >= player_position.x else -1.0
	var opponent_facing := -player_facing
	var player_body_offset := _fighter_body_offset(player_facing, player_hit_flash, player_motion_phase, player_velocity.length())
	var opponent_body_offset := _fighter_body_offset(opponent_facing, opponent_hit_flash, opponent_motion_phase, opponent_velocity.length())
	var player_strike_extension := _kick_motion(0.0, pending_attack_startup, player_strike_animation_timer, 0.34) if pending_attack_is_kick else (_cross_motion(player_strike_animation_timer, 0.34) if pending_attack_name == "CROSS" else _attack_motion(player_strike_animation_timer, 0.30))
	if player_strike_animation_timer > 0.0 and not player_attack_hit_checked and player_strike_extension >= 0.55:
		if _fighter_strike_hits_target(
			player_position, player_facing, player_body_offset, pending_attack_name, player_strike_extension,
			opponent_position, opponent_facing, opponent_body_offset
		):
			_resolve_player_attack()
			if screen != Screen.FIGHT or ko_presentation_phase != KOPresentationPhase.NONE:
				queue_redraw()
				return
	if player_was_striking and player_strike_animation_timer <= 0.0 and not player_attack_hit_checked:
		player_attack_hit_checked = true
		if ai_vs_ai_mode:
			player_ai_retreat_timer = maxf(player_ai_retreat_timer, 0.42)
		fight_message.text = "%s WHIFF  /  RECOVER" % pending_attack_name
		_show_combat_feedback("WHIFF", player_position + Vector2(0.0, -104.0), RED)
	var opponent_strike_extension := _opponent_strike_extension()
	if opponent_strike_animation_timer > 0.0 and not opponent_attack_hit_checked and opponent_strike_extension >= 0.55:
		if _fighter_strike_hits_target(
			opponent_position, opponent_facing, opponent_body_offset,
			opponent_attack_name, opponent_strike_extension,
			player_position, player_facing, player_body_offset
		):
			_resolve_opponent_attack()
			if screen != Screen.FIGHT or ko_presentation_phase != KOPresentationPhase.NONE:
				queue_redraw()
				return
	if opponent_was_striking and opponent_strike_animation_timer <= 0.0 and not opponent_attack_hit_checked:
		opponent_attack_hit_checked = true
		opponent_backstep_timer = maxf(opponent_backstep_timer, 0.42)
		fight_message.text = "%s WHIFF" % opponent_attack_name
		_show_combat_feedback("WHIFF", opponent_position + Vector2(0.0, -100.0), ACCENT)
	if opponent_blitz_timer > 0.0:
		fight_message.text = "OPPONENT BLITZ!  /  MOVE OR GUARD"
	if bout_time <= 0.0:
		_score_current_round()
		if bout_round < ROUND_COUNT:
			_begin_next_round()
		else:
			_finish_bout(true)
	_update_fight_hud()
	queue_redraw()


func _start_ko_presentation(
	victim_is_player: bool, impact_direction: float = 0.0, face_hit: bool = false
) -> void:
	if screen != Screen.FIGHT or ko_presentation_phase != KOPresentationPhase.NONE:
		return
	ko_victim_is_player = victim_is_player
	var victim_position := player_position if victim_is_player else opponent_position
	ko_fall_direction = signf(impact_direction)
	if ko_fall_direction == 0.0:
		ko_fall_direction = 1.0 if victim_position.x < 640.0 else -1.0
	ko_face_hit = face_hit
	ko_presentation_phase = KOPresentationPhase.IMPACT
	ko_phase_timer = 0.0
	player_velocity = Vector2.ZERO
	opponent_velocity = Vector2.ZERO
	player_attack_windup = 0.0
	opponent_windup = 0.0
	player_strike_animation_timer = 0.0
	opponent_strike_animation_timer = 0.0
	player_attack_hit_checked = true
	opponent_attack_hit_checked = true
	opponent_blitz_timer = 0.0
	opponent_backstep_timer = 0.0
	player_ai_guard_timer = 0.0
	guarding = false
	opponent_guarding = false
	opponent_guard_timer = 0.0
	opponent_guard_cooldown = 0.0
	opponent_guard_reaction_timer = 0.0
	opponent_guard_tracking = false
	opponent_guard_attempted = false
	hitstop_timer = 0.0
	screen_shake_timer = 0.0
	screen_shake_strength = 0.0
	ko_ragdoll_points.clear()
	ko_ragdoll_previous.clear()
	ko_ragdoll_radii.clear()
	ko_ragdoll_links.clear()
	if victim_is_player:
		player_hit_flash = KO_IMPACT_DURATION
		player_flash_color = Color("#fff6f5")
	else:
		opponent_hit_flash = KO_IMPACT_DURATION
		opponent_flash_color = Color("#fff6f5")
	fight_message.text = "KNOCKOUT!  /  FIGHT STOPPED"
	queue_redraw()


func _update_ko_presentation(delta: float) -> void:
	ko_phase_timer += delta
	match ko_presentation_phase:
		KOPresentationPhase.IMPACT:
			if ko_phase_timer >= KO_IMPACT_DURATION:
				_initialize_ko_ragdoll(delta)
				ko_presentation_phase = KOPresentationPhase.FALL
				ko_phase_timer = 0.0
		KOPresentationPhase.FALL:
			_update_ko_ragdoll(delta)
			if ko_phase_timer >= KO_FALL_DURATION:
				ko_presentation_phase = KOPresentationPhase.SETTLE
				ko_phase_timer = 0.0
		KOPresentationPhase.SETTLE:
			_update_ko_ragdoll(delta)
			if ko_phase_timer >= KO_SETTLE_DURATION:
				_finish_bout()


func _update_opponent_footwork(delta: float) -> void:
	var target_velocity := Vector2.ZERO
	if (
		opponent_hitstun <= 0.0 and opponent_windup <= 0.0
		and (opponent_strike_animation_timer <= 0.0 or opponent_backstep_timer > 0.0)
	):
		var to_player := player_position - opponent_position
		var distance := absf(to_player.x)
		if distance > 0.0:
			var toward_player := signf(to_player.x)
			if opponent_backstep_timer > 0.0:
				target_velocity.x = -toward_player * 145.0
			elif opponent_blitz_timer > 0.0 and distance > 160.0:
				target_velocity.x = toward_player * 175.0
			elif opponent_blitz_timer > 0.0 and distance < 96.0:
				target_velocity.x = -toward_player * 90.0
			elif opponent_blitz_timer > 0.0:
				target_velocity.x = toward_player * 24.0
			elif ai_vs_ai_mode and distance > 166.0:
				target_velocity.x = toward_player * 150.0
			elif ai_vs_ai_mode and distance < 104.0:
				target_velocity.x = -toward_player * 110.0
			elif ai_vs_ai_mode:
				target_velocity.x = toward_player * (24.0 if opponent_strafe_direction > 0.0 else -30.0)
			elif distance > 166.0:
				target_velocity.x = toward_player * 92.0
			elif distance < 104.0:
				target_velocity.x = -toward_player * 92.0
			else:
				target_velocity.x = toward_player * (12.0 if opponent_strafe_direction > 0.0 else -42.0)
			if opponent_blitz_timer <= 0.0 and opponent_backstep_timer <= 0.0:
				if player_stamina < 20.0 and distance > 120.0:
					target_velocity.x = toward_player * 112.0
				elif not ai_vs_ai_mode and player_attack_windup > 0.0 and distance < 155.0:
					target_velocity.x = -toward_player * (105.0 if pending_attack_heavy else 74.0)
	target_velocity = target_velocity.limit_length(240.0 if opponent_blitz_timer > 0.0 else (185.0 if ai_vs_ai_mode else 145.0))
	if opponent_rocked_timer > 0.0:
		target_velocity *= 0.45
	target_velocity.x += _ai_center_bias(opponent_position.x)
	opponent_velocity = opponent_velocity.move_toward(target_velocity, 480.0 * delta)
	opponent_position += opponent_velocity * delta
	_constrain_opponent_to_cage()
	opponent_motion_phase += delta * (2.5 + opponent_velocity.length() * 0.02)


func _update_opponent_guard(delta: float) -> void:
	var threat_active := player_attack_windup > 0.0 or player_strike_animation_timer > 0.0
	var attack_window := player_attack_windup + player_strike_animation_timer
	if opponent_guarding:
		if threat_active:
			opponent_guard_timer = maxf(opponent_guard_timer, attack_window + 0.12)
		opponent_guard_timer = maxf(0.0, opponent_guard_timer - delta)
		if (
			opponent_guard_timer <= 0.0 or opponent_hitstun > 0.0
			or opponent_rocked_timer > 0.0 or opponent_stamina <= 0.0
		):
			opponent_guarding = false
		if not threat_active:
			opponent_guard_tracking = false
			opponent_guard_attempted = false
			opponent_guard_reaction_timer = 0.0
		return

	var can_react := (
		threat_active and absf(player_position.x - opponent_position.x) <= 215.0
		and opponent_stamina >= 8.0 and not opponent_guard_exhausted
		and opponent_guard_cooldown <= 0.0
		and opponent_hitstun <= 0.0 and opponent_rocked_timer <= 0.0
		and opponent_windup <= 0.0 and opponent_strike_animation_timer <= 0.0
		and opponent_blitz_timer <= 0.0
	)
	if not can_react:
		opponent_guard_tracking = false
		opponent_guard_attempted = false
		opponent_guard_reaction_timer = 0.0
		return
	if not opponent_guard_tracking:
		opponent_guard_tracking = true
		opponent_guard_attempted = false
		opponent_guard_reaction_timer = OPPONENT_GUARD_REACTION
	opponent_guard_reaction_timer = maxf(0.0, opponent_guard_reaction_timer - delta)
	if opponent_guard_reaction_timer > 0.0 or opponent_guard_attempted:
		return
	opponent_guard_attempted = true
	opponent_guarding = true
	opponent_guard_timer = maxf(0.22, attack_window + 0.12)


func _update_showcase_player_ai(delta: float) -> Vector2:
	var distance := absf(player_position.x - opponent_position.x)
	var toward_opponent := signf(opponent_position.x - player_position.x)
	player_ai_guard_timer = maxf(0.0, player_ai_guard_timer - delta)
	player_ai_retreat_timer = maxf(0.0, player_ai_retreat_timer - delta)
	if opponent_windup > 0.0 and distance < 158.0 and player_ai_guard_timer <= 0.0 and player_rocked_timer <= 0.0 and randf() < 0.48:
		player_ai_guard_timer = randf_range(0.24, 0.38)
	guarding = (
		player_ai_guard_timer > 0.0 and player_stamina > 0.0 and not player_guard_exhausted
		and player_recovery <= 0.0 and player_hitstun <= 0.0 and player_rocked_timer <= 0.0
	)
	if player_attack_windup > 0.0 or player_strike_animation_timer > 0.0:
		return Vector2.ZERO
	if player_ai_retreat_timer > 0.0:
		var retreat_direction := -toward_opponent
		var retreat_velocity := retreat_direction * 180.0 + _ai_center_bias(player_position.x)
		return Vector2(clampf(retreat_velocity / 240.0, -1.0, 1.0), 0.0)
	player_ai_decision_timer -= delta
	if player_ai_decision_timer <= 0.0:
		if distance > 164.0:
			player_ai_move_direction = toward_opponent
		elif distance < 104.0:
			player_ai_move_direction = -toward_opponent
		else:
			player_ai_move_direction = toward_opponent if randf() < 0.58 else -toward_opponent
		if (
			player_cooldown <= 0.0 and player_hitstun <= 0.0
			and distance >= 104.0 and distance <= 164.0
		):
			_start_showcase_player_attack(_choose_ai_attack(distance, false, 0.25))
		player_ai_decision_timer = randf_range(0.32, 0.62)
	var center_biased_velocity := player_ai_move_direction * 240.0 + _ai_center_bias(player_position.x)
	return Vector2(clampf(center_biased_velocity / 240.0, -1.0, 1.0), 0.0)


func _ai_center_bias(position_x: float) -> float:
	var center_offset := position_x - AI_CENTER_X
	var distance_from_center := absf(center_offset)
	if distance_from_center <= AI_CENTER_SOFT_RADIUS:
		return 0.0
	var pressure := clampf(
		(distance_from_center - AI_CENTER_SOFT_RADIUS)
		/ (AI_CENTER_FULL_RADIUS - AI_CENTER_SOFT_RADIUS),
		0.0, 1.0
	)
	return -signf(center_offset) * AI_CENTER_MAX_PULL * pressure


func _choose_ai_attack(distance: float, blitzing: bool, kick_bias: float) -> String:
	var roll := randf()
	if blitzing:
		if roll < 0.28:
			return "JAB"
		if roll < 0.59:
			return "CROSS"
		if roll < 0.8:
			return "LEFT HOOK"
		return "RIGHT HOOK"
	var normalized_kick_bias := clampf(kick_bias, 0.0, 1.0)
	var kick_weight := 0.04 + normalized_kick_bias * 0.12
	if distance > 132.0:
		kick_weight = 0.28 + normalized_kick_bias * 0.32
		if distance > 160.0:
			kick_weight = 0.42 + normalized_kick_bias * 0.30
	elif distance > 108.0:
		kick_weight = 0.1 + normalized_kick_bias * 0.18
	if roll < kick_weight * 0.55:
		return "REAR KICK"
	if roll < kick_weight:
		return "FRONT KICK"
	var punch_roll := (roll - kick_weight) / (1.0 - kick_weight)
	if punch_roll < 0.22:
		return "JAB"
	if punch_roll < 0.5:
		return "CROSS"
	if punch_roll < 0.75:
		return "LEFT HOOK"
	return "RIGHT HOOK"


func _start_showcase_player_attack(attack_name: String) -> void:
	match attack_name:
		"JAB":
			_player_jab()
		"CROSS":
			_player_cross()
		"LEFT HOOK":
			_player_left_hook()
		"RIGHT HOOK":
			_player_right_hook()
		"FRONT KICK":
			_player_front_kick()
		"REAR KICK":
			_player_rear_kick()


func _opponent_attack_stamina_cost(attack_name: String) -> float:
	match attack_name:
		"JAB":
			return 13.0
		"CROSS":
			return 20.0
		"LEFT HOOK":
			return 18.0
		"RIGHT HOOK":
			return 22.0
		"FRONT KICK":
			return 24.0
		"REAR KICK":
			return 29.0
	return 20.0


func _opponent_attack_base_damage(attack_name: String) -> float:
	match attack_name:
		"JAB":
			return 1.3
		"CROSS":
			return 2.9
		"LEFT HOOK":
			return 2.5
		"RIGHT HOOK":
			return 3.1
		"FRONT KICK":
			return 2.6
		"REAR KICK":
			return 3.8
	return 2.9


func _opponent_attack_startup(attack_name: String) -> float:
	match attack_name:
		"JAB":
			return 0.24
		"CROSS":
			return 0.42
		"LEFT HOOK":
			return 0.34
		"RIGHT HOOK":
			return 0.42
		"FRONT KICK":
			return 0.48
		"REAR KICK":
			return 0.58
	return 0.42


func _opponent_strike_duration(attack_name: String) -> float:
	match attack_name:
		"JAB":
			return 0.26
		"CROSS":
			return 0.34
		"LEFT HOOK":
			return 0.30
		"RIGHT HOOK":
			return 0.32
		"FRONT KICK":
			return 0.30
		"REAR KICK":
			return 0.34
	return 0.30


func _opponent_strike_extension() -> float:
	var duration := _opponent_strike_duration(opponent_attack_name)
	if opponent_attack_is_kick:
		return _kick_motion(0.0, opponent_attack_startup, opponent_strike_animation_timer, duration)
	if opponent_attack_name == "CROSS":
		return _cross_motion(opponent_strike_animation_timer, duration)
	return _attack_motion(opponent_strike_animation_timer, duration)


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
	if ko_presentation_phase != KOPresentationPhase.NONE:
		if key_event.keycode == KEY_SPACE or key_event.keycode == KEY_ESCAPE:
			_finish_bout()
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
	if ko_presentation_phase != KOPresentationPhase.NONE:
		if event is InputEventMouseButton:
			var skip_event := event as InputEventMouseButton
			if skip_event.pressed and skip_event.button_index == MOUSE_BUTTON_LEFT:
				_finish_bout()
				get_viewport().set_input_as_handled()
		return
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
	_player_attack(2.2, 0.58, 13.0, 0.24, 0.16, false, "JAB", false)


func _player_cross() -> void:
	_player_attack(3.6, 1.08, 24.0, 0.5, 0.34, true, "CROSS", false)


func _player_left_hook() -> void:
	_player_attack(3.1, 0.98, 21.0, 0.42, 0.3, false, "LEFT HOOK", false)


func _player_right_hook() -> void:
	_player_attack(4.0, 1.2, 28.0, 0.56, 0.4, true, "RIGHT HOOK", false)


func _player_front_kick() -> void:
	_player_attack(3.2, 1.08, 23.0, 0.48, 0.32, false, "FRONT KICK", true)


func _player_rear_kick() -> void:
	_player_attack(4.8, 1.5, 35.0, 0.66, 0.5, true, "REAR KICK", true)


func _draw() -> void:
	draw_rect(Rect2(Vector2.ZERO, size), BG)
	if screen == Screen.FIGHT or screen == Screen.PAUSED:
		var shake_offset := Vector2.ZERO
		if screen_shake_enabled and screen_shake_timer > 0.0:
			shake_offset = Vector2(
				randf_range(-screen_shake_strength, screen_shake_strength),
				randf_range(-screen_shake_strength, screen_shake_strength) * 0.35
			)
			draw_set_transform(shake_offset)
		_draw_arena(shake_offset)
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


func _draw_arena(draw_offset: Vector2) -> void:
	draw_rect(Rect2(Vector2(0.0, 0.0), Vector2(1280.0, 720.0)), Color("#09090c"))
	for i in range(22):
		var x := 20.0 + float(i) * 59.0
		var head_center := Vector2(x, 226.0 + float((i * 7) % 5) * 7.0)
		var head_radius := 8.0 + float(i % 3)
		var crowd_color := Color("#222228") if i % 3 == 0 else Color("#2a292f")
		var shoulder_width := 15.0 + float(i % 4) * 2.0
		draw_colored_polygon(PackedVector2Array([
			head_center + Vector2(-shoulder_width, 47.0), head_center + Vector2(-shoulder_width + 2.0, 19.0),
			head_center + Vector2(-8.0, 10.0), head_center + Vector2(8.0, 10.0),
			head_center + Vector2(shoulder_width - 2.0, 19.0), head_center + Vector2(shoulder_width, 47.0)
		]), crowd_color)
		draw_circle(head_center, head_radius, crowd_color.lerp(Color("#3a383f"), 0.22))
		draw_arc(head_center + Vector2(0.0, -1.0), head_radius, PI, TAU, 16, Color("#504d54", 0.5), 1.5)
	var cage_outline := PackedVector2Array([
		Vector2(245.0, 245.0), Vector2(1035.0, 245.0), Vector2(1185.0, 375.0),
		Vector2(1185.0, 535.0), Vector2(1035.0, 615.0), Vector2(245.0, 615.0),
		Vector2(95.0, 535.0), Vector2(95.0, 375.0)
	])
	draw_colored_polygon(cage_outline, Color("#17171c"))
	var fence_color := Color(0.78, 0.77, 0.81, 0.28)
	var rear_left_top := Vector2(245.0, 245.0)
	var rear_right_top := Vector2(1035.0, 245.0)
	var rear_left_floor := Vector2(260.0, 365.0)
	var rear_right_floor := Vector2(1020.0, 365.0)
	for column in range(33):
		var column_t := float(column) / 32.0
		var top_point := rear_left_top.lerp(rear_right_top, column_t)
		var floor_point := rear_left_floor.lerp(rear_right_floor, column_t)
		draw_line(top_point, floor_point, fence_color, 1.0)
		if column < 32:
			var next_top := rear_left_top.lerp(rear_right_top, float(column + 1) / 32.0)
			var next_floor := rear_left_floor.lerp(rear_right_floor, float(column + 1) / 32.0)
			draw_line(top_point, next_floor, fence_color, 1.0)
			draw_line(next_top, floor_point, fence_color, 1.0)
	for row in range(1, 7):
		var row_t := float(row) / 7.0
		var row_y := lerpf(245.0, 365.0, row_t)
		var row_left := rear_left_top.lerp(rear_left_floor, row_t)
		var row_right := rear_right_top.lerp(rear_right_floor, row_t)
		draw_line(Vector2(row_left.x, row_y), Vector2(row_right.x, row_y), fence_color, 1.0)
	for side_step in range(7):
		var side_t := float(side_step) / 6.0
		draw_line(
			Vector2(245.0, 245.0).lerp(Vector2(95.0, 375.0), side_t),
			Vector2(260.0, 365.0).lerp(Vector2(95.0, 445.0), side_t),
			fence_color, 1.0
		)
		draw_line(
			Vector2(245.0, 245.0).lerp(Vector2(260.0, 365.0), side_t),
			Vector2(95.0, 375.0).lerp(Vector2(95.0, 445.0), side_t),
			fence_color, 1.0
		)
		draw_line(
			Vector2(1035.0, 245.0).lerp(Vector2(1185.0, 375.0), side_t),
			Vector2(1020.0, 365.0).lerp(Vector2(1185.0, 445.0), side_t),
			fence_color, 1.0
		)
		draw_line(
			Vector2(1035.0, 245.0).lerp(Vector2(1020.0, 365.0), side_t),
			Vector2(1185.0, 375.0).lerp(Vector2(1185.0, 445.0), side_t),
			fence_color, 1.0
		)
	draw_polyline(cage_outline, Color("#77747a"), 5.0, true)
	draw_line(Vector2(245.0, 245.0), rear_left_floor, Color("#55535a"), 7.0)
	draw_line(Vector2(1035.0, 245.0), rear_right_floor, Color("#55535a"), 7.0)
	draw_line(Vector2(95.0, 375.0), Vector2(95.0, 445.0), Color("#55535a"), 7.0)
	draw_line(Vector2(1185.0, 375.0), Vector2(1185.0, 445.0), Color("#55535a"), 7.0)
	draw_line(Vector2(249.0, 278.0), Vector2(256.0, 326.0), RED, 8.0)
	draw_line(Vector2(1031.0, 278.0), Vector2(1024.0, 326.0), Color("#f0eeee"), 8.0)
	var ring := PackedVector2Array([
		Vector2(260.0, 365.0), Vector2(1020.0, 365.0), Vector2(1185.0, 445.0),
		Vector2(1185.0, 535.0), Vector2(1020.0, 615.0), Vector2(260.0, 615.0),
		Vector2(95.0, 535.0), Vector2(95.0, 445.0)
	])
	draw_colored_polygon(ring, Color("#bfc2c8"))
	draw_polyline(ring, Color("#d7d4d7"), 5.0, true)
	draw_rect(Rect2(Vector2(390.0, 294.0), Vector2(190.0, 38.0)), Color("#0e0e12"))
	draw_rect(Rect2(Vector2(390.0, 294.0), Vector2(3.0, 38.0)), ACCENT)
	draw_colored_polygon(PackedVector2Array([
		Vector2(411.0, 299.0), Vector2(404.0, 314.0), Vector2(411.0, 314.0),
		Vector2(406.0, 328.0), Vector2(425.0, 307.0), Vector2(416.0, 307.0),
		Vector2(421.0, 299.0)
	]), Color("#e8c34a"))
	draw_string(ThemeDB.fallback_font, Vector2(432.0, 312.0), "RINGFUEL", HORIZONTAL_ALIGNMENT_LEFT, 136.0, 13, TEXT)
	draw_string(ThemeDB.fallback_font, Vector2(432.0, 327.0), "ENERGY / PERFORMANCE", HORIZONTAL_ALIGNMENT_LEFT, 136.0, 8, Color("#e8c34a"))
	draw_rect(Rect2(Vector2(700.0, 294.0), Vector2(190.0, 38.0)), Color("#0e0e12"))
	draw_rect(Rect2(Vector2(887.0, 294.0), Vector2(3.0, 38.0)), Color("#e8c34a"))
	draw_colored_polygon(PackedVector2Array([
		Vector2(722.0, 299.0), Vector2(735.0, 304.0), Vector2(733.0, 317.0),
		Vector2(722.0, 328.0), Vector2(711.0, 317.0), Vector2(709.0, 304.0)
	]), Color("#e8c34a"))
	draw_string(ThemeDB.fallback_font, Vector2(716.0, 317.0), "C", HORIZONTAL_ALIGNMENT_LEFT, 13.0, 14, Color("#111115"))
	draw_string(ThemeDB.fallback_font, Vector2(744.0, 312.0), "CAGEWISE", HORIZONTAL_ALIGNMENT_LEFT, 135.0, 13, TEXT)
	draw_string(ThemeDB.fallback_font, Vector2(744.0, 327.0), "SPORTSBOOK", HORIZONTAL_ALIGNMENT_LEFT, 135.0, 8, Color("#e8c34a"))
	draw_circle(Vector2(640.0, 490.0), 72.0, Color("#1c1c21"))
	draw_arc(Vector2(640.0, 490.0), 72.0, 0.0, TAU, 64, Color("#b99a42"), 2.0)
	draw_colored_polygon(PackedVector2Array([
		Vector2(647.0, 433.0), Vector2(624.0, 471.0), Vector2(638.0, 471.0),
		Vector2(630.0, 495.0), Vector2(658.0, 456.0), Vector2(644.0, 456.0)
	]), Color("#e8c34a"))
	draw_string(ThemeDB.fallback_font, Vector2(576.0, 514.0), "RINGFUEL", HORIZONTAL_ALIGNMENT_CENTER, 128.0, 12, TEXT)
	draw_string(ThemeDB.fallback_font, Vector2(576.0, 529.0), "ENERGY", HORIZONTAL_ALIGNMENT_CENTER, 128.0, 9, Color("#e8c34a"))
	draw_string(ThemeDB.fallback_font, Vector2(270.0, 354.0), "WHITE CORNER", HORIZONTAL_ALIGNMENT_LEFT, -1.0, 10, TEXT)
	draw_string(ThemeDB.fallback_font, Vector2(1010.0, 354.0), "RED CORNER", HORIZONTAL_ALIGNMENT_RIGHT, -1.0, 10, RED)
	_draw_blood_stains()
	var player_facing := 1.0 if opponent_position.x >= player_position.x else -1.0
	var player_windup_progress := _windup_ease(player_attack_windup, pending_attack_startup)
	var player_attack_extension := _cross_motion(player_strike_animation_timer, 0.34) if pending_attack_name == "CROSS" and not pending_attack_is_kick else (_attack_motion(player_strike_animation_timer, 0.30) if not pending_attack_is_kick else 0.0)
	var player_is_kicking := pending_attack_is_kick and (player_attack_windup > 0.0 or player_strike_animation_timer > 0.0)
	var player_kick_extension := _kick_motion(player_attack_windup, pending_attack_startup, player_strike_animation_timer, 0.34) if player_is_kicking else 0.0
	var player_active_extension := player_kick_extension if pending_attack_is_kick else player_attack_extension
	var player_attack_name := pending_attack_name
	var opponent_windup_progress := _windup_ease(opponent_windup, opponent_attack_startup)
	var opponent_attack_extension := _opponent_strike_extension()
	var opponent_is_kicking := opponent_attack_is_kick and (opponent_windup > 0.0 or opponent_strike_animation_timer > 0.0)
	var opponent_kick_extension := _kick_motion(opponent_windup, opponent_attack_startup, opponent_strike_animation_timer, _opponent_strike_duration(opponent_attack_name)) if opponent_is_kicking else 0.0
	var opponent_active_extension := opponent_kick_extension if opponent_attack_is_kick else opponent_attack_extension
	var ko_fall_active := ko_presentation_phase == KOPresentationPhase.FALL or ko_presentation_phase == KOPresentationPhase.SETTLE
	if ko_fall_active and ko_victim_is_player:
		_draw_ko_fallen_fighter(
			player_shorts_color, player_skin_color, player_hair_color, player_hair_style,
			player_face_swelling, player_cut_count,
			player_facing, draw_offset
		)
	else:
		_draw_fighter(
			player_position, player_shorts_color, player_skin_color, player_hair_color, player_hair_style, Color("#f6f1e7"),
			player_facing, guarding, player_windup_progress, player_attack_extension, player_is_kicking, player_kick_extension, player_attack_name,
			player_hit_flash, player_flash_color, player_motion_phase, player_velocity.length(), player_face_swelling, player_cut_count, draw_offset
		)
	if ko_fall_active and not ko_victim_is_player:
		_draw_ko_fallen_fighter(
			opponent_shorts_color, opponent_skin_color, opponent_hair_color, opponent_hair_style,
			opponent_face_swelling, opponent_cut_count,
			-player_facing, draw_offset
		)
	else:
		_draw_fighter(
			opponent_position, opponent_shorts_color, opponent_skin_color, opponent_hair_color, opponent_hair_style, Color("#f6d8d1"),
			-player_facing, opponent_guarding, opponent_windup_progress, opponent_attack_extension, opponent_is_kicking, opponent_kick_extension, opponent_attack_name,
			opponent_hit_flash, opponent_flash_color, opponent_motion_phase, opponent_velocity.length(), opponent_face_swelling, opponent_cut_count, draw_offset
		)
	if ko_presentation_phase == KOPresentationPhase.NONE and player_rocked_timer > 0.0:
		draw_string(ThemeDB.fallback_font, player_position + Vector2(-58.0, -138.0), "WOBBLED", HORIZONTAL_ALIGNMENT_CENTER, 116.0, 12, RED)
	if ko_presentation_phase == KOPresentationPhase.NONE and opponent_rocked_timer > 0.0:
		draw_string(ThemeDB.fallback_font, opponent_position + Vector2(-58.0, -138.0), "WOBBLED", HORIZONTAL_ALIGNMENT_CENTER, 116.0, 12, RED)
	if show_hitboxes and ko_presentation_phase == KOPresentationPhase.NONE:
		var player_body_offset := _fighter_body_offset(player_facing, player_hit_flash, player_motion_phase, player_velocity.length())
		var opponent_body_offset := _fighter_body_offset(-player_facing, opponent_hit_flash, opponent_motion_phase, opponent_velocity.length())
		_draw_fighter_hitboxes(
			player_position, player_facing, player_body_offset, pending_attack_name,
			player_strike_animation_timer, player_active_extension, player_attack_hit_checked
		)
		_draw_fighter_hitboxes(
			opponent_position, -player_facing, opponent_body_offset, opponent_attack_name,
			opponent_strike_animation_timer, opponent_active_extension, opponent_attack_hit_checked
		)
	if ko_presentation_phase == KOPresentationPhase.NONE and opponent_blitz_timer > 0.0:
		var blitz_banner_position := Vector2(opponent_position.x - 48.0, opponent_position.y - 156.0)
		draw_rect(Rect2(blitz_banner_position, Vector2(96.0, 24.0)), Color("#101115e8"))
		draw_rect(Rect2(blitz_banner_position, Vector2(3.0, 24.0)), RED)
		draw_string(ThemeDB.fallback_font, blitz_banner_position + Vector2(0.0, 18.0), "BLITZ!", HORIZONTAL_ALIGNMENT_CENTER, 96.0, 14, TEXT)
	if ko_presentation_phase == KOPresentationPhase.NONE and opponent_windup > 0.0:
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
	draw_rect(Rect2(Vector2(24.0, 641.0), Vector2(430.0, 56.0)), Color("#111115d8"))
	draw_rect(Rect2(Vector2(24.0, 641.0), Vector2(3.0, 56.0)), ACCENT)
	draw_string(ThemeDB.fallback_font, Vector2(38.0, 662.0), "A / D MOVE    Q / E HOOKS    LMB JAB    RMB CROSS", HORIZONTAL_ALIGNMENT_LEFT, 405.0, 11, TEXT)
	draw_string(ThemeDB.fallback_font, Vector2(38.0, 683.0), "R FRONT KICK    F REAR KICK    W BLOCK    ESC PAUSE", HORIZONTAL_ALIGNMENT_LEFT, 405.0, 11, MUTED)
	if ko_presentation_phase != KOPresentationPhase.NONE:
		draw_rect(Rect2(Vector2(520.0, 136.0), Vector2(240.0, 34.0)), Color("#101115ed"))
		draw_rect(Rect2(Vector2(520.0, 136.0), Vector2(4.0, 34.0)), RED)
		draw_string(ThemeDB.fallback_font, Vector2(520.0, 159.0), "KNOCKOUT", HORIZONTAL_ALIGNMENT_CENTER, 240.0, 18, TEXT)
		draw_string(
			ThemeDB.fallback_font, Vector2(480.0, 184.0), "SPACE OR CLICK TO SKIP",
			HORIZONTAL_ALIGNMENT_CENTER, 320.0, 12, MUTED
		)


func _spawn_blood_stain(position: Vector2) -> void:
	var radius := randf_range(3.0, 6.0)
	for stain_index in range(blood_stains.size()):
		var stain: Dictionary = blood_stains[stain_index]
		var stain_position: Vector2 = stain["position"]
		if stain_position.distance_to(position) > 22.0:
			continue
		var old_radius: float = stain["radius"]
		var old_area := old_radius * old_radius
		var new_area := radius * radius
		var total_area := old_area + new_area
		blood_stains[stain_index]["position"] = (stain_position * old_area + position * new_area) / total_area
		blood_stains[stain_index]["radius"] = minf(sqrt(total_area), 20.0)
		return
	blood_stains.append({
		"position": position,
		"radius": radius,
		"rotation": randf_range(-PI, PI)
	})
	if blood_stains.size() > 18:
		blood_stains.pop_front()


func _draw_blood_stains() -> void:
	for stain in blood_stains:
		var stain_position: Vector2 = stain["position"]
		var radius: float = stain["radius"]
		var rotation: float = stain["rotation"]
		draw_circle(stain_position, radius * 0.62, Color(0.31, 0.025, 0.045, 0.82))
		draw_circle(stain_position + Vector2(-radius * 0.16, -radius * 0.18), radius * 0.18, Color(0.52, 0.045, 0.065, 0.78))
		var droplet_angles := [0.25, 1.8, 3.3, 5.0]
		var droplet_sizes := [0.22, 0.17, 0.2, 0.16]
		for droplet_index in range(droplet_angles.size()):
			var angle: float = droplet_angles[droplet_index] + rotation
			var droplet_size: float = droplet_sizes[droplet_index]
			var droplet_position := stain_position + Vector2(cos(angle), sin(angle)) * minf(radius * 1.45, 10.0)
			draw_circle(
				droplet_position, minf(radius * droplet_size, 2.2),
				Color(0.38, 0.025, 0.045, 0.8)
			)


func _draw_fighter_hitboxes(
	center: Vector2, facing: float, body_offset: Vector2, attack_name: String, strike_timer: float,
	strike_extension: float, hit_checked: bool
) -> void:
	var head_center := _fighter_screen_point(center, body_offset, Vector2(facing * 2.0, -53.0))
	draw_circle(head_center, 20.0 * 1.45, Color(0.1, 0.85, 0.9, 0.12))
	draw_arc(head_center, 20.0 * 1.45, 0.0, TAU, 48, Color("#39d6dc"), 2.0)
	var torso_top_left := _fighter_screen_point(center, body_offset, Vector2(-27.0, -24.0))
	var torso_rect := Rect2(torso_top_left, Vector2(54.0, 55.0) * 1.45)
	draw_rect(torso_rect, Color(0.1, 0.85, 0.9, 0.1))
	draw_rect(torso_rect, Color("#39d6dc"), false, 2.0)
	if strike_timer > 0.0 and strike_extension >= 0.55:
		var contact_point := _fighter_strike_contact_point(center, facing, body_offset, attack_name, strike_extension)
		var radius := 8.0 * 1.45 if attack_name == "FRONT KICK" or attack_name == "REAR KICK" else 10.0 * 1.45
		var hitbox_color := Color("#73f0a3") if hit_checked else Color("#ffb83f")
		draw_circle(contact_point, radius, Color(hitbox_color.r, hitbox_color.g, hitbox_color.b, 0.2))
		draw_arc(contact_point, radius, 0.0, TAU, 32, hitbox_color, 2.5)


func _draw_fighter(
	center: Vector2,
	shorts: Color,
	skin: Color,
	hair: Color,
	hair_style: int,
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
	cut_count: int,
	draw_offset: Vector2
) -> void:
	var fighter_scale := 1.45
	var scale_pivot := center + Vector2(0.0, 77.0)
	draw_set_transform(scale_pivot * (1.0 - fighter_scale) + draw_offset, 0.0, Vector2(fighter_scale, fighter_scale))
	var hurt := hit_flash > 0.0
	var movement_ratio := clampf(move_speed / 250.0, 0.0, 1.0)
	var body_offset := _fighter_body_offset(facing, hit_flash, motion_phase, move_speed)
	var stride := sin(motion_phase * 5.2) * 7.0 * movement_ratio
	var arm_sway := sin(motion_phase * 5.2) * 5.0 * movement_ratio
	var body_center := center + body_offset
	var skin_color := skin.lerp(flash_color, 0.55 if hurt else 0.0)
	var torso_shadow := skin_color.lerp(Color("#58362e"), 0.24)
	var torso_highlight := skin_color.lerp(Color("#ffe3c8"), 0.20)
	var shorts_color := shorts.lerp(flash_color, 0.55 if hurt else 0.0)
	var glove_color := gloves.lerp(flash_color, 0.4 if hurt else 0.0)
	var hair_color := hair
	var hip := body_center + Vector2(0.0, 22.0)
	var lead_shoulder := body_center + Vector2(facing * 14.0, -9.0)
	var rear_shoulder := body_center + Vector2(-facing * 14.0, -9.0)
	var lead_elbow := Vector2(facing * 24.0, -12.0 + arm_sway * 0.2)
	var rear_elbow := Vector2(facing * 18.0, -1.0 - arm_sway * 0.2)
	var lead_hand := Vector2(facing * 36.0, -32.0 + arm_sway * 0.2)
	var rear_hand := Vector2(facing * 29.0, -25.0 - arm_sway * 0.2)
	if is_guarding:
		lead_hand = Vector2(facing * 20.0, -39.0)
		rear_hand = Vector2(facing * 27.0, -31.0)
		lead_elbow = Vector2(facing * 15.0, -20.0)
		rear_elbow = Vector2(facing * 17.0, -13.0)
	elif windup_progress > 0.0:
		lead_hand = Vector2(facing * 36.0, -32.0).lerp(Vector2(facing * 20.0, -39.0), windup_progress)
		rear_hand = Vector2(facing * 29.0, -25.0).lerp(Vector2(facing * 27.0, -31.0), windup_progress)
		lead_elbow = Vector2(facing * 24.0, -12.0).lerp(Vector2(facing * 15.0, -20.0), windup_progress)
		rear_elbow = Vector2(facing * 18.0, -1.0).lerp(Vector2(facing * 17.0, -13.0), windup_progress)
		if attack_name == "CROSS" or attack_name == "RIGHT HOOK":
			if attack_name == "CROSS":
				lead_hand = Vector2(facing * 36.0, -32.0)
				rear_hand = Vector2(facing * 29.0, -25.0).lerp(Vector2(facing * 18.0, -39.0), windup_progress)
				rear_elbow = Vector2(facing * 18.0, -1.0).lerp(Vector2(facing * 12.0, -14.0), windup_progress)
			else:
				lead_hand = Vector2(facing * 20.0, -39.0)
				rear_hand = Vector2(facing * 29.0, -25.0).lerp(Vector2(facing * 38.0, -28.0), windup_progress)
				rear_elbow = Vector2(facing * 18.0, -1.0).lerp(Vector2(facing * 29.0, -8.0), windup_progress)
		elif attack_name == "LEFT HOOK":
			lead_hand = Vector2(facing * 36.0, -32.0).lerp(Vector2(facing * 24.0, -22.0), windup_progress)
			lead_elbow = Vector2(facing * 24.0, -12.0).lerp(Vector2(facing * 31.0, -11.0), windup_progress)
	elif attack_extension > 0.0:
		if attack_name == "CROSS":
			lead_hand = Vector2(facing * 36.0, -32.0)
			rear_hand = Vector2(facing * (18.0 + 80.0 * attack_extension), -39.0 + 2.0 * attack_extension)
			rear_elbow = Vector2(facing * (12.0 + 30.0 * attack_extension), -14.0 + 8.0 * attack_extension)
		elif attack_name == "LEFT HOOK":
			lead_hand = Vector2(facing * (36.0 + 25.0 * attack_extension), -32.0 - 3.0 * attack_extension)
			lead_elbow = Vector2(facing * (24.0 + 9.0 * attack_extension), -12.0 - 4.0 * attack_extension)
			rear_hand = Vector2(facing * 27.0, -31.0)
		elif attack_name == "RIGHT HOOK":
			lead_hand = Vector2(facing * 20.0, -39.0)
			rear_hand = Vector2(facing * (29.0 + 60.0 * attack_extension), -25.0 - 4.0 * attack_extension)
			rear_elbow = Vector2(facing * (18.0 + 22.0 * attack_extension), -1.0 - 5.0 * attack_extension)
		else:
			lead_hand = Vector2(facing * (36.0 + 34.0 * attack_extension), -32.0 - 2.0 * attack_extension)
			lead_elbow = Vector2(facing * (24.0 + 11.0 * attack_extension), -12.0 - 5.0 * attack_extension)
			rear_hand = Vector2(facing * 27.0, -31.0)

	var shadow_points := PackedVector2Array()
	for i in range(16):
		var angle := TAU * float(i) / 16.0
		shadow_points.append(body_center + Vector2(cos(angle) * 30.0, 94.0 + sin(angle) * 8.0))
	draw_colored_polygon(shadow_points, Color(0.02, 0.03, 0.04, 0.38))
	if hurt:
		draw_circle(body_center + Vector2(0.0, 3.0), 43.0, Color(1.0, 0.22, 0.18, 0.13))

	var rear_knee := body_center + Vector2(-facing * 23.0 + stride, 69.0 - absf(stride) * 0.25)
	var lead_knee := body_center + Vector2(facing * 23.0 - stride, 69.0 - absf(stride) * 0.25)
	var rear_ankle := rear_knee + Vector2(-facing * 9.0, 22.0)
	var lead_ankle := lead_knee + Vector2(facing * 9.0, 22.0)
	var is_front_kicking := is_kicking and attack_name == "FRONT KICK"
	var is_rear_kicking := is_kicking and attack_name == "REAR KICK"
	if not is_rear_kicking:
		draw_line(hip + Vector2(-facing * 9.0, 8.0), rear_knee, Color("#111115"), 18.0)
		draw_line(hip + Vector2(-facing * 9.0, 8.0), rear_knee, shorts_color, 16.0)
		draw_line(rear_knee, rear_ankle, Color("#111115"), 13.0)
		draw_line(rear_knee, rear_ankle, skin_color, 11.0)
	if not is_front_kicking:
		draw_line(hip + Vector2(facing * 9.0, 8.0), lead_knee, Color("#111115"), 18.0)
		draw_line(hip + Vector2(facing * 9.0, 8.0), lead_knee, shorts_color, 16.0)
		draw_line(lead_knee, lead_ankle, Color("#111115"), 13.0)
		draw_line(lead_knee, lead_ankle, skin_color, 11.0)
	if not is_rear_kicking:
		_draw_bare_foot(rear_ankle, facing, skin_color)
	if not is_front_kicking:
		_draw_bare_foot(lead_ankle, facing, skin_color)
	var torso_outline := PackedVector2Array([
		body_center + Vector2(-18.0, -20.0), body_center + Vector2(-11.0, -24.0),
		body_center + Vector2(11.0, -24.0), body_center + Vector2(18.0, -20.0),
		body_center + Vector2(25.0, -11.0), body_center + Vector2(22.0, 9.0),
		body_center + Vector2(16.0, 21.0), body_center + Vector2(-16.0, 21.0),
		body_center + Vector2(-22.0, 9.0), body_center + Vector2(-25.0, -11.0)
	])
	draw_colored_polygon(torso_outline, skin_color)
	torso_outline.append(torso_outline[0])
	draw_polyline(torso_outline, Color("#111115"), 1.5, true)
	draw_line(body_center + Vector2(-20.0, -14.0), body_center + Vector2(-3.0, -10.0), torso_highlight, 2.5, true)
	draw_line(body_center + Vector2(3.0, -10.0), body_center + Vector2(20.0, -14.0), torso_highlight, 2.5, true)
	draw_line(body_center + Vector2(-18.0, -4.0), body_center + Vector2(-3.0, 1.0), torso_shadow, 1.5, true)
	draw_line(body_center + Vector2(3.0, 1.0), body_center + Vector2(18.0, -4.0), torso_shadow, 1.5, true)
	draw_line(body_center + Vector2(-18.0, -3.0), body_center + Vector2(-5.0, 1.0), torso_highlight, 1.0, true)
	draw_line(body_center + Vector2(5.0, 1.0), body_center + Vector2(18.0, -3.0), torso_highlight, 1.0, true)
	draw_line(body_center + Vector2(0.0, -9.0), body_center + Vector2(0.0, 19.0), torso_shadow, 1.2, true)
	draw_line(body_center + Vector2(-9.0, 12.0), body_center + Vector2(-2.0, 12.0), torso_shadow, 1.5, true)
	draw_line(body_center + Vector2(2.0, 12.0), body_center + Vector2(9.0, 12.0), torso_shadow, 1.5, true)
	draw_line(body_center + Vector2(-8.0, 18.0), body_center + Vector2(-2.0, 18.0), torso_shadow, 1.5, true)
	draw_line(body_center + Vector2(2.0, 18.0), body_center + Vector2(8.0, 18.0), torso_shadow, 1.5, true)
	draw_line(body_center + Vector2(-8.0, 13.0), body_center + Vector2(-2.0, 13.0), torso_highlight, 0.9, true)
	draw_line(body_center + Vector2(2.0, 13.0), body_center + Vector2(8.0, 13.0), torso_highlight, 0.9, true)
	draw_line(body_center + Vector2(-7.0, 19.0), body_center + Vector2(-2.0, 19.0), torso_highlight, 0.9, true)
	draw_line(body_center + Vector2(2.0, 19.0), body_center + Vector2(7.0, 19.0), torso_highlight, 0.9, true)
	draw_circle(body_center + Vector2(0.0, 21.0), 1.2, torso_shadow)
	draw_line(body_center + Vector2(-22.0, -7.0), body_center + Vector2(-17.0, 12.0), torso_shadow, 1.5, true)
	draw_line(body_center + Vector2(22.0, -7.0), body_center + Vector2(17.0, 12.0), torso_shadow, 1.5, true)
	draw_colored_polygon(PackedVector2Array([
		hip + Vector2(-20.0, -1.0), hip + Vector2(20.0, -1.0),
		hip + Vector2(25.0, 17.0), hip + Vector2(6.0, 19.0),
		hip + Vector2(0.0, 13.0), hip + Vector2(-7.0, 19.0),
		hip + Vector2(-24.0, 17.0)
	]), shorts_color)
	draw_line(hip + Vector2(-18.0, 2.0), hip + Vector2(18.0, 2.0), Color("#f1e8cf"), 4.0)
	draw_line(hip + Vector2(-18.0, 14.0), hip + Vector2(-7.0, 17.0), shorts_color.lerp(Color("#f4f0e9"), 0.3), 2.0)
	draw_line(hip + Vector2(7.0, 17.0), hip + Vector2(20.0, 13.0), shorts_color.lerp(Color("#f4f0e9"), 0.3), 2.0)
	draw_line(hip + Vector2(facing * 17.0, 4.0), hip + Vector2(facing * 21.0, 14.0), shorts_color.lerp(Color("#101014"), 0.35), 2.0)
	if is_kicking:
		var kick_side := -1.0 if is_rear_kicking else 1.0
		var kick_hip := hip + Vector2(facing * 9.0 * kick_side, 8.0)
		var kick_knee := body_center + Vector2(facing * lerpf(23.0, 48.0, kick_extension), lerpf(69.0, 25.0, kick_extension))
		var kick_foot := body_center + Vector2(facing * lerpf(23.0, 82.0, kick_extension), lerpf(91.0, 15.0, kick_extension))
		draw_line(kick_hip, kick_knee, Color("#111115"), 17.0, true)
		draw_line(kick_hip, kick_knee, shorts_color, 15.0, true)
		draw_line(kick_knee, kick_foot, Color("#111115"), 14.0, true)
		draw_line(kick_knee, kick_foot, skin_color, 12.0, true)
		draw_line(kick_foot, kick_foot + Vector2(facing * 14.0, -2.0), Color("#111115"), 13.0, true)
		draw_line(kick_foot, kick_foot + Vector2(facing * 14.0, -2.0), skin_color, 11.0, true)
		draw_line(kick_knee.lerp(kick_foot, 0.3), kick_knee.lerp(kick_foot, 0.72), skin_color.lerp(Color("#ffffff"), 0.22), 2.0, true)
		_draw_bare_foot(kick_foot + Vector2(facing * 4.0, -1.0), facing, skin_color)
	var head := body_center + Vector2(facing * 2.0, -53.0)
	draw_line(body_center + Vector2(0.0, -24.0), head + Vector2(0.0, 15.0), skin_color, 11.0)
	draw_circle(head, 20.0, skin_color)
	draw_arc(head, 20.0, 0.0, TAU, 32, skin_color.lerp(Color("#111115"), 0.4), 1.5)
	var face_shadow := skin_color.lerp(Color("#58362e"), 0.3)
	var face_highlight := skin_color.lerp(Color("#fff0d6"), 0.2)
	_draw_fighter_hair(head, facing, hair_color, hair_style)
	var ear := head + Vector2(-facing * 14.0, 1.0)
	draw_circle(ear, 4.2, skin_color.lerp(face_shadow, 0.18))
	draw_arc(ear, 4.2, 0.0, TAU, 20, face_shadow, 1.1)
	draw_line(ear + Vector2(-facing * 1.5, -2.0), ear + Vector2(facing * 1.5, 2.0), face_shadow, 1.0, true)
	draw_line(head + Vector2(facing * 4.0, -2.0), head + Vector2(facing * 12.0, -2.5), face_highlight, 2.5, true)
	draw_circle(head + Vector2(facing * 9.0, -2.5), 1.5, Color("#182027"))
	draw_circle(head + Vector2(facing * 9.5, -3.0), 0.45, Color("#f8eee0"))
	draw_line(head + Vector2(facing * 3.0, -8.0), head + Vector2(facing * 12.0, -7.0), hair_color, 2.5, true)
	draw_line(head + Vector2(facing * 10.0, -1.0), head + Vector2(facing * 13.0, 4.0), face_shadow, 1.5, true)
	draw_line(head + Vector2(facing * 13.0, 4.0), head + Vector2(facing * 9.0, 6.0), face_shadow, 1.5, true)
	draw_circle(head + Vector2(facing * 11.0, 5.0), 0.8, face_shadow)
	draw_line(head + Vector2(facing * 5.0, 10.0), head + Vector2(facing * 12.0, 9.0), Color("#743f3a"), 1.6, true)
	draw_line(head + Vector2(facing * 6.0, 12.0), head + Vector2(facing * 11.0, 11.5), face_highlight, 1.0, true)
	draw_line(head + Vector2(facing * 4.0, 15.0), head + Vector2(facing * 11.0, 14.0), face_shadow, 1.0, true)
	if face_swelling > 0.0:
		draw_circle(head + Vector2(facing * 4.0, 5.0), 5.0 + face_swelling * 3.0, Color(0.58, 0.12, 0.15, 0.28 * face_swelling))
	draw_line(head + Vector2(facing * 2.0, 2.0), head + Vector2(facing * 6.0, 4.0), face_highlight, 0.9, true)
	var cut_offsets := [Vector2(7.0, -6.0), Vector2(11.0, 2.0), Vector2(2.0, 8.0)]
	for cut_index in range(cut_count):
		var cut_start: Vector2 = head + Vector2(facing * cut_offsets[cut_index].x, cut_offsets[cut_index].y)
		var cut_end := cut_start + Vector2(facing * 4.0, 3.0)
		draw_line(cut_start, cut_end, Color("#4b1018"), 3.0)
		draw_line(cut_start + Vector2(facing, 0.0), cut_end - Vector2(facing, 0.0), Color("#a8202b"), 1.0)
	var punch_active := (windup_progress > 0.0 or attack_extension > 0.0) and (
		attack_name == "JAB" or attack_name == "CROSS"
		or attack_name == "LEFT HOOK" or attack_name == "RIGHT HOOK"
	)
	var rear_hand_punching := attack_name == "CROSS" or attack_name == "RIGHT HOOK"
	_draw_fighter_arm(
		rear_shoulder, rear_elbow, rear_hand, facing, skin_color, glove_color,
		is_guarding or (punch_active and rear_hand_punching)
	)
	_draw_fighter_arm(
		lead_shoulder, lead_elbow, lead_hand, facing, skin_color, glove_color,
		is_guarding or (punch_active and not rear_hand_punching)
	)
	draw_set_transform(draw_offset, 0.0, Vector2.ONE)


func _initialize_ko_ragdoll(delta: float) -> void:
	ko_ragdoll_points.clear()
	ko_ragdoll_previous.clear()
	ko_ragdoll_radii.clear()
	ko_ragdoll_links.clear()
	var victim_position := player_position if ko_victim_is_player else opponent_position
	var other_position := opponent_position if ko_victim_is_player else player_position
	var facing := 1.0 if other_position.x >= victim_position.x else -1.0
	var local_points: Array[Vector2] = [
		Vector2(facing * 2.0, -53.0), Vector2(0.0, -30.0),
		Vector2(facing * 14.0, -9.0), Vector2(facing * 24.0, -12.0), Vector2(facing * 36.0, -32.0),
		Vector2(-facing * 14.0, -9.0), Vector2(facing * 18.0, -1.0), Vector2(facing * 29.0, -25.0),
		Vector2(0.0, 22.0), Vector2(facing * 23.0, 69.0), Vector2(facing * 32.0, 91.0),
		Vector2(facing * 47.0, 93.0), Vector2(-facing * 23.0, 69.0), Vector2(-facing * 32.0, 91.0),
		Vector2(-facing * 47.0, 93.0)
	]
	var pelvis_pivot := Vector2(0.0, 22.0)
	var lean_angle := ko_fall_direction * (0.42 if ko_face_hit else 0.26)
	var shared_velocity := Vector2(ko_fall_direction * (310.0 if ko_face_hit else 245.0), -42.0)
	var joint_radii: Array[float] = [25.0, 10.0, 11.0, 8.0, 8.0, 11.0, 8.0, 8.0, 17.0, 10.0, 8.0, 6.0, 10.0, 8.0, 6.0]
	for joint_index in range(local_points.size()):
		var local_point: Vector2 = local_points[joint_index]
		local_point = pelvis_pivot + (local_point - pelvis_pivot).rotated(lean_angle)
		var point := _fighter_screen_point(victim_position, Vector2.ZERO, local_point)
		ko_ragdoll_points.append(point)
		ko_ragdoll_radii.append(joint_radii[joint_index])
		var velocity := shared_velocity + Vector2(randf_range(-6.0, 6.0), randf_range(-5.0, 5.0))
		if joint_index == KORagdollJoint.HEAD:
			velocity += Vector2(ko_fall_direction * (48.0 if ko_face_hit else 22.0), -18.0)
		elif joint_index == KORagdollJoint.NECK:
			velocity += Vector2(ko_fall_direction * 18.0, -8.0)
		elif joint_index == KORagdollJoint.LEAD_WRIST or joint_index == KORagdollJoint.REAR_WRIST:
			velocity.x += ko_fall_direction * 12.0
		elif joint_index == KORagdollJoint.LEAD_ANKLE or joint_index == KORagdollJoint.REAR_ANKLE:
			velocity.x -= ko_fall_direction * 14.0
		ko_ragdoll_previous.append(point - velocity * delta)
	var link_data := [
		[KORagdollJoint.HEAD, KORagdollJoint.NECK, 8.0],
		[KORagdollJoint.NECK, KORagdollJoint.PELVIS, 18.0],
		[KORagdollJoint.NECK, KORagdollJoint.LEAD_SHOULDER, 9.0],
		[KORagdollJoint.LEAD_SHOULDER, KORagdollJoint.LEAD_ELBOW, 8.0],
		[KORagdollJoint.LEAD_ELBOW, KORagdollJoint.LEAD_WRIST, 7.0],
		[KORagdollJoint.NECK, KORagdollJoint.REAR_SHOULDER, 9.0],
		[KORagdollJoint.REAR_SHOULDER, KORagdollJoint.REAR_ELBOW, 8.0],
		[KORagdollJoint.REAR_ELBOW, KORagdollJoint.REAR_WRIST, 7.0],
		[KORagdollJoint.PELVIS, KORagdollJoint.LEAD_KNEE, 12.0],
		[KORagdollJoint.LEAD_KNEE, KORagdollJoint.LEAD_ANKLE, 8.0],
		[KORagdollJoint.LEAD_ANKLE, KORagdollJoint.LEAD_TOE, 6.0],
		[KORagdollJoint.PELVIS, KORagdollJoint.REAR_KNEE, 12.0],
		[KORagdollJoint.REAR_KNEE, KORagdollJoint.REAR_ANKLE, 8.0],
		[KORagdollJoint.REAR_ANKLE, KORagdollJoint.REAR_TOE, 6.0]
	]
	for link in link_data:
		_add_ko_ragdoll_link(int(link[0]), int(link[1]), float(link[2]))


func _add_ko_ragdoll_link(start_joint: int, end_joint: int, radius: float) -> void:
	ko_ragdoll_links.append({
		"start": start_joint,
		"end": end_joint,
		"length": ko_ragdoll_points[start_joint].distance_to(ko_ragdoll_points[end_joint]),
		"radius": radius
	})


func _update_ko_ragdoll(delta: float) -> void:
	if ko_ragdoll_points.is_empty():
		return
	var frame_delta := minf(delta, 0.05)
	var damping_per_frame := 0.985 if ko_presentation_phase == KOPresentationPhase.FALL else 0.86
	var damping := pow(damping_per_frame, frame_delta * 60.0)
	for joint_index in range(ko_ragdoll_points.size()):
		var point := ko_ragdoll_points[joint_index]
		var displacement := (point - ko_ragdoll_previous[joint_index]) * damping
		ko_ragdoll_previous[joint_index] = point
		ko_ragdoll_points[joint_index] = point + displacement + Vector2(0.0, KO_RAGDOLL_GRAVITY * frame_delta * frame_delta)
	for _iteration in range(KO_RAGDOLL_SOLVER_ITERATIONS):
		_solve_ko_ragdoll_bones()
		_solve_ko_ragdoll_joint_collisions()
		_solve_ko_ragdoll_body_collisions()
		_solve_ko_ragdoll_ground()


func _solve_ko_ragdoll_bones() -> void:
	for link in ko_ragdoll_links:
		var start_index: int = link["start"]
		var end_index: int = link["end"]
		var difference := ko_ragdoll_points[end_index] - ko_ragdoll_points[start_index]
		var length := difference.length()
		if length <= 0.001:
			continue
		var correction := difference * ((length - float(link["length"])) / (length * 2.0))
		ko_ragdoll_points[start_index] += correction
		ko_ragdoll_points[end_index] -= correction


func _solve_ko_ragdoll_joint_collisions() -> void:
	for first_index in range(ko_ragdoll_points.size()):
		for second_index in range(first_index + 1, ko_ragdoll_points.size()):
			if _ko_ragdoll_joints_connected(first_index, second_index):
				continue
			var difference := ko_ragdoll_points[first_index] - ko_ragdoll_points[second_index]
			var distance := difference.length()
			var min_distance := ko_ragdoll_radii[first_index] + ko_ragdoll_radii[second_index]
			if distance >= min_distance:
				continue
			var normal := difference / distance if distance > 0.001 else Vector2.RIGHT
			var correction := normal * ((min_distance - distance) * 0.5)
			ko_ragdoll_points[first_index] += correction
			ko_ragdoll_points[second_index] -= correction


func _solve_ko_ragdoll_body_collisions() -> void:
	for first_link_index in range(ko_ragdoll_links.size()):
		var first_link: Dictionary = ko_ragdoll_links[first_link_index]
		for second_link_index in range(first_link_index + 1, ko_ragdoll_links.size()):
			var second_link: Dictionary = ko_ragdoll_links[second_link_index]
			if (
				first_link["start"] == second_link["start"] or first_link["start"] == second_link["end"]
				or first_link["end"] == second_link["start"] or first_link["end"] == second_link["end"]
			):
				continue
			for first_sample in range(1, 4):
				var first_t := float(first_sample) * 0.25
				var first_point: Vector2 = ko_ragdoll_points[first_link["start"]].lerp(
					ko_ragdoll_points[first_link["end"]], first_t
				)
				for second_sample in range(1, 4):
					var second_t := float(second_sample) * 0.25
					var second_point: Vector2 = ko_ragdoll_points[second_link["start"]].lerp(
						ko_ragdoll_points[second_link["end"]], second_t
					)
					var difference := first_point - second_point
					var distance := difference.length()
					var min_distance := float(first_link["radius"]) + float(second_link["radius"])
					if distance >= min_distance:
						continue
					var normal := difference / distance if distance > 0.001 else Vector2.RIGHT
					var correction := normal * ((min_distance - distance) * 0.12)
					ko_ragdoll_points[first_link["start"]] += correction * (1.0 - first_t)
					ko_ragdoll_points[first_link["end"]] += correction * first_t
					ko_ragdoll_points[second_link["start"]] -= correction * (1.0 - second_t)
					ko_ragdoll_points[second_link["end"]] -= correction * second_t


func _solve_ko_ragdoll_ground() -> void:
	for joint_index in range(ko_ragdoll_points.size()):
		var point := ko_ragdoll_points[joint_index]
		var floor_y := KO_GROUND_Y - ko_ragdoll_radii[joint_index]
		if point.y > floor_y:
			point.y = floor_y
			var previous_point := ko_ragdoll_previous[joint_index]
			previous_point.y = point.y
			previous_point.x = lerpf(previous_point.x, point.x, 0.08)
			ko_ragdoll_previous[joint_index] = previous_point
		point.x = clampf(point.x, 105.0 + ko_ragdoll_radii[joint_index], 1175.0 - ko_ragdoll_radii[joint_index])
		ko_ragdoll_points[joint_index] = point
	for link in ko_ragdoll_links:
		for sample_index in range(1, 4):
			var t := float(sample_index) * 0.25
			var start_index: int = link["start"]
			var end_index: int = link["end"]
			var sample_point: Vector2 = ko_ragdoll_points[start_index].lerp(ko_ragdoll_points[end_index], t)
			var floor_y := KO_GROUND_Y - float(link["radius"])
			if sample_point.y <= floor_y:
				continue
			var correction := sample_point.y - floor_y
			var start_point := ko_ragdoll_points[start_index]
			var end_point := ko_ragdoll_points[end_index]
			start_point.y -= correction * (1.0 - t)
			end_point.y -= correction * t
			ko_ragdoll_points[start_index] = start_point
			ko_ragdoll_points[end_index] = end_point
			var start_previous := ko_ragdoll_previous[start_index]
			var end_previous := ko_ragdoll_previous[end_index]
			start_previous.y = start_point.y
			end_previous.y = end_point.y
			ko_ragdoll_previous[start_index] = start_previous
			ko_ragdoll_previous[end_index] = end_previous


func _ko_ragdoll_joints_connected(first_index: int, second_index: int) -> bool:
	for link in ko_ragdoll_links:
		if (
			(link["start"] == first_index and link["end"] == second_index)
			or (link["start"] == second_index and link["end"] == first_index)
		):
			return true
	return false


func _draw_ko_fallen_fighter(
	shorts: Color, skin: Color, hair: Color, hair_style: int, face_swelling: float, cut_count: int,
	facing: float, draw_offset: Vector2
) -> void:
	if ko_ragdoll_points.size() != KO_RAGDOLL_JOINT_COUNT:
		return
	var head: Vector2 = ko_ragdoll_points[KORagdollJoint.HEAD]
	var neck: Vector2 = ko_ragdoll_points[KORagdollJoint.NECK]
	var pelvis: Vector2 = ko_ragdoll_points[KORagdollJoint.PELVIS]
	var shadow := PackedVector2Array()
	for point_index in range(16):
		var angle := TAU * float(point_index) / 16.0
		shadow.append(Vector2(pelvis.x + cos(angle) * 72.0, KO_GROUND_Y + sin(angle) * 7.0))
	draw_colored_polygon(shadow, Color(0.02, 0.03, 0.04, 0.42))

	_draw_ko_bone(KORagdollJoint.PELVIS, KORagdollJoint.REAR_KNEE, shorts, 26.0)
	_draw_ko_bone(KORagdollJoint.REAR_KNEE, KORagdollJoint.REAR_ANKLE, skin, 17.0)
	_draw_ko_bone(KORagdollJoint.REAR_ANKLE, KORagdollJoint.REAR_TOE, skin, 12.0)
	_draw_ko_bone(KORagdollJoint.NECK, KORagdollJoint.REAR_SHOULDER, skin, 17.0)
	_draw_ko_bone(KORagdollJoint.REAR_SHOULDER, KORagdollJoint.REAR_ELBOW, skin, 15.0)
	_draw_ko_bone(KORagdollJoint.REAR_ELBOW, KORagdollJoint.REAR_WRIST, skin, 13.0)
	_draw_ko_bone(KORagdollJoint.HEAD, KORagdollJoint.NECK, skin, 15.0)
	_draw_ko_bone(KORagdollJoint.NECK, KORagdollJoint.PELVIS, skin, 39.0)
	var torso_axis := (neck - pelvis).normalized()
	var torso_side := Vector2(-torso_axis.y, torso_axis.x)
	draw_line(
		neck.lerp(pelvis, 0.48) - torso_side * 10.0,
		neck.lerp(pelvis, 0.48) + torso_side * 10.0,
		skin.lerp(Color("#58362e"), 0.22), 1.8, true
	)
	_draw_ko_bone(KORagdollJoint.NECK, KORagdollJoint.LEAD_SHOULDER, skin, 17.0)
	_draw_ko_bone(KORagdollJoint.LEAD_SHOULDER, KORagdollJoint.LEAD_ELBOW, skin, 15.0)
	_draw_ko_bone(KORagdollJoint.LEAD_ELBOW, KORagdollJoint.LEAD_WRIST, skin, 13.0)
	_draw_ko_bone(KORagdollJoint.PELVIS, KORagdollJoint.LEAD_KNEE, shorts, 26.0)
	_draw_ko_bone(KORagdollJoint.LEAD_KNEE, KORagdollJoint.LEAD_ANKLE, skin, 17.0)
	_draw_ko_bone(KORagdollJoint.LEAD_ANKLE, KORagdollJoint.LEAD_TOE, skin, 12.0)

	var pelvis_shape := PackedVector2Array([
		pelvis - torso_axis * 11.0 - torso_side * 18.0,
		pelvis + torso_axis * 9.0 - torso_side * 19.0,
		pelvis + torso_axis * 9.0 + torso_side * 19.0,
		pelvis - torso_axis * 11.0 + torso_side * 18.0
	])
	draw_colored_polygon(pelvis_shape, shorts)
	pelvis_shape.append(pelvis_shape[0])
	draw_polyline(pelvis_shape, Color("#111115"), 2.0, true)
	draw_line(pelvis - torso_axis * 7.0 - torso_side * 15.0, pelvis - torso_axis * 7.0 + torso_side * 15.0, Color("#f1e8cf"), 3.0, true)

	var lead_hand: Vector2 = ko_ragdoll_points[KORagdollJoint.LEAD_WRIST]
	var rear_hand: Vector2 = ko_ragdoll_points[KORagdollJoint.REAR_WRIST]
	draw_circle(rear_hand, 8.5, Color("#111115"))
	draw_circle(rear_hand, 6.0, Color("#f6f1e7"))
	draw_circle(lead_hand, 8.5, Color("#111115"))
	draw_circle(lead_hand, 6.0, Color("#f6f1e7"))
	var head_axis := (head - neck).normalized()
	if head_axis.length_squared() < 0.001:
		head_axis = Vector2.UP
	var head_rotation := Vector2.UP.angle_to(head_axis)
	draw_set_transform(head + draw_offset, head_rotation, Vector2(1.45, 1.45))
	var face_shadow := skin.lerp(Color("#58362e"), 0.3)
	var face_highlight := skin.lerp(Color("#fff0d6"), 0.2)
	draw_circle(Vector2.ZERO, 20.0, skin)
	draw_arc(Vector2.ZERO, 20.0, 0.0, TAU, 32, skin.lerp(Color("#111115"), 0.4), 1.5)
	_draw_fighter_hair(Vector2.ZERO, facing, hair, hair_style)
	var ear := Vector2(-facing * 14.0, 1.0)
	draw_circle(ear, 4.2, skin.lerp(face_shadow, 0.18))
	draw_arc(ear, 4.2, 0.0, TAU, 20, face_shadow, 1.1)
	draw_line(Vector2(facing * 4.0, -2.0), Vector2(facing * 12.0, -2.5), face_highlight, 2.5, true)
	draw_circle(Vector2(facing * 9.0, -2.5), 1.5, Color("#182027"))
	draw_circle(Vector2(facing * 9.5, -3.0), 0.45, Color("#f8eee0"))
	draw_line(Vector2(facing * 3.0, -8.0), Vector2(facing * 12.0, -7.0), hair, 2.5, true)
	draw_line(Vector2(facing * 10.0, -1.0), Vector2(facing * 13.0, 4.0), face_shadow, 1.5, true)
	draw_line(Vector2(facing * 13.0, 4.0), Vector2(facing * 9.0, 6.0), face_shadow, 1.5, true)
	draw_line(Vector2(facing * 5.0, 10.0), Vector2(facing * 12.0, 9.0), Color("#743f3a"), 1.6, true)
	draw_line(Vector2(facing * 6.0, 12.0), Vector2(facing * 11.0, 11.5), face_highlight, 1.0, true)
	if face_swelling > 0.0:
		draw_circle(Vector2(facing * 4.0, 5.0), 5.0 + face_swelling * 3.0, Color(0.58, 0.12, 0.15, 0.28 * face_swelling))
	var cut_offsets := [Vector2(7.0, -6.0), Vector2(11.0, 2.0), Vector2(2.0, 8.0)]
	for cut_index in range(cut_count):
		var cut_start: Vector2 = Vector2(facing * cut_offsets[cut_index].x, cut_offsets[cut_index].y)
		var cut_end := cut_start + Vector2(facing * 4.0, 3.0)
		draw_line(cut_start, cut_end, Color("#4b1018"), 3.0)
		draw_line(cut_start + Vector2(facing, 0.0), cut_end - Vector2(facing, 0.0), Color("#a8202b"), 1.0)
	draw_set_transform(draw_offset)


func _draw_ko_bone(start_joint: int, end_joint: int, color: Color, width: float) -> void:
	var start: Vector2 = ko_ragdoll_points[start_joint]
	var finish: Vector2 = ko_ragdoll_points[end_joint]
	draw_line(start, finish, Color("#111115"), width + 2.0, true)
	draw_line(start, finish, color, width, true)


func _draw_fighter_hair(head: Vector2, facing: float, hair_color: Color, style: int) -> void:
	match style:
		0:
			draw_arc(head + Vector2(0.0, -2.0), 19.0, PI, TAU, 24, hair_color, 4.0)
			draw_line(head + Vector2(-14.0, -8.0), head + Vector2(14.0, -8.0), hair_color, 2.0, true)
		1:
			draw_colored_polygon(PackedVector2Array([
				head + Vector2(-16.0, -8.0), head + Vector2(-15.0, -17.0),
				head + Vector2(-7.0, -22.0), head + Vector2(5.0, -21.0),
				head + Vector2(15.0, -15.0), head + Vector2(18.0, -7.0),
				head + Vector2(9.0, -11.0), head + Vector2(3.0, -8.0),
				head + Vector2(-5.0, -11.0)
			]), hair_color)
			draw_line(head + Vector2(-8.0, -19.0), head + Vector2(4.0, -21.0), hair_color.lerp(Color("#d4b28b"), 0.18), 1.5, true)
		2:
			draw_arc(head + Vector2(0.0, -3.0), 19.0, PI, TAU, 24, hair_color, 6.0)
			for curl_index in range(7):
				var curl_x := -14.0 + float(curl_index) * 4.5
				var curl_y := -16.0 - (3.0 if curl_index > 1 and curl_index < 5 else 0.0)
				draw_circle(head + Vector2(curl_x, curl_y), 3.2, hair_color)
		3:
			draw_colored_polygon(PackedVector2Array([
				head + Vector2(-15.0, -8.0), head + Vector2(-14.0, -19.0),
				head + Vector2(-11.0, -25.0), head + Vector2(8.0, -25.0),
				head + Vector2(14.0, -18.0), head + Vector2(15.0, -8.0),
				head + Vector2(7.0, -10.0), head + Vector2(-4.0, -10.0)
			]), hair_color)
			draw_line(head + Vector2(-8.0, -22.0), head + Vector2(7.0, -22.0), hair_color.lerp(Color("#d4b28b"), 0.16), 1.5, true)
		_:
			draw_colored_polygon(PackedVector2Array([
				head + Vector2(-16.0, -8.0), head + Vector2(-15.0, -17.0),
				head + Vector2(-7.0, -22.0), head + Vector2(5.0, -23.0),
				head + Vector2(15.0, -15.0), head + Vector2(18.0, -7.0),
				head + Vector2(10.0, -10.0), head + Vector2(3.0, -12.0),
				head + Vector2(-5.0, -10.0)
			]), hair_color)
			draw_line(head + Vector2(-7.0, -20.0), head + Vector2(facing * 12.0, -17.0), hair_color.lerp(Color("#d4b28b"), 0.18), 1.5, true)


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


func _cross_motion(remaining: float, duration: float) -> float:
	if remaining <= 0.0 or duration <= 0.0:
		return 0.0
	var progress := clampf(1.0 - remaining / duration, 0.0, 1.0)
	if progress < 0.42:
		return _ease_in_out(progress / 0.42)
	return 1.0 - _ease_in_out((progress - 0.42) / 0.58)


func _kick_motion(windup_remaining: float, windup_duration: float, strike_remaining: float, strike_duration: float) -> float:
	if windup_remaining > 0.0 and windup_duration > 0.0:
		return 0.36 * _windup_ease(windup_remaining, windup_duration)
	if strike_remaining <= 0.0 or strike_duration <= 0.0:
		return 0.0
	var progress := clampf(1.0 - strike_remaining / strike_duration, 0.0, 1.0)
	if progress < 0.28:
		return lerpf(0.36, 1.0, _ease_in_out(progress / 0.28))
	return lerpf(1.0, 0.0, _ease_in_out((progress - 0.28) / 0.72))


func _draw_fighter_arm(
	shoulder: Vector2, elbow_offset: Vector2, wrist_offset: Vector2, facing: float,
	skin: Color, glove: Color, fist_closed: bool
) -> void:
	var elbow := shoulder + elbow_offset
	var wrist := shoulder + wrist_offset
	var upper_axis := (elbow - shoulder).normalized()
	var upper_side := Vector2(-upper_axis.y, upper_axis.x)
	var forearm_axis := (wrist - elbow).normalized()
	var forearm_side := Vector2(-forearm_axis.y, forearm_axis.x)
	var hand_axis := Vector2(facing, 0.12).normalized()
	var hand_side := Vector2(-hand_axis.y, hand_axis.x)
	var skin_shadow := skin.lerp(Color("#58362e"), 0.25)
	var skin_highlight := skin.lerp(Color("#fff0d6"), 0.28)
	draw_line(shoulder, elbow, Color("#111115"), 20.0, true)
	draw_line(shoulder, elbow, skin, 18.0, true)
	draw_line(
		shoulder.lerp(elbow, 0.22) + upper_side * 5.0,
		shoulder.lerp(elbow, 0.68) + upper_side * 5.0,
		skin_highlight, 1.7, true
	)
	draw_line(
		shoulder.lerp(elbow, 0.38) - upper_side * 5.0,
		shoulder.lerp(elbow, 0.72) - upper_side * 5.0,
		skin_shadow, 1.1, true
	)
	draw_circle(elbow, 10.0, Color("#111115"))
	draw_circle(elbow, 8.5, skin)
	draw_line(elbow, wrist, Color("#111115"), 16.0, true)
	draw_line(elbow, wrist, skin, 14.0, true)
	draw_line(
		elbow.lerp(wrist, 0.2) + forearm_side * 4.0,
		elbow.lerp(wrist, 0.78) + forearm_side * 4.0,
		skin_highlight, 1.5, true
	)
	draw_line(
		elbow.lerp(wrist, 0.3) - forearm_side * 4.0,
		elbow.lerp(wrist, 0.82) - forearm_side * 4.0,
		skin_shadow, 1.0, true
	)

	var cuff_center := wrist + hand_axis * 2.0
	draw_line(cuff_center - hand_side * 6.0, cuff_center + hand_side * 6.0, Color("#111115"), 13.0, true)
	draw_line(cuff_center - hand_side * 5.0, cuff_center + hand_side * 5.0, glove, 10.0, true)
	draw_line(
		cuff_center - hand_side * 4.0 + hand_axis * 1.0,
		cuff_center + hand_side * 4.0 + hand_axis * 1.0,
		glove.lerp(Color("#ffffff"), 0.32), 1.3, true
	)

	if fist_closed:
		var fist_shape := PackedVector2Array([
			wrist + hand_axis * 2.0 - hand_side * 5.0,
			wrist + hand_axis * 4.0 - hand_side * 7.0,
			wrist + hand_axis * 12.0 - hand_side * 6.0,
			wrist + hand_axis * 16.0 - hand_side * 3.0,
			wrist + hand_axis * 16.0 + hand_side * 4.0,
			wrist + hand_axis * 12.0 + hand_side * 7.0,
			wrist + hand_axis * 4.0 + hand_side * 6.0
		])
		draw_colored_polygon(fist_shape, glove)
		fist_shape.append(fist_shape[0])
		draw_polyline(fist_shape, Color("#111115"), 2.0, true)
		for seam_index in range(3):
			var seam_start := wrist + hand_axis * 11.0 + hand_side * (-3.5 + float(seam_index) * 3.5)
			draw_line(
				seam_start, seam_start + hand_axis * 3.0,
				glove.lerp(Color("#111115"), 0.24), 1.0, true
			)
		draw_line(
			wrist + hand_axis * 5.0 - hand_side * 4.0,
			wrist + hand_axis * 13.0 - hand_side * 4.0,
			glove.lerp(Color("#ffffff"), 0.28), 1.2, true
		)
		return

	var palm_shape := PackedVector2Array([
		wrist + hand_axis * 2.0 - hand_side * 4.0,
		wrist + hand_axis * 4.0 - hand_side * 6.0,
		wrist + hand_axis * 13.0 - hand_side * 5.0,
		wrist + hand_axis * 16.0 - hand_side * 2.0,
		wrist + hand_axis * 16.0 + hand_side * 4.0,
		wrist + hand_axis * 12.0 + hand_side * 6.0,
		wrist + hand_axis * 4.0 + hand_side * 5.0
	])
	draw_colored_polygon(palm_shape, skin)
	palm_shape.append(palm_shape[0])
	draw_polyline(palm_shape, Color("#111115"), 1.5, true)
	var glove_pad := PackedVector2Array([
		wrist + hand_axis * 4.0 - hand_side * 4.2,
		wrist + hand_axis * 5.0 - hand_side * 4.8,
		wrist + hand_axis * 12.0 - hand_side * 4.0,
		wrist + hand_axis * 14.0 - hand_side * 2.4,
		wrist + hand_axis * 13.0 + hand_side * 2.4,
		wrist + hand_axis * 10.0 + hand_side * 4.2,
		wrist + hand_axis * 5.0 + hand_side * 3.8
	])
	draw_colored_polygon(glove_pad, glove)
	glove_pad.append(glove_pad[0])
	draw_polyline(glove_pad, Color("#111115"), 1.4, true)
	draw_line(
		wrist + hand_axis * 6.0 - hand_side * 2.8,
		wrist + hand_axis * 11.0 - hand_side * 2.8,
		glove.lerp(Color("#ffffff"), 0.3), 1.0, true
	)

	var finger_lengths := [4.5, 5.5, 5.0, 4.0]
	for finger_index in range(4):
		var side_offset := (float(finger_index) - 1.5) * 2.8
		var finger_base := wrist + hand_axis * 13.0 + hand_side * side_offset
		var finger_length: float = finger_lengths[finger_index]
		var finger_tip := finger_base + hand_axis * finger_length + hand_side * (side_offset * 0.24)
		var finger_width := 1.15 if finger_index == 3 else 1.4
		var finger_shape := PackedVector2Array([
			finger_base - hand_side * finger_width,
			finger_base + hand_side * finger_width,
			finger_tip + hand_side * finger_width * 0.65,
			finger_tip - hand_side * finger_width * 0.65
		])
		draw_colored_polygon(finger_shape, skin)
		finger_shape.append(finger_shape[0])
		draw_polyline(finger_shape, Color("#111115"), 0.9, true)
		draw_line(
			finger_base + hand_axis * 3.0 - hand_side * finger_width * 0.55,
			finger_base + hand_axis * 3.0 + hand_side * finger_width * 0.55,
			skin_shadow, 0.75, true
		)
		draw_line(
			finger_tip - hand_axis * 1.5 - hand_side * finger_width * 0.4,
			finger_tip - hand_axis * 1.5 + hand_side * finger_width * 0.4,
			skin_highlight, 0.7, true
		)
	var thumb_base := wrist + hand_axis * 6.0 + hand_side * 5.0
	var thumb_tip := wrist + hand_axis * 11.0 + hand_side * 9.0
	draw_line(thumb_base, thumb_tip, Color("#111115"), 4.0, true)
	draw_line(thumb_base, thumb_tip, skin, 2.8, true)
	draw_line(
		thumb_base.lerp(thumb_tip, 0.55) - hand_axis * 1.0,
		thumb_base.lerp(thumb_tip, 0.55) + hand_axis * 1.0,
		skin_shadow, 0.8, true
	)


func _draw_bare_foot(ankle: Vector2, facing: float, skin: Color) -> void:
	var foot_shape := PackedVector2Array([
		ankle + Vector2(-facing * 5.0, -4.5),
		ankle + Vector2(facing * 4.0, -5.0),
		ankle + Vector2(facing * 13.0, -2.5),
		ankle + Vector2(facing * 17.0, 1.5),
		ankle + Vector2(facing * 15.0, 6.0),
		ankle + Vector2(facing * 5.0, 7.0),
		ankle + Vector2(-facing * 5.0, 3.5)
	])
	draw_colored_polygon(foot_shape, skin)
	foot_shape.append(foot_shape[0])
	draw_polyline(foot_shape, Color("#111115"), 1.8, true)
	for toe_index in range(3):
		var toe_start := ankle + Vector2(facing * (9.0 + float(toe_index) * 1.3), -1.5 + float(toe_index) * 1.6)
		draw_line(toe_start, toe_start + Vector2(facing * 2.5, 1.0), skin.lerp(Color("#603f35"), 0.35), 0.8, true)


func _apply_face_damage(player_is_victim: bool, damage: float, cut_chance: float, spawn_stain: bool = true) -> void:
	if player_is_victim:
		player_face_swelling = minf(1.0, player_face_swelling + 0.12 + damage * 0.012)
		if player_cut_count < 3 and randf() < cut_chance:
			player_cut_count += 1
			if spawn_stain:
				_spawn_blood_stain(player_position + Vector2(0.0, 94.0))
	else:
		opponent_face_swelling = minf(1.0, opponent_face_swelling + 0.12 + damage * 0.012)
		if opponent_cut_count < 3 and randf() < cut_chance:
			opponent_cut_count += 1
			if spawn_stain:
				_spawn_blood_stain(opponent_position + Vector2(0.0, 94.0))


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
	_make_label(main_menu_board, "Local cards lead to regional scouts, then a shot at the\nApex Championship. Each promotion brings a new opponent,\na new crowd, and a new story.", Vector2(30.0, 244.0), Vector2(540.0, 110.0), 16, TEXT)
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
	hitbox_button = _make_button(settings_panel, "", Vector2(32.0, 372.0), Vector2(576.0, 50.0), _toggle_hitboxes)
	_make_label(settings_panel, "A / D MOVE    Q LEFT HOOK    E RIGHT HOOK    LMB JAB    RMB CROSS\nR FRONT KICK    F REAR KICK    HOLD W TO BLOCK    ESC PAUSE", Vector2(32.0, 431.0), Vector2(576.0, 52.0), 12, TEXT)
	_make_button(settings_panel, "BACK TO MAIN MENU", Vector2(32.0, 490.0), Vector2(576.0, 44.0), _close_settings, true)

	pause_panel = _make_panel(self, Vector2(400.0, 204.0), Vector2(480.0, 340.0), PANEL)
	_make_label(pause_panel, "TIME OUT", Vector2(28.0, 26.0), Vector2(420.0, 40.0), 24, TEXT)
	_make_label(pause_panel, "Breathe. The fight is still yours.", Vector2(30.0, 81.0), Vector2(420.0, 26.0), 13, MUTED)
	_make_button(pause_panel, "RESUME  /  ESC", Vector2(28.0, 137.0), Vector2(424.0, 54.0), _resume_bout, true)
	_make_button(pause_panel, "END BOUT  /  MAIN MENU", Vector2(28.0, 209.0), Vector2(424.0, 48.0), _end_bout_to_menu)

	fight_hud = Control.new()
	fight_hud.size = Vector2(1280.0, 720.0)
	fight_hud.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(fight_hud)
	var player_card := _make_panel(fight_hud, Vector2(24.0, 22.0), Vector2(420.0, 86.0), Color("#101115e8"))
	var opponent_card := _make_panel(fight_hud, Vector2(836.0, 22.0), Vector2(420.0, 86.0), Color("#101115e8"))
	player_card.mouse_filter = Control.MOUSE_FILTER_IGNORE
	opponent_card.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var opponent_accent := opponent_card.get_child(0) as ColorRect
	opponent_accent.color = Color("#d0d2d7")
	player_name_label = _make_label(player_card, "CONTENDER", Vector2(16.0, 8.0), Vector2(388.0, 22.0), 15, TEXT)
	player_status_label = _make_label(player_card, "FIGHTER HEALTH", Vector2(16.0, 30.0), Vector2(388.0, 12.0), 9, MUTED)
	player_health_fill = _make_health_bar(player_card, Vector2(16.0, 44.0), Vector2(FIGHTER_BAR_WIDTH, 12.0), ACCENT)
	player_stamina_fill = _make_health_bar(player_card, Vector2(16.0, 66.0), Vector2(FIGHTER_BAR_WIDTH, 6.0), Color("#d7b653"))
	_make_label(player_card, "STAMINA", Vector2(16.0, 73.0), Vector2(75.0, 10.0), 8, MUTED)
	opponent_name_label = _make_label(opponent_card, "LEO VARGA", Vector2(16.0, 8.0), Vector2(388.0, 22.0), 15, TEXT)
	opponent_name_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	opponent_style_label = _make_label(opponent_card, "OPPONENT", Vector2(16.0, 30.0), Vector2(388.0, 12.0), 9, MUTED)
	opponent_style_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	opponent_health_fill = _make_health_bar(opponent_card, Vector2(16.0, 44.0), Vector2(FIGHTER_BAR_WIDTH, 12.0), Color("#d0d2d7"))
	opponent_stamina_fill = _make_health_bar(opponent_card, Vector2(16.0, 66.0), Vector2(FIGHTER_BAR_WIDTH, 6.0), Color("#d7b653"))
	var opponent_stamina_label := _make_label(opponent_card, "STAMINA", Vector2(16.0, 73.0), Vector2(388.0, 10.0), 8, MUTED)
	opponent_stamina_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	fight_clock_panel = _make_panel(fight_hud, Vector2(492.0, 606.0), Vector2(296.0, 82.0), Color("#101115f2"))
	fight_clock_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	fight_round_label = _make_label(fight_clock_panel, "ROUND 1 / 3", Vector2(12.0, 6.0), Vector2(272.0, 16.0), 10, ACCENT)
	fight_round_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	fight_timer_label = _make_label(fight_clock_panel, "01:00", Vector2(12.0, 20.0), Vector2(272.0, 36.0), 28, TEXT)
	fight_timer_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	fight_message = _make_label(fight_clock_panel, "LIVE FIGHT NIGHT", Vector2(12.0, 58.0), Vector2(272.0, 16.0), 10, MUTED)
	fight_message.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER

	result_panel = _make_panel(self, Vector2(320.0, 195.0), Vector2(640.0, 340.0), PANEL)
	result_title = _make_label(result_panel, "", Vector2(32.0, 32.0), Vector2(496.0, 52.0), 28, ACCENT)
	result_details = _make_label(result_panel, "", Vector2(34.0, 100.0), Vector2(570.0, 150.0), 13, TEXT)
	result_button = _make_button(result_panel, "CONTINUE", Vector2(32.0, 260.0), Vector2(576.0, 48.0), _return_from_result, true)
	fps_label = _make_label(self, "FPS --", Vector2(565.0, 4.0), Vector2(150.0, 18.0), 11, MUTED)
	fps_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	var version := str(ProjectSettings.get_setting("application/config/version", "0.0.9")).trim_prefix("v")
	build_label = _make_label(self, "BUILD v%s" % version, Vector2(1080.0, 683.0), Vector2(170.0, 20.0), 11, MUTED)
	build_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	for hud_label in [player_name_label, player_status_label, opponent_name_label, opponent_style_label, fight_round_label, fight_timer_label, fight_message, fps_label, build_label]:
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
	label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	label.add_theme_font_size_override("font_size", font_size)
	label.add_theme_color_override("font_color", color)
	parent.add_child(label)
	return label


func _make_panel(parent: Control, position: Vector2, panel_size: Vector2, color: Color) -> Panel:
	var panel := Panel.new()
	panel.position = position
	panel.size = panel_size
	panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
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
	background.mouse_filter = Control.MOUSE_FILTER_IGNORE
	parent.add_child(background)
	var fill := ColorRect.new()
	fill.position = position
	fill.size = bar_size
	fill.color = fill_color
	fill.mouse_filter = Control.MOUSE_FILTER_IGNORE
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
	player_name_label.text = "CONTENDER%s" % ("  /  AI" if ai_vs_ai_mode else "")
	player_status_label.text = "AI SHOWCASE" if ai_vs_ai_mode else "PLAYER CORNER"
	opponent_name_label.text = current_opponent_name.to_upper()
	opponent_style_label.text = current_opponent_style.to_upper()
	player_health_fill.size.x = FIGHTER_BAR_WIDTH * player_health / MAX_HEALTH
	opponent_health_fill.size.x = FIGHTER_BAR_WIDTH * opponent_health / MAX_HEALTH
	player_stamina_fill.size.x = FIGHTER_BAR_WIDTH * player_stamina / _max_stamina()
	opponent_stamina_fill.size.x = FIGHTER_BAR_WIDTH * opponent_stamina / OPPONENT_MAX_STAMINA
	var seconds_remaining := int(ceil(bout_time))
	fight_round_label.text = "ROUND %d / %d" % [bout_round, ROUND_COUNT]
	fight_timer_label.text = "%02d:%02d" % [seconds_remaining / 60, seconds_remaining % 60]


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


func _spawn_blood_splash(origin: Vector2, direction: Vector2) -> void:
	var base_direction := direction.normalized()
	if base_direction == Vector2.ZERO:
		base_direction = Vector2.RIGHT
	var blood_colors := [Color("#8d1322"), Color("#c52335"), Color("#560d18")]
	for particle_index in range(7):
		var velocity := base_direction.rotated(randf_range(-1.25, 1.25)) * randf_range(65.0, 145.0)
		var lifetime := randf_range(0.12, 0.25)
		hit_particles.append({
			"position": origin,
			"velocity": velocity,
			"lifetime": lifetime,
			"max_lifetime": lifetime,
			"size": randf_range(1.5, 3.2),
			"color": blood_colors[particle_index % blood_colors.size()]
		})


func _spawn_blood_hit_effect(impact_point: Vector2, direction: Vector2, mat_position: Vector2) -> void:
	_spawn_blood_splash(impact_point, direction)
	_spawn_blood_stain(mat_position)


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
	if not sound_enabled and is_instance_valid(crowd_cheer_player):
		crowd_cheer_player.stop()
		crowd_cheer_intensity = 0.0
	_save_settings()
	_update_settings_buttons()


func _toggle_hitboxes() -> void:
	show_hitboxes = not show_hitboxes
	_save_settings()
	_update_settings_buttons()
	queue_redraw()


func _update_settings_buttons() -> void:
	if is_instance_valid(fullscreen_button):
		fullscreen_button.text = "DISPLAY MODE: FULLSCREEN" if is_fullscreen else "DISPLAY MODE: WINDOWED"
		screen_shake_button.text = "IMPACT CAMERA SHAKE: ON" if screen_shake_enabled else "IMPACT CAMERA SHAKE: OFF"
		show_fps_button.text = "FPS COUNTER: ON" if show_fps else "FPS COUNTER: OFF"
		sound_button.text = "FIGHT AUDIO: ON" if sound_enabled else "FIGHT AUDIO: OFF"
		hitbox_button.text = "SHOW HITBOXES: ON" if show_hitboxes else "SHOW HITBOXES: OFF"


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
	show_hitboxes = bool(settings.get_value("combat", "show_hitboxes", false))
	show_fps = bool(settings.get_value("display", "show_fps", true))
	sound_enabled = bool(settings.get_value("audio", "sound_effects", true))
	if is_fullscreen:
		DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_FULLSCREEN)


func _save_settings() -> void:
	var settings := ConfigFile.new()
	settings.set_value("display", "fullscreen", is_fullscreen)
	settings.set_value("display", "show_fps", show_fps)
	settings.set_value("combat", "screen_shake", screen_shake_enabled)
	settings.set_value("combat", "show_hitboxes", show_hitboxes)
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
	opponent_attack_chance = 0.52 + float(selected_promotion) * 0.04
	_start_bout()


func _start_quick_fight() -> void:
	is_career_bout = false
	ai_vs_ai_mode = false
	var opponent_index := randi_range(0, EXHIBITION_OPPONENTS.size() - 1)
	current_opponent_name = EXHIBITION_OPPONENTS[opponent_index]
	current_opponent_style = EXHIBITION_STYLES[opponent_index]
	opponent_damage_bonus = [0.0, 0.3, 0.6][opponent_index]
	opponent_kick_chance = [0.15, 0.28, 0.62][opponent_index]
	opponent_attack_chance = [0.52, 0.60, 0.56][opponent_index]
	_start_bout()


func _start_ai_showcase() -> void:
	is_career_bout = false
	ai_vs_ai_mode = true
	var opponent_index := randi_range(0, EXHIBITION_OPPONENTS.size() - 1)
	current_opponent_name = EXHIBITION_OPPONENTS[opponent_index]
	current_opponent_style = EXHIBITION_STYLES[opponent_index]
	opponent_damage_bonus = [0.0, 0.3, 0.6][opponent_index]
	opponent_kick_chance = [0.15, 0.28, 0.62][opponent_index]
	opponent_attack_chance = [0.52, 0.60, 0.56][opponent_index]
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
	career_news = "CAMP: You worked on %s. The next bout will test it." % attribute
	_save_career()
	_update_ui()


func _start_bout() -> void:
	screen = Screen.FIGHT
	ko_presentation_phase = KOPresentationPhase.NONE
	ko_phase_timer = 0.0
	ko_ragdoll_points.clear()
	ko_ragdoll_previous.clear()
	ko_ragdoll_radii.clear()
	ko_ragdoll_links.clear()
	player_health = MAX_HEALTH
	opponent_health = MAX_HEALTH
	player_stamina = _max_stamina()
	opponent_stamina = OPPONENT_MAX_STAMINA
	opponent_guarding = false
	opponent_guard_exhausted = false
	opponent_guard_timer = 0.0
	opponent_guard_cooldown = 0.0
	opponent_guard_reaction_timer = 0.0
	opponent_guard_tracking = false
	opponent_guard_attempted = false
	var shorts_palette: Array[Color] = [
		Color("#24262d"), Color("#23406b"), Color("#7d2530"),
		Color("#245348"), Color("#8b642a"), Color("#49315e")
	]
	var player_shorts_index := randi_range(0, shorts_palette.size() - 1)
	var opponent_shorts_index := randi_range(0, shorts_palette.size() - 2)
	if opponent_shorts_index >= player_shorts_index:
		opponent_shorts_index += 1
	player_shorts_color = shorts_palette[player_shorts_index]
	opponent_shorts_color = shorts_palette[opponent_shorts_index]
	var player_skin_index := randi_range(0, SKIN_TONES.size() - 1)
	var opponent_skin_index := randi_range(0, SKIN_TONES.size() - 2)
	if opponent_skin_index >= player_skin_index:
		opponent_skin_index += 1
	player_skin_color = SKIN_TONES[player_skin_index]
	opponent_skin_color = SKIN_TONES[opponent_skin_index]
	var player_hair_index := randi_range(0, HAIR_TONES.size() - 1)
	var opponent_hair_index := randi_range(0, HAIR_TONES.size() - 1)
	player_hair_color = HAIR_TONES[player_hair_index]
	opponent_hair_color = HAIR_TONES[opponent_hair_index]
	player_hair_style = randi_range(0, 4)
	opponent_hair_style = randi_range(0, 3)
	if opponent_hair_style >= player_hair_style:
		opponent_hair_style += 1
	player_stamina_recovery_delay = 0.0
	opponent_stamina_recovery_delay = 0.0
	player_rocked_timer = 0.0
	opponent_rocked_timer = 0.0
	bout_time = ROUND_LENGTH
	bout_round = 1
	round_break_timer = 0.0
	player_cooldown = 0.0
	player_recovery = 0.0
	player_attack_windup = 0.0
	pending_attack_damage = 0.0
	pending_attack_heavy = false
	pending_attack_name = "JAB"
	pending_attack_is_kick = false
	player_hitstun = 0.0
	opponent_hitstun = 0.0
	player_fight_stats = _new_fight_stats()
	opponent_fight_stats = _new_fight_stats()
	player_round_stats = _new_fight_stats()
	opponent_round_stats = _new_fight_stats()
	judge_scorecards.clear()
	for judge_index in range(JUDGE_NAMES.size()):
		judge_scorecards.append({
			"name": JUDGE_NAMES[judge_index],
			"player_total": 0,
			"opponent_total": 0,
			"rounds": []
		})
	player_hit_flash = 0.0
	opponent_hit_flash = 0.0
	player_face_swelling = 0.0
	opponent_face_swelling = 0.0
	player_cut_count = 0
	opponent_cut_count = 0
	opponent_cooldown = 0.0
	opponent_windup = 0.0
	opponent_attack_name = "CROSS"
	opponent_attack_startup = 0.52
	opponent_attack_is_kick = false
	opponent_blitz_timer = 0.0
	opponent_blitz_cooldown = randf_range(20.0, 40.0)
	opponent_backstep_timer = 0.0
	opponent_backstep_cooldown = randf_range(3.0, 7.0)
	player_strike_animation_timer = 0.0
	opponent_strike_animation_timer = 0.0
	player_attack_hit_checked = false
	opponent_attack_hit_checked = false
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
	player_ai_retreat_timer = 0.0
	hit_particles.clear()
	blood_stains.clear()
	player_position = PLAYER_START
	opponent_position = OPPONENT_START
	guarding = false
	player_guard_exhausted = false
	fight_timer_label.text = "ROUND 1 / 3  60"
	fight_message.text = "AI VS AI  /  WATCHING" if ai_vs_ai_mode else "3 ROUNDS  /  CLEAN WORK"
	_update_ui()
	queue_redraw()


func _begin_next_round() -> void:
	ko_presentation_phase = KOPresentationPhase.NONE
	ko_phase_timer = 0.0
	bout_round += 1
	bout_time = ROUND_LENGTH
	round_break_timer = ROUND_BREAK_LENGTH
	player_stamina = minf(_max_stamina(), player_stamina + _max_stamina() * 0.32)
	opponent_stamina = minf(OPPONENT_MAX_STAMINA, opponent_stamina + OPPONENT_MAX_STAMINA * 0.32)
	player_stamina_recovery_delay = 0.0
	opponent_stamina_recovery_delay = 0.0
	player_cooldown = 0.0
	player_recovery = 0.0
	player_attack_windup = 0.0
	opponent_cooldown = 0.8
	opponent_windup = 0.0
	opponent_attack_name = "CROSS"
	opponent_attack_is_kick = false
	opponent_guarding = false
	opponent_guard_timer = 0.0
	opponent_guard_cooldown = 0.0
	opponent_guard_reaction_timer = 0.0
	opponent_guard_tracking = false
	opponent_guard_attempted = false
	if opponent_blitz_timer > 0.0:
		opponent_blitz_timer = 0.0
		opponent_blitz_cooldown = randf_range(20.0, 40.0)
	opponent_backstep_timer = 0.0
	opponent_backstep_cooldown = randf_range(3.0, 7.0)
	player_hitstun = 0.0
	opponent_hitstun = 0.0
	player_rocked_timer = 0.0
	opponent_rocked_timer = 0.0
	player_hit_flash = 0.0
	opponent_hit_flash = 0.0
	player_strike_animation_timer = 0.0
	opponent_strike_animation_timer = 0.0
	player_attack_hit_checked = false
	opponent_attack_hit_checked = false
	hitstop_timer = 0.0
	player_velocity = Vector2.ZERO
	opponent_velocity = Vector2.ZERO
	player_position = PLAYER_START
	opponent_position = OPPONENT_START
	player_ai_retreat_timer = 0.0
	guarding = false
	player_guard_exhausted = false
	hit_particles.clear()
	player_round_stats = _new_fight_stats()
	opponent_round_stats = _new_fight_stats()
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
	if player_stamina <= 0.0:
		player_guard_exhausted = true
	player_cooldown = cooldown
	player_recovery = startup + recovery
	player_attack_windup = startup
	pending_attack_damage = base_damage
	pending_attack_heavy = is_heavy
	pending_attack_name = attack_name
	pending_attack_is_kick = is_kick
	pending_attack_startup = startup
	player_attack_hit_checked = false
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
	player_attack_hit_checked = true
	var opponent_already_cut := opponent_cut_count > 0
	var punch_direction := Vector2(1.0 if opponent_position.x >= player_position.x else -1.0, -0.08).normalized()
	var player_facing := 1.0 if opponent_position.x >= player_position.x else -1.0
	var opponent_facing := -player_facing
	var player_extension := _kick_motion(0.0, pending_attack_startup, player_strike_animation_timer, 0.34) if pending_attack_is_kick else (_cross_motion(player_strike_animation_timer, 0.34) if pending_attack_name == "CROSS" else _attack_motion(player_strike_animation_timer, 0.30))
	var player_body_offset := _fighter_body_offset(player_facing, player_hit_flash, player_motion_phase, player_velocity.length())
	var opponent_body_offset := _fighter_body_offset(opponent_facing, opponent_hit_flash, opponent_motion_phase, opponent_velocity.length())
	var attack_origin := _fighter_strike_contact_point(
		player_position, player_facing, player_body_offset, pending_attack_name, player_extension
	)
	var opponent_head := _fighter_screen_point(
		opponent_position, opponent_body_offset, Vector2(opponent_facing * 2.0, -53.0)
	)
	var head_hit := _fighter_strike_hits_head(
		player_position, player_facing, player_body_offset, pending_attack_name, player_extension,
		opponent_position, opponent_facing, opponent_body_offset
	)
	var face_impact := _fighter_face_impact_point(attack_origin, opponent_head)
	var jab_damage_scale := 0.6 if pending_attack_name == "JAB" else 1.0
	var damage := (pending_attack_damage + float(stats["technique"]) * 0.18 + float(stats["power"]) * 0.12) * 0.8 * jab_damage_scale
	var was_blocked := opponent_guarding and opponent_stamina > 0.0 and not opponent_guard_exhausted
	var was_counter := not was_blocked and (opponent_windup > 0.0 or (
		opponent_strike_animation_timer > 0.0 and not opponent_attack_hit_checked
	))
	var is_big_punch := pending_attack_name == "CROSS" or pending_attack_name.contains("HOOK")
	var caused_rock := was_counter and is_big_punch and not was_blocked
	if was_counter:
		damage *= 1.2
		opponent_windup = 0.0
		opponent_strike_animation_timer = 0.0
		opponent_attack_hit_checked = true
		opponent_cooldown = 0.72
	if was_blocked:
		damage *= 0.28
		opponent_stamina = maxf(0.0, opponent_stamina - 4.0)
		opponent_stamina_recovery_delay = 0.7
		opponent_guard_cooldown = OPPONENT_GUARD_COOLDOWN
		opponent_guard_timer = minf(opponent_guard_timer, 0.12)
		if opponent_stamina <= 0.0:
			opponent_guarding = false
			opponent_guard_exhausted = true
	if caused_rock:
		opponent_rocked_timer = randf_range(2.0, 4.0)
		opponent_hitstun = 0.34
	opponent_health = maxf(0.0, opponent_health - damage)
	if was_blocked:
		_record_block(false)
		_play_sound(block_sound, randf_range(0.92, 1.08))
	else:
		_record_clean_strike(true, damage, pending_attack_name != "JAB", was_counter, caused_rock)
		_play_sound(impact_sound, randf_range(0.94, 1.06))
		_play_crowd_cheer(1.0 if was_counter else (0.86 if pending_attack_heavy or pending_attack_is_kick else 0.34))
	var knockback := (opponent_position - player_position).normalized()
	if knockback == Vector2.ZERO:
		knockback = Vector2(punch_direction.x, 0.0)
	var push_speed := 260.0 if pending_attack_name == "FRONT KICK" else (210.0 if pending_attack_name == "REAR KICK" else (170.0 if pending_attack_heavy else 110.0))
	var push_distance := 24.0 if pending_attack_name == "FRONT KICK" else (19.0 if pending_attack_name == "REAR KICK" else (16.0 if pending_attack_heavy else 10.0))
	opponent_velocity += knockback * (push_speed * (0.58 if was_blocked else 1.0))
	opponent_hit_flash = 0.24
	opponent_flash_color = Color("#82d9ff") if was_blocked else Color("#fff6f5")
	opponent_hitstun = maxf(opponent_hitstun, 0.06 if was_blocked else (0.34 if caused_rock else (0.28 if pending_attack_heavy else 0.18)))
	if not was_blocked and not pending_attack_is_kick and head_hit:
		if opponent_already_cut:
			_spawn_blood_hit_effect(
				face_impact, punch_direction, opponent_position + Vector2(0.0, 94.0)
			)
		var cut_chance := 0.42 if pending_attack_name.contains("HOOK") else (0.28 if pending_attack_name == "CROSS" else 0.16)
		_apply_face_damage(false, damage, cut_chance, not opponent_already_cut)
	opponent_position += knockback * (push_distance * (0.55 if was_blocked else 1.0))
	_constrain_opponent_to_cage()
	var hit_origin := face_impact if head_hit else attack_origin
	_spawn_particles(hit_origin, punch_direction, Color("#82d9ff") if was_blocked else RED, 9, 1.0)
	var impact_text := "BLOCKED" if was_blocked else ("WOBBLED!" if caused_rock else ("COUNTER" if was_counter else pending_attack_name))
	var impact_color := Color("#82d9ff") if was_blocked else RED
	fight_message.text = impact_text
	_show_combat_feedback(
		impact_text if was_blocked or caused_rock or was_counter else "CLEAN HIT",
		opponent_position + Vector2(0.0, -104.0), impact_color
	)
	if ai_vs_ai_mode:
		player_ai_retreat_timer = maxf(player_ai_retreat_timer, 0.42)
	hitstop_timer = 0.045
	_trigger_screen_shake(1.5 if was_blocked else 4.0)
	if opponent_health <= 0.0:
		_start_ko_presentation(false, knockback.x, head_hit and not pending_attack_is_kick and not was_blocked)


func _resolve_opponent_attack() -> void:
	if screen != Screen.FIGHT:
		return
	opponent_attack_hit_checked = true
	var player_already_cut := player_cut_count > 0
	var incoming := (_opponent_attack_base_damage(opponent_attack_name) + opponent_damage_bonus + float(wins) * 0.12 + float(randi_range(0, 1))) * 0.8
	var was_counter := not guarding and (
		player_attack_windup > 0.0 or (player_strike_animation_timer > 0.0 and not player_attack_hit_checked)
	)
	if was_counter:
		incoming *= 1.2
		player_attack_windup = 0.0
		player_strike_animation_timer = 0.0
		player_attack_hit_checked = true
		player_cooldown = maxf(player_cooldown, 0.72)
	var is_big_punch := opponent_attack_name == "CROSS" or opponent_attack_name.contains("HOOK")
	var caused_rock := was_counter and is_big_punch
	var player_facing := 1.0 if opponent_position.x >= player_position.x else -1.0
	var opponent_facing := -player_facing
	var opponent_extension := _opponent_strike_extension()
	var opponent_body_offset := _fighter_body_offset(opponent_facing, opponent_hit_flash, opponent_motion_phase, opponent_velocity.length())
	var player_body_offset := _fighter_body_offset(player_facing, player_hit_flash, player_motion_phase, player_velocity.length())
	var contact_point := _fighter_strike_contact_point(
		opponent_position, opponent_facing, opponent_body_offset, opponent_attack_name, opponent_extension
	)
	var player_head := _fighter_screen_point(
		player_position, player_body_offset, Vector2(player_facing * 2.0, -53.0)
	)
	var head_hit := _fighter_strike_hits_head(
		opponent_position, opponent_facing, opponent_body_offset, opponent_attack_name,
		opponent_extension, player_position, player_facing, player_body_offset
	)
	var face_impact := _fighter_face_impact_point(contact_point, player_head)
	var knockback_direction := Vector2(player_facing, 0.0)
	_spawn_particles(contact_point, knockback_direction, RED, 5, 0.65)
	if guarding:
		incoming *= 0.28
		_record_block(true)
		player_stamina = maxf(0.0, player_stamina - 4.0)
		if player_stamina <= 0.0:
			player_guard_exhausted = true
		player_hitstun = 0.06
		player_flash_color = Color("#82d9ff")
		_play_sound(block_sound, randf_range(0.92, 1.08))
		fight_message.text = "BLOCK"
		_show_combat_feedback("BLOCK", player_position + Vector2(0.0, -104.0), Color("#82d9ff"))
	else:
		player_hitstun = 0.34 if caused_rock else 0.24
		player_flash_color = RED
		_play_sound(impact_sound, randf_range(0.88, 1.05))
		var is_big_strike := opponent_attack_is_kick or opponent_attack_name == "CROSS" or opponent_attack_name == "RIGHT HOOK"
		_play_crowd_cheer(0.84 if is_big_strike else 0.38)
		if caused_rock:
			player_rocked_timer = randf_range(2.0, 4.0)
			guarding = false
		fight_message.text = "WOBBLED!" if caused_rock else ("COUNTER" if was_counter else opponent_attack_name)
		_show_combat_feedback(
			"WOBBLED!" if caused_rock else ("COUNTER" if was_counter else opponent_attack_name),
			player_position + Vector2(0.0, -100.0), RED
		)
		_record_clean_strike(false, incoming, opponent_attack_name != "JAB", was_counter, caused_rock)
		if not opponent_attack_is_kick and head_hit:
			if player_already_cut:
				_spawn_blood_hit_effect(
					face_impact, Vector2(-player_facing, -0.08),
					player_position + Vector2(0.0, 94.0)
				)
			var cut_chance := 0.42 if opponent_attack_name.contains("HOOK") else (0.28 if opponent_attack_name == "CROSS" else 0.16)
			_apply_face_damage(true, incoming, cut_chance, not player_already_cut)
		if player_attack_windup > 0.0:
			player_attack_windup = 0.0
	player_hit_flash = 0.22
	player_position += Vector2(-player_facing, 0.0) * (7.0 if guarding else 18.0)
	hitstop_timer = 0.045
	_trigger_screen_shake(4.0 if not guarding else 1.5)
	player_velocity += Vector2(-player_facing, 0.0) * (80.0 if guarding else 220.0)
	_constrain_player_to_cage()
	player_health = maxf(0.0, player_health - incoming)
	var impact_color := Color("#82d9ff") if guarding else RED
	_spawn_particles(contact_point, Vector2(-player_facing, 0.0), impact_color, 9, 1.0)
	opponent_backstep_timer = maxf(opponent_backstep_timer, 0.42)
	if player_health <= 0.0:
		_start_ko_presentation(
			true, -player_facing, head_hit and not opponent_attack_is_kick and not guarding
		)


func _fighter_body_offset(facing: float, hit_flash: float, motion_phase: float, move_speed: float) -> Vector2:
	var movement_ratio := clampf(move_speed / 250.0, 0.0, 1.0)
	var breathing := sin(motion_phase * 2.2) * 1.5
	var step_bob := absf(sin(motion_phase * 5.2)) * 2.0 * movement_ratio
	return Vector2(-facing * 7.0 if hit_flash > 0.0 else 0.0, breathing - step_bob)


func _fighter_screen_point(center: Vector2, body_offset: Vector2, local_point: Vector2) -> Vector2:
	var pivot := center + Vector2(0.0, 77.0)
	return pivot + (body_offset + local_point - Vector2(0.0, 77.0)) * 1.45


func _fighter_strike_contact_point(
	center: Vector2, facing: float, body_offset: Vector2, attack_name: String, extension: float
) -> Vector2:
	if attack_name == "FRONT KICK" or attack_name == "REAR KICK":
		var kick_foot := Vector2(facing * lerpf(23.0, 82.0, extension), lerpf(91.0, 15.0, extension))
		kick_foot += Vector2(facing * 14.0, -2.0)
		return _fighter_screen_point(center, body_offset, kick_foot)
	var rear_hand := attack_name == "CROSS" or attack_name == "RIGHT HOOK"
	var shoulder := Vector2(-facing * 14.0, -9.0) if rear_hand else Vector2(facing * 14.0, -9.0)
	var wrist_offset := Vector2.ZERO
	match attack_name:
		"CROSS":
			wrist_offset = Vector2(facing * (18.0 + 80.0 * extension), -39.0 + 2.0 * extension)
		"LEFT HOOK":
			wrist_offset = Vector2(facing * (36.0 + 25.0 * extension), -32.0 - 3.0 * extension)
		"RIGHT HOOK":
			wrist_offset = Vector2(facing * (29.0 + 60.0 * extension), -25.0 - 4.0 * extension)
		_:
			wrist_offset = Vector2(facing * (36.0 + 34.0 * extension), -32.0 - 2.0 * extension)
	var fist := shoulder + wrist_offset + Vector2(facing * 5.0, 2.0)
	return _fighter_screen_point(center, body_offset, fist)


func _fighter_strike_hits_target(
	attacker_center: Vector2,
	attacker_facing: float,
	attacker_body_offset: Vector2,
	attack_name: String,
	extension: float,
	target_center: Vector2,
	target_facing: float,
	target_body_offset: Vector2
) -> bool:
	var contact_point := _fighter_strike_contact_point(
		attacker_center, attacker_facing, attacker_body_offset, attack_name, extension
	)
	var hit_radius := 8.0 * 1.45 if attack_name == "FRONT KICK" or attack_name == "REAR KICK" else 10.0 * 1.45
	var head_center := _fighter_screen_point(target_center, target_body_offset, Vector2(target_facing * 2.0, -53.0))
	if contact_point.distance_to(head_center) <= 20.0 * 1.45 + hit_radius:
		return true
	var torso_top_left := _fighter_screen_point(target_center, target_body_offset, Vector2(-27.0, -24.0))
	var torso_size := Vector2(54.0, 55.0) * 1.45
	var torso := Rect2(torso_top_left, torso_size)
	var closest_point := Vector2(
		clampf(contact_point.x, torso.position.x, torso.end.x),
		clampf(contact_point.y, torso.position.y, torso.end.y)
	)
	return contact_point.distance_to(closest_point) <= hit_radius


func _fighter_strike_hits_head(
	attacker_center: Vector2,
	attacker_facing: float,
	attacker_body_offset: Vector2,
	attack_name: String,
	extension: float,
	target_center: Vector2,
	target_facing: float,
	target_body_offset: Vector2
) -> bool:
	var contact_point := _fighter_strike_contact_point(
		attacker_center, attacker_facing, attacker_body_offset, attack_name, extension
	)
	var hit_radius := 8.0 * 1.45 if attack_name == "FRONT KICK" or attack_name == "REAR KICK" else 10.0 * 1.45
	var head_center := _fighter_screen_point(
		target_center, target_body_offset, Vector2(target_facing * 2.0, -53.0)
	)
	return contact_point.distance_to(head_center) <= 20.0 * 1.45 + hit_radius


func _fighter_face_impact_point(contact_point: Vector2, head_center: Vector2) -> Vector2:
	var direction := contact_point - head_center
	if direction.length_squared() < 0.001:
		direction = Vector2.RIGHT
	return head_center + direction.normalized() * 18.0 * 1.45


func _new_fight_stats() -> Dictionary:
	return {
		"sig_landed": 0,
		"sig_attempted": 0,
		"blocks": 0,
		"damage": 0.0,
		"power_hits": 0,
		"counter_hits": 0,
		"rocks": 0
	}


func _record_strike_attempt(player_attacking: bool) -> void:
	if player_attacking:
		player_fight_stats["sig_attempted"] = int(player_fight_stats["sig_attempted"]) + 1
		player_round_stats["sig_attempted"] = int(player_round_stats["sig_attempted"]) + 1
	else:
		opponent_fight_stats["sig_attempted"] = int(opponent_fight_stats["sig_attempted"]) + 1
		opponent_round_stats["sig_attempted"] = int(opponent_round_stats["sig_attempted"]) + 1


func _record_clean_strike(
	player_attacking: bool, damage: float, is_power: bool, was_counter: bool, caused_rock: bool
) -> void:
	var fight_stats: Dictionary = player_fight_stats if player_attacking else opponent_fight_stats
	var round_stats: Dictionary = player_round_stats if player_attacking else opponent_round_stats
	fight_stats["sig_landed"] = int(fight_stats["sig_landed"]) + 1
	fight_stats["damage"] = float(fight_stats["damage"]) + damage
	round_stats["sig_landed"] = int(round_stats["sig_landed"]) + 1
	round_stats["damage"] = float(round_stats["damage"]) + damage
	if is_power:
		fight_stats["power_hits"] = int(fight_stats["power_hits"]) + 1
		round_stats["power_hits"] = int(round_stats["power_hits"]) + 1
	if was_counter:
		fight_stats["counter_hits"] = int(fight_stats["counter_hits"]) + 1
		round_stats["counter_hits"] = int(round_stats["counter_hits"]) + 1
	if caused_rock:
		fight_stats["rocks"] = int(fight_stats["rocks"]) + 1
		round_stats["rocks"] = int(round_stats["rocks"]) + 1


func _record_block(player_defending: bool) -> void:
	if player_defending:
		player_fight_stats["blocks"] = int(player_fight_stats["blocks"]) + 1
		player_round_stats["blocks"] = int(player_round_stats["blocks"]) + 1
	else:
		opponent_fight_stats["blocks"] = int(opponent_fight_stats["blocks"]) + 1
		opponent_round_stats["blocks"] = int(opponent_round_stats["blocks"]) + 1


func _effective_round_score(round_stats: Dictionary, judge_index: int) -> float:
	return (
		float(round_stats["damage"]) * float(JUDGE_DAMAGE_WEIGHTS[judge_index])
		+ float(round_stats["sig_landed"]) * float(JUDGE_VOLUME_WEIGHTS[judge_index])
		+ float(round_stats["power_hits"]) * float(JUDGE_IMPACT_WEIGHTS[judge_index])
		+ float(round_stats["counter_hits"]) * float(JUDGE_COUNTER_WEIGHTS[judge_index])
		+ float(round_stats["rocks"]) * 2.5
	)


func _score_current_round() -> void:
	for judge_index in range(judge_scorecards.size()):
		var player_score := _effective_round_score(player_round_stats, judge_index)
		var opponent_score := _effective_round_score(opponent_round_stats, judge_index)
		var score_difference := player_score - opponent_score
		var damage_difference := float(player_round_stats["damage"]) - float(opponent_round_stats["damage"])
		var player_points := 10
		var opponent_points := 9
		if absf(score_difference) < 0.08:
			player_points = 10
			opponent_points = 10
		elif score_difference > 0.0:
			if (int(player_round_stats["rocks"]) > int(opponent_round_stats["rocks"]) and score_difference >= 1.8) or (
				damage_difference >= 8.0 and float(player_round_stats["damage"]) >= 14.0
			):
				opponent_points = 8
		else:
			if (int(opponent_round_stats["rocks"]) > int(player_round_stats["rocks"]) and score_difference <= -1.8) or (
				damage_difference <= -8.0 and float(opponent_round_stats["damage"]) >= 14.0
			):
				player_points = 8
		var judge: Dictionary = judge_scorecards[judge_index]
		judge["player_total"] = int(judge["player_total"]) + player_points
		judge["opponent_total"] = int(judge["opponent_total"]) + opponent_points
		var round_scores: Array = judge["rounds"]
		round_scores.append({"player": player_points, "opponent": opponent_points})
		judge["rounds"] = round_scores
		judge_scorecards[judge_index] = judge


func _decision_votes() -> Vector3i:
	var player_votes := 0
	var opponent_votes := 0
	var drawn_cards := 0
	for judge in judge_scorecards:
		if int(judge["player_total"]) > int(judge["opponent_total"]):
			player_votes += 1
		elif int(judge["opponent_total"]) > int(judge["player_total"]):
			opponent_votes += 1
		else:
			drawn_cards += 1
	return Vector3i(player_votes, opponent_votes, drawn_cards)


func _decision_result_label(player_won: bool) -> String:
	var votes := _decision_votes()
	var winning_votes := votes.x if player_won else votes.y
	var losing_votes := votes.y if player_won else votes.x
	if winning_votes == 3:
		return "UNANIMOUS DECISION"
	if winning_votes == 2 and losing_votes == 1:
		return "SPLIT DECISION"
	if winning_votes == 2:
		return "MAJORITY DECISION"
	return "DRAW"


func _judge_summary() -> String:
	var score_lines := PackedStringArray()
	for judge_index in range(judge_scorecards.size()):
		var judge: Dictionary = judge_scorecards[judge_index]
		score_lines.append("%s %d-%d" % [
			str(judge["name"]).replace("JUDGE ", "J"), judge["player_total"], judge["opponent_total"]
		])
	return "JUDGES: " + "  /  ".join(score_lines)


func _fight_statistics_summary() -> String:
	return "SIG STRIKES: YOU %d/%d  |  OPP %d/%d\nBLOCKS: YOU %d  |  OPP %d" % [
		player_fight_stats["sig_landed"], player_fight_stats["sig_attempted"],
		opponent_fight_stats["sig_landed"], opponent_fight_stats["sig_attempted"],
		player_fight_stats["blocks"], opponent_fight_stats["blocks"]
	]


func _finish_bout(was_decision: bool = false) -> void:
	if screen != Screen.FIGHT:
		return
	ko_presentation_phase = KOPresentationPhase.NONE
	ko_phase_timer = 0.0
	ko_ragdoll_points.clear()
	ko_ragdoll_previous.clear()
	ko_ragdoll_radii.clear()
	ko_ragdoll_links.clear()
	var votes := _decision_votes() if was_decision else Vector3i.ZERO
	var is_draw := (votes.z >= 2 or (votes.x < 2 and votes.y < 2)) if was_decision else is_equal_approx(player_health, opponent_health)
	var is_win := votes.x >= 2 if was_decision else player_health > opponent_health
	var result_method := "DRAW" if was_decision and is_draw else (_decision_result_label(is_win) if was_decision else "KO / TKO")
	if is_career_bout:
		var previous_highest_promotion := _highest_unlocked_promotion()
		if is_draw:
			draws += 1
			var draw_purse: int = PROMOTION_DRAW_PURSES[selected_promotion]
			cash += draw_purse
			result_title.text = "DRAW  /  BACK TO CAMP"
			result_title.add_theme_color_override("font_color", ACCENT)
			result_details.text = "You and %s fought to a draw. You received $%d.\nCareer record: %d - %d - %d\nThe coaches want a rematch camp before the next card." % [current_opponent_name, draw_purse, wins, losses, draws]
			career_news = "DRAW: You and %s couldn't settle it. The rematch is already being discussed." % current_opponent_name
		elif is_win:
			wins += 1
			var win_purse: int = PROMOTION_WIN_PURSES[selected_promotion]
			cash += win_purse
			result_title.text = "VICTORY  /  %s" % result_method
			result_title.add_theme_color_override("font_color", ACCENT)
			result_details.text = "You defeated %s by %s and earned $%d.\nCareer record: %d - %d - %d\nYour performance is changing the conversation." % [current_opponent_name, result_method.to_lower(), win_purse, wins, losses, draws]
			career_news = "UPSET: You beat %s at %s. The next contract is closer." % [current_opponent_name, PROMOTION_NAMES[selected_promotion]]
		else:
			losses += 1
			var loss_purse: int = PROMOTION_LOSS_PURSES[selected_promotion]
			cash += loss_purse
			result_title.text = "DEFEAT  /  %s" % result_method
			result_title.add_theme_color_override("font_color", RED)
			result_details.text = "%s won by %s. You still earned $%d.\nCareer record: %d - %d - %d\nThe road gets tougher. Regroup and build your game." % [current_opponent_name, result_method.to_lower(), loss_purse, wins, losses, draws]
			career_news = "COMEBACK: %s won by %s. Camp starts tomorrow." % [current_opponent_name, result_method.to_lower()]
		var newly_unlocked_promotion := _highest_unlocked_promotion()
		if newly_unlocked_promotion > previous_highest_promotion:
			selected_promotion = newly_unlocked_promotion
			career_news = "BREAKING: %s offered you a contract. New opponent next." % PROMOTION_NAMES[newly_unlocked_promotion]
		_save_career()
	else:
		result_title.add_theme_color_override("font_color", ACCENT if is_win or is_draw else RED)
		if ai_vs_ai_mode and is_draw:
			result_title.text = "AI SHOWCASE DRAW"
			result_details.text = "%s and the contender fought to a draw.\nNo career record or purse is affected.\nStart another showcase to watch a new matchup." % current_opponent_name
		elif ai_vs_ai_mode and is_win:
			result_title.text = "AI SHOWCASE  /  CONTENDER WINS"
			result_details.text = "The contender's AI defeated %s by %s.\nNo career record or purse is affected.\nStart another showcase to watch a new matchup." % [current_opponent_name, result_method.to_lower()]
		elif ai_vs_ai_mode:
			result_title.text = "AI SHOWCASE  /  OPPONENT WINS"
			result_details.text = "%s's AI won by %s.\nNo career record or purse is affected.\nStart another showcase to watch a new matchup." % [current_opponent_name, result_method.to_lower()]
		elif is_draw:
			result_title.text = "EXHIBITION DRAW"
			result_details.text = "%s and you fought to a draw.\nExhibitions do not change your career record or purse.\nTry a different opponent and test another approach." % current_opponent_name
		elif is_win:
			result_title.text = "EXHIBITION WIN"
			result_details.text = "You defeated %s by %s.\nYour career record and purse are unchanged.\nBring that confidence into the next fight." % [current_opponent_name, result_method.to_lower()]
		else:
			result_title.text = "EXHIBITION LOSS"
			result_details.text = "%s won by %s.\nYour career record and purse are unchanged.\nReview the distance, then try again." % [current_opponent_name, result_method.to_lower()]
	var result_summary := _fight_statistics_summary()
	if was_decision:
		result_summary = _judge_summary() + "\n" + result_summary
	result_details.text += "\n\n" + result_summary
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
	career_news = career_news.replace("Maya", "you").replace("Daria Volkov", "Marek Volkov").replace("Nadia Petrov", "Artem Petrov")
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
