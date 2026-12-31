extends RefCounted

const Catalog := preload("res://scripts/gear_catalog.gd")
const Item := Catalog.Item
const Syn := Catalog.Synergy

const IDOL_INTERVAL := 7.0
const IDOL_RADIUS := 780.0
const ANTI_KILL_REQ := 12
const IKUN_ORBIT_R := 74.0
const IKUN_COLLECT_RANGE := 420.0
const IKUN_TOSS_INTERVAL := 3.6
const IKUN_TOSS_RANGE := 360.0

var idol_timer := 0.0
var idol_waves := 0
var sport_refreshes := 0
var sport_last_weapon := -1
var anti_kills := 0
var anti_boss_hits := 0
var anti_letters := 0
var ikun_shield_used := false
var ikun_shield_left := 0
var ikun_shield_blocks := 0
var ikun_pos := Vector2.ZERO
var ikun_toss_cd := 1.2
var ikun_collected := 0
var ikun_stuns := 0

func reset(player_pos: Vector2) -> void:
	idol_timer = 0.0
	idol_waves = 0
	sport_refreshes = 0
	sport_last_weapon = -1
	anti_kills = 0
	anti_boss_hits = 0
	anti_letters = 0
	ikun_shield_used = false
	ikun_shield_left = 0
	ikun_shield_blocks = 0
	ikun_pos = player_pos + Vector2(-64, -24)
	ikun_toss_cd = 1.2
	ikun_collected = 0
	ikun_stuns = 0

func clear_stage(player_pos: Vector2) -> void:
	idol_timer = 0.0
	anti_boss_hits = 0
	ikun_shield_used = false
	ikun_shield_left = 0
	ikun_pos = player_pos + Vector2(-64, -24)
	ikun_toss_cd = 1.2

func step(sim, dt: float) -> void:
	var idol_t: int = sim.synergy_tier(Syn.IDOL)
	if idol_t >= 4:
		var cd := 4.5 if idol_t >= 6 else IDOL_INTERVAL
		idol_timer += dt
		if idol_timer >= cd - 0.000001:
			idol_timer = maxf(0.0, idol_timer - cd)
			trigger_idol_wave(sim)
	else:
		idol_timer = 0.0

	if sim.synergy_tier(Syn.ANTI_BLACK) < 4:
		anti_kills = 0
		anti_boss_hits = 0

	if sim.synergy_tier(Syn.IKUN) >= 4:
		_step_ikun(sim, dt)
	else:
		ikun_pos = sim.player + Vector2(-64, -24)
		ikun_toss_cd = 1.2

func trigger_idol_wave(sim) -> void:
	idol_waves += 1
	var mythic: bool = sim.synergy_tier(Syn.IDOL) >= 6
	sim._fx("ring", sim.player, sim.player, 520.0 if mythic else 420.0, "ffd84d" if mythic else "ff8cf0", 0.44)
	if mythic:
		sim.hype.add_heat(10.0, sim)
	for e in sim.enemies.duplicate():
		if e.undercover_revealed or e.converted or (sim.guard and sim.guard.is_airborne(e)): continue
		if e.pos.distance_to(sim.player) > IDOL_RADIUS + e.radius(): continue
		var crit: bool = sim.rng.randf() < sim.crit_rate()
		var mult: float = (1.8 if mythic else 1.0) * (sim.elite_boss_damage_scale() if (e == sim.boss or e.affix != sim.Affix.NONE) else 1.0)
		var dmg := maxi(1, roundi(18.0 * (1.0 + 0.06 * sim.stage) * sim.power() * mult * (sim.crit_multiplier() if crit else 1.0)))
		if mythic and e != sim.boss:
			sim.apply_stun(e, 1.0)
		sim._apply_damage(e, -1, dmg, crit, 32.0, false)

func on_pose(sim) -> void:
	if sim.synergy_tier(Syn.IDOL) >= 4:
		trigger_idol_wave(sim)

func on_dash(sim) -> void:
	var sport_t: int = sim.synergy_tier(Syn.SPORT)
	if sport_t < 4: return
	var cooling: Array[int] = []
	var owned: Array[int] = []
	for id in sim.WEAPON_IDS:
		if sim.gear[id] <= 0: continue
		owned.append(id)
		if id != Item.HOOP and sim.cds[id] > 0.0:
			cooling.append(id)
	var pool: Array[int] = cooling if not cooling.is_empty() else owned
	if pool.is_empty(): return
	if sport_t >= 6:
		for id in owned:
			sim.cds[id] = 0.0
			if id == Item.HOOP:
				for e in sim.enemies: e.ring = 0.0
		sport_refreshes += 1
		sport_last_weapon = pool[0]
		sim.sport_crit_left = 1.5
		sim._fx("ring", sim.player, sim.player, 92.0, "ffd24d", 0.30)
		return
	var chosen: int = pool[sim.rng.randi_range(0, pool.size() - 1)]
	sim.cds[chosen] = 0.0
	if chosen == Item.HOOP:
		for e in sim.enemies:
			e.ring = 0.0
	sport_refreshes += 1
	sport_last_weapon = chosen
	sim._fx("ring", sim.player, sim.player, 68.0, "ffd24d", 0.25)

