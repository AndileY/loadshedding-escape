extends Node2D

const STATE_MENU: int = 0
const STATE_PLAYING: int = 1
const STATE_PAUSED: int = 2
const STATE_WIN: int = 3
const STATE_LOSE: int = 4

const WORLD_SIZE: Vector2 = Vector2(1024, 680)
const PLAYER_SIZE: Vector2 = Vector2(24, 30)
const START_POS: Vector2 = Vector2(468, 338)
const PLAYER_SPEED: float = 165.0
const SPRINT_SPEED: float = 230.0
const INTERACT_RADIUS: float = 44.0

const GREEN: Color = Color("#6AFF9F")
const RED: Color = Color("#FF3B3B")
const YELLOW: Color = Color("#FFB000")
const BLUE: Color = Color("#A9C7FF")
const WHITE: Color = Color("#F2F6FF")
const PANEL: Color = Color(0.02, 0.03, 0.045, 0.86)

var state: int = STATE_MENU
var current_stage: int = 1 
var player_pos: Vector2 = START_POS
var player_dir: Vector2 = Vector2.RIGHT
var health: int = 5
var battery: float = 100.0
var score: int = 0
var time_elapsed: float = 0.0
var has_keycard: bool = false
var generators_online: int = 0
var generators_required: int = 2
var gate_open: bool = false
var prompt_text: String = ""
var objective_text: String = ""
var final_bonus_added: bool = false
var hit_cooldown: float = 0.0

var background: Texture2D
var menu_bg: Texture2D

var generators: Array = []
var pickups: Array = []
var drones: Array = []
var blockers: Array = []
var gate_blocker: Rect2 = Rect2(Vector2(835, 210), Vector2(120, 175))
var exit_zone: Rect2 = Rect2(Vector2(904, 230), Vector2(76, 145))

var sounds: Dictionary = {}

func _ready() -> void:
	background = load("res://assets/background/level_background.png")
	menu_bg = load("res://assets/background/menu_title.png")
	_setup_input()
	_load_audio()
	current_stage = 1
	_load_stage_data(1)
	queue_redraw()

func _setup_input() -> void:
	_register_action("move_left", [KEY_A, KEY_LEFT])
	_register_action("move_right", [KEY_D, KEY_RIGHT])
	_register_action("move_up", [KEY_W, KEY_UP])
	_register_action("move_down", [KEY_S, KEY_DOWN])
	_register_action("sprint", [KEY_SHIFT])
	_register_action("interact", [KEY_E])
	_register_action("pause", [KEY_ESCAPE, KEY_P])
	_register_action("restart", [KEY_R])
	_register_action("start_game", [KEY_ENTER, KEY_SPACE])

func _register_action(action_name: String, keycodes: Array) -> void:
	if not InputMap.has_action(action_name):
		InputMap.add_action(action_name)
	InputMap.action_erase_events(action_name)
	for keycode in keycodes:
		var event: InputEventKey = InputEventKey.new()
		event.physical_keycode = keycode
		InputMap.action_add_event(action_name, event)

func _load_audio() -> void:
	var names: Array = ["collect", "power", "alarm", "door", "win", "lose"]
	for sound_name in names:
		var player: AudioStreamPlayer = AudioStreamPlayer.new()
		player.stream = load("res://assets/audio/%s.wav" % sound_name)
		add_child(player)
		sounds[sound_name] = player

