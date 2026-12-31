extends RefCounted

const Catalog := preload("res://scripts/gear_catalog.gd")
const Item := Catalog.Item
const Talent := Catalog.Talent

static func fire(sim, id: int, p: Vector2, dir: Vector2) -> void:
	var b = sim._new_shot()
	b.beat_scale = sim.attack_scale if id != sim.ENEMY_PEA_ID else 1.0
	b.id = id
	b.pos = p
	b.velocity = dir * (sim.ENEMY_PEA_SPEED if id == sim.ENEMY_PEA_ID else float(Catalog.PROJECTILE_SPEED[id]))
	b.golden = id == Item.BASKETBALL and sim.golden_ball
	sim.shots.append(b)

static func attack(sim, dt: float) -> void:
	sim.swing = maxf(0, sim.swing - dt)
	for id in sim.WEAPON_IDS:
		if not sim.gear[id]: continue
		sim.cds[id] -= dt
		if id >= Item.BOWL:
			if sim.cds[id] > 0: continue
			# Preview the beat before instant hits, commit only successful casts.
			sim.attack_scale = sim.next_beat_scale()
			if _attack_extended(sim, id):
				sim.cds[id] = sim.interval(id)
				sim.note_weapon_attack()
				if sim.graphics: sim.thrown.emit(id)
				if sim.echo_chance() > 0.0 and Catalog.has_any_tag(id, Catalog.Tag.AREA | Catalog.Tag.EXPLOSIVE) and sim.rng.randf() < sim.echo_chance():
					_attack_extended(sim, id)
				sim.attack_scale = 1.0
				sim.passive.attack(sim)
			sim.attack_scale = 1.0
			continue
		if id == Item.HOOP:
			_attack_orbit(sim, id)
		elif sim.cds[id] <= 0:
			if id == Item.PADDLE:
				_attack_paddle(sim)
				continue
			_attack_ranged_core(sim, id)
	sim.passive.flush_waves(sim)

static func _attack_orbit(sim, id: int) -> void:
	var radius: float = sim.reach(id)
	# Burning enemies can remove several neighbours during one hit.
	var targets: Array = sim.weapon_targets()
	targets.reverse()
	for e in targets:
		if e.life <= 0 or (e.obstacle_radius==0 and not sim.enemies.has(e)): continue
		if e.undercover_revealed or e.converted or (sim.guard and sim.guard.is_airborne(e)): continue
		if e.ring <= 0 and sim.player.distance_to(e.pos) <= radius + e.radius():
			e.ring = sim.interval(id)
			sim.cds[id] = e.ring
			sim.passive.attack(sim)
			sim.note_weapon_attack()
			sim._damage(e, id, 12)
			sim.attack_scale = 1.0

static func _attack_paddle(sim) -> void:
	var dist: float = sim.reach(Item.PADDLE)
	var target = null
	var shortest := INF
	for e in sim.enemies:
		var d: float = sim.player.distance_to(e.pos)
		if e.undercover_revealed or e.converted or (sim.guard and sim.guard.is_airborne(e)): continue
		if e.cloak <= 0 and d <= dist + e.radius() and d < shortest:
			shortest = d
			target = e
	if not target: target = sim.weapon_target(sim.player,dist)
	var closest = null
	if sim.gear[Item.PADDLE] == sim.max_tier(Item.PADDLE) and not sim.evolved.has(Item.PADDLE):
		for b in sim.shots:
			if b.id == sim.ENEMY_PEA_ID and b.pos.distance_squared_to(sim.player) < dist * dist:
				closest = b
				break
	if not target and not closest: return
	sim.note_weapon_attack()
	sim.swing_dir = sim.player.direction_to(closest.pos if closest else target.pos)
	if sim.swing_dir.is_zero_approx(): sim.swing_dir = sim.heading
	sim.swing = 0.23
	var edge: float = cos(sim.arc_angle()) - 0.000001 # Include the boundary despite float rounding.
	var targets: Array = sim.weapon_targets()
	targets.reverse()
	for e in targets:
		if e.life <= 0 or (e.obstacle_radius==0 and not sim.enemies.has(e)): continue
		if e.converted or e.undercover_revealed or (sim.guard and sim.guard.is_airborne(e)): continue
		if e.pos.distance_to(sim.player) <= dist + e.radius() and sim.player.direction_to(e.pos).dot(sim.swing_dir) >= edge:
			sim._damage(e, Item.PADDLE, 85)
	if sim.gear[Item.PADDLE] == sim.max_tier(Item.PADDLE) and not sim.evolved.has(Item.PADDLE):
		for i in range(sim.shots.size() - 1, -1, -1):
			var b = sim.shots[i]
			if b.id == sim.ENEMY_PEA_ID and b.pos.distance_to(sim.player) < dist and sim.player.direction_to(b.pos).dot(sim.swing_dir) >= edge:
				sim.shots.remove_at(i)
	if sim.evolved.has(Item.PADDLE): burst(sim, sim.player, 170, Item.PADDLE, 0.6, "64fcff", 60)
	sim.cds[Item.PADDLE] = sim.interval(Item.PADDLE)
	sim.attack_scale = 1.0
	sim.passive.attack(sim)
	if sim.graphics: sim.thrown.emit(Item.PADDLE)

static func _attack_ranged_core(sim, id: int) -> void:
	var target = sim.weapon_target(sim.player, sim.reach(id), id == Item.SHUTTLECOCK)
	if not target: return
	sim.note_weapon_attack()
	var dir: Vector2 = sim.player.direction_to(target.pos)
	if dir.is_zero_approx(): dir = sim.heading
	fire(sim, id, sim.player, dir)
	if sim.ranks[Talent.EXTRA_SHOT] and sim.rng.randf() < 0.3:
		var second = sim.weapon_target(sim.player, sim.reach(id), false, [target])
		fire(sim, id, sim.player, sim.player.direction_to(second.pos) if second else dir.rotated(0.045))
	sim.cds[id] = sim.interval(id)
	sim.attack_scale = 1.0
	sim.passive.attack(sim)
	if sim.graphics: sim.thrown.emit(id)

const TourWeapons = preload("res://scripts/tour_weapons.gd")
const EncoreWeapons = preload("res://scripts/encore_weapons.gd")

