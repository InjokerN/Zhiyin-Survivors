extends RefCounted

enum Supply { MAGNET, HEART, HEAT }
const NAMES := ["全场磁铁", "急救包", "热搜火花"]
const ACTS := ["三分投篮","铁山碎桩","吉他独奏","应援领喊","冲榜连击","真爱投递","定格快拍","铁盾守门","纸翼穿环","花茶圆舞","红油颠勺","天台打碟","全堂肃静"]
const RADIUS := 94.0
const HOLD := 2.0
const DURATION := 1.4
const DROP_CHANCE := 0.03

var stages: Array[int] = []
var available := false
var point := Vector2.ZERO
var hold := 0.0
var performing := false
var prior_invincible := 0.0
var time := 0.0
var timer := 0.0
var loot_rng := RandomNumberGenerator.new()
var supplies: Array[Dictionary] = []
var flights: Array[Vector2] = []
var flight_left := 0.0
var message := ""
var message_left := 0.0

func seed_run(seed_id: int, count: int) -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = hash([seed_id,&"cameos"])
	var pool := range(count)
	stages.clear()
	for i in rng.randi_range(2,3):
		stages.append(pool.pop_at(rng.randi_range(0,pool.size()-1)))

func clear() -> void:
	available = false
	performing = false
	hold = 0.0
	time = 0.0
	timer = 0.0
	supplies.clear()
	flights.clear()
	flight_left = 0.0
	message_left = 0.0

func setup(g) -> void:
	clear()
	loot_rng.seed = hash([g.rng.seed,g.stage,&"supply"])
	if g.stage not in stages: return
	var rng := RandomNumberGenerator.new()
	rng.seed = hash([g.rng.seed,g.stage,&"solo"])
	var offset := rng.randf_range(0,TAU)
	for i in 120:
		var p: Vector2 = g.WORLD_CENTER + Vector2.from_angle(offset+i*2.4)*Vector2(454,193)*rng.randf_range(0.75,1.09)
		if p.distance_to(g.WORLD_CENTER)<215 or not g.props.free_at(p,RADIUS+12): continue
		point = p
		available = true
		return
	# Keep the spawn outside the interaction circle even in a crowded layout.
	for i in 48:
		var p: Vector2 = g.WORLD_CENTER + Vector2.from_angle(offset+i*TAU/48)*(RADIUS+8)
		if g.props.free_at(p,RADIUS):
			point = p
			available = true
			return

func roll() -> int:
	if loot_rng.randf() >= DROP_CHANCE: return -1
	return [Supply.MAGNET,Supply.MAGNET,Supply.HEART,Supply.HEAT][loot_rng.randi_range(0,3)]

func _spawn(g, kind: int) -> void:
	for trial in 48:
		var p: Vector2 = (g.player + Vector2.from_angle(loot_rng.randf_range(0,TAU))*loot_rng.randf_range(120,260)).clamp(g.PLAY_MIN,g.PLAY_MAX)
		if p.distance_to(g.player)<95 or not g.props.free_at(p,37): continue
		if available and p.distance_to(point)<RADIUS+30: continue
		if supplies.any(func(s): return s.pos.distance_to(p)<86): continue
		supplies.append({"kind":kind,"pos":p,"left":15.0})
		break

func _take(g, kind: int) -> void:
	match kind:
		Supply.MAGNET:
			var before: int = g.money
			var old_hp: int = g.hp
			# Inventory is settled now. Only screen effects survive the pickup.
			for i in range(g.drops.size()-1,-1,-1):
				if g.graphics: flights.append(g.drops[i].pos)
				g.collect_drop(i,false)
			flight_left = 0.72
			message = "全场磁铁   玉米 +%d" % (g.money-before)
			if g.hp>old_hp: message += "   生命 +%d"%(g.hp-old_hp)
		Supply.HEART:
			var old: int = g.hp
			g.hp = mini(g.max_hp(),g.hp+20)
			message = "急救包   生命 +%d" % (g.hp-old) if old < g.max_hp() else "生命已满"
		Supply.HEAT:
			var old_heat := roundi(g.hype.heat)
			g.hype.add_heat(18,g)
			message = "热搜火花   热度 +%d"%(roundi(g.hype.heat)-old_heat) if old_heat < g.hype.MAX_HEAT else "热度已满"
	g.reward_pulse(["60faff","6dff9d","ffcb44"][kind])
	message_left = 1.55
	if g.graphics: g.bonus_taken.emit()

func step(g,dt: float) -> void:
	message_left = maxf(0.0,message_left-dt)
	flight_left = maxf(0.0,flight_left-dt)
	if flight_left <= 0.0: flights.clear()
	timer += dt
	while timer >= 1.0-0.000001:
		timer -= 1.0
		var kind := roll()
		if kind >= 0: _spawn(g,kind)
	for i in range(supplies.size()-1,-1,-1):
		var s := supplies[i]
		s.left -= dt
		if g.player.distance_to(s.pos)<=36.0:
			_take(g,s.kind)
			supplies.remove_at(i)
		elif s.left <= 0.0: supplies.remove_at(i)
	if not available or g.elapsed >= g.StageCfg.stage_duration(g.stage): return
	if g.player.distance_to(point)>RADIUS:
		hold = 0.0
		return
	hold += dt
	if hold+0.000001 < HOLD: return
	available = false
	performing = true
	time = 0.0
	g.moving = false
	g.face = 1 if point.x >= g.player.x else -1
	prior_invincible = g.invincible
	g.invincible = maxf(g.invincible,DURATION)
	if g.graphics: g.bonus_taken.emit()

func perform(g,dt: float) -> void:
	time = minf(time+dt,DURATION)
	if time + 0.000001 < DURATION: return
	performing = false
	g.invincible = maxf(prior_invincible,0.25)
	var corn: int = g.income(12+3*(g.stage/2),false)
	var previous_heat := roundi(g.hype.heat)
	g.hype.add_heat(12+g.stage,g)
	var heat := roundi(g.hype.heat)-previous_heat
	message = "%s   玉米 +%d   热度 +%d" % [ACTS[g.hero_id],corn,heat]
	message_left = 2.2
	g.reward_pulse("ffe478")
	if g.graphics: g.bonus_taken.emit()