func _load_stage_data(stage_num: int) -> void:
	player_pos = START_POS
	player_dir = Vector2.RIGHT
	has_keycard = false
	generators_online = 0
	gate_open = false
	prompt_text = ""
	hit_cooldown = 0.0
	
	if stage_num == 1:
		generators_required = 2
		objective_text = "Stage 1: Activate 2 generators"
		generators = [
			{"name": "Generator 01", "pos": Vector2(330, 250), "online": false},
			{"name": "Generator 02", "pos": Vector2(710, 595), "online": false}
		]
		pickups = [
			{"type": "keycard", "pos": Vector2(420, 505), "active": true},
			{"type": "battery", "pos": Vector2(560, 500), "active": true},
			{"type": "battery", "pos": Vector2(795, 585), "active": true},
			{"type": "health", "pos": Vector2(318, 525), "active": true}
		]
		drones = [
			{"name": "Security Drone A", "pos": Vector2(660, 275), "patrol": [Vector2(570, 260), Vector2(775, 280), Vector2(745, 420), Vector2(590, 390)], "target_index": 1, "facing": Vector2.DOWN, "vision": 145.0, "speed_mult": 1.0},
			{"name": "Security Drone B", "pos": Vector2(865, 535), "patrol": [Vector2(835, 490), Vector2(925, 550), Vector2(860, 610)], "target_index": 1, "facing": Vector2.LEFT, "vision": 120.0, "speed_mult": 1.0}
		]
		blockers = [
			Rect2(Vector2(0, 0), Vector2(1024, 18)),
			Rect2(Vector2(0, 662), Vector2(1024, 18)),
			Rect2(Vector2(0, 0), Vector2(18, 680)),
			Rect2(Vector2(1006, 0), Vector2(18, 680)),
			Rect2(Vector2(40, 120), Vector2(345, 95)),
			Rect2(Vector2(40, 430), Vector2(265, 80)),
			Rect2(Vector2(470, 0), Vector2(55, 135)),
			Rect2(Vector2(790, 0), Vector2(170, 90)),
			Rect2(Vector2(740, 380), Vector2(200, 68)),
			Rect2(Vector2(480, 530), Vector2(310, 75))
		]
	else:
		generators_required = 3
		objective_text = "Stage 2: Activate 3 generators"
		generators = [
			{"name": "Generator 01", "pos": Vector2(120, 220), "online": false},
			{"name": "Generator 02", "pos": Vector2(510, 140), "online": false},
			{"name": "Generator 03", "pos": Vector2(700, 580), "online": false}
		]
		pickups = [
			{"type": "keycard", "pos": Vector2(210, 580), "active": true},
			{"type": "battery", "pos": Vector2(500, 420), "active": true},
			{"type": "battery", "pos": Vector2(890, 140), "active": true},
			{"type": "health", "pos": Vector2(80, 80), "active": true}
		]
		drones = [
			{"name": "Security Drone A", "pos": Vector2(660, 275), "patrol": [Vector2(570, 260), Vector2(775, 280), Vector2(745, 420), Vector2(590, 390)], "target_index": 1, "facing": Vector2.DOWN, "vision": 150.0, "speed_mult": 1.25},
			{"name": "Security Drone B", "pos": Vector2(865, 535), "patrol": [Vector2(835, 490), Vector2(925, 550), Vector2(860, 610)], "target_index": 1, "facing": Vector2.LEFT, "vision": 130.0, "speed_mult": 1.25},
			{"name": "Central Core Sentry", "pos": Vector2(468, 450), "patrol": [Vector2(360, 450), Vector2(580, 450)], "target_index": 1, "facing": Vector2.UP, "vision": 160.0, "speed_mult": 1.4}
		]
		blockers = [
			Rect2(Vector2(0, 0), Vector2(1024, 18)),
			Rect2(Vector2(0, 662), Vector2(1024, 18)),
			Rect2(Vector2(0, 0), Vector2(18, 680)),
			Rect2(Vector2(1006, 0), Vector2(18, 680)),
			Rect2(Vector2(40, 120), Vector2(345, 95)),
			Rect2(Vector2(40, 430), Vector2(265, 80)),
			Rect2(Vector2(470, 0), Vector2(55, 135)),
			Rect2(Vector2(790, 0), Vector2(170, 90)),
			Rect2(Vector2(740, 380), Vector2(200, 68)),
			Rect2(Vector2(480, 530), Vector2(310, 75)),
			Rect2(Vector2(350, 220), Vector2(40, 180)), 
			Rect2(Vector2(650, 120), Vector2(40, 150))
		]

