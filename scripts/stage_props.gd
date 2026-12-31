extends RefCounted

const RADII := {&"crate":28, &"truck":54, &"barrier":40, &"speaker":32, &"drum":29, &"cone":22, &"plant":31}
const Venues = preload("res://scripts/venues.gd")
const SOLID := [&"crate", &"truck", &"barrier", &"speaker", &"drum", &"cone", &"plant"] + Venues.ANCHOR + Venues.CACHE
const BREAKABLE := SOLID
const THEMES := [
	[&"cone", &"drum", &"crate"], [&"truck", &"plant", &"crate"],
	[&"speaker", &"drum", &"barrier"], [&"plant", &"barrier", &"cone"],
	[&"speaker", &"barrier", &"drum"]
]
const REVEAL_DISTANCE := 250.0

class Prop extends RefCounted:
	var kind: StringName
	var pos: Vector2
	var origin: Vector2
	var radius: float
	var used := false
	var target # MatchSim.Chick, kept separate from the moving enemy population.
	var hit_flash := 0.0
	var dash_hit := false
	var active := false
	var warning := false
	var cooldown := 0.0
	var phase: float

var items: Array[Prop] = []
var stage := -1
var clock := 0.0
var undercover_assigned := false
var undercover_spawn := 0
var spawn_count := 0
var escape_direction := Vector2.RIGHT
var speed_boost_left := 0.0

static func durability(kind:StringName, wave:int) -> int:
	var base := 200
	if kind in Venues.CACHE or kind in [&"cone",&"crate",&"drum"]: base = 120
	elif kind in Venues.ANCHOR: base = 300
	elif kind==&"truck": base = 400
	return roundi(base * (1.0 + 0.12*wave))

func setup(game) -> void:
	clear()
	stage = game.stage
	var act := clampi(stage / 5, 0, THEMES.size()-1)
	var layout_rng := RandomNumberGenerator.new()
	layout_rng.seed = hash([game.rng.seed, stage, &"stage_props"])
	undercover_spawn = layout_rng.randi_range(6,15) if layout_rng.randf() < 0.32 else 0
	var id: int = game.hero_id
	layout_rng.seed = hash([game.rng.seed, stage, id, &"venue"])
	var flip := Vector2(1 if layout_rng.randf()<0.5 else -1,1 if layout_rng.randf()<0.5 else -1)
	var pool: Array = THEMES[act].duplicate()
	pool.erase(&"truck")
	pool.append_array([&"crate",&"barrier",&"drum",&"speaker",&"cone",&"plant"])
	# First act keeps fewer random props so themed landmarks do not crowd early movement.
	var early := stage < 5
	var count := layout_rng.randi_range(10 if early else 13, 13 if early else 17)
	for i in count:
		var kind: StringName
		if i == 4: kind = &"truck"
		elif i in [0,2,5,7,9]: kind = Venues.ANCHOR[id]
		elif i in [1,3,6,8]: kind = Venues.CACHE[id]
		else: kind = pool[layout_rng.randi_range(0,pool.size()-1)]
		var rad := float(RADII.get(kind,39 if kind==Venues.ANCHOR[id] else 29))
		var track := 153.0 if kind == &"truck" else 0.0
		var margin := Vector2(rad+track+40,rad+40)
		for trial in 90:
			var p: Vector2
			if trial<28 and i<10:
				p = game.WORLD_CENTER + Venues.placement(id,i,layout_rng,flip)
				if p != p.clamp(game.PLAY_MIN+margin,game.PLAY_MAX-margin): continue
			else:
				p = Vector2(layout_rng.randf_range(game.PLAY_MIN.x+margin.x,game.PLAY_MAX.x-margin.x),
					layout_rng.randf_range(game.PLAY_MIN.y+margin.y,game.PLAY_MAX.y-margin.y))
			if i>=4 and absf(p.x-game.WORLD_CENTER.x)<550 and absf(p.y-game.WORLD_CENTER.y)<280: continue
			var delta: Vector2 = (p-game.WORLD_CENTER).abs()
			if Vector2(maxf(delta.x-track,0.0),delta.y).length() < 183+rad: continue
			if not free_at(p,rad+103,track): continue
			var prop := Prop.new()
			prop.kind = kind
			prop.pos = p
			prop.origin = p
			prop.radius = rad
			prop.phase = layout_rng.randf_range(0.0,TAU)
			prop.target = game.Chick.new()
			prop.target.obstacle_radius = rad
			prop.target.pos = p
			prop.target.max_life = durability(kind,stage)
			prop.target.life = prop.target.max_life
			items.append(prop)
			break