func on_kill(sim) -> void:
	var anti_t: int = sim.synergy_tier(Syn.ANTI_BLACK)
	if anti_t < 4:
		anti_kills = 0
		return
	var req := 8 if anti_t >= 6 else ANTI_KILL_REQ
	anti_kills += 1
	if anti_kills < req: return
	anti_kills -= req
	var count := 3 if anti_t >= 6 else 1
	for i in count:
		_fire_anti_letter(sim, (i - 1) * 0.16 if count > 1 else 0.0)

func on_boss_or_elite_hit(sim) -> void:
	var anti_t: int = sim.synergy_tier(Syn.ANTI_BLACK)
	if anti_t < 4:
		anti_boss_hits = 0
		return
	var req := 10 if anti_t >= 6 else 15
	anti_boss_hits += 1
	if anti_boss_hits < req: return
	anti_boss_hits -= req
	var count := 3 if anti_t >= 6 else 1
	for i in count:
		_fire_anti_letter(sim, (i - 1) * 0.16 if count > 1 else 0.0)

func _fire_anti_letter(sim, angle_offset := 0.0) -> void:
	var target = sim._nearest(sim.player, 1400.0, true)
	var dir: Vector2 = sim.player.direction_to(target.pos) if target else sim.heading
	if dir.is_zero_approx(): dir = Vector2.RIGHT
	sim._fire(Item.SHUTTLECOCK, sim.player, dir.rotated(angle_offset))
	var shot = sim.shots.back()
	shot.homing = true
	shot.bounce_target = target
	anti_letters += 1
	sim._fx("ring", sim.player, sim.player, 58.0, "74f6ff", 0.25)

func try_block_fatal_shot(sim, shot_pos: Vector2, raw_dmg := 14) -> bool:
	if sim.invincible > 0.0 or sim.shield_charges > 0: return false
	var ikun_t: int = sim.synergy_tier(Syn.IKUN)
	if ikun_t < 4: return false
	var cap := 2 if ikun_t >= 6 else 1
	if ikun_shield_left >= cap: return false
	var glass_mult := 1.0 + 0.5 * float(sim.gear[Item.GLASS])
	var lethal: int = sim.mitigate(float(raw_dmg) * glass_mult, float(sim.defense()))
	if sim.hp > lethal: return false
	ikun_shield_left += 1
	ikun_shield_used = ikun_shield_left >= cap
	ikun_shield_blocks += 1
	sim.invincible = maxf(sim.invincible, 0.5)
	sim._fx("ring", sim.player, sim.player, 92.0, "6effd8", 0.4)
	sim._fx("ring", shot_pos, shot_pos, 32.0, "ffd84d", 0.25)
	sim.hype.push_topic("#I坤挡枪护驾#", sim)
	return true

func _step_ikun(sim, dt: float) -> void:
	var target_drop = null
	var best_d := IKUN_COLLECT_RANGE
	for d in sim.drops:
		if d.age < 0.28: continue
		var dist: float = d.pos.distance_to(sim.player)
		if dist <= best_d:
			best_d = dist
			target_drop = d
	var goal: Vector2 = target_drop.pos if target_drop else sim.player + Vector2.from_angle(sim.elapsed * 2.4 + 1.1) * IKUN_ORBIT_R
	ikun_pos = ikun_pos.move_toward(goal, 460.0 * dt)
	for i in range(sim.drops.size() - 1, -1, -1):
		var d = sim.drops[i]
		if d.age >= 0.28 and d.pos.distance_squared_to(ikun_pos) <= 30.0 * 30.0:
			sim.collect_drop(i)
			ikun_collected += 1
	ikun_toss_cd -= dt
	if ikun_toss_cd <= 0.0:
		var foe = sim._nearest(ikun_pos, IKUN_TOSS_RANGE)
		if foe:
			ikun_toss_cd = (IKUN_TOSS_INTERVAL * 0.5) if sim.synergy_tier(Syn.IKUN) >= 6 else IKUN_TOSS_INTERVAL
			var mult: float = sim.elite_boss_damage_scale() if (foe == sim.boss or foe.affix != sim.Affix.NONE) else 1.0
			var dmg := maxi(1, roundi(14.0 * sim.power() * mult))
			sim._fx("bolt", ikun_pos, foe.pos, 0.0, "6effd8", 0.24)
			sim._fx("ring", foe.pos, foe.pos, 46.0, "6effd8", 0.28)
			if foe != sim.boss:
				sim.apply_stun(foe, 0.9)
			sim._apply_damage(foe, -1, dmg, false, 18.0, false)
			ikun_stuns += 1
