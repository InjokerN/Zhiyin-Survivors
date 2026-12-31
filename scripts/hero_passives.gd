extends RefCounted

const Heroes = preload("res://scripts/hero_catalog.gd")
const Id = Heroes.Id
const WALL_RADIUS := 112.0
const FLYER_RADIUS := 165.0
const WAVE_RADIUS := 225.0
const FOCUS_DISTANCE := 180.0
const PUSH_RADIUS := 165.0
# A later conversion system can subscribe without mutating the enemy list inside _hurt.
signal flyers_sent(at: Vector2, radius: float)
var wall_left := 0.0
var flyers_left := 0.0
var flyers_at := Vector2.ZERO
var timer := 0.0
var beats := 0
var marshal_hits := 0
var waves_pending := 0
var bumped := {}

func clear_stage() -> void:
	wall_left = 0
	flyers_left = 0
	bumped.clear()
	# Carry active combat time and unfinished attack counts through shops.

func step(sim, dt: float) -> bool:
	wall_left = maxf(0,wall_left-dt)
	flyers_left = maxf(0,flyers_left-dt)
	match sim.hero_id:
		Id.LEADER:
			timer += dt
			if timer >= 15.0-0.000001:
				timer = maxf(0,timer-15.0)
				wall_left = 4.0
		Id.GRINDER:
			timer += dt
			if timer >= 20.0-0.000001 and sim.dash_left<=0 and sim.hype.pose_left<=0 and sim.events.can_dash():
				timer = maxf(0,timer-20.0)
				return true
	return false

func blocks(sim, start: Vector2, end: Vector2) -> bool:
	if wall_left<=0: return false
	var near := Geometry2D.get_closest_point_to_segment(sim.player,start,end) if start!=end else end
	return near.distance_squared_to(sim.player)<=WALL_RADIUS*WALL_RADIUS

func on_hit(sim) -> void:
	if sim.hero_id!=Id.FAN: return
	flyers_left = 0.68
	flyers_at = sim.player
	flyers_sent.emit(flyers_at,FLYER_RADIUS)

func on_shield_block(sim) -> void:
	if sim.hero_id != Id.STAGEHAND: return
	var push: float = 100.0 * sim.events.force_factor() * sim.knockback_scale()
	for e in sim.enemies:
		if e == sim.boss or e.undercover or e.converted or e.life <= 0: continue
		if e.pos.distance_to(sim.player) > PUSH_RADIUS + e.radius(): continue
		var dir: Vector2 = sim.player.direction_to(e.pos)
		if dir.is_zero_approx(): dir = sim.heading
		e.pos = (e.pos + dir * push).clamp(sim.PLAY_MIN, sim.PLAY_MAX)
	sim._fx("ring", sim.player, sim.player, PUSH_RADIUS, "ffcf37", 0.30)

func on_dash(sim) -> void:
	if sim.hero_id == Id.ROSE:
		for id in sim.WEAPON_IDS:
			if sim.gear[id] and Heroes.Gear.has_tag(id,Heroes.Gear.Tag.MELEE):
				sim.cds[id] = 0.0
		for e in sim.enemies:
			if e.life>0 and not e.converted and not e.undercover and sim.player.distance_to(e.pos)<=225:
				e.fragile = maxf(e.fragile,2.0)
		sim._fx("ring",sim.player,sim.player,225,"ff759c",0.32)
		return
	if sim.hero_id != Id.PILOT: return
	for id in sim.WEAPON_IDS:
		if sim.gear[id] > 0 and sim.cds[id] > 0.0 and Heroes.Gear.has_tag(id, Heroes.Gear.Tag.SUMMON):
			sim.cds[id] *= 0.5
	for tower in sim.turrets:
		if tower.cd > 0.0: tower.cd *= 0.5

func shoulder(sim, start: Vector2) -> void:
	if sim.hero_id!=Id.FIGHTER: return
	for e in sim.enemies:
		if e==sim.boss or e.undercover or e.converted or e.life<=0 or bumped.has(e): continue
		var p: Vector2 = Geometry2D.get_closest_point_to_segment(e.pos,start,sim.player) if start!=sim.player else start
		if e.pos.distance_to(p)>sim.hero_radius()+e.radius()+12: continue
		bumped[e] = true
		var dir: Vector2 = p.direction_to(e.pos)
		if dir.is_zero_approx(): dir = sim.heading
		var force: float = 105.0*sim.events.force_factor()*sim.knockback_scale()
		var dest: Vector2 = e.pos+dir*force
		e.pos = dest.clamp(sim.PLAY_MIN,sim.PLAY_MAX)
		var hold: float = sim.events.wall_stun() if dest!=e.pos and sim.events.active==&"shoulder" else 0.25
		e.stun = maxf(e.stun, hold)
		e.frozen = maxf(e.frozen, hold)
		sim._fx("ring",p,p,52,"ffab36")

func attack(sim) -> void:
	sim.events.on_attack(sim)
	if sim.hero_id == Id.MARSHAL:
		marshal_hits += 1
		if marshal_hits >= 14:
			marshal_hits -= 14
			sim.shield_charges = mini(sim.max_shield_charges(), sim.shield_charges + 1)
	if sim.hero_id!=Id.ROCKER: return
	beats += 1
	if beats>=8:
		beats -= 8
		waves_pending += 1

func flush_waves(sim) -> void:
	# Orbit contacts iterate the live list. Apply area damage only after that loop.
	while waves_pending>0:
		waves_pending -= 1
		sim._burst(sim.player,WAVE_RADIUS,sim.Item.GUITAR,1.0,"fb62ca",48)
		sim._fx("ring",sim.player,sim.player,WAVE_RADIUS*0.72,"61fff1",0.32)
