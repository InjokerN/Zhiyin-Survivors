extends SceneTree

const G := preload("res://scripts/match.gd")
const P := G.BossAI.Phase
const DT := 1.0 / 60.0
var checks := 0
var failures := 0

func check(condition: bool, label: String) -> void:
	checks += 1
	if not condition:
		failures += 1
		push_error(label)

func setup(stage: int) -> G:
	var game := G.new(109)
	game.stage = stage
	game._prepare_waves()
	game.spawn_index = game.spawn_queue.size()
	game.cds.fill(999.0)
	game.elapsed = game.StageCfg.boss_entry_time(stage) - 0.01
	game.step(DT, Vector2.ZERO, false)
	return game

func advance_phase(game: G) -> void:
	game._advance(game.boss, game.guard.left)

func tick(game: G, frames: int, move := Vector2.ZERO) -> void:
	for i in frames: game.step(DT, move, false)

func editor() -> void:
	var game := setup(9)
	var ai := game.guard
	check(ai.kind == &"editor" and ai.phase == P.ENTRY, "editor entrance")
	game._damage(game.boss, 0, 0, 5000)
	check(game.boss.life == game.boss.max_life, "editor entry immune")
	advance_phase(game)
	check(ai.attack == &"drift" and ai.phase == P.AIM, "drift warning")
	var point := ai.target
	var original := game.player
	game.player += Vector2(0, 140)
	advance_phase(game)
	check(ai.phase == P.DASH and ai.target == point, "drift locked")
	advance_phase(game)
	check(game.hp == game.max_hp() and game.boss.pos.is_equal_approx(point), "drift avoid and endpoint")
	game.player = original
	advance_phase(game)
	check(ai.attack == &"wall" and ai.phase == P.AIM and not ai.marks.is_empty(), "wall warning")
	var along := ai.origin.direction_to(ai.target)
	var across := Vector2(absf(along.y), absf(along.x))
	var center := (game.PLAY_MIN + game.PLAY_MAX) / 2
	var gap := game.player + across * (92.0 if game.player.dot(across) < center.dot(across) else -92.0)
	check(ai.marks.all(func(mark: Vector2) -> bool:
		return absf((mark - gap).dot(across)) > G.BossEditor.WALL_RADIUS + game.hero_radius()
	), "wall warning leaves traversable gap")
	advance_phase(game)
	check(ai.hazards.size() == ai.marks.size(), "wall bolts match warning lanes")
	game.player = gap
	tick(game, 28)
	check(game.hp == game.max_hp(), "wall safe gap")
	game.player = ai.hazards[0].p + along * 45.0
	tick(game, 6)
	var after_wall := game.hp
	check(after_wall < game.max_hp(), "wall bolt damage")
	var life := game.boss.max_life
	game.boss.life = life / 2 + 1
	game._damage(game.boss, 0)
	check(ai.attack == &"break" and ai.angry and ai.hat_time > 0, "editor keyboard breaks at half health")
	game.boss.pos = game.player + Vector2(120, 0)
	advance_phase(game)
	check(ai.attack == &"slash" and ai.phase == P.AIM and is_equal_approx(ai.radius, 220.0), "spacebar slash warning")
	game.invincible = 0
	var slash_target := ai.target
	game.player = ai.origin + ai.origin.direction_to(ai.target).orthogonal() * 110.0
	advance_phase(game)
	check(game.hp == after_wall and ai.target == slash_target, "spacebar avoid locked arc")

	game = setup(9)
	advance_phase(game)
	advance_phase(game)
	advance_phase(game)
	var after_drift := game.hp
	check(after_drift < game.max_hp(), "drift damages player on the route")
	game.boss.pos = game.player + Vector2(120, 0)
	game.boss.life = game.boss.max_life / 2 + 1
	game._damage(game.boss, 0)
	game.guard.next_wall = false
	advance_phase(game)
	game.invincible = 0
	advance_phase(game)
	check(game.hp < after_drift, "spacebar slash damages inside arc")