func _reset_gameplay_data() -> void:
	health = 5
	battery = 100.0
	score = 0
	time_elapsed = 0.0
	final_bonus_added = false
	current_stage = 1
	_load_stage_data(1)

func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("start_game"):
		if state == STATE_MENU or state == STATE_WIN or state == STATE_LOSE:
			_reset_gameplay_data()
			state = STATE_PLAYING
			_play("power")
		elif state == STATE_PAUSED:
			state = STATE_PLAYING
	if event.is_action_pressed("pause"):
		if state == STATE_PLAYING:
			state = STATE_PAUSED
		elif state == STATE_PAUSED:
			state = STATE_PLAYING
	if event.is_action_pressed("restart"):
		_reset_gameplay_data()
		state = STATE_PLAYING
	if event.is_action_pressed("interact") and state == STATE_PLAYING:
		_interact()
	queue_redraw()

func _process(delta: float) -> void:
	if state != STATE_PLAYING:
		queue_redraw()
		return
	time_elapsed += delta
	hit_cooldown = max(0.0, hit_cooldown - delta)
	prompt_text = ""
	_move_player(delta)
	battery = max(0.0, battery - 2.8 * delta)
	_collect_pickups()
	_update_drones(delta)
	_update_objective()
	_check_exit()
	if battery <= 0.0:
		state = STATE_LOSE
		objective_text = "Battery ran out on Stage %d" % current_stage
		_play("lose")
	elif health <= 0:
		state = STATE_LOSE
		objective_text = "Caught by security on Stage %d" % current_stage
		_play("lose")
	_update_prompt()
	queue_redraw()

func _move_player(delta: float) -> void:
	var input_dir: Vector2 = Input.get_vector("move_left", "move_right", "move_up", "move_down")
	if input_dir.length() <= 0.01:
		return
	input_dir = input_dir.normalized()
	player_dir = input_dir
	var sprinting: bool = Input.is_action_pressed("sprint") and battery > 8.0
	var speed: float = SPRINT_SPEED if sprinting else PLAYER_SPEED
	if sprinting:
		battery = max(0.0, battery - 7.0 * delta)
	var movement: Vector2 = input_dir * speed * delta
	_try_move(Vector2(movement.x, 0.0))
	_try_move(Vector2(0.0, movement.y))

func _try_move(delta_pos: Vector2) -> void:
	var next_rect: Rect2 = Rect2(player_pos + delta_pos - PLAYER_SIZE * 0.5, PLAYER_SIZE)
	if _is_blocked(next_rect):
		return
	player_pos += delta_pos

func _is_blocked(rect: Rect2) -> bool:
	for blocker in blockers:
		if rect.intersects(blocker):
			return true
	if not gate_open and rect.intersects(gate_blocker):
		return true
	return false

func _collect_pickups() -> void:
	var player_rect: Rect2 = _player_rect()
	for pickup in pickups:
		var active: bool = pickup["active"]
		if not active:
			continue
		var pos: Vector2 = pickup["pos"]
		if player_rect.intersects(Rect2(pos - Vector2(14, 14), Vector2(28, 28))):
			pickup["active"] = false
			var kind: String = pickup["type"]
			if kind == "keycard":
				has_keycard = true
				score += 200
				_play("collect")
			elif kind == "battery":
				battery = min(100.0, battery + 35.0)
				score += 70
				_play("collect")
			elif kind == "health":
				health = min(5, health + 1)
				score += 50
				_play("collect")