static func _attack_extended(sim, id: int) -> bool:
	if id >= Item.HOTPOT_LADLE: return EncoreWeapons.cast(sim, id)
	if id >= Item.BATON: return TourWeapons.cast(sim,id)
	var radius: float = sim.reach(id)
	var target = sim.weapon_target(sim.player, radius, id == Item.REPORT)
	if id not in [Item.SAUCE, Item.STATEMENT, Item.FAN_TURRET, Item.ORBIT_MIC, Item.MINI_STAGE] and not target and not (id == Item.MIC and sim.evolved.has(id) and not sim.enemies.is_empty()):
		return false
	var dir: Vector2 = sim.player.direction_to(target.pos) if target else sim.heading
	if dir.is_zero_approx(): dir = sim.heading
	match id:
		Item.BOWL, Item.SOCCER, Item.ABACUS, Item.BOOMERANG, Item.STAR_DISC, Item.LAW_CANNON, Item.BASKET_SNIPER, Item.FROST_DISC, Item.TRUTH_SCROLL:
			fire(sim, id, sim.player, dir)
		Item.REPORT:
			var evo: bool = sim.evolved.has(id)
			var cnt := 2 if evo else 1
			for k in cnt:
				var ang := (k - (cnt - 1) * 0.5) * 0.24
				fire(sim, id, sim.player, dir.rotated(ang))
				if evo:
					var shot = sim.shots.back()
					shot.velocity *= 1.25
					shot.bounce_target = target
		Item.MIRROR_SHARD:
			var evo: bool = sim.evolved.has(id)
			var cnt := 3 if evo else 1
			for k in cnt:
				var ang := (k - (cnt - 1) * 0.5) * 0.18
				fire(sim, id, sim.player, dir.rotated(ang))
		Item.FAN_GLIDER:
			var evo: bool = sim.evolved.has(id)
			var cnt: int = (5 if evo else 2) + int(sim.summon_cap_bonus())
			for k in cnt:
				var ang: float = (k - (cnt - 1) * 0.5) * 0.34
				fire(sim, id, sim.player, dir.rotated(ang))
				sim.shots.back().bounce_target = target
		Item.MIC_FLAIL:
			var evo: bool = sim.evolved.has(id)
			var r_eff: float = radius * (1.28 if evo else 1.0)
			sim._fx("ring", sim.player, sim.player, r_eff, "c77dff" if evo else "ed82e6", 0.28)
			for e in sim.weapon_targets():
				if e.converted or e.undercover_revealed or e.pos.distance_to(sim.player) > r_eff + e.radius(): continue
				if evo and e != sim.boss: sim.apply_stun(e, 0.70)
				sim._damage(e, id, 65.0 if evo else 42.0, 1.35 if evo else 1.0)
		Item.HOT_WOK:
			var evo: bool = sim.evolved.has(id)
			sim._fx("ring" if evo else "arc", sim.player, sim.player + dir, radius, "ff6137", 0.26)
			for e in sim.weapon_targets():
				if e.converted or e.undercover_revealed or e.pos.distance_to(sim.player) > radius + e.radius(): continue
				if not evo and dir.dot(sim.player.direction_to(e.pos)) < 0.0: continue
				e.burn = maxf(e.burn, sim.burn_duration_base())
				e.burn_source = id
				sim._damage(e, id, 45.0, 1.25 if evo else 1.0)
				if e.obstacle_radius==0 and e.life <= 0 and (evo or sim.rng.randf() < 0.22):
					sim.income(1, false)
		Item.GAVEL_SLAM:
			var evo: bool = sim.evolved.has(id)
			var center: Vector2 = target.pos
			var br := 125.0 if evo else 92.0
			burst(sim, center, br, id, 1.35 if evo else 1.0, "ffcf37", 40.0)
			for e in sim.weapon_targets():
				if e.converted or e.undercover_revealed or e.pos.distance_to(center) > br * sim.area_scale() + e.radius(): continue
				if e != sim.boss: sim.apply_stun(e, 1.1 if evo else 0.70)
				if e == sim.boss or e.affix != sim.Affix.NONE:
					sim._damage(e, id, 20.0, 0.35)
		Item.DISCO_ORB:
			var evo: bool = sim.evolved.has(id)
			var rays := 8 if evo else 4
			var ray_cap := 3 if evo else 2
			var hit_counts := {}
			var center: Vector2 = target.pos
			for k in rays:
				var ang: float = sim.elapsed * 2.1 + k * TAU / rays
				var end: Vector2 = (center + Vector2.from_angle(ang) * radius * 0.72).clamp(sim.PLAY_MIN, sim.PLAY_MAX)
				sim._fx("bolt", center, end, 0.0, "c77dff" if k % 2 == 0 else "60d8ff", 0.26)
				for e in sim.weapon_targets():
					if e.converted or e.undercover_revealed or e.life <= 0: continue
					if int(hit_counts.get(e, 0)) >= ray_cap: continue
					if Geometry2D.get_closest_point_to_segment(e.pos, center, end).distance_to(e.pos) <= 22.0 + e.radius():
						hit_counts[e] = int(hit_counts.get(e, 0)) + 1
						if evo:
							e.burn = maxf(e.burn, sim.burn_duration_base())
							e.burn_source = id
						sim._damage(e, id, 10.0, 1.15 if evo else 1.0)
		Item.CORN_MORTAR:
			var evo: bool = sim.evolved.has(id)
			var shots_n := 3 if evo else 1
			for k in shots_n:
				var ang := (k - (shots_n - 1) * 0.5) * 0.22
				fire(sim, id, sim.player, dir.rotated(ang))
		Item.SPOTLIGHT_BEAM:
			var evo: bool = sim.evolved.has(id)
			var end: Vector2 = sim.player + dir * (radius * (1.35 if evo else 1.0))
			var half_w := 40.0 if evo else 24.0
			sim._fx("bolt", sim.player, end, 0.0, "ffcf37", 0.28)
			if evo: sim.hype.add_heat(8.0, sim)
			var mult := 1.40 if sim.hype.in_spotlight else 1.0
			for e in sim.weapon_targets():
				if e.converted or e.undercover_revealed or e.life <= 0: continue
				if Geometry2D.get_closest_point_to_segment(e.pos, sim.player, end).distance_to(e.pos) <= half_w + e.radius():
					sim._damage(e, id, 16.0, mult * (1.35 if evo else 1.0), true, sim.player, evo)
		Item.CHEER_HORN:
			var evo: bool = sim.evolved.has(id)
			var r_eff: float = radius * (1.30 if evo else 1.0)
			sim._fx("arc", sim.player, sim.player + dir, r_eff, "5ae5a5", 0.28)
			for e in sim.weapon_targets():
				if e.converted or e.undercover_revealed or e.pos.distance_to(sim.player) > r_eff + e.radius(): continue
				if dir.dot(sim.player.direction_to(e.pos)) < (0.15 if evo else 0.45): continue
				sim._damage(e, id, 70.0, 1.25 if evo else 1.0)
				if sim.can_convert(e) and sim.convert_rng.randf() < (0.45 if evo else 0.24) + sim.convert_bonus():
					sim._convert_enemy(e)
		Item.BARRAGE_KEYBOARD:
			var evo: bool = sim.evolved.has(id)
			var n := 8 if evo else 4
			for k in n:
				var spread := (k - (n - 1) * 0.5) * 0.08
				fire(sim, id, sim.player, dir.rotated(spread))
		Item.FIRE_HOOP:
			var evo: bool = sim.evolved.has(id)
			var drops_n := 2 if evo else 1
			for k in drops_n:
				var spot: Vector2 = target.pos if k == 0 else (target.pos + Vector2(sim.rng.randf_range(-85, 85), sim.rng.randf_range(-85, 85))).clamp(sim.PLAY_MIN, sim.PLAY_MAX)
				burst(sim, spot, 122.0 if evo else 96.0, id, 1.25 if evo else 1.0, "ff5260", 30.0)
				patch(sim, spot, id, (108.0 if evo else 76.0) * 1.18 * sim.area_scale(), 2.8)
		Item.GOLD_ABACUS:
			var evo: bool = sim.evolved.has(id)
			var spread := [-0.14, 0.0, 0.14] if evo else [0.0]
			for ang in spread:
				fire(sim, id, sim.player, dir.rotated(ang))
		Item.TWIN_FANS:
			var cleared := 0
			for j in range(sim.shots.size() - 1, -1, -1):
				var b = sim.shots[j]
				if b.id == sim.ENEMY_PEA_ID and b.pos.distance_to(sim.player) <= radius:
					sim.shots.remove_at(j)
					cleared += 1
			if cleared > 0: sim.hype.on_deflect(sim)
			var hit_once := {}
			for side in [-1.0, 1.0]:
				var sdir := dir.rotated(0.45 * side)
				sim._fx("arc", sim.player, sim.player + sdir, radius, "5ae5a5", 0.22)
				for e in sim.weapon_targets():
					if e.converted or e.undercover_revealed or e.pos.distance_to(sim.player) > radius + e.radius(): continue
					if sdir.dot(sim.player.direction_to(e.pos)) >= 0.45:
						var fan_mult := 0.50 if hit_once.has(e) else 1.0
						hit_once[e] = true
						sim._damage(e, id, 42.0, fan_mult)
		Item.TAPE_WHIP:
			var end: Vector2 = sim.player + dir * radius
			sim._fx("bolt", sim.player, end, 0.0, "ff5260", 0.24)
			for e in sim.weapon_targets():
				if e.converted or e.undercover_revealed or e.life <= 0: continue
				if Geometry2D.get_closest_point_to_segment(e.pos, sim.player, end).distance_to(e.pos) <= 28.0 + e.radius():
					e.slow = maxf(e.slow, 1.6)
					sim._damage(e, id, 24.0)
			if sim.rng.randf() < 0.35:
				sim._fx("ring", end, end, 64.0, "ffcf37", 0.22)
				burst(sim, end, 64.0, id, 0.75, "ffcf37", 18.0)
		Item.PEPPER_SPRAY:
			sim._fx("arc", sim.player, sim.player + dir, radius, "ff7533", 0.26)
			for e in sim.weapon_targets():
				if e.converted or e.undercover_revealed or e.pos.distance_to(sim.player) > radius + e.radius(): continue
				if dir.dot(sim.player.direction_to(e.pos)) < 0.35: continue
				e.burn = maxf(e.burn, sim.burn_duration_base())
				e.burn_source = id
				e.fragile = maxf(e.fragile, 3.0)
				sim._damage(e, id, 16.0)
		Item.MINI_STAGE:
			var evo: bool = sim.evolved.has(id)
			var pr: float = (132.0 if evo else 94.0) * sim.area_scale()
			patch(sim, sim.player, id, pr, 4.2 if evo else 3.4)
			sim._fx("ring", sim.player, sim.player, pr, "5ae5a5", 0.30)
		Item.IRON_SHOULDER:
			var evo: bool = sim.evolved.has(id)
			var r_eff: float = radius * (1.28 if evo else 1.0)
			sim._fx("arc", sim.player, sim.player + dir, r_eff, "ffcf37" if evo else "60d8ff", 0.26)
			var hit_any := false
			for e in sim.weapon_targets():
				if e.converted or e.undercover_revealed or e.pos.distance_to(sim.player) > r_eff + e.radius(): continue
				if e.pos != sim.player and dir.dot(sim.player.direction_to(e.pos)) < (0.0 if evo else 0.30): continue
				hit_any = true
				sim._damage(e, id, 85.0 if evo else 60.0)
			if evo and hit_any and sim.rng.randf() < 0.25:
				sim.shield_charges = mini(sim.max_shield_charges(), sim.shield_charges + 1)
		Item.VIRAL_ROCKET:
			fire(sim, id, sim.player, dir)
			sim.shots.back().bounce_target = target
		Item.SYNTH_DECK:
			var evo: bool = sim.evolved.has(id)
			var pr: float = (128.0 if evo else 84.0) * sim.area_scale() * sim.explosive_area_scale()
			patch(sim, target.pos, id, pr, 3.0)
			burst(sim, target.pos, 96.0 if evo else 68.0, id, 1.15 if evo else 0.9, "9264e9", 24.0)
		Item.AXE_GUITAR:
			var evo: bool = sim.evolved.has(id)
			sim._fx("ring" if evo else "arc", sim.player, sim.player + dir, radius, "ff5260" if evo else "ff943d", 0.25)
			for e in sim.weapon_targets():
				if e.converted or e.undercover_revealed or e.pos.distance_to(sim.player) > radius + e.radius(): continue
				if not evo and dir.dot(sim.player.direction_to(e.pos)) < -0.5: continue
				var mult := 1.5 if e.life * 4 >= e.max_life * 3 else 1.0
				sim._damage(e, id, 42.0, mult)
		Item.CORN_SMG:
			var evo: bool = sim.evolved.has(id)
			var shots_n := 5 if evo else 3
			for k in shots_n:
				var spread := (k - (shots_n - 1) * 0.5) * 0.09
				fire(sim, id, sim.player, dir.rotated(spread))
		Item.FROST_BEAM:
			var evo: bool = sim.evolved.has(id)
			var pr: float = (115.0 if evo else 78.0) * sim.area_scale()
			patch(sim, target.pos, id, pr, 2.8)
			sim._fx("ring", target.pos, target.pos, pr, "77ecff", 0.30)
		Item.DRONE_SWARM:
			var evo: bool = sim.evolved.has(id)
			var swarm_n: int = (5 if evo else 3) + int(sim.summon_cap_bonus())
			for k in swarm_n:
				var ang: float = (k - (swarm_n - 1) * 0.5) * 0.32
				fire(sim, id, sim.player, dir.rotated(ang))
				sim.shots.back().bounce_target = target
		Item.FLAME_STEP:
			var evo: bool = sim.evolved.has(id)
			var dirs := 8 if evo else 4
			sim._fx("ring", sim.player, sim.player, radius, "ff6137", 0.28)
			var hit_any := false
			for e in sim.weapon_targets():
				if e.converted or e.undercover_revealed or e.pos.distance_to(sim.player) > radius + e.radius(): continue
				hit_any = true
				e.burn = maxf(e.burn, sim.burn_duration_base())
				e.burn_source = id
				sim._damage(e, id, 32.0, 1.25 if evo else 1.0)
			for k in dirs:
				var end: Vector2 = sim.player + Vector2.from_angle(k * TAU / dirs) * radius
				sim._fx("bolt", sim.player, end, 0.0, "ff943d", 0.22)
			if evo and hit_any:
				sim.dash_cd = maxf(0.0, sim.dash_cd - 0.25)
		Item.CHAIN_WHIP:
			var evo: bool = sim.evolved.has(id)
			var end: Vector2 = sim.player + dir * radius
			var half_w := 44.0 if evo else 24.0
			sim._fx("bolt", sim.player, end, 0.0, "ffcf37" if evo else "ff943d", 0.24)
			for e in sim.weapon_targets():
				if e.converted or e.undercover_revealed or e.life <= 0: continue
				var near := Geometry2D.get_closest_point_to_segment(e.pos, sim.player, end)
				if near.distance_to(e.pos) <= half_w + e.radius():
					var tip_hit: bool = sim.player.distance_to(e.pos) >= radius * 0.65
					if tip_hit and e != sim.boss:
						sim.apply_stun(e, 0.45)
					sim._damage(e, id, 28.0, 1.35 if tip_hit else 1.0)
					if evo: chain(sim, e)
		Item.CORN_CANNON:
			var evo: bool = sim.evolved.has(id)
			var center: Vector2 = target.pos
			var corn_mult: float = 1.0 + 0.04 * mini(15, sim.money / 15)
			burst(sim, center, 118.0 if evo else 96.0, id, corn_mult, "ffcf37", 36.0)
			var splinters := 6 if evo else 3
			for j in splinters:
				var spot: Vector2 = (center + Vector2.from_angle(j * TAU / splinters + sim.elapsed) * 86.0).clamp(sim.PLAY_MIN, sim.PLAY_MAX)
				burst(sim, spot, 56.0, id, 0.55 * corn_mult, "ff943d", 14.0)
			if evo and sim.rng.randf() < 0.35:
				sim.income(1, false)
		Item.ORBIT_MIC:
			var evo: bool = sim.evolved.has(id)
			var cleared := 0
			for j in range(sim.shots.size() - 1, -1, -1):
				var b = sim.shots[j]
				if b.id == sim.ENEMY_PEA_ID and b.pos.distance_to(sim.player) <= radius + 12.0:
					sim.shots.remove_at(j)
					cleared += 1
			if cleared > 0: sim.hype.on_deflect(sim)
			var hit_any := cleared > 0
			for e in sim.weapon_targets():
				if e.converted or e.undercover_revealed or e.pos.distance_to(sim.player) > radius + e.radius(): continue
				hit_any = true
				sim._damage(e, id, 26.0, 1.25 if evo else 1.0)
			if evo and target:
				fire(sim, Item.DRONE, sim.player, dir)
				sim.shots.back().bounce_target = target
				hit_any = true
			if not hit_any: return false
			sim._fx("ring", sim.player, sim.player, radius, "6effd8" if evo else "60d8ff", 0.22)
		Item.METEOR_BALL:
			var evo: bool = sim.evolved.has(id)
			var drops_n := 2 if evo else 1
			for k in drops_n:
				var spot: Vector2 = target.pos if k == 0 else (target.pos + Vector2(sim.rng.randf_range(-90, 90), sim.rng.randf_range(-90, 90))).clamp(sim.PLAY_MIN, sim.PLAY_MAX)
				burst(sim, spot, 128.0 if evo else 104.0, id, 1.25 if evo else 1.0, "ff6137", 45.0)
				patch(sim, spot, id, (96.0 if evo else 74.0) * sim.area_scale())
		Item.VAMP_CHORD:
			sim._fx("ring", sim.player, sim.player, radius, "9264e9", 0.26)
			for e in sim.weapon_targets():
				if e.converted or e.undercover_revealed or e.pos.distance_to(sim.player) > radius + e.radius(): continue
				sim._damage(e, id, 20.0)
				sim.vamp_hits += 1
				if sim.vamp_hits >= 15:
					sim.vamp_hits -= 15
					sim.hp = mini(sim.max_hp(), sim.hp + 6)
					sim._fx("heal", sim.player, sim.player, 0, "68ffa5", 0.5)
		Item.VIP_CARD:
			var spread := [-0.18, 0.0, 0.18] if sim.evolved.has(id) else [0.0]
			for ang in spread:
				fire(sim, id, sim.player, dir.rotated(ang))
		Item.LASER_PEN:
			var beams := [-0.32, 0.0, 0.32] if sim.evolved.has(id) else [0.0]
			for ang in beams:
				var bdir := dir.rotated(ang)
				var end: Vector2 = sim.player + bdir * radius
				sim._fx("bolt", sim.player, end, 0.0, "6effd8" if sim.evolved.has(id) else "74f6ff", 0.24)
				for e in sim.weapon_targets():
					if e.converted or e.undercover_revealed or e.life <= 0: continue
					var near := Geometry2D.get_closest_point_to_segment(e.pos, sim.player, end)
					if near.distance_to(e.pos) <= 26.0 + e.radius():
						sim._damage(e, id, 10.0)
						if sim.evolved.has(id) and sim.can_convert(e) and sim.convert_rng.randf() < 0.28 + sim.convert_bonus():
							sim._convert_enemy(e)
		Item.DRUM:
			_fire_drum_beat(sim, 0, radius)
			sim.drum_pulses.append({"delay": 0.16, "beat": 1, "r": radius, "scale":sim.attack_scale})
			sim.drum_pulses.append({"delay": 0.32, "beat": 2, "r": radius, "scale":sim.attack_scale})
		Item.ICE_SKATE:
			var evo: bool = sim.evolved.has(id)
			var r_eff: float = radius * (1.25 if evo else 1.0)
			sim._fx("ring", sim.player, sim.player, r_eff, "b9fffc" if evo else "77ecff", 0.26)
			for e in sim.weapon_targets():
				if e.converted or e.undercover_revealed or e.pos.distance_to(sim.player) > r_eff + e.radius(): continue
				var bonus := (2.05 if evo else 1.45) if (e.slow > 0.0 or e.frozen > 0.0) else 1.0
				e.slow = maxf(e.slow, 2.2 if evo else 1.6)
				if evo and e != sim.boss:
					sim.apply_stun(e, 0.85)
				sim._damage(e, id, 22.0, bonus)
		Item.FAN_TURRET:
			var cap: int = 2 + int(sim.summon_cap_bonus())
			while sim.turrets.size() >= cap:
				sim.turrets.pop_front()
			sim.turrets.append({"pos": sim.player, "life": 9.0 * sim.ikun_duration_scale(), "cd": 0.18, "scale":sim.attack_scale})
			sim._fx("ring", sim.player, sim.player, 42.0, "6effd8", 0.25)
		Item.ROPE:
			var mult := 1.25 if sim.moving else 1.0
			sim._fx("ring", sim.player, sim.player, radius, "ffd84d", 0.22)
			for e in sim.weapon_targets():
				if e.converted or e.undercover_revealed or e.pos.distance_to(sim.player) > radius + e.radius(): continue
				sim._damage(e, id, 16.0, mult)
		Item.DUNK_HOOP:
			var center: Vector2 = target.pos
			var pull_r: float = 95.0 * sim.area_scale()
			sim._fx("ring", center, center, pull_r, "ff943d", 0.34)
			for e in sim.weapon_targets():
				if e.converted or e.undercover_revealed or e.pos.distance_to(center) > pull_r + e.radius(): continue
				if e != sim.boss and e.obstacle_radius==0:
					e.pos = e.pos.move_toward(center, 36.0).clamp(sim.PLAY_MIN, sim.PLAY_MAX)
					e.frozen = maxf(e.frozen, 0.75)
				sim._damage(e, id, 0.0, 1.0, true, center)
		Item.STATEMENT:
			var cleared := 0
			for j in range(sim.shots.size() - 1, -1, -1):
				var b = sim.shots[j]
				if b.id == sim.ENEMY_PEA_ID and b.pos.distance_to(sim.player) <= radius:
					sim.shots.remove_at(j)
					cleared += 1
			if cleared > 0: sim.hype.on_deflect(sim)
			if cleared == 0 and not target: return false
			sim._fx("ring", sim.player, sim.player, radius, "b9fffc", 0.32)
			for e in sim.weapon_targets():
				if e.converted or e.undercover_revealed or e.pos.distance_to(sim.player) > radius + e.radius(): continue
				sim._damage(e, id, 55.0)
		Item.MIC:
			burst(sim, sim.player, 1450.0 if sim.evolved.has(id) else radius / sim.area_scale(), id, 1.0, "fb8be8", 22)
			if sim.evolved.has(id): sim._fx("ring", sim.player, sim.player, 470, "feccfc", 0.48)
		Item.GUITAR:
			var extent := 2 if sim.evolved.has(id) else 1
			for i in range(-extent, extent + 1): fire(sim, id, sim.player, dir.rotated(i * 0.24))
		Item.GLOW, Item.FLASH, Item.COLA, Item.CHUCK:
			var color: String = {14:"93ff86", 15:"fffacd", 17:"77ecff", 19:"ffbd61"}[id]
			sim._fx("ring" if id == Item.FLASH else "arc", sim.player, sim.player + dir, radius, color)
			for e in sim.weapon_targets():
				if e.converted or e.pos.distance_to(sim.player) > radius + e.radius(): continue
				if id == Item.COLA and dir.dot(sim.player.direction_to(e.pos)) < 0.63: continue
				if id == Item.GLOW and sim.rng.randf() < 0.3: e.frozen = maxf(e.frozen,0.45)
				if id == Item.FLASH: e.frozen = maxf(e.frozen, 0.90)
				if id == Item.COLA:
					e.slow = 1.25
					if sim.evolved.has(id): e.frozen = maxf(e.frozen,0.29)
				sim._damage(e, id, 7)
				if id == Item.CHUCK and e.life > 0:
					sim._damage(e, id, 12)
					if sim.evolved.has(id) and e.life > 0:
						sim._damage(e, id, 12)
			if id == Item.CHUCK and sim.evolved.has(id):
				sim._fx("ring", sim.player, sim.player, 125.0 * sim.area_scale(), "ffcf37", 0.28)
				burst(sim, sim.player, 125.0, id, 0.75, "ffcf37", 75.0)
				for foe in sim.weapon_targets():
					if not foe.converted and foe != sim.boss and foe.pos.distance_to(sim.player) <= 125.0 * sim.area_scale() + foe.radius():
						sim.apply_stun(foe, 0.6)
		Item.BUCKET: toss(sim, sim.player, target.pos)
		Item.SAUCE: patch(sim, sim.player, id, radius)
		Item.DRONE:
			for index in drone_count(sim):
				var origin := drone_position(sim, index)
				var aim = sim.weapon_target(origin, radius + 70)
				if aim:
					fire(sim, id, origin, origin.direction_to(aim.pos))
					sim.shots.back().bounce_target = aim
		_: return false
	return true

