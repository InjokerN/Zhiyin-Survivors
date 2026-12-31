extends RefCounted

const MAX_HEAT := 100.0
const TIER_HOT := 40.0
const TIER_VIRAL := 80.0
const TIER_NAMES := ["路人甲", "冲上热搜", "全网爆红"]
const SPOT_RADIUS := 125.0
const SPOT_CHANCE_PER_SEC := 0.001
const SPOT_PRESSURE := 1.5
const POSE_CD := 12.0
const POSE_DUR := 0.7
const POSE_CRIT_DUR := 3.0
const POSE_PUSH_R := 185.0
const MAX_ENEMIES := 60
const MAX_ELITES_NORMAL := 2
const MAX_ELITES_BOSS := 1
const CAPTURE_TIME := 3.5
const CAPTURE_HEAT := 25.0
const OVERHEAT_TIME := 10.0
const OVERHEAT_DROP := 60.0

var heat := 0.0
var tier := 0
var in_spotlight := false
var spotlight_posing := false
var has_spot := false
var spot_pos := Vector2.ZERO
var spot_rng := RandomNumberGenerator.new()
var spot_roll_timer := 0.0
var entered_spot := false
var pose_cd := 0.0
var pose_left := 0.0
var pose_crit_left := 0.0
var overheat_timer := 0.0
var captured := false
var capture_time := 0.0
var flash_left := 0.0
var star_active := false
var chill_heat_cd := 0.0
var hot_topic := ""
var hot_topic_time := 0.0

func tier_of() -> int:
	return 2 if heat >= TIER_VIRAL else (1 if heat >= TIER_HOT else 0)

func corn_bonus_tenths() -> int:
	return 55 if tier == 2 else (25 if tier == 1 else 0)

func damage_bonus() -> float:
	return (0.12 if tier == 1 else 0.0) + (0.25 if star_active else 0.0)

func haste_bonus() -> float:
	return (0.15 if in_spotlight else 0.0) + (0.15 if tier == 2 else 0.0) + (0.3 if star_active else 0.0)

func crit_bonus() -> float:
	return 1.0 if pose_crit_left > 0.0 else (0.15 if tier == 2 else 0.0)

func enemy_speed_mult() -> float:
	return (1.08 if tier >= 1 else 1.0) * pressure()

func pressure() -> float:
	return SPOT_PRESSURE if in_spotlight else 1.0

func spawn_rate_mult() -> float:
	return pressure()

func contains_player(sim) -> bool:
	return has_spot and sim.player.distance_to(spot_pos) <= sim.spotlight_radius()

func start_stage(sim) -> void:
	spot_rng.seed = hash([sim.rng.seed, sim.stage, &"stage_spotlight"])
	has_spot = false
	entered_spot = false
	spot_roll_timer = 0.0

func _place(sim, first: bool) -> void:
	# Sample within the current camera, keeping the pool clear of solid props.
	var cam: Vector2 = (sim.player - Vector2(640,360)).clamp(Vector2.ZERO,sim.WORLD_SIZE-Vector2(1280,720))
	var pad := minf(180.0, sim.spotlight_radius())
	var lo := (cam+Vector2(pad+16,pad+92)).max(sim.PLAY_MIN+Vector2.ONE*pad)
	var hi := (cam+Vector2(1264-pad,700-pad)).min(sim.PLAY_MAX-Vector2.ONE*pad)
	var best := spot_pos
	var best_score := -INF
	for trial in 48:
		var p := Vector2(spot_rng.randf_range(lo.x,hi.x),spot_rng.randf_range(lo.y,hi.y))
		var score := p.distance_to(sim.player)-maxf(215.0,pad+60.0)
		if not first: score = minf(score,p.distance_to(spot_pos)-260.0)
		for prop in sim.props.items:
			if prop.used: continue
			var nearest: Vector2 = prop.pos
			if prop.kind == &"truck":
				nearest = prop.origin + Vector2(clampf(p.x-prop.origin.x,-153,153),0)
			score = minf(score,p.distance_to(nearest)-prop.radius-pad)
		if sim.special.available: score = minf(score,p.distance_to(sim.special.point)-pad-100)
		if score>best_score:
			best = p
			best_score = score
		if score>=0.0: break
	spot_pos = best

func elite_rate_mult() -> float:
	return 2.0 if tier == 2 else 1.0

func elite_cap(boss_active: bool) -> int:
	return MAX_ELITES_BOSS if boss_active else MAX_ELITES_NORMAL

func on_stage_reset() -> void:
	hot_topic = ""
	hot_topic_time = 0.0
	has_spot = false
	entered_spot = false
	spot_pos = Vector2.ZERO
	spot_roll_timer = 0.0
	in_spotlight = false
	spotlight_posing = false
	pose_cd = 0.0
	pose_left = 0.0
	pose_crit_left = 0.0
	overheat_timer = 0.0
	star_active = false
	captured = false
	capture_time = 0.0
	flash_left = 0.0
	chill_heat_cd = 0.0

func push_topic(text: String, sim) -> void:
	hot_topic = text
	hot_topic_time = 3.0
	if sim.graphics:
		sim.hot_topic.emit(text)

func heat_floor(sim) -> float:
	return TIER_HOT if sim.has_relic(sim.Relics.Id.HYPE_ENGINE) else 0.0

func add_heat(delta: float, sim) -> void:
	if delta>0:
		delta *= sim.events.heat_factor() * sim.heat_gain_scale()
		if contains_player(sim):
			delta *= sim.spotlight_gain()
	var old_tier := tier
	heat = clampf(heat + delta, heat_floor(sim), MAX_HEAT)
	tier = tier_of()
	if tier > old_tier:
		if tier == 1:
			push_topic("#坤坤冲上热搜#", sim)
		elif tier == 2:
			push_topic("#全网爆红挡不住#", sim)
	if heat >= MAX_HEAT and not star_active:
		star_active = true
		overheat_timer = 0.0
		sim.star_count += 1
		push_topic("#顶流觉醒#", sim)