func _interact() -> void:
	for gen in generators:
		var online: bool = gen["online"]
		if online:
			continue
		var gen_pos: Vector2 = gen["pos"]
		if player_pos.distance_to(gen_pos) <= INTERACT_RADIUS:
			gen["online"] = true
			generators_online += 1
			score += 150
			battery = min(100.0, battery + 15.0)
			_play("power")
			return
	if player_pos.distance_to(Vector2(855, 295)) <= 72.0:
		if generators_online >= generators_required and has_keycard:
			gate_open = true
			score += 200
			_play("door")
		else:
			prompt_text = "Gate locked: need keycard and %d generators." % generators_required
			_play("alarm")

func _update_drones(delta: float) -> void:
	for drone in drones:
		var pos: Vector2 = drone["pos"]
		var target: Vector2
		var speed_mult: float = drone.get("speed_mult", 1.0)
		var speed: float = 72.0 * speed_mult
		var can_see: bool = _drone_can_see_player(drone)
		if can_see:
			target = player_pos
			speed = 125.0 * speed_mult
		else:
			var patrol: Array = drone["patrol"]
			var target_index: int = drone["target_index"]
			target = patrol[target_index]
			if pos.distance_to(target) < 10.0:
				drone["target_index"] = (target_index + 1) % patrol.size()
				var new_index: int = drone["target_index"]
				target = patrol[new_index]
		var direction: Vector2 = target - pos
		if direction.length() > 0.01:
			direction = direction.normalized()
			drone["facing"] = direction
			drone["pos"] = pos + direction * speed * delta
		var drone_pos: Vector2 = drone["pos"]
		if drone_pos.distance_to(player_pos) < 28.0 and hit_cooldown <= 0.0:
			health -= 1
			battery = max(0.0, battery - 8.0)
			hit_cooldown = 1.0
			_play("alarm")

func _drone_can_see_player(drone: Dictionary) -> bool:
	var pos: Vector2 = drone["pos"]
	var facing: Vector2 = drone["facing"]
	var vision: float = drone["vision"]
	var to_player: Vector2 = player_pos - pos
	if to_player.length() > vision:
		return false
	if facing.length() <= 0.01:
		return false
	return facing.normalized().dot(to_player.normalized()) > 0.55

func _update_objective() -> void:
	if generators_online < generators_required:
		objective_text = "Activate %d/%d Generators" % [generators_online, generators_required]
	elif not has_keycard:
		objective_text = "Find the security card"
	elif not gate_open:
		objective_text = "Unlock the escape gate"
	else:
		objective_text = "Escape through the gate!"

func _update_prompt() -> void:
	if prompt_text != "":
		return
	for gen in generators:
		var online: bool = gen["online"]
		var pos: Vector2 = gen["pos"]
		var name: String = gen["name"]
		if not online and player_pos.distance_to(pos) <= INTERACT_RADIUS:
			prompt_text = "Press E to activate %s" % name
			return
	if player_pos.distance_to(Vector2(855, 295)) <= 72.0 and not gate_open:
		prompt_text = "Press E to unlock gate"

func _check_exit() -> void:
	if exit_zone.intersects(_player_rect()) and gate_open:
		if current_stage == 1:
			current_stage = 2
			score += 500
			battery = min(100.0, battery + 25.0)
			_load_stage_data(2)
			_play("power")
		else:
			state = STATE_WIN
			if not final_bonus_added:
				var time_bonus_raw: int = int(1200.0 - time_elapsed * 4.0)
				var time_bonus: int = time_bonus_raw if time_bonus_raw > 0 else 0
				score += time_bonus + int(battery * 5.0)
				final_bonus_added = true
			_play("win")

func _player_rect() -> Rect2:
	return Rect2(player_pos - PLAYER_SIZE * 0.5, PLAYER_SIZE)

func _play(sound_name: String) -> void:
	if sounds.has(sound_name):
		var player: AudioStreamPlayer = sounds[sound_name]
		if player.stream != null:
			player.play()

