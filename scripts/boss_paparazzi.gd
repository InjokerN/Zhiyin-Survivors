extends "res://scripts/boss_ai.gd"

const LIGHT_RADIUS := 125.0
const BLACKOUT_TIME := 4.8
const SNAP_INTERVAL := 1.2
const SNAP_RADIUS := 68.0

var next_blackout := true
var snap_left := 0.0
var snap_target := Vector2.ZERO
var snap_warning := false

func _init() -> void:
	kind = &"paparazzi"

func entry_hint() -> String:
	return "熄灯后进追光圈摆 Pose，震碎长焦镜头。"

func skill_label() -> String:
	match attack:
		&"blackout": return "封边追光" if pressure else "熄灯追光"
		&"lunge": return "抢拍冲刺"
		&"shattered": return "颜值反杀"
	return ""

func pose_spotlight(at: Vector2) -> bool:
	return attack == &"blackout" and phase == Phase.DASH and at.distance_to(target) <= radius

func on_pose(game) -> void:
	if not pose_spotlight(game.player): return
	origin = game.boss.pos
	attack = &"shattered"
	snap_warning = false
	marks.clear()
	hat_origin = origin
	hat_time = 1.7
	_begin(game, Phase.REST, 1.7)
	game._apply_damage(game.boss, -1, roundi(game.boss.max_life * 0.12), false, 0.0, false)
	game.hype.push_topic("#长焦镜头被帅碎了#", game)

func on_health_changed(_game, _foe) -> void:
	pass

func clear() -> void:
	super.clear()
	snap_warning = false
	phase = Phase.REST

func on_defeated(game, _foe) -> void:
	clear()
	game.hype.push_topic("#狗仔收机退场#", game)

func advance(game, foe, dt: float) -> void:
	_track_pressure(game, dt)
	hat_time = maxf(0.0, hat_time - dt)
	left = maxf(0.0, left - dt)
	if phase == Phase.DASH:
		if attack == &"blackout":
			_follow_light(game, foe, dt)
		else:
			var before: Vector2 = foe.pos
			foe.pos = origin.lerp(target, 1.0 - left / duration)
			if _swept_contact(game, before, foe.pos, foe.radius()): game._hurt(roundi(game.boss.atk * 1.25))
	elif phase == Phase.REST and attack != &"shattered":
		foe.pos = foe.pos.move_toward(game.player, 226.0 * movement_mult(game) * (1.15 if frenzied else 1.0) * dt)
	if left > 0.0: return
	match phase:
		Phase.ENTRY, Phase.REST:
			_warn(game, foe)
		Phase.AIM:
			if attack == &"blackout":
				snap_left = SNAP_INTERVAL
				_begin(game, Phase.DASH, BLACKOUT_TIME)
			else:
				var speed := 950.0 * movement_mult(game) * (1.15 if frenzied else 1.0)
				_begin(game, Phase.DASH, maxf(0.15, origin.distance_to(target) / speed))
		Phase.DASH:
			marks.clear()
			snap_warning = false
			_begin(game, Phase.REST, 0.65 if frenzied else 1.0)

func _warn(game, foe) -> void:
	origin = foe.pos
	marks.clear()
	pressure = _take_pressure()
	if pressure or next_blackout:
		attack = &"blackout"
		radius = LIGHT_RADIUS
		target = game.player
		marks.append(target)
	else:
		attack = &"lunge"
		radius = foe.radius()
		var direction := origin.direction_to(game.player)
		if direction.is_zero_approx(): direction = Vector2.RIGHT
		target = (origin + direction * clampf(origin.distance_to(game.player) + 90.0, 190.0, 710.0)).clamp(game.PLAY_MIN, game.PLAY_MAX)
	if not pressure: next_blackout = not next_blackout
	foe.aim = origin.direction_to(target)
	_begin(game, Phase.AIM, 1.0 if attack == &"blackout" else 0.72)

func _follow_light(game, foe, dt: float) -> void:
	target = target.move_toward(game.player, 104.0 * dt)
	marks[0] = target
	foe.aim = foe.pos.direction_to(game.player)
	if foe.pos.distance_to(game.player) > 142.0:
		foe.pos = foe.pos.move_toward(game.player, 170.0 * movement_mult(game) * (1.15 if frenzied else 1.0) * dt)
	snap_left -= dt
	if not snap_warning and snap_left <= 0.62 and not pose_spotlight(game.player):
		snap_warning = true
		snap_target = game.player
	if snap_left <= 0.0:
		if snap_warning and not pose_spotlight(game.player) and game.player.distance_to(snap_target) <= SNAP_RADIUS + game.hero_radius():
			game._hurt(game.boss.atk)
		snap_warning = false
		snap_left += SNAP_INTERVAL
