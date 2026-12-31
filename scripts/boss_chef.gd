extends "res://scripts/boss_ai.gd"

const ATTACKS: Array[StringName] = [&"egg", &"pan", &"oil", &"toss"]
const THROW_REACH := 280.0
const OIL_FACTOR := 0.67

var cycle := 0

func _init() -> void:
	kind = &"chef"

func skill_label() -> String:
	match attack:
		&"egg": return "烫煎蛋"
		&"pan": return "铁锅弹反"
		&"oil": return "热油点名" if pressure else "热油漫地"
		&"toss": return "颠勺抛怪"
	return ""

func entry_hint() -> String:
	return "离开落点红圈，亮锅时绕开弹回的投射物。"

func on_health_changed(_game, _foe) -> void:
	pass

func on_defeated(game, _foe) -> void:
	clear()
	game.hype.push_topic("#厨神收摊了#", game)

func reflect_projectile(game, shot) -> bool:
	if attack != &"pan" or phase != Phase.DASH: return false
	var velocity: Vector2 = -shot.velocity.normalized()
	if velocity.is_zero_approx(): velocity = game.boss.pos.direction_to(game.player)
	if velocity.is_zero_approx(): velocity = Vector2.RIGHT
	velocity *= 430.0
	_new_hazard(&"reflect", shot.pos, shot.pos + velocity * 1.55, 1.55, 10.0, velocity)
	return true

func advance(game, foe, dt: float) -> void:
	_track_pressure(game, dt)
	_step_hazards(game, dt)
	left = maxf(0.0, left - dt)
	if phase == Phase.REST:
		var speed := 380.0 if frenzied else 145.0
		if foe.pos.distance_to(game.player) > 150:
			foe.pos = foe.pos.move_toward(game.player, speed * movement_mult(game) * dt)
	if left > 0.0: return
	match phase:
		Phase.ENTRY, Phase.REST:
			_warn(game, foe)
		Phase.AIM:
			_execute(game)
		Phase.DASH:
			marks.clear()
			_begin(game, Phase.REST, 0.65 if frenzied else 1.12)

func _warn(game, foe) -> void:
	pressure = _take_pressure()
	if pressure:
		attack = &"oil"
	else:
		attack = ATTACKS[cycle % ATTACKS.size()]
		cycle += 1
	origin = foe.pos
	target = game.player
	foe.aim = origin.direction_to(target)
	marks.clear()
	match attack:
		&"egg":
			radius = 53.0
			marks.append(target)
		&"pan":
			radius = foe.radius()
		&"oil":
			radius = 88.0
			marks.append(target)
		&"toss":
			captured = _find_ingredient(game, foe)
			if captured:
				radius = 65.0
				marks.append(target)
			else:
				attack = &"egg"
				radius = 53.0
				marks.append(target)
	_begin(game, Phase.AIM, 0.72 if frenzied else 0.95)

func _find_ingredient(game, foe):
	var candidate = null
	var closest := THROW_REACH
	for enemy in game.enemies:
		if enemy == foe or enemy.undercover or enemy.life <= 0 or enemy.affix != game.Affix.NONE: continue
		var distance: float = enemy.pos.distance_to(foe.pos)
		if distance < closest:
			closest = distance
			candidate = enemy
	return candidate

func _execute(game) -> void:
	match attack:
		&"egg":
			_new_hazard(&"egg", origin, target, 0.44, radius)
			_begin(game, Phase.DASH, 0.44)
		&"pan":
			_begin(game, Phase.DASH, 1.3)
		&"oil":
			_new_hazard(&"oil", target, target, 4.5, radius)
			if game.player.distance_to(target) <= radius + game.hero_radius(): game._hurt(roundi(game.boss.atk * 0.75))
			_begin(game, Phase.DASH, 0.34)
		&"toss":
			if captured and captured.life > 0:
				_new_hazard(&"toss", origin, target, 0.58, radius)
			else:
				captured = null
			_begin(game, Phase.DASH, 0.58)

func _release_toss(game, at: Vector2) -> void:
	if captured and captured.life > 0:
		captured.pos = at
		captured.frozen = maxf(captured.frozen, 0.40)
	captured = null