func _draw() -> void:
	if state == STATE_MENU:
		_draw_menu()
		return
	_draw_game_world()
	
	# NOTE: The loop that was drawing visible placeholder layout squares 
	# over your background art has been completely removed from here!
	# (Collisions still function exactly the same in the logic background)

	_draw_gameplay_objects()
	_draw_hud()
	
	if state == STATE_PAUSED:
		_draw_center_message("PAUSED\n\nPress Esc/P to continue\nPress R to restart", WHITE)
	elif state == STATE_WIN:
		var win_txt = "ALL STAGES ESCAPED!\n\nFinal Score: %05d\nTotal Time: %s\n\nPress Enter to play again" % [score, _format_time(time_elapsed)]
		_draw_center_message(win_txt, GREEN)
	elif state == STATE_LOSE:
		var lose_txt = "GAME OVER\n\n%s\nScore: %05d\n\nPress Enter to try again" % [objective_text, score]
		_draw_center_message(lose_txt, RED)

func _draw_menu() -> void:
	if menu_bg != null:
		draw_texture_rect(menu_bg, Rect2(Vector2.ZERO, WORLD_SIZE), false)
	else:
		draw_rect(Rect2(Vector2.ZERO, WORLD_SIZE), Color("#0B0F14"))
		
	var title_font: Font = ThemeDB.fallback_font
	
	draw_string(title_font, Vector2(257, 172), "LOADSHEDDING", HORIZONTAL_ALIGNMENT_LEFT, -1, 62, Color(0, 0, 0, 0.45))
	
	_draw_panel(Rect2(Vector2(707, 430), Vector2(250, 170)), Color(0.01, 0.015, 0.025, 0.85), Color("#38465B"))
	draw_string(ThemeDB.fallback_font, Vector2(746, 474), "> START GAME", HORIZONTAL_ALIGNMENT_LEFT, -1, 26, YELLOW)
	draw_string(ThemeDB.fallback_font, Vector2(770, 516), "OPTIONS", HORIZONTAL_ALIGNMENT_LEFT, -1, 22, Color("#CCCCCC"))
	draw_string(ThemeDB.fallback_font, Vector2(770, 558), "QUIT", HORIZONTAL_ALIGNMENT_LEFT, -1, 22, Color("#CCCCCC"))
	draw_string(ThemeDB.fallback_font, Vector2(315, 640), "Press Enter or Space to start", HORIZONTAL_ALIGNMENT_LEFT, -1, 19, WHITE)

func _draw_game_world() -> void:
	if background != null:
		draw_texture_rect(background, Rect2(Vector2.ZERO, WORLD_SIZE), false)
	else:
		draw_rect(Rect2(Vector2.ZERO, WORLD_SIZE), Color("#0B0F14"))

func _draw_gameplay_objects() -> void:
	for gen in generators:
		var online: bool = gen["online"]
		var pos: Vector2 = gen["pos"]
		_draw_glow(pos, GREEN if online else YELLOW, 26.0)
		draw_rect(Rect2(pos - Vector2(10, 12), Vector2(20, 24)), Color("#1A1F26"))
		draw_rect(Rect2(pos - Vector2(10, 12), Vector2(20, 24)), GREEN if online else YELLOW, false, 2)
		draw_string(ThemeDB.fallback_font, pos + Vector2(-20, -22), "GEN", HORIZONTAL_ALIGNMENT_LEFT, -1, 10, GREEN if online else YELLOW)
	for pickup in pickups:
		var active: bool = pickup["active"]
		if not active:
			continue
		var pos: Vector2 = pickup["pos"]
		var kind: String = pickup["type"]
		if kind == "keycard":
			_draw_glow(pos, GREEN, 24.0)
			draw_rect(Rect2(pos - Vector2(9, 12), Vector2(18, 24)), Color("#B4FFCF"))
			draw_rect(Rect2(pos - Vector2(5, -1), Vector2(10, 3)), Color("#2ECC71"))
			draw_string(ThemeDB.fallback_font, pos + Vector2(-28, 25), "CARD", HORIZONTAL_ALIGNMENT_LEFT, -1, 10, GREEN)
		elif kind == "battery":
			_draw_glow(pos, BLUE, 18.0)
			draw_rect(Rect2(pos - Vector2(7, 11), Vector2(14, 22)), Color("#46AFF9"))
			draw_rect(Rect2(pos - Vector2(3, 12), Vector2(6, 4)), WHITE)
		elif kind == "health":
			_draw_glow(pos, RED, 18.0)
			draw_rect(Rect2(pos - Vector2(10, 10), Vector2(20, 20)), WHITE)
			draw_rect(Rect2(pos - Vector2(3, 8), Vector2(6, 16)), RED)
			draw_rect(Rect2(pos - Vector2(8, 3), Vector2(16, 6)), RED)
	for drone in drones:
		_draw_drone(drone)
	_draw_player()
	if gate_open:
		draw_rect(gate_blocker, Color(0.1, 1.0, 0.35, 0.12))
		draw_string(ThemeDB.fallback_font, Vector2(850, 205), "STAGE ACCESS", HORIZONTAL_ALIGNMENT_LEFT, -1, 12, GREEN)