static func step_projectiles(sim, dt: float) -> void:
	for i in range(sim.shots.size() - 1, -1, -1):
		if i >= sim.shots.size(): continue
		var b = sim.shots[i]
		sim.attack_scale = b.beat_scale
		var from: Vector2=b.pos
		b.age += dt
		if b.age < 0: continue
		b.squash = maxf(0, b.squash - dt)
		if sim.graphics and sim.extra_fx:
			b.trail.push_front(b.pos)
			if b.trail.size() > 6: b.trail.pop_back()
		if b.id == Item.BOOMERANG:
			if not b.returning and b.age >= 0.42:
				b.returning = true
				b.hit.clear()
				if sim.evolved.has(Item.BOOMERANG):
					burst(sim, b.pos, 115.0, Item.BOOMERANG, 0.85, "60d8ff", 28.0)
			if b.returning:
				var spd: float = float(Catalog.PROJECTILE_SPEED[Item.BOOMERANG]) * 1.15
				b.velocity = b.pos.direction_to(sim.player) * spd
				b.pos = b.pos.move_toward(sim.player, spd * dt)
				if b.pos.distance_to(sim.player) <= 28.0:
					sim.shots.remove_at(i)
					continue
			else:
				b.pos += b.velocity * dt
		elif b.golden and not b.hit.is_empty():
			if not _advance_golden_bounce(sim, b, dt):
				sim.shots.remove_at(i)
				continue
		elif b.homing:
			if not b.bounce_target or b.bounce_target.life <= 0 or b.bounce_target in b.hit:
				b.bounce_target = sim.weapon_target(b.pos, 1200.0, true, b.hit)
			if b.bounce_target:
				b.velocity = b.pos.direction_to(b.bounce_target.pos) * float(Catalog.PROJECTILE_SPEED[b.id])
			b.pos += b.velocity * dt
		else:
			b.pos += b.velocity * dt
		if b.id==sim.ENEMY_PEA_ID and sim.passive.blocks(sim,from,b.pos):
			sim._fx("ring",b.pos,b.pos,23,"63ffd3")
			sim.shots.remove_at(i)
			continue
		if sim.props.projectile_blocked(sim,b,from,b.pos):
			sim.shots.remove_at(i)
			continue
		if not Rect2(-120, -120, sim.WORLD_SIZE.x + 240, sim.WORLD_SIZE.y + 240).has_point(b.pos) or b.age > 5.0 * sim.ikun_duration_scale():
			sim.shots.remove_at(i)
			continue
		if b.id >= Item.BOWL:
			if _step_special_projectile(sim, b): sim.shots.remove_at(i)
			continue
		if b.id == sim.ENEMY_PEA_ID:
			_step_enemy_pea(sim, i, b)
			continue
		_step_standard_projectile(sim, i, b)
	sim.attack_scale = 1.0