func chef() -> void:
	var game := setup(14)
	var ai := game.guard
	check(ai.kind == &"chef" and ai.phase == P.ENTRY, "chef entrance")
	advance_phase(game)
	check(ai.attack == &"egg" and ai.marks == [game.player], "egg landing warning")
	var target := ai.target
	game.player += Vector2(0, 150)
	advance_phase(game)
	check(ai.hazards[0].target == target and ai.hazards[0].kind == &"egg", "egg locked projectile landing")
	advance_phase(game)
	check(game.hp == game.max_hp(), "egg landing avoid")
	advance_phase(game)
	check(ai.attack == &"pan" and ai.phase == P.AIM, "pan warning")
	advance_phase(game)
	game.boss.pos = game.player + Vector2(95, 0)
	var before := game.boss.life
	for id in [game.Item.BASKETBALL, game.Item.BOWL]:
		game._fire(id, game.boss.pos, Vector2.RIGHT)
	game._projectiles(0.0)
	check(game.boss.life == before and game.shots.is_empty() and ai.hazards.size() == 2, "pan reflects normal and special shots")
	game._damage(game.boss, game.Item.PADDLE)
	check(game.boss.life < before, "pan can take melee damage")
	var original := game.player
	game.player += Vector2(0, 110)
	tick(game, 17)
	check(game.hp == game.max_hp(), "reflected projectile dodge")
	game._fire(game.Item.BASKETBALL, game.boss.pos, game.player.direction_to(game.boss.pos))
	game._projectiles(0.0)
	tick(game, 35)
	var after_reflect := game.hp
	check(after_reflect < game.max_hp(), "reflected projectile damages player")
	advance_phase(game)
	advance_phase(game)
	check(ai.attack == &"oil" and ai.marks == [game.player], "oil landing warning")
	game.invincible = 0
	advance_phase(game)
	var after_oil := game.hp
	check(ai.in_oil(game.player) and after_oil < after_reflect, "oil spill damages and persists")
	var start := game.player
	tick(game, 1, Vector2.LEFT)
	var expected := start + Vector2.LEFT * game.speed() * DT * G.BossChef.OIL_FACTOR
	check(game.player.distance_to(expected) < 0.0002, "oil movement penalty")
	game.player = original
	game._summon(0, game.boss.pos + Vector2(70, 0))
	var minion: G.Chick = game.enemies.back()
	advance_phase(game)
	advance_phase(game)
	check(ai.attack == &"toss" and ai.captured == minion and ai.phase == P.AIM, "chef selects nearby minion and warns")
	var landing := ai.target
	game.player += Vector2(0, 155)
	advance_phase(game)
	game._damage(minion, 0, 0, 5000)
	check(ai.hazards.any(func(hazard: Dictionary) -> bool: return hazard.kind == &"toss") and minion.life > 0, "airborne minion protected")
	advance_phase(game)
	check(ai.captured == null and minion.pos == landing and game.hp == after_oil, "toss resolves once at locked point and can be dodged")

	game = setup(14)
	advance_phase(game)
	advance_phase(game)
	advance_phase(game)
	var after_egg := game.hp
	check(after_egg < game.max_hp(), "egg landing damages player")
	advance_phase(game)
	advance_phase(game)
	advance_phase(game)
	advance_phase(game)
	game.player += Vector2(0, 160)
	advance_phase(game)
	check(game.hp == after_egg, "can sidestep oil before it lands")
	game._summon(0, game.boss.pos + Vector2.LEFT * 80)
	advance_phase(game)
	advance_phase(game)
	game.invincible = 0
	advance_phase(game)
	advance_phase(game)
	check(game.hp < after_egg, "thrown minion damages player on landing")