func _draw_drone(drone: Dictionary) -> void:
	var pos: Vector2 = drone["pos"]
	var facing: Vector2 = drone["facing"]
	if facing.length() <= 0.01:
		facing = Vector2.DOWN
	var seen: bool = _drone_can_see_player(drone)
	var cone_alpha: float = 0.24 if seen else 0.15
	var cone_len: float = 92.0
	var left: Vector2 = facing.normalized().rotated(-0.48) * cone_len
	var right: Vector2 = facing.normalized().rotated(0.48) * cone_len
	draw_colored_polygon([pos, pos + left, pos + right], Color(1.0, 0.10, 0.09, cone_alpha))
	_draw_glow(pos, RED, 24.0)
	draw_circle(pos, 12, Color("#22262D"))
	draw_circle(pos, 8, Color("#5A1518"))
	draw_circle(pos, 3, Color("#FF6A6A"))
	var dirs: Array = [Vector2(1, 0), Vector2(-1, 0), Vector2(0, 1), Vector2(0, -1)]
	for dir in dirs:
		var arm_pos: Vector2 = pos + dir * 14.0
		draw_circle(arm_pos, 3, Color("#2B3038"))
		draw_circle(arm_pos, 2, RED)

func _draw_player() -> void:
	var beam_len: float = 86.0 + battery * 0.45
	var d: Vector2 = player_dir.normalized()
	var left: Vector2 = d.rotated(-0.30) * beam_len
	var right: Vector2 = d.rotated(0.30) * beam_len
	draw_colored_polygon([player_pos, player_pos + left, player_pos + right], Color(0.88, 0.93, 1.0, 0.34))
	_draw_glow(player_pos, BLUE, 26.0)
	var origin: Vector2 = player_pos - Vector2(9, 15)
	draw_rect(Rect2(origin + Vector2(5, 9), Vector2(13, 13)), Color("#31527F"))
	draw_rect(Rect2(origin + Vector2(1, 10), Vector2(6, 13)), Color("#2E6B38"))
	draw_rect(Rect2(origin + Vector2(6, 22), Vector2(4, 9)), Color("#44331E"))
	draw_rect(Rect2(origin + Vector2(13, 22), Vector2(4, 9)), Color("#44331E"))
	draw_circle(origin + Vector2(12, 6), 6, Color("#B99170"))
	draw_circle(origin + Vector2(9, 3), 4, Color("#3A1A0D"))
	draw_circle(origin + Vector2(13, 2), 4, Color("#3A1A0D"))
	draw_circle(origin + Vector2(17, 4), 3, Color("#3A1A0D"))
	draw_circle(player_pos + d * 11.0, 3, Color("#FFF0B0"))