static func _advance_golden_bounce(sim, b, dt: float) -> bool:
	b.bounce_left -= dt
	if b.bounce_left <= 0.000001:
		return false
	if not b.bounce_target or b.bounce_target.life <= 0:
		b.bounce_target = sim.weapon_target(b.pos, sim.bounce_reach(), false, b.hit)
	if not b.bounce_target:
		return false
	var speed: float = Catalog.PROJECTILE_SPEED[b.id]
	b.velocity = b.pos.direction_to(b.bounce_target.pos) * speed
	b.pos = b.pos.move_toward(b.bounce_target.pos, speed * dt)
	return true

static func _step_enemy_pea(sim, i: int, b) -> void:
	if sim.evolved.has(Item.PADDLE) and b.pos.distance_to(sim.player) <= sim.reach(Item.PADDLE):
		sim.shots.remove_at(i)
		var foe = sim.weapon_target(b.pos, 1400)
		if foe:
			sim._fx("bolt", b.pos, foe.pos, 0, "b9fffc")
			sim._damage(foe, Item.PADDLE, 45)
		return
	if b.pos.distance_squared_to(sim.player) < pow(sim.hero_radius() + sim.PEA_RADIUS, 2):
		sim.shots.remove_at(i)
		if sim.synergy.try_block_fatal_shot(sim, b.pos, b.dmg): return
		sim._hurt(b.dmg)