func free_at(p: Vector2, clearance: float, track := 0.0) -> bool:
	for prop in items:
		if prop.used: continue
		var delta := (p-prop.origin).abs()
		delta.x = maxf(0.0,delta.x-track-(153.0 if prop.kind == &"truck" else 0.0))
		if delta.length() < clearance+prop.radius: return false
	return true

func clear() -> void:
	items.clear()
	stage = -1
	clock = 0.0
	undercover_assigned = false
	undercover_spawn = 0
	spawn_count = 0
	escape_direction = Vector2.RIGHT
	speed_boost_left = 0.0

func step(game, dt: float) -> void:
	if game.stage != stage: setup(game)
	clock += dt
	speed_boost_left = maxf(0.0, speed_boost_left - dt)
	for prop in items:
		prop.cooldown = maxf(0.0, prop.cooldown - dt)
		if prop.used: continue
		if prop.kind == &"truck":
			prop.pos = prop.origin + Vector2(sin(clock * 0.37 + prop.phase) * 153.0, 0.0)
		prop.target.pos = prop.pos
		prop.hit_flash = maxf(0.0,prop.hit_flash-dt)
		if game.dash_left<=0: prop.dash_hit = false
		var e = prop.target
		e.ring = maxf(0.0,e.ring-dt)
		e.fragile = maxf(0.0,e.fragile-dt)
		e.slow = maxf(0.0,e.slow-dt)
		e.frozen = maxf(0.0,e.frozen-dt)

func adjust_move(game, from: Vector2, to: Vector2, _dt: float) -> Vector2:
	if game.stage != stage: setup(game)
	var candidate := to
	for prop in items:
		if prop.used or prop.kind not in SOLID: continue
		var radius: float = prop.radius + game.hero_radius()
		if not _crosses(from, candidate, prop.pos, radius): continue
		if game.dash_left > 0.0 and not prop.dash_hit:
			prop.dash_hit = true
			hit(game,prop.target,roundi(45.0*game.power()))
			if prop.used: continue
		# A moving truck may overlap the hero. Allow outward movement to leave it.
		if from.distance_squared_to(prop.pos) < radius*radius and candidate.distance_squared_to(prop.pos) >= from.distance_squared_to(prop.pos):
			continue
		var slide_x := Vector2(candidate.x, from.y)
		var slide_y := Vector2(from.x, candidate.y)
		if not _crosses(from,slide_x,prop.pos,radius):
			candidate = slide_x
		elif not _crosses(from,slide_y,prop.pos,radius):
			candidate = slide_y
		else:
			candidate = from
	return candidate

func basketball_multiplier(_at: Vector2) -> float:
	return 1.0

func amp_multiplier(_at: Vector2) -> float:
	return 1.0

func speed_boost_factor() -> float:
	return 1.0

func hit(game, target, damage:int) -> void:
	if damage<=0 or target.life<=0: return
	for prop in items:
		if prop.target!=target or prop.used: continue
		target.hits += 1
		target.life = maxi(0,target.life-damage)
		prop.hit_flash = 0.12
		if target.life==0: _break_prop(game,prop)
		return

