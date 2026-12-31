extends RefCounted

const C = preload("res://scripts/gear_catalog.gd")
const I = C.Item

static func eligible(g, e) -> bool:
	return e.life > 0 and not e.undercover_revealed and not e.converted and not (g.guard and g.guard.is_airborne(e))

static func cast(g, id: int) -> bool:
	var p: Vector2 = g.player
	var r: float = g.reach(id)
	var evo: bool = g.evolved.has(id)
	var target = g.weapon_target(p, r, id in [I.PATROL_BEACON, I.DRONE_CAMERA])
	if not target: return false
	var at: Vector2 = target.pos
	var dir := p.direction_to(at)
	if dir.is_zero_approx(): dir = Vector2.RIGHT
	match id:
		I.HOTPOT_LADLE:
			var arc_r := r * (1.25 if evo else 1.0)
			g._fx("ring" if evo else "arc", p, at, arc_r, "ff6a2b" if evo else "ff8c3a", 0.28)
			g._fx("ring", at, at, 95.0 if evo else 60.0, "ff4e1f", 0.36)
			for e in g.weapon_targets():
				if not eligible(g, e): continue
				var d := p.distance_to(e.pos)
				if d > arc_r + e.radius(): continue
				if not evo and d > 24.0 and dir.dot(p.direction_to(e.pos)) < 0.25: continue
				e.burn = maxf(e.burn, g.burn_duration_base() * (1.4 if evo else 1.0))
				e.burn_source = id
				g._damage(e, id, 8.0, 1.25 if evo else 1.0, true, p)
		I.DJ_TURNTABLE:
			var count := 2 if evo else 1
			for k in count:
				var a := dir.rotated((-0.28 if k == 0 else 0.28) if evo else 0.0)
				var end := p + a * r
				g._fx("line", p, end, 0, "ff66d9" if evo else "70ecff", 0.24)
				for e in g.weapon_targets():
					if not eligible(g, e): continue
					if Geometry2D.get_closest_point_to_segment(e.pos, p, end).distance_to(e.pos) <= (38.0 if evo else 28.0) + e.radius():
						if evo: e.fragile = maxf(e.fragile, 2.0)
						e.frozen = maxf(e.frozen, 0.45)
						g._damage(e, id, 6.0, 1.15 if evo else 1.0, true, p)
		I.PATROL_BEACON:
			var hops := 3 if evo else 2
			var visited := []
			var src := p
			var cur = target
			for k in hops:
				if not cur: break
				visited.append(cur)
				g._fx("bolt", src, cur.pos, 0, "66ffd8" if evo else "80eeff", 0.26)
				if evo and cur != g.boss: cur.stun = maxf(cur.stun, 0.35)
				g._damage(cur, id, 0.0, 1.0 if k == 0 else 0.78, true, src)
				src = cur.pos
				cur = g.weapon_target(src, 190.0 * g.scale_factor(), false, visited)
		I.BAMBOO_CLAPPER:
			var hits := 4 if evo else 2
			for k in hits:
				if not eligible(g, target): break
				g._fx("line", p, target.pos, 0, "ffdf7a", 0.16)
				g._damage(target, id, 10.0, 1.0, true, p, evo and k == hits - 1)
		I.DUMBBELL_TOSS:
			var br: float = (120.0 if evo else 88.0) * g.area_scale() * g.explosive_area_scale()
			g._fx("ring", at, at, br, "ff9e42", 0.30)
			for e in g.weapon_targets():
				if not eligible(g, e): continue
				if at.distance_to(e.pos) <= br + e.radius():
					if evo and e != g.boss: e.stun = maxf(e.stun, 0.45)
					g._damage(e, id, 22.0, 1.2 if evo else 1.0, true, at)
		I.STAMP_ROLLER:
			for s in ([-1, 1] if evo else [1]):
				var d2 := dir * float(s)
				var end := p + d2 * r
				g._fx("line", p, end, 0, "ff5260", 0.24)
				for e in g.weapon_targets():
					if not eligible(g, e): continue
					if Geometry2D.get_closest_point_to_segment(e.pos, p, end).distance_to(e.pos) <= 34.0 + e.radius():
						e.fragile = maxf(e.fragile, 4.0 if evo else 2.0)
						g._damage(e, id, 10.0, 1.15 if evo else 1.0, true, p)
		I.COIN_FOUNTAIN:
			var beams := 5 if evo else 3
			var mult: float = 1.0 + minf(0.50, floorf(float(g.money) / 25.0) * 0.10)
			for k in beams:
				var spread := (k - (beams - 1) * 0.5) * 0.18
				var end := p + dir.rotated(spread) * r
				g._fx("line", p, end, 0, "ffcf37", 0.20)
				for e in g.weapon_targets():
					if not eligible(g, e): continue
					if Geometry2D.get_closest_point_to_segment(e.pos, p, end).distance_to(e.pos) <= 22.0 + e.radius():
						g._damage(e, id, 0.0, mult, true, p)
						if evo and e.obstacle_radius == 0 and e.life <= 0 and g.rng.randf() < 0.25:
							g.income(1, false)
		I.CHEER_POM:
			var pr := r * (1.25 if evo else 1.0)
			for j in range(g.shots.size() - 1, -1, -1):
				if g.shots[j].id == g.ENEMY_PEA_ID and p.distance_to(g.shots[j].pos) <= pr:
					g.shots.remove_at(j)
			g._fx("ring" if evo else "arc", p, at, pr, "ff83bc", 0.26)
			for e in g.weapon_targets():
				if not eligible(g, e): continue
				if p.distance_to(e.pos) <= pr + e.radius():
					g._damage(e, id, 8.0, 1.2 if evo else 1.0, true, p)
		I.FROST_FAN:
			var fr := r * (1.25 if evo else 1.0)
			g._fx("arc", p, at, fr, "7feaff", 0.26)
			for e in g.weapon_targets():
				if not eligible(g, e): continue
				var d := p.distance_to(e.pos)
				if d > fr + e.radius(): continue
				if not evo and d > 24.0 and dir.dot(p.direction_to(e.pos)) < 0.2: continue
				if evo or d <= fr * 0.55:
					e.frozen = maxf(e.frozen, 0.9 if evo else 0.6)
				g._damage(e, id, 6.0, 1.2 if evo else 1.0, true, p)
		I.FLAME_YO_YO:
			for k in (2 if evo else 1):
				var end := p + dir.rotated((-0.22 if k == 0 else 0.22) if evo else 0.0) * r
				g._fx("line", p, end, 0, "ff7a2b", 0.22)
				if evo: g._fx("ring", end, end, 68.0, "ff4e1f", 0.26)
				for e in g.weapon_targets():
					if not eligible(g, e): continue
					if Geometry2D.get_closest_point_to_segment(e.pos, p, end).distance_to(e.pos) <= 28.0 + e.radius():
						e.burn = maxf(e.burn, g.burn_duration_base())
						e.burn_source = id
						g._damage(e, id, 8.0, 1.2 if evo else 1.0, true, p)
		I.BASS_CANNON:
			var br: float = (135.0 if evo else 98.0) * g.area_scale() * g.explosive_area_scale()
			g._fx("ring", at, at, br, "a578ff", 0.30)
			if evo: g._fx("ring", at, at, br * 1.45, "ff66d9", 0.38)
			for e in g.weapon_targets():
				if not eligible(g, e): continue
				var dist := at.distance_to(e.pos)
				if dist <= br + e.radius():
					g._damage(e, id, 28.0, 1.0, true, at)
				elif evo and dist <= br * 1.45 + e.radius():
					g._damage(e, id, 18.0, 0.72, true, at)
		I.DRONE_CAMERA:
			var shots := 4 if evo else 2
			var seen := []
			for k in shots:
				var foe = g.weapon_target(p, r, true, seen)
				if not foe: break
				seen.append(foe)
				g._fx("bolt", p + Vector2(-24 if k % 2 == 0 else 24, -18), foe.pos, 0, "66ffd8", 0.18)
				g._damage(foe, id, 0.0, 1.0, true, p, evo and foe.life * 2 > foe.max_life)
		I.LASER_HARP:
			var strings := 7 if evo else 4
			for k in strings:
				var spread := (k - (strings - 1) * 0.5) * (0.14 if evo else 0.18)
				var end := p + dir.rotated(spread) * r
				g._fx("line", p, end, 0, "99f6ff" if evo else "ff83e5", 0.22)
				for e in g.weapon_targets():
					if not eligible(g, e): continue
					if Geometry2D.get_closest_point_to_segment(e.pos, p, end).distance_to(e.pos) <= 20.0 + e.radius():
						if evo: e.frozen = maxf(e.frozen, 0.35)
						g._damage(e, id, 0.0, 1.1 if evo else 1.0, true, p)
		I.SPICY_SKEWER:
			var cnt := 3 if evo else 1
			for k in cnt:
				var end := p + dir.rotated((k - (cnt - 1) * 0.5) * 0.18) * r
				g._fx("line", p, end, 0, "ff6a2b", 0.18)
				for e in g.weapon_targets():
					if not eligible(g, e): continue
					if Geometry2D.get_closest_point_to_segment(e.pos, p, end).distance_to(e.pos) <= 24.0 + e.radius():
						e.burn = maxf(e.burn, g.burn_duration_base() * (1.4 if evo else 1.0))
						e.burn_source = id
						g._damage(e, id, 0.0, 1.15 if evo else 1.0, true, p)
		I.SHIELD_BOOMERANG:
			var pr := r * (1.2 if evo else 1.0)
			for j in range(g.shots.size() - 1, -1, -1):
				if g.shots[j].id == g.ENEMY_PEA_ID and p.distance_to(g.shots[j].pos) <= pr * 0.7:
					g.shots.remove_at(j)
			for k in (2 if evo else 1):
				var end := p + dir.rotated((-0.25 if k == 0 else 0.25) if evo else 0.0) * pr
				g._fx("line", p, end, 0, "6effd8", 0.24)
				if evo: g._fx("ring", end, end, 76.0, "6effd8", 0.26)
				for e in g.weapon_targets():
					if not eligible(g, e): continue
					if Geometry2D.get_closest_point_to_segment(e.pos, p, end).distance_to(e.pos) <= 30.0 + e.radius():
						g._damage(e, id, 12.0, 1.2 if evo else 1.0, true, p)
		I.BUBBLE_TEA_GUN:
			var br: float = (115.0 if evo else 84.0) * g.area_scale() * g.explosive_area_scale()
			g._fx("ring", at, at, br, "a578ff" if evo else "c79266", 0.28)
			for e in g.weapon_targets():
				if not eligible(g, e): continue
				if at.distance_to(e.pos) <= br + e.radius():
					e.frozen = maxf(e.frozen, 0.85 if evo else 0.45)
					g._damage(e, id, 10.0, 1.15 if evo else 1.0, true, at)
		I.GONG_HAMMER:
			var gr := r * (1.25 if evo else 1.0)
			g._fx("ring", p, p, gr, "ffcf37", 0.30)
			for e in g.weapon_targets():
				if not eligible(g, e): continue
				if p.distance_to(e.pos) <= gr + e.radius():
					if e != g.boss: e.stun = maxf(e.stun, 0.45 if evo else 0.28)
					var em := 1.4 if (evo and (e == g.boss or e.affix != 0)) else 1.0
					g._damage(e, id, 28.0, em, true, p)
		I.NEON_SIGN:
			var spots := [at, at + dir.orthogonal() * 72.0] if evo else [at]
			var br: float = (112.0 if evo else 88.0) * g.area_scale() * g.explosive_area_scale()
			g.hype.add_heat(2.0, g)
			for sp in spots:
				g._fx("ring", sp, sp, br, "ff66d9", 0.30)
				for e in g.weapon_targets():
					if not eligible(g, e): continue
					if sp.distance_to(e.pos) <= br + e.radius():
						g._damage(e, id, 14.0, 1.0, true, sp, evo and g.hype.tier >= 1)
		I.PAPER_CRANE:
			var cnt := 5 if evo else 3
			var seen := []
			for k in cnt:
				var foe = g.weapon_target(p, r, false, seen)
				if not foe: break
				seen.append(foe)
				g._fx("bolt", p, foe.pos, 0, "ffdf7a", 0.22)
				g._damage(foe, id, 0.0, 1.15 if evo else 1.0, true, p)
				if foe.obstacle_radius == 0 and foe.life <= 0 and g.rng.randf() < (0.22 if evo else 0.12):
					g.hp = mini(g.max_hp(), g.hp + 3)
		I.GAVEL_DRONE:
			var cnt := 2 if evo else 1
			var seen := []
			for k in cnt:
				var foe = g.weapon_target(p, r, true, seen)
				if not foe: break
				seen.append(foe)
				g._fx("ring", foe.pos, foe.pos, 58.0, "ff943d", 0.24)
				if foe != g.boss: foe.stun = maxf(foe.stun, 0.45)
				if evo: foe.fragile = maxf(foe.fragile, 2.5)
				g._damage(foe, id, 10.0, 1.25 if evo else 1.0, true, p)
		I.SPARKLER_WAND:
			var cnt := 6 if evo else 3
			for k in cnt:
				var foe = g.weapon_target(p, r, false)
				if not foe: break
				g._fx("bolt", p, foe.pos, 0, "ffcf37", 0.16)
				foe.burn = maxf(foe.burn, g.burn_duration_base())
				foe.burn_source = id
				g._damage(foe, id, 0.0, 1.1 if evo else 1.0, true, p)
		I.TRAFFIC_CONE_LAUNCHER:
			var br: float = (112.0 if evo else 86.0) * g.area_scale() * g.explosive_area_scale()
			g._fx("ring", at, at, br, "ff8c3a", 0.28)
			if evo: g._fx("line", p, at, 0, "ffcf37", 0.24)
			for e in g.weapon_targets():
				if not eligible(g, e): continue
				if at.distance_to(e.pos) <= br + e.radius():
					e.frozen = maxf(e.frozen, 0.55)
					if evo and e != g.boss: e.stun = maxf(e.stun, 0.30)
					g._damage(e, id, 12.0, 1.15 if evo else 1.0, true, at)
		I.FEATHER_DUSTER:
			for j in range(g.shots.size() - 1, -1, -1):
				if g.shots[j].id == g.ENEMY_PEA_ID and p.distance_to(g.shots[j].pos) <= r * 0.75:
					g.shots.remove_at(j)
			g._fx("arc", p, at, r, "ffdf7a", 0.20)
			for e in g.weapon_targets():
				if not eligible(g, e): continue
				if p.distance_to(e.pos) <= r + e.radius():
					g._damage(e, id, 8.0, 1.0, true, p)
		I.HYPE_MEGAPHONE:
			var mult: float = 1.0 + 0.18 * float(g.hype.tier)
			g.hype.add_heat(2.5, g)
			g._fx("arc", p, at, r, "ff6699", 0.26)
			for e in g.weapon_targets():
				if not eligible(g, e): continue
				if p.distance_to(e.pos) <= r + e.radius() and (p.distance_to(e.pos) <= 24.0 or dir.dot(p.direction_to(e.pos)) >= 0.2):
					g._damage(e, id, 8.0, mult, true, p)
		_: return false
	return true