# Solid scenery stops the shot, but explosive ammunition still detonates on contact.
static func hit_solid(sim, b, target) -> void:
	var id: int = b.id
	var evo: bool = sim.evolved.has(id)
	var mult := 1.0
	var splash := 0.0
	var tint := "ffcf37"
	match id:
		Item.DRONE_SWARM:
			splash = 96.0 if evo else 68.0
			tint = "6effd8"
		Item.LAW_CANNON:
			splash = 148.0 if evo else 112.0
			if evo: mult = 1.35
			tint = "ff5260"
		Item.CORN_MORTAR:
			splash = 136.0 if evo else 104.0
			if evo: mult = 1.25
		Item.VIRAL_ROCKET:
			mult = 1.0 + 0.5 * sim.hype.heat / 100.0
			splash = 96.0 * mult
			tint = "ff6137"
	sim._damage(target,id,0.0,0.30*mult if splash>0 else mult)
	if splash>0: burst(sim,b.pos,splash,id,0.70*mult,tint)

static func _step_special_projectile(sim, b) -> bool:
	var id: int = b.id
	# Other planes in the volley can defeat or convert our target before impact.
	if id == Item.FAN_GLIDER and b.bounce_target and (b.bounce_target.life <= 0 or b.bounce_target.converted or b.bounce_target.undercover_revealed):
		b.bounce_target = sim.weapon_target(b.pos, 320.0, false, b.hit)
	if id == Item.MIRROR_SHARD and b.split and sim.evolved.has(id) and b.bounce_target and (b.bounce_target.life <= 0 or b.bounce_target.converted or b.bounce_target.undercover_revealed):
		b.bounce_target = sim.weapon_target(b.pos, 320.0, false, b.hit)
	if (id in [Item.DRONE, Item.FAN_TURRET, Item.DRONE_SWARM, Item.FAN_GLIDER, Item.VIRAL_ROCKET] or (id in [Item.MIRROR_SHARD, Item.REPORT] and sim.evolved.has(id))) and b.bounce_target and b.bounce_target.life > 0:
		var spd := float(Catalog.PROJECTILE_SPEED[id]) * (1.25 if (id == Item.REPORT and sim.evolved.has(id)) else 1.0)
		b.velocity = b.pos.direction_to(b.bounce_target.pos) * spd
	if id == Item.TRUTH_SCROLL:
		var clear_r := 52.0 if sim.evolved.has(id) else 34.0
		for s in sim.shots:
			if s.id == sim.ENEMY_PEA_ID and s.pos.distance_to(b.pos) <= clear_r:
				s.age = 999.0
	if id == Item.SOCCER:
		var wall: Vector2 = b.pos.clamp(sim.PLAY_MIN, sim.PLAY_MAX)
		if wall != b.pos:
			if wall.x != b.pos.x: b.velocity.x *= -1
			if wall.y != b.pos.y: b.velocity.y *= -1
			b.pos = wall
			b.bounces += 1
			b.hit.clear()
			if b.bounces > sim.gear[id] + 1: return true
			if sim.evolved.has(id) and not b.split:
				var aim = sim.weapon_target(wall, 1350)
				if aim:
					fire(sim, id, wall, wall.direction_to(aim.pos))
					sim.shots.back().split = true
					sim.shots.back().bounces = sim.gear[id] + 1
			sim._fx("ring", wall, wall, 38, "f7ff97")
	var radius: float = sim.projectile_radius(id)
	for e in sim.enemies.duplicate():
		if e.undercover_revealed or e.converted or (sim.guard and sim.guard.is_airborne(e)): continue
		if e in b.hit or e.life <= 0 or b.pos.distance_to(e.pos) > radius + e.radius(): continue
		if sim.guard and e == sim.boss and sim.guard.reflect_projectile(sim, b): return true
		b.hit.append(e)
		var mult := 1.35 if (id == Item.BOOMERANG and b.returning and sim.evolved.has(id)) else 1.0
		if id == Item.DRONE_SWARM:
			mult = 0.30
		elif id == Item.LAW_CANNON:
			mult = 0.30 * (1.35 if sim.evolved.has(id) else 1.0)
		elif id == Item.CORN_MORTAR:
			mult = 0.30 * (1.25 if sim.evolved.has(id) else 1.0)
		elif id == Item.VIRAL_ROCKET:
			mult = 0.30 * (1.0 + 0.50 * (sim.hype.heat / 100.0))
		sim._damage(e, id, 80 if id == Item.BOWL else 0, mult, true, e.pos - b.velocity)
		if id == Item.BOWL and sim.evolved.has(id): burst(sim, b.pos, 74, id, 0.45, "9ec8ff")
		if id == Item.ABACUS and sim.evolved.has(id):
			sim.bead_hits += 1
			if sim.bead_hits % 6 == 0: sim.income(1, false)
		if id == Item.REPORT:
			var evo_r: bool = sim.evolved.has(id)
			if evo_r:
				e.fragile = maxf(e.fragile, 3.0)
			if e != sim.boss:
				e.rush = 0.0
				e.timer = maxf(e.timer, 0.8)
				sim.apply_stun(e, 1.2 if evo_r else 0.55)
		if id == Item.MIRROR_SHARD and not b.split:
			for side in [-1, 1]:
				var nxt = sim.weapon_target(e.pos, 320.0, false, b.hit)
				var sdir: Vector2 = e.pos.direction_to(nxt.pos) if nxt else b.velocity.normalized().rotated(0.45 * side)
				fire(sim, id, e.pos, sdir)
				var shard = sim.shots.back()
				shard.split = true
				shard.hit.append(e)
				if sim.evolved.has(id):
					shard.bounce_target = nxt
		if id == Item.VIP_CARD:
			var max_hits: int = 1 + mini(4, sim.money / 25) + (2 if sim.evolved.has(id) else 0) + sim.extra_pierce()
			if b.hit.size() >= max_hits: return true
			continue
		if id == Item.STAR_DISC:
			var max_b: int = (7 if sim.evolved.has(id) else 3) + int(sim.extra_pierce())
			if sim.evolved.has(id) and not b.split:
				var extra = sim.weapon_target(e.pos, 260.0, false, b.hit)
				if extra:
					fire(sim, Item.MIRROR_SHARD, e.pos, e.pos.direction_to(extra.pos))
					sim.shots.back().split = true
					sim.shots.back().hit.append(e)
			if b.hit.size() >= max_b: return true
			var nxt = sim.weapon_target(b.pos, 320.0, false, b.hit)
			if nxt:
				b.velocity = b.pos.direction_to(nxt.pos) * Catalog.PROJECTILE_SPEED[id]
				return false
			return true
		if id == Item.CORN_SMG:
			if sim.evolved.has(id) and e.life <= 0 and sim.rng.randf() < 0.25:
				sim.income(1, false)
			var max_p: int = (2 if sim.evolved.has(id) else 1) + int(sim.extra_pierce())
			if b.hit.size() >= max_p: return true
			continue
		if id == Item.DRONE_SWARM:
			var evo: bool = sim.evolved.has(id)
			burst(sim, b.pos, 96.0 if evo else 68.0, id, 0.70, "6effd8", 22.0)
			if evo:
				for foe in sim.weapon_targets():
					if foe.pos.distance_to(b.pos) <= 105.0 and sim.can_convert(foe) and sim.convert_rng.randf() < 0.30 + sim.convert_bonus():
						sim._convert_enemy(foe)
			return true
		if id == Item.LAW_CANNON:
			var evo: bool = sim.evolved.has(id)
			var br := 148.0 if evo else 112.0
			burst(sim, b.pos, br, id, 0.70 * (1.35 if evo else 1.0), "ff5260", 48.0)
			for s in sim.shots:
				if s.id == sim.ENEMY_PEA_ID and s.pos.distance_to(b.pos) <= br * sim.area_scale():
					s.age = 999.0
			if evo:
				sim.hype.add_heat(6.0, sim)
				if e != sim.boss: sim.apply_stun(e, 1.1)
			return true
		if id == Item.BASKET_SNIPER:
			var evo: bool = sim.evolved.has(id)
			var dist_bonus := minf(0.80, sim.player.distance_to(e.pos) / 400.0 * 0.45)
			if dist_bonus > 0.05:
				sim._damage(e, id, 12.0, dist_bonus, true, b.pos, evo)
			if evo:
				burst(sim, e.pos, 78.0, id, 0.70, "ffcf37", 24.0)
				continue
			if b.hit.size() >= 2 + sim.extra_pierce(): return true
			continue
		if id == Item.FAN_GLIDER:
			var evo: bool = sim.evolved.has(id)
			sim.hype.add_heat(2.0 if evo else 1.0, sim)
			if b.hit.size() >= 2 + sim.extra_pierce(): return true
			b.bounce_target = sim.weapon_target(b.pos, 320.0, false, b.hit)
			continue
		if id == Item.CORN_MORTAR:
			var evo: bool = sim.evolved.has(id)
			burst(sim, b.pos, 136.0 if evo else 104.0, id, 0.70 * (1.25 if evo else 1.0), "ffcf37", 36.0)
			if evo or sim.rng.randf() < 0.30:
				sim.income(2 if evo else 1, false)
			return true
		if id == Item.FROST_DISC:
			var evo: bool = sim.evolved.has(id)
			e.slow = maxf(e.slow, 2.0)
			if e != sim.boss: sim.apply_stun(e, 0.85 if evo else 0.45)
			if evo: burst(sim, e.pos, 76.0, id, 0.55, "77ecff", 10.0)
			var max_b: int = (6 if evo else 3) + int(sim.extra_pierce())
			if b.hit.size() >= max_b: return true
			var nxt = sim.weapon_target(b.pos, 320.0, false, b.hit)
			if nxt:
				b.velocity = b.pos.direction_to(nxt.pos) * Catalog.PROJECTILE_SPEED[id]
				return false
			return true
		if id == Item.BARRAGE_KEYBOARD:
			var evo: bool = sim.evolved.has(id)
			if evo and e.life <= 0:
				sim.cds[id] = maxf(0.0, sim.cds[id] - 0.12)
			var max_p: int = (2 if evo else 1) + int(sim.extra_pierce())
			if b.hit.size() >= max_p: return true
			continue
		if id == Item.GOLD_ABACUS:
			var evo: bool = sim.evolved.has(id)
			if evo:
				sim.bead_hits += 1
				if sim.bead_hits % 4 == 0: sim.income(1, false)
			var max_p: int = (3 if evo else 2) + int(sim.extra_pierce())
			if b.hit.size() >= max_p: return true
			continue
		if id == Item.VIRAL_ROCKET:
			var h_mult: float = 1.0 + 0.50 * (sim.hype.heat / 100.0)
			burst(sim, b.pos, 96.0 * h_mult, id, 0.70 * h_mult, "ff6137", 36.0)
			e.burn = maxf(e.burn, sim.burn_duration_base())
			e.burn_source = id
			return true
		if id == Item.TRUTH_SCROLL:
			if sim.evolved.has(id) and e != sim.boss:
				sim.apply_stun(e, 0.90)
			continue
		if id == Item.BOOMERANG: continue
		if id == Item.MIRROR_SHARD and sim.evolved.has(id):
			var max_m: int = (1 if b.split else 3) + int(sim.extra_pierce())
			if b.hit.size() >= max_m: return true
			continue
		if id in [Item.DRONE, Item.FAN_TURRET, Item.REPORT, Item.MIRROR_SHARD] or (id in [Item.GUITAR, Item.ABACUS] and not sim.evolved.has(id)):
			if b.hit.size() > sim.extra_pierce(): return true
			continue
	return false