func projectile_blocked(game, shot, from: Vector2, to: Vector2) -> bool:
	var hostile: bool = shot.id==game.ENEMY_PEA_ID
	var radius: float = 0.0 if hostile else game.projectile_radius(shot.id)
	var first: Prop
	var best := INF
	for prop in items:
		if prop.used or prop.target in shot.hit: continue
		var d := from.distance_squared_to(prop.pos)
		var contact := prop.radius+radius
		# A wide projectile leaving cover should not hit the wall behind its owner.
		if not hostile and d>prop.radius*prop.radius and (to-from).dot(prop.pos-from)<0: continue
		if not _crosses(from,to,prop.pos,contact): continue
		if d<best:
			first = prop
			best = d
	if not first: return false
	if not hostile:
		if shot.id>=game.Item.BOWL:
			game.Weapons.hit_solid(game,shot,first.target)
		else:
			game._damage(first.target,shot.id)
	return true

func consider_spawn(enemy) -> void:
	spawn_count += 1
	if not undercover_assigned and undercover_spawn > 0 and spawn_count == undercover_spawn:
		undercover_assigned = true
		enemy.undercover = true

func advance_undercover(game, enemy, dt: float) -> bool:
	if not enemy.undercover_revealed:
		if enemy.pos.distance_to(game.player) > 64.0:
			enemy.pos = enemy.pos.move_toward(game.player, enemy.speed * 0.65 * dt)
		return false
	enemy.pos += escape_direction * 255.0 * dt
	return not Rect2(game.PLAY_MIN,game.PLAY_MAX-game.PLAY_MIN).grow(20.0).has_point(enemy.pos)

func hit_undercover(game, enemy) -> void:
	if enemy.undercover_revealed: return
	enemy.undercover_hits += 1
	if enemy.undercover_hits >= 2: _reveal(game,enemy)

func reveal_nearby(game) -> void:
	for enemy in game.enemies:
		if enemy.undercover and not enemy.undercover_revealed and enemy.pos.distance_to(game.player) <= REVEAL_DISTANCE:
			_reveal(game,enemy)

func _reveal(game, enemy) -> void:
	enemy.undercover_revealed = true
	var away: Vector2 = game.player.direction_to(enemy.pos)
	escape_direction = away if not away.is_zero_approx() else Vector2.RIGHT
	_scatter(game, enemy.pos, 12, 2)
	game.hype.push_topic("#其实我是I坤#",game)

func _break_prop(game, prop: Prop) -> void:
	if prop.used: return
	prop.used = true
	prop.target.life = 0
	game._fx("ring",prop.pos,prop.pos,prop.radius*1.65,"ffdc87",0.24)
	if prop.kind == Venues.CACHE[game.hero_id]: Venues.reward(game,game.hero_id,prop.pos)
	elif prop.kind == &"crate": _scatter(game,prop.pos,3,1)
	elif prop.kind == &"drum":
		game._fx("ring",prop.pos,prop.pos,168,"6ffaff",0.35)
		for enemy in game.enemies:
			if enemy != game.boss and enemy.pos.distance_to(prop.pos) < 168:
				enemy.frozen = maxf(enemy.frozen,1.0)

func _scatter(game, at: Vector2, count: int, amount: int) -> void:
	for index in count:
		var drop = game.Kernel.new()
		var direction := Vector2.from_angle(TAU*index/count)
		drop.pos = (at + direction*18.0).clamp(game.PLAY_MIN,game.PLAY_MAX)
		drop.velocity = direction*104.0
		drop.amount = amount
		game.drops.append(drop)

func _slow_enemies(game, prop: Prop) -> void:
	for enemy in game.enemies:
		if enemy != game.boss and not enemy.undercover and _contains(prop,enemy.pos):
			enemy.slow = maxf(enemy.slow,0.15)

func _contains(prop: Prop, point: Vector2) -> bool:
	return prop.pos.distance_squared_to(point) <= prop.radius*prop.radius

func _crosses(from: Vector2, to: Vector2, center: Vector2, radius: float) -> bool:
	var closest := from if from.is_equal_approx(to) else Geometry2D.get_closest_point_to_segment(center, from, to)
	return closest.distance_squared_to(center) <= radius*radius