func _draw_hud() -> void:
	_draw_panel(Rect2(Vector2(18, 16), Vector2(230, 78)), PANEL, Color("#38465B"))
	draw_string(ThemeDB.fallback_font, Vector2(28, 37), "BATTERY", HORIZONTAL_ALIGNMENT_LEFT, -1, 16, WHITE)
	_draw_meter(Vector2(30, 50), 130, battery / 100.0, GREEN)
	draw_string(ThemeDB.fallback_font, Vector2(170, 66), "%d%%" % int(battery), HORIZONTAL_ALIGNMENT_LEFT, -1, 17, WHITE)
	draw_string(ThemeDB.fallback_font, Vector2(28, 94), "HEALTH", HORIZONTAL_ALIGNMENT_LEFT, -1, 16, WHITE)
	for i in range(5):
		var x: float = 32.0 + float(i) * 25.0
		_draw_heart(Vector2(x, 112), i < health)
	draw_string(ThemeDB.fallback_font, Vector2(410, 37), "SCORE", HORIZONTAL_ALIGNMENT_LEFT, -1, 15, WHITE)
	draw_string(ThemeDB.fallback_font, Vector2(410, 61), "%05d" % score, HORIZONTAL_ALIGNMENT_LEFT, -1, 26, YELLOW)
	draw_string(ThemeDB.fallback_font, Vector2(505, 37), "TIME", HORIZONTAL_ALIGNMENT_LEFT, -1, 15, WHITE)
	draw_string(ThemeDB.fallback_font, Vector2(505, 61), _format_time(time_elapsed), HORIZONTAL_ALIGNMENT_LEFT, -1, 24, BLUE)
	_draw_panel(Rect2(Vector2(690, 20), Vector2(200, 78)), PANEL, Color("#38465B"))
	draw_string(ThemeDB.fallback_font, Vector2(704, 45), "OBJECTIVE (STAGE %d)" % current_stage, HORIZONTAL_ALIGNMENT_LEFT, -1, 13, YELLOW)
	draw_string(ThemeDB.fallback_font, Vector2(704, 68), objective_text, HORIZONTAL_ALIGNMENT_LEFT, -1, 14, WHITE)
	draw_string(ThemeDB.fallback_font, Vector2(704, 88), "Progress: %d/%d" % [generators_online, generators_required], HORIZONTAL_ALIGNMENT_LEFT, -1, 13, GREEN)
	_draw_minimap(Rect2(Vector2(910, 20), Vector2(95, 95)))
	_draw_panel(Rect2(Vector2(24, 575), Vector2(190, 78)), PANEL, Color("#38465B"))
	_draw_item_slot(Vector2(36, 588), "1", "FLASH")
	_draw_item_slot(Vector2(94, 588), "2", "CARD" if has_keycard else "----")
	_draw_item_slot(Vector2(152, 588), "3", "GEN %d/%d" % [generators_online, generators_required])
	if prompt_text != "":
		_draw_panel(Rect2(Vector2(315, 620), Vector2(394, 34)), PANEL, Color("#38465B"))
		draw_string(ThemeDB.fallback_font, Vector2(336, 643), prompt_text, HORIZONTAL_ALIGNMENT_LEFT, -1, 16, WHITE)

func _draw_panel(rect: Rect2, fill: Color, border: Color) -> void:
	draw_rect(rect, fill)
	draw_rect(rect, border, false, 2)

func _draw_meter(pos: Vector2, width: int, value: float, color_value: Color) -> void:
	var bg: Rect2 = Rect2(pos, Vector2(width, 18))
	draw_rect(bg, Color("#121820"))
	draw_rect(bg, WHITE, false, 2)
	var fill_width: float = max(0.0, min(1.0, value)) * float(width - 6)
	draw_rect(Rect2(pos + Vector2(3, 3), Vector2(fill_width, 12)), color_value)