static func _step_standard_projectile(sim, i: int, b) -> void:
	var radius: float = sim.projectile_radius(b.id)
	for e in sim.enemies:
		if e.undercover_revealed or e.converted or (sim.guard and sim.guard.is_airborne(e)): continue
		if e.pos.distance_squared_to(b.pos) > pow(radius + e.radius(), 2) or e in b.hit: continue
		if sim.guard and e == sim.boss and sim.guard.reflect_projectile(sim, b):
			sim.shots.remove_at(i)
			return
		if b.id == Item.BASKETBALL: b.squash = 0.1
		if b.golden:
			if b.hit.is_empty():
				b.bounce_left = Catalog.EVOLUTION.duration * sim.ikun_duration_scale()
			var bonus := minf(b.hit.size() * Catalog.EVOLUTION.bonus_per_jump, Catalog.EVOLUTION.bonus_cap)
			b.hit.append(e)
			sim._damage(e, b.id, 0.0, 1.0 + bonus, true, e.pos - b.velocity)
			b.bounce_target = sim.weapon_target(b.pos, sim.bounce_reach(), false, b.hit)
			if not b.bounce_target:
				sim.shots.remove_at(i)
			break
		b.hit.append(e)
		sim._damage(e, b.id, 0, 1.0, true, e.pos - b.velocity)
		if b.id == Item.SHUTTLECOCK and sim.evolved.has(b.id): chain(sim, e)
		if b.hit.size() > maxi(2 if b.homing else int(b.event_ball),sim.gear[b.id]) + (sim.bounce_bonus() if b.id == Item.BASKETBALL else 0) + sim.extra_pierce():
			sim.shots.remove_at(i)
		elif b.id == Item.BASKETBALL:
			var next = sim.weapon_target(b.pos, sim.bounce_reach(), false, b.hit)
			if next:
				b.velocity = b.pos.direction_to(next.pos) * Catalog.PROJECTILE_SPEED[b.id]
			else:
				sim.shots.remove_at(i)
		break