func pressure_and_clear() -> void:
	for stage in [9, 14]:
		var game := setup(stage)
		var ai := game.guard
		advance_phase(game)
		game.player = game.PLAY_MIN + Vector2(4, 4)
		game.invincible = 999.0
		tick(game, 899)
		check(not ai.frenzied, "no frenzy until 15s on stage %d" % (stage + 1))
		tick(game, 2)
		check(ai.frenzied, "frenzy after 15s on stage %d" % (stage + 1))
		var warned := false
		for frame in 300:
			tick(game, 1)
			if ai.pressure and ai.phase == P.AIM:
				warned = (ai.attack == (&"wall" if stage == 9 else &"oil")) and not ai.marks.is_empty()
				break
		check(warned, "18s edge pressure exposes dodge warning for stage %d" % (stage + 1))
		game.hype.has_spot = true
		game.hype._place(game,true)
		game.player = game.hype.spot_pos
		tick(game, 1)
		check(not ai.frenzied and ai.idle_hit == 0, "spotlight resets frenzy")
		game.player = game.PLAY_MIN
		ai.idle_hit = 16.0
		ai.frenzied = true
		game._damage(game.boss, 0)
		check(not ai.frenzied and ai.idle_hit == 0, "damage resets frenzy")
		game.hp = 2
		game._damage(game.boss, 0, 0, 5000)
		if stage == 9:
			check(ai.attack == &"blue_screen" and not game.shopping and ai.left > 0, "blue screen before shop")
			tick(game, 60)
		else:
			tick(game, 1)
		check(game.stage_outcome == &"kill" and game.shopping and game.hp == game.max_hp(), "kill victory after encounter")
		game.next_stage()
		check(game.guard == null and game.boss == null and game.shots.is_empty() and game.enemies.is_empty(), "kill cross-stage reset")
		game = setup(stage)
		advance_phase(game)
		ai = game.guard
		ai._new_hazard(&"oil", game.player, game.player, 4.5, 88.0)
		game.hp = 20
		game.elapsed = game.StageCfg.stage_duration(stage) - 0.01
		tick(game, 1)
		check(game.stage_outcome == &"survive" and game.shopping and game.hp == 45 and ai.hazards.is_empty(), "timeout victory clears hazards")
		game.next_stage()
		check(game.guard == null and game.boss == null and game.shots.is_empty() and game.enemies.is_empty(), "timeout cross-stage reset")
	for stage in [4]:
		check(setup(stage).guard.kind == &"guard", "guard unchanged at stage %d" % (stage + 1))