func on_hurt(sim) -> void:
	heat = maxf(heat_floor(sim), heat - sim.hurt_heat_loss())
	tier = tier_of()

func on_kill(is_elite: bool, sim) -> void:
	if sim.elapsed <= 0.0:
		return
	add_heat(5.0 if is_elite else 1.0, sim)

func on_deflect(sim) -> void:
	add_heat(8.0, sim)

func _shock_clear(sim, radius: float, push: float) -> void:
	for i in range(sim.shots.size() - 1, -1, -1):
		var b = sim.shots[i]
		if b.id == sim.ENEMY_PEA_ID and b.pos.distance_to(sim.player) <= radius:
			sim.shots.remove_at(i)
	for e in sim.enemies:
		if e != sim.boss and e.pos.distance_to(sim.player) <= radius:
			var dir: Vector2 = sim.player.direction_to(e.pos)
			if dir.is_zero_approx():
				dir = Vector2.RIGHT
			e.pos = (e.pos + dir * push).clamp(sim.PLAY_MIN, sim.PLAY_MAX)
	sim._fx("ring", sim.player, sim.player, radius, "ffd84d", 0.36)

func try_pose(sim) -> bool:
	if pose_cd > 0.0 or pose_left > 0.0:
		return false
	sim.props.reveal_nearby(sim)
	pose_cd = sim.pose_cooldown()
	pose_left = POSE_DUR
	sim.pose_count += 1
	sim.invincible = maxf(sim.invincible, POSE_DUR + 0.1)
	if sim.ranks[sim.Talent.POSE_NOVA] > 0:
		sim._fx("ring", sim.player, sim.player, 220.0, "74f6ff", 0.36)
		for e in sim.enemies.duplicate():
			if e.life <= 0 or e.converted or e.undercover: continue
			if e.pos.distance_to(sim.player) <= 220.0 + e.radius():
				if e != sim.boss: e.frozen = maxf(e.frozen, 0.85)
				var dmg := maxi(1, roundi(22.0 * sim.power()))
				sim._apply_damage(e, -1, dmg, false, 45.0, false)
	_shock_clear(sim, 320.0 if sim.gear[sim.Item.POSE_MIRROR] > 0 else POSE_PUSH_R, 120.0)
	if sim.gear[sim.Item.POSE_MIRROR] > 0:
		add_heat(15.0 * sim.gear[sim.Item.POSE_MIRROR], sim)
	if sim.has_pose_cape():
		sim.pose_speed_left = 2.5
		sim.shield_charges = mini(sim.max_shield_charges(), sim.shield_charges + 1)
	if in_spotlight:
		pose_crit_left = sim.pose_crit_duration()
		sim._drop_corn(4)
		push_topic("#这波Pose帅上热搜#", sim)
	if sim.graphics:
		sim.pose_triggered.emit(in_spotlight)
	return true

func step(sim, dt: float) -> void:
	hot_topic_time = maxf(0.0, hot_topic_time - dt)
	pose_left = maxf(0.0, pose_left - dt)
	pose_crit_left = maxf(0.0, pose_crit_left - dt)
	chill_heat_cd = maxf(0.0, chill_heat_cd - dt)
	flash_left = maxf(0.0, flash_left - dt)
	if not has_spot:
		spot_roll_timer += dt
		while spot_roll_timer >= 1.0 - 0.000001:
			spot_roll_timer -= 1.0
			if spot_rng.randf() < SPOT_CHANCE_PER_SEC:
				has_spot = true
				entered_spot = false
				captured = false
				capture_time = 0.0
				_place(sim, true)
				break
	in_spotlight = contains_player(sim)
	spotlight_posing = in_spotlight
	pose_cd = maxf(0.0, pose_cd - dt * (2.0 if in_spotlight else 1.0))
	if in_spotlight:
		entered_spot = true
		add_heat(10.0 * dt, sim)
		if not captured:
			capture_time += dt * sim.capture_speed_scale()
			if capture_time + 0.000001 >= CAPTURE_TIME:
				capture_time = CAPTURE_TIME
				captured = true
				sim.capture_count += 1
				flash_left = 0.42
				_shock_clear(sim, 245.0, 150.0)
				sim._drop_corn(6)
				push_topic("#C位拿下#", sim)
				add_heat(CAPTURE_HEAT, sim)
	else:
		spotlight_posing = false
		captured = false
		capture_time = 0.0
		if has_spot and entered_spot:
			has_spot = false
			entered_spot = false
			spot_roll_timer = 0.0
		var decay: float = 3.0 * float(sim.heat_decay_scale())
		heat = maxf(heat_floor(sim), heat - decay * dt)
		tier = tier_of()
	if sim.chilled and chill_heat_cd <= 0.0:
		chill_heat_cd = 1.0
		add_heat(8.0, sim)
	if star_active:
		overheat_timer += dt
		var star_dur: float = OVERHEAT_TIME + 3.0 * float(sim.gear[sim.Item.HYPE_BATTERY])
		if overheat_timer + 0.000001 >= star_dur:
			_shock_clear(sim, POSE_PUSH_R, 140.0)
			sim._drop_corn(6)
			push_topic("#爆点红包全网疯抢#", sim)
			var keep_floor: float = minf(90.0, OVERHEAT_DROP + 15.0 * float(sim.gear[sim.Item.HYPE_BATTERY]))
			heat = minf(heat, keep_floor)
			tier = tier_of()
			star_active = false
			overheat_timer = 0.0
