extends "res://scripts/boss_ai.gd"

const WALL_SPEED := 560.0
const WALL_SPACING := 46.0
const WALL_RADIUS := 18.0
const SLASH_RADIUS := 220.0
const SLASH_HALF_ANGLE := PI * 0.42

var next_wall := false

func _init() -> void:
	kind = &"editor"

func skill_label() -> String:
	match attack:
		&"drift": return "电竞椅漂移"
		&"wall": return "封边弹幕墙" if pressure else "弹幕墙"
		&"slash": return "空格键横劈"
		&"break": return "键盘碎裂"
		&"blue_screen": return "蓝屏"
	return ""

func entry_hint() -> String:
	return "避开漂移路线，从弹幕墙的缺口穿过。"

func on_health_changed(game, foe) -> void:
	if angry or foe.life * 2 > foe.max_life: return
	enrage(game, foe.pos)
	attack = &"break"
	marks.clear()
	_begin(game, Phase.REST, 0.95)

func on_defeated(game, foe) -> void:
	clear()
	attack = &"blue_screen"
	hat_origin = foe.pos
	phase = Phase.REST
	death_left = 0.90
	left = death_left
	duration = death_left
	game.hype.push_topic("#总编蓝屏了#", game)

func advance(game, foe, dt: float) -> void:
	_track_pressure(game, dt)
	hat_time = maxf(0, hat_time - dt)
	_step_hazards(game, dt)
	left = maxf(0.0, left - dt)
	if phase == Phase.DASH and attack == &"drift":
		var before: Vector2 = foe.pos
		foe.pos = origin.lerp(target, 1.0 - left / duration)
		if _swept_contact(game, before, foe.pos, foe.radius()): game._hurt(roundi(game.boss.atk * 1.25))
	elif phase == Phase.REST and attack != &"break":
		var speed := 355.0 if frenzied else 180.0
		if foe.pos.distance_to(game.player) > 110.0:
			foe.pos = foe.pos.move_toward(game.player, speed * movement_mult(game) * dt)
	if left > 0.0: return
	match phase:
		Phase.ENTRY, Phase.REST:
			_warn(game, foe)
		Phase.AIM:
			_execute(game, foe)
		Phase.DASH:
			marks.clear()
			_begin(game, Phase.REST, 0.68 if frenzied else 1.05)

func _warn(game, foe) -> void:
	origin = foe.pos
	target = game.player
	var dir := origin.direction_to(target)
	if dir.is_zero_approx(): dir = Vector2.RIGHT
	marks.clear()
	pressure = _take_pressure()
	if pressure or next_wall:
		attack = &"wall"
		radius = WALL_RADIUS
		_wall_warning(game, dir)
	elif angry and origin.distance_to(target) <= SLASH_RADIUS + 90:
		attack = &"slash"
		radius = SLASH_RADIUS
		target = origin + dir * radius
	else:
		attack = &"drift"
		radius = foe.radius()
		var distance := clampf(origin.distance_to(target) + 105.0, 215.0, 920.0)
		target = (origin + dir * distance).clamp(game.PLAY_MIN, game.PLAY_MAX)
	if not pressure: next_wall = not next_wall
	foe.aim = origin.direction_to(target)
	_begin(game, Phase.AIM, 0.90 if attack == &"wall" else (0.65 if frenzied else 0.82))

func _wall_warning(game, dir: Vector2) -> void:
	# Lock the whole cross section and leave three adjacent lanes open.
	var along := Vector2(signf(dir.x), 0) if absf(dir.x) >= absf(dir.y) else Vector2(0, signf(dir.y))
	var across := Vector2(absf(along.y), absf(along.x))
	origin = game.player - along * 155.0
	target = origin + along * WALL_SPEED * 2.4
	var low: float = game.PLAY_MIN.dot(across)
	var high: float = game.PLAY_MAX.dot(across)
	var player_lane: float = game.player.dot(across)
	var safe_dir := 1.0 if player_lane < (low + high) * 0.5 else -1.0
	var gap_center := clampf(player_lane + safe_dir * 92.0, low + 100.0, high - 100.0)
	var spacing := WALL_SPACING * 0.82 if frenzied else WALL_SPACING
	for lane in range(ceili((high - low) / spacing) + 1):
		var at := minf(high, low + lane * spacing)
		if absf(at - gap_center) < WALL_SPACING * 1.5: continue
		marks.append(origin + across * (at - player_lane))

func _execute(game, foe) -> void:
	match attack:
		&"drift":
			var speed := (1140.0 if frenzied else 930.0) * movement_mult(game)
			_begin(game, Phase.DASH, maxf(0.14, origin.distance_to(target) / speed))
		&"wall":
			var velocity := origin.direction_to(target) * WALL_SPEED
			for at in marks:
				_new_hazard(&"wall", at, at + velocity * 2.4, 2.4, WALL_RADIUS, velocity)
			_begin(game, Phase.DASH, 0.18)
		&"slash":
			var offset: Vector2 = game.player - origin
			var angle := offset.normalized().dot(origin.direction_to(target))
			if offset.length() <= radius + game.hero_radius() and (offset.is_zero_approx() or angle >= cos(SLASH_HALF_ANGLE)):
				game._hurt(roundi(game.boss.atk * 1.25))
			_begin(game, Phase.DASH, 0.30)