func paparazzi() -> void:
	var game := setup(19)
	var ai: G.BossPaparazzi = game.guard
	check(ai.kind == &"paparazzi" and ai.phase == P.ENTRY, "paparazzi entrance")
	advance_phase(game)
	check(ai.attack == &"blackout" and ai.phase == P.AIM and ai.marks == [game.player], "blackout warning")
	var life := game.boss.life
	game.step(DT, Vector2.ZERO, false, true)
	check(game.boss.life == life, "pose in warning does not shatter")
	advance_phase(game)
	check(ai.phase == P.DASH and ai.pose_spotlight(game.player), "blackout active with pose circle")
	game.player += Vector2(0, 540)
	game.hype.pose_cd = 0
	game.hype.pose_left = 0
	game.step(DT, Vector2.ZERO, false, true)
	check(game.boss.life == life and ai.attack == &"blackout", "pose outside chasing light does not shatter")
	game.hype.pose_cd = 0
	game.hype.pose_left = 0
	game.player = ai.target
	game.gear[game.Item.BASKETBALL] = 0
	var damage := game.damage_done[game.Item.BASKETBALL]
	var hit_count := game.hit_count
	ai.frenzied = true
	ai.idle_hit = 16.0
	game.step(DT, Vector2.ZERO, false, true)
	check(ai.attack == &"shattered" and ai.phase == P.REST and not ai.pose_spotlight(game.player), "pose inside light shatters camera")
	check(life - game.boss.life == roundi(game.boss.max_life * 0.12) and game.damage_done[game.Item.BASKETBALL] == damage and game.hit_count == hit_count, "camera shatter deals fixed damage without basketball")
	check(not ai.frenzied, "camera shatter resets frenzy")
	advance_phase(game)
	check(ai.attack == &"lunge" and ai.phase == P.AIM, "paparazzi lunge warning")
	var end := ai.target
	game.player += Vector2(0, 215)
	advance_phase(game)
	advance_phase(game)
	check(game.hp == game.max_hp() and game.boss.pos.is_equal_approx(end), "paparazzi locked lunge can be sidestepped")
	game._damage(game.boss, game.Item.PADDLE, 0.0, 5000.0)
	tick(game, 1)
	check(game.shopping and game.stage_outcome == &"kill", "paparazzi kill")
	game.next_stage()
	check(game.guard == null and game.boss == null, "paparazzi clears on stage transfer")

	for dodge in [false, true]:
		game = setup(19)
		ai = game.guard
		advance_phase(game)
		advance_phase(game)
		game.player += Vector2(0, 540)
		tick(game, 38)
		check(ai.snap_warning and ai.snap_target.is_equal_approx(game.player), "blackout outside player gets locked shot warning")
		if dodge: game.player += Vector2(105, 0)
		tick(game, 37)
		check((game.hp == game.max_hp()) if dodge else (game.hp < game.max_hp()), "paparazzi shot hits only in marked range")
		game.elapsed = game.StageCfg.stage_duration(19) - DT / 2.0
		tick(game, 1)
		check(game.stage_outcome == &"survive" and game.shopping and ai.marks.is_empty() and ai.phase != P.DASH and not ai.snap_warning, "paparazzi survive clears light warning")

func king() -> void:
	var game := setup(24)
	var ai: G.BossKing = game.guard
	check(ai.kind == &"king" and ai.form == 1 and ai.phase == P.ENTRY, "king entrance and P1")
	advance_phase(game)
	check(ai.attack == &"ball_rain" and ai.marks.size() == 5 and ai.marks[0].is_equal_approx(game.player), "P1 fake ball rain warns all landings")
	advance_phase(game)
	check(ai.hazards.size() == 5 and ai.hazards[0].kind == &"ball", "P1 fake ball rain spawns matching hazards")
	advance_phase(game)
	var after_rain := game.hp
	check(after_rain < game.max_hp(), "fake ball rain damages the landing")
	advance_phase(game)
	check(ai.attack == &"spotlight" and ai.phase == P.AIM, "P1 spotlight warning")
	game.invincible = 0
	game.player += Vector2(0, 130)
	advance_phase(game)
	check(game.hp == after_rain, "P1 spotlight locked and dodgeable")
	advance_phase(game)
	advance_phase(game)
	check(ai.attack == &"decoys" and ai.marks.size() == 2 and ai.marks[0] != ai.marks[1], "P1 warns two distinct decoy positions")
	advance_phase(game)
	check(ai.decoys.size() == 2 and game.enemies.has(ai.decoys[0]) and game.enemies.has(ai.decoys[1]), "P1 summons two live decoys")
	var decoys := ai.decoys.duplicate()
	game._damage(game.boss, game.Item.BASKETBALL, 0.0, 5000.0)
	check(ai.form == 2 and ai.angry and ai.attack == &"mask_break" and game.boss.life == ceili(game.boss.max_life * 2.0 / 3.0), "P2 breaks mask and gates burst damage")
	check(ai.hazards.is_empty() and ai.marks.is_empty(), "P2 clears P1 warnings and hazards")
	advance_phase(game)
	check(ai.decoys.is_empty() and not game.enemies.has(decoys[0]) and not game.enemies.has(decoys[1]), "P2 removes decoys")
	check(ai.attack == &"crown_dash" and ai.phase == P.AIM, "P2 charge warning")
	var end := ai.target
	game.player += Vector2(0, 220)
	advance_phase(game)
	advance_phase(game)
	check(game.hp == after_rain and game.boss.pos.is_equal_approx(end), "P2 charge allows dodging and locks target")
	game._damage(game.boss, game.Item.BASKETBALL, 0.0, 5000.0)
	check(ai.form == 3 and ai.attack == &"capital" and ai.shield_hp > 0 and game.boss.life == ceili(game.boss.max_life / 3.0), "P3 capital shield and health gate")
	var health := game.boss.life
	advance_phase(game)
	var capacity := ai.shield_hp
	game._damage(game.boss, game.Item.BASKETBALL)
	check(game.boss.life == health and ai.shield_hp < capacity, "capital shield absorbs hit damage")
	game._damage(game.boss, game.Item.BASKETBALL, 0.0, 5000.0)
	check(game.boss.life == health and ai.shield_hp == 0 and ai.shield_time == 0.0, "capital shield can be broken")
	game.hp = 2
	game._damage(game.boss, game.Item.BASKETBALL, 0.0, 5000.0)
	check(ai.attack == &"encore" and ai.left > 0 and not game.won, "king kill plays encore")
	tick(game, 75)
	check(game.won and game.stage_outcome == &"kill" and game.hp == game.max_hp() and game.enemies.is_empty(), "king kill ending and clear")
	game = setup(24)
	ai = game.guard
	advance_phase(game)
	advance_phase(game)
	game.player += Vector2(0, 350)
	advance_phase(game)
	check(game.hp == game.max_hp(), "can run clear of fake ball rain")
	game.hp = 20
	game.elapsed = game.StageCfg.stage_duration(24) - DT / 2.0
	tick(game, 1)
	check(game.won and game.stage_outcome == &"survive" and not game.boss_defeated and game.hp == 45 and ai.hazards.is_empty(), "king survive ending and clear")
	game = G.new(109)
	check(game.guard == null and game.boss == null and game.enemies.is_empty(), "restart without boss or hazards")