static func burst(sim, p: Vector2, r: float, id: int, strength: float, color: String, force := 0.0) -> void:
	var exp_mult: float = sim.explosive_area_scale() if (id >= 0 and Catalog.has_tag(id, Catalog.Tag.EXPLOSIVE)) else 1.0
	r *= sim.area_scale() * exp_mult
	sim._fx("ring", p, p, r, color)
	var hit_any := false
	for e in sim.weapon_targets():
		if not e.converted and e.pos.distance_to(p) <= r + e.radius():
			if e.obstacle_radius==0: hit_any = true
			sim._damage(e, id, force, strength, true, p)
	if hit_any and id >= 0 and Catalog.has_tag(id, Catalog.Tag.EXPLOSIVE) and sim.gear[Item.POPCORN_BUCKET] > 0 and sim.rng.randf() < minf(0.45, 0.15 * sim.gear[Item.POPCORN_BUCKET]):
		sim.income(1, false)

static func chain(sim, first) -> void:
	var at: Vector2 = first.pos
	var visited := [first]
	for i in 3:
		var next = sim.weapon_target(at, 176 * sim.scale_factor(), false, visited)
		if not next: break
		sim._fx("bolt", at, next.pos, 0, "65edff", 0.22)
		visited.append(next)
		sim._damage(next, Item.SHUTTLECOCK, 0.0, 0.65, true, at)
		at = next.pos

static func patch(sim, p: Vector2, id: int, r: float, dur := 2.2) -> void:
	while sim.patches.size() >= 16:
		sim.patches.pop_front()
	sim.patches.append({"p":p, "r":r, "id":id, "life":dur, "tick":0.0, "scale":sim.attack_scale})

static func toss(sim, p: Vector2, to: Vector2, small := false) -> void:
	sim.buckets.append({"p":p, "end":to, "age":0.0, "small":small, "scale":sim.attack_scale})

static func _fire_drum_beat(sim, beat: int, base_r: float) -> void:
	var r: float = base_r * [0.75, 1.0, 1.25][clampi(beat, 0, 2)]
	var evo: bool = sim.evolved.has(Item.DRUM)
	var strength := 1.5 if beat == 2 else 1.0
	var force := 55.0 if evo else 24.0
	sim._fx("ring", sim.player, sim.player, r, "ff7533" if evo else "ff8cf0", 0.28)
	for e in sim.weapon_targets():
		if e.converted or e.undercover_revealed or e.pos.distance_to(sim.player) > r + e.radius(): continue
		if beat == 2 and e != sim.boss:
			e.frozen = maxf(e.frozen, 0.45)
		if evo:
			e.burn = maxf(e.burn, 2.0 * (1.0 + 0.5 * sim.gear[Item.BURN_OIL]))
			e.burn_source = Item.DRUM
		sim._damage(e, Item.DRUM, force, strength)