func _draw_heart(pos: Vector2, filled: bool) -> void:
	var c: Color = RED if filled else Color("#26303D")
	draw_circle(pos + Vector2(5, 4), 5, c)
	draw_circle(pos + Vector2(13, 4), 5, c)
	draw_colored_polygon([pos + Vector2(0, 6), pos + Vector2(18, 6), pos + Vector2(9, 18)], c)
	draw_polyline([pos + Vector2(0, 6), pos + Vector2(5, 0), pos + Vector2(9, 4), pos + Vector2(13, 0), pos + Vector2(18, 6), pos + Vector2(9, 18), pos + Vector2(0, 6)], WHITE, 1)

func _draw_minimap(rect: Rect2) -> void:
	_draw_panel(rect, Color(0.03, 0.07, 0.12, 0.85), Color("#4E78A7"))
	draw_rect(Rect2(rect.position + Vector2(10, 15), Vector2(70, 55)), Color(0.08, 0.16, 0.24, 0.65), false, 1)
	for gen in generators:
		var p: Vector2 = gen["pos"]
		draw_circle(rect.position + Vector2(p.x / 1024.0 * rect.size.x, p.y / 680.0 * rect.size.y), 2, GREEN if gen["online"] else YELLOW)
	draw_circle(rect.position + Vector2(player_pos.x / 1024.0 * rect.size.x, player_pos.y / 680.0 * rect.size.y), 3, WHITE)

func _draw_item_slot(pos: Vector2, number: String, label: String) -> void:
	draw_rect(Rect2(pos, Vector2(48, 54)), Color("#0E131C"))
	draw_rect(Rect2(pos, Vector2(48, 54)), Color("#687284"), false, 2)
	draw_string(ThemeDB.fallback_font, pos + Vector2(5, 15), number, HORIZONTAL_ALIGNMENT_LEFT, -1, 13, WHITE)
	draw_string(ThemeDB.fallback_font, pos + Vector2(5, 39), label, HORIZONTAL_ALIGNMENT_LEFT, -1, 10, GREEN if label != "----" else Color("#777777"))

func _draw_glow(pos: Vector2, color_value: Color, radius: float) -> void:
	for i in range(3):
		var r: float = radius + float(i) * 9.0
		var alpha_value: float = 0.12 * (1.0 - float(i) / 3.0)
		draw_circle(pos, r, Color(color_value.r, color_value.g, color_value.b, alpha_value))

func _draw_center_message(text: String, color_value: Color) -> void:
	var font: Font = ThemeDB.fallback_font
	var font_size: int = 22
	var line_spacing: float = 32.0
	var lines: PackedStringArray = text.split("\n")
	
	var max_w: float = 0.0
	for line in lines:
		var w = font.get_string_size(line, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size).x
		if w > max_w: max_w = w
			
	var total_h: float = lines.size() * line_spacing
	
	var pad_x: float = 45.0
	var pad_y: float = 40.0
	var b_width: float = max_w + (pad_x * 2.0)
	var b_height: float = total_h + (pad_y * 2.0)
	
	var b_pos: Vector2 = Vector2(
		(WORLD_SIZE.x - b_width) * 0.5,
		(WORLD_SIZE.y - b_height) * 0.5
	)
	
	_draw_panel(Rect2(b_pos, Vector2(b_width, b_height)), Color(0.01, 0.015, 0.025, 0.94), Color("#3D4A5E"))
	
	var current_y: float = b_pos.y + pad_y + font.get_ascent(font_size)
	for line in lines:
		var line_w = font.get_string_size(line, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size).x
		var text_x: float = b_pos.x + (b_width - line_w) * 0.5
		draw_string(font, Vector2(text_x, current_y), line, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size, color_value)
		current_y += line_spacing

func _format_time(seconds: float) -> String:
	var total: int = int(seconds)
	var minutes: int = int(total / 60)
	var secs: int = total % 60
	return "%02d:%02d" % [minutes, secs]