func shield_expiry() -> void:
	var game := setup(24)
	var ai: G.BossKing = game.guard
	advance_phase(game)
	game._damage(game.boss, 0, 0.0, 5000.0)
	advance_phase(game)
	game._damage(game.boss, 0, 0.0, 5000.0)
	game.invincible = 999.0
	tick(game, 303)
	check(ai.shield_hp == 0 and ai.shield_time == 0.0 and ai.form == 3, "capital shield expires when left alone")
	var prior := game.boss.life
	game._damage(game.boss, 0)
	check(game.boss.life < prior, "can damage king after shield expiry")

func late_pressure() -> void:
	for stage in [19, 24]:
		var game := setup(stage)
		var ai := game.guard
		game.player = game.PLAY_MIN + Vector2(10, 10)
		advance_phase(game)
		game.invincible = 999.0
		var warned := false
		var saw_frenzy := false
		for frame in 1560:
			# Leave the active chasing light to accumulate time without engagement.
			if stage == 19 and ai.pose_spotlight(game.player):
				game.player = game.PLAY_MAX - Vector2(10, 10) if game.player.distance_to(game.PLAY_MIN) < 100 else game.PLAY_MIN + Vector2(10, 10)
			tick(game, 1)
			if ai.frenzied: saw_frenzy = true
			if ai.pressure and ai.phase == P.AIM:
				warned = ai.attack == (&"blackout" if stage == 19 else &"spotlight") and not ai.marks.is_empty()
				break
		check(saw_frenzy, "late boss frenzy against non-interacting edge player")
		check(warned, "late boss periodic edge pressure")

func _initialize() -> void:
	paparazzi()
	king()
	late_pressure()
	shield_expiry()
	editor()
	chef()
	pressure_and_clear()
	print("BOSSES checks=", checks, " failures=", failures)
	quit(int(failures > 0))