static func drone_count(sim) -> int:
	return (3 if sim.evolved.has(Item.DRONE) else 1) + int(sim.summon_cap_bonus())

static func drone_position(sim, index: int) -> Vector2:
	return sim.player + Vector2.from_angle(sim.elapsed * 2.9 + index * TAU / drone_count(sim)) * 61

static func step_passives(sim, dt: float, ended_dash: bool) -> void:
	for i in range(sim.effects.size() - 1, -1, -1):
		sim.effects[i].life -= dt
		if sim.effects[i].life <= 0: sim.effects.remove_at(i)
	sim.heal_cd = maxf(0, sim.heal_cd - dt)
	if ended_dash and sim.has_spring():
		burst(sim, sim.player, 136, Item.BASKETBALL, 1.0, "8dffdc", 75)
	if sim.gear[Item.BOMB]:
		sim.bomb_cd -= dt
		if sim.bomb_cd <= 1.2 and not sim.bomb_armed:
			sim.bomb_pos = sim.player
			sim.bomb_armed = true
		if sim.bomb_cd <= 0:
			sim.bomb_cd = 8
			sim.bomb_armed = false
			burst(sim, sim.bomb_pos, 175, Item.BASKETBALL, 4.0 + 1.4 * sim.gear[Item.CHILI], "ff754b", 60)
			if sim.player.distance_to(sim.bomb_pos) < 175 * sim.area_scale(): sim._hurt(22)
	if sim.evolved.has(Item.HOOP):
		sim.fire_cd -= dt
		if sim.fire_cd <= 0:
			sim.fire_cd = 0.44
			patch(sim, sim.player + Vector2.from_angle(sim.elapsed * 4) * sim.reach(Item.HOOP), Item.HOOP, 48 * sim.area_scale())
	for i in range(sim.buckets.size() - 1, -1, -1):
		var bucket: Dictionary = sim.buckets[i]
		bucket.age += dt
		if bucket.age < Catalog.BUCKET_FLIGHT: continue
		sim.buckets.remove_at(i)
		sim.attack_scale = bucket.get("scale", 1.0)
		burst(sim, bucket.end, 60 if bucket.small else 108, Item.BUCKET, 0.5 if bucket.small else 1.0, "ff9933", 18)
		if sim.evolved.has(Item.BUCKET) and not bucket.small:
			for j in 4: toss(sim, bucket.end, bucket.end + Vector2.from_angle(j * PI / 2) * 90, true)
	for i in range(sim.patches.size() - 1, -1, -1):
		var p: Dictionary = sim.patches[i]
		p.life -= dt
		p.tick -= dt
		if p.tick <= 0:
			sim.attack_scale = p.get("scale", 1.0)
			p.tick = 0.50 if p.id in [Item.SYNTH_DECK, Item.FROST_BEAM] else 0.38
			if p.id == Item.SYNTH_DECK:
				sim._fx("ring", p.p, p.p, p.r, "9264e9", 0.24)
			elif p.id == Item.FROST_BEAM:
				sim._fx("ring", p.p, p.p, p.r, "77ecff", 0.24)
			elif p.id == Item.MINI_STAGE:
				sim._fx("ring", p.p, p.p, p.r, "5ae5a5", 0.24)
				if sim.evolved.has(Item.MINI_STAGE) and sim.player.distance_to(p.p) <= p.r + 36.0:
					sim.hp = mini(sim.max_hp(), sim.hp + 2)
			for e in sim.weapon_targets():
				if not e.converted and e.pos.distance_to(p.p) <= p.r + e.radius():
					if p.id == Item.FROST_BEAM:
						e.slow = maxf(e.slow, 1.5)
						if sim.evolved.has(Item.FROST_BEAM) and e != sim.boss:
							sim.apply_stun(e, 0.55)
							var tdmg := clampi(roundi(e.life * 0.05), 1, 80)
							sim._apply_damage(e, -1, tdmg, false, 0.0, false)
					var p_mult := 1.0
					if p.id == Item.HOOP: p_mult = 0.55
					elif p.id in [Item.METEOR_BALL, Item.FIRE_HOOP]: p_mult = 0.35
					elif p.id == Item.MINI_STAGE: p_mult = 0.60
					sim._damage(e, p.id, 0, p_mult)
		if p.life <= 0:
			if p.id == Item.SYNTH_DECK and sim.evolved.has(Item.SYNTH_DECK):
				sim.hype.add_heat(6.0, sim)
				for e in sim.weapon_targets():
					if not e.converted and e != sim.boss and e.pos.distance_to(p.p) <= p.r + e.radius():
						sim.apply_stun(e, 0.9)
			sim.patches.remove_at(i)
	for i in range(sim.drum_pulses.size() - 1, -1, -1):
		var dp: Dictionary = sim.drum_pulses[i]
		dp.delay -= dt
		if dp.delay <= 0.0:
			sim.attack_scale = dp.get("scale", 1.0)
			_fire_drum_beat(sim, int(dp.beat), float(dp.r))
			sim.drum_pulses.remove_at(i)
	var turret_div: float = sim.haste() * sim.summon_attack_scale() if not sim.turrets.is_empty() else 1.0
	for i in range(sim.turrets.size() - 1, -1, -1):
		var tr: Dictionary = sim.turrets[i]
		tr.life -= dt
		tr.cd -= dt
		if tr.cd <= 0.0 and (tr.get("gift", false) or sim.gear[Item.FAN_TURRET] > 0):
			var aim = sim.weapon_target(tr.pos, sim.reach(Item.FAN_TURRET))
			if aim:
				sim.attack_scale = tr.get("scale", 1.0)
				if sim.evolved.has(Item.FAN_TURRET):
					var bdir: Vector2 = tr.pos.direction_to(aim.pos)
					var bend: Vector2 = tr.pos + bdir * sim.reach(Item.FAN_TURRET)
					sim._fx("bolt", tr.pos, bend, 0.0, "6effd8", 0.22)
					sim._fx("ring", tr.pos, tr.pos, 72.0, "ffcf37", 0.22)
					for foe in sim.weapon_targets():
						if foe.converted or foe.undercover_revealed or foe.life <= 0: continue
						if Geometry2D.get_closest_point_to_segment(foe.pos, tr.pos, bend).distance_to(foe.pos) <= 24.0 + foe.radius():
							sim._damage(foe, Item.FAN_TURRET, 12.0, 1.2)
				else:
					fire(sim, Item.FAN_TURRET, tr.pos, tr.pos.direction_to(aim.pos))
					sim.shots.back().bounce_target = aim
				tr.cd = 0.92 / maxf(0.5, turret_div)
		if tr.life <= 0.0:
			sim.turrets.remove_at(i)
	sim.attack_scale = 1.0
	for e in sim.enemies.duplicate():
		if e.life <= 0 or e.obstacle_radius > 0 or e.converted or e.undercover or not sim.enemies.has(e): continue
		if e.burn > 0:
			e.burn -= dt
			e.burn_tick -= dt
			if e.burn_tick <= 0:
				e.burn_tick = 0.45
				if e.burn_source == -1:
					var raw_b: float = 7.0 * sim.power() * sim.burn_mult() * (1.20 if e.fragile > 0.0 else 1.0)
					var bdmg: int = sim.mitigate(raw_b, float(e.defense))
					sim._apply_damage(e, -1, bdmg, false, 0.0, false)
					continue
				sim._damage(e, e.burn_source, 0.0, (0.28 + 0.1 * sim.gear[Item.CHILI]) * sim.burn_mult(), false)
