extends "res://scripts/boss_ai.gd"

const P1: Array[StringName] = [&"ball_rain", &"spotlight", &"decoys"]
const P2: Array[StringName] = [&"crown_dash", &"ball_rain", &"spotlight"]
const P3: Array[StringName] = [&"spotlight", &"crown_dash", &"ball_rain"]
const SHIELD_TIME := 5.0
const DECOY_TIME := 9.0

var form := 1
var cycle := 0
var shield_hp := 0
var shield_time := 0.0
var decoys: Array = []
var decoy_left := 0.0

func _init() -> void:
	kind = &"king"

func entry_hint() -> String:
	return "跑出落点红圈，留意分身和护盾。"

func skill_label() -> String:
	match attack:
		&"ball_rain": return "假球雨"
		&"spotlight": return "封边点名" if pressure else "黑粉点名"
		&"decoys": return "水军分身"
		&"crown_dash": return "黑金冲锋"
		&"mask_break": return "面具碎裂"
		&"capital": return "资本护盾"
		&"encore": return "真香谢幕"
	return ""

func spawn_reserve() -> int:
	return 2 if form == 1 and decoys.is_empty() else 0

func _threshold(foe) -> int:
	return ceili(float(foe.max_life) * float(3 - form) / 3.0)

func modify_damage(game, foe, amount: int) -> int:
	if phase == Phase.REST and attack in [&"mask_break", &"capital"]: return 0
	if shield_hp > 0 and shield_time > 0.0:
		shield_hp = maxi(0, shield_hp - amount)
		if shield_hp == 0:
			shield_time = 0.0
			game.hype.push_topic("#资本护盾被打穿了#", game)
		return 0
	return mini(amount, foe.life - _threshold(foe))

func on_health_changed(game, foe) -> void:
	if form >= 3 or foe.life > _threshold(foe): return
	form += 1
	cycle = 0
	marks.clear()
	hazards.clear()
	decoy_left = 0.0
	origin = foe.pos
	hat_origin = origin
	if form == 2:
		enrage(game, origin)
		attack = &"mask_break"
		_begin(game, Phase.REST, 0.95)
		game.hype.push_topic("#我只是研究对手#", game)
	else:
		attack = &"capital"
		shield_time = SHIELD_TIME
		shield_hp = roundi(float(foe.max_life) * 0.12)
		_begin(game, Phase.REST, 0.75)
		game.hype.push_topic("#资本护盾启动#", game)

func clear() -> void:
	super.clear()
	decoys.clear()
	decoy_left = 0.0
	shield_time = 0.0
	shield_hp = 0

func on_defeated(game, foe) -> void:
	clear()
	attack = &"encore"
	origin = foe.pos
	hat_origin = origin
	phase = Phase.REST
	death_left = 1.15
	left = death_left
	duration = death_left
	game.hype.push_topic("#黑粉王真香举灯牌#", game)

func advance(game, foe, dt: float) -> void:
	_track_pressure(game, dt)
	_step_hazards(game, dt)
	_step_decoys(game, dt)
	shield_time = maxf(0, shield_time - dt)
	if shield_time <= 0.0: shield_hp = 0
	hat_time = maxf(0, hat_time - dt)
	left = maxf(0.0, left - dt)
	if phase == Phase.DASH and attack == &"crown_dash":
		var before: Vector2 = foe.pos
		foe.pos = origin.lerp(target, 1.0 - left / duration)
		if _swept_contact(game, before, foe.pos, foe.radius()): game._hurt(roundi(game.boss.atk * 1.25))
	elif phase == Phase.REST and attack not in [&"mask_break", &"capital"]:
		var speed := (172.0 + 28.0 * form) * movement_mult(game) * (1.15 if frenzied else 1.0)
		if foe.pos.distance_to(game.player) > 125.0:
			foe.pos = foe.pos.move_toward(game.player, speed * dt)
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
		attack = &"spotlight"
	else:
		var attacks := P1 if form == 1 else (P2 if form == 2 else P3)
		attack = attacks[cycle % attacks.size()]
		cycle += 1
	if attack == &"decoys" and not decoys.is_empty(): attack = &"ball_rain"
	origin = foe.pos
	target = game.player
	var aim := origin.direction_to(target)
	if aim.is_zero_approx(): aim = Vector2.RIGHT
	foe.aim = aim
	marks.clear()
	match attack:
		&"ball_rain":
			radius = 48.0
			marks.append(target)
			var count := 4 + 2 * int(frenzied) + 2 * (form - 1)
			for index in count:
				var offset := Vector2.from_angle(index * TAU / count + 0.25) * (144.0 + 37.0 * (index % 2))
				marks.append((target + offset).clamp(game.PLAY_MIN, game.PLAY_MAX))
		&"spotlight":
			radius = 90.0 if pressure else 74.0
			marks.append(target)
		&"decoys":
			radius = 35.0
			var lateral := aim.orthogonal() * 145.0
			marks.append((origin + lateral).clamp(game.PLAY_MIN, game.PLAY_MAX))
			marks.append((origin - lateral).clamp(game.PLAY_MIN, game.PLAY_MAX))
		&"crown_dash":
			radius = foe.radius()
			target = (origin + aim * clampf(origin.distance_to(target) + 130.0, 230.0, 850.0)).clamp(game.PLAY_MIN, game.PLAY_MAX)
	_begin(game, Phase.AIM, 0.88 if frenzied else 1.03)

func _execute(game) -> void:
	match attack:
		&"ball_rain":
			var flight := 0.68
			for i in marks.size():
				var point := marks[i]
				_new_hazard(&"ball", point + Vector2(0.0, -235.0), point, 0.50 + 0.06 * (i % 4), radius)
			_begin(game, Phase.DASH, flight)
		&"spotlight":
			if game.player.distance_to(target) <= radius + game.hero_radius(): game._hurt(game.boss.atk)
			_begin(game, Phase.DASH, 0.28)
		&"decoys":
			for at in marks:
				if game.enemies.size() >= game.Hype.MAX_ENEMIES: break
				game._summon(game.Kind.CHICK, at)
				var decoy = game.enemies.back()
				decoy.size_mult = 1.65
				decoy.max_life = roundi(float(game.boss.max_life) * 0.06)
				decoy.life = decoy.max_life
				decoys.append(decoy)
			decoy_left = DECOY_TIME
			_begin(game, Phase.DASH, 0.38)
		&"crown_dash":
			var speed := 960.0 * movement_mult(game) * (1.15 if frenzied else 1.0)
			_begin(game, Phase.DASH, maxf(0.15, origin.distance_to(target) / speed))

func _step_decoys(game, dt: float) -> void:
	if decoys.is_empty(): return
	decoy_left = maxf(0.0, decoy_left - dt)
	for i in range(decoys.size() - 1, -1, -1):
		var decoy = decoys[i]
		if decoy_left <= 0.0:
			game.enemies.erase(decoy)
			decoys.remove_at(i)
		elif decoy.life <= 0:
			decoys.remove_at(i)
