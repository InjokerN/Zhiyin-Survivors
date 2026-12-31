extends SceneTree

const Game := preload("res://scripts/match.gd")
const Catalog := Game.Catalog
const Item := Catalog.Item
const K := Game.Kind
const Motion := preload("res://scripts/motion.gd")
const DT := 1.0 / 60.0

func _foe(g: Game, offset: Vector2, life := 600, kind := K.RED) -> Game.Chick:
	g._spawn(kind)
	var e := g.enemies.back() as Game.Chick
	e.pos = g.player + offset
	e.max_life = life
	e.life = life
	return e

func _test_4_new_enemies() -> void:
	# TROLL: fires 3-shot fan
	var g := Game.new(701)
	g.graphics = false
	g.spawn_index = g.spawn_queue.size()
	g.cds.fill(99.0)
	var t := _foe(g, Vector2(260, 0), 300, K.TROLL)
	t.timer = 0.0
	for i in 45: g._advance(t, DT)
	assert(g.shots.size() == 3, "TROLL should fire 3-shot spread, got %d" % g.shots.size())

	# LEECH: drains heat & heals self
	g = Game.new(702)
	g.graphics = false
	g.hype.heat = 50.0
	var l := _foe(g, Vector2(160, 0), 200, K.LEECH)
	l.life = 100
	l.timer = 0.0
	g._advance(l, DT)
	assert(g.hype.heat < 50.0 and l.life > 100, "LEECH should drain heat and heal self")

	# SPAMMER: drops slowing mud/ice field
	g = Game.new(703)
	g.graphics = false
	var sp := _foe(g, Vector2(180, 0), 300, K.SPAMMER)
	sp.timer = 0.0
	g._advance(sp, DT)
	assert(g.ice_fields.size() == 1, "SPAMMER should drop slowing field")

	# HECKLER: windup then blasts nearby player
	g = Game.new(704)
	g.graphics = false
	var hk := _foe(g, Vector2(85, 0), 300, K.HECKLER)
	hk.timer = 0.0
	var hp0 := g.hp
	for i in 45: g._advance(hk, DT)
	assert(g.hp < hp0, "HECKLER blast within 110px should hurt player")

func _test_6_weapons_and_4_evolutions() -> void:
	var m := Motion.new()
	for id in range(49, 63):
		var clip := "item" + str(id)
		assert(m.has_animation(clip) and m.get_frame_texture(clip, 0) != null, "Missing icon " + clip)
	for clip in ["troll_chase", "leech_chase", "spammer_chase", "heckler_chase"]:
		assert(m.has_animation(clip) and m.get_frame_count(clip) == 12, "Missing enemy clip " + clip)

	# 1. BOOMERANG + evolution (returns & hits twice + turnaround burst)
	var g := Game.new(710)
	g.graphics = false
	g.gear.fill(0)
	g.gear[Item.BOOMERANG] = 3
	g.gear[Item.HOURGLASS] = 1
	g.shopping = true
	assert(g.evolve(Item.BOOMERANG))
	g.shopping = false
	g.spawn_index = g.spawn_queue.size()
	g.cds.fill(0.0)
	var e := _foe(g, Vector2(160, 0), 1000)
	e.speed = 0.0
	g._attack(DT)
	assert(g.shots.size() == 1)
	for i in 60: g._projectiles(DT)
	assert(e.hits >= 2, "Evolved BOOMERANG should hit on outbound and return/burst, got %d" % e.hits)

	# 2. LASER_PEN + evolution (3-way piercing beams)
	g = Game.new(711)
	g.graphics = false
	g.gear.fill(0)
	g.gear[Item.LASER_PEN] = 3
	g.gear[Item.LIGHTBOARD] = 1
	g.shopping = true
	assert(g.evolve(Item.LASER_PEN))
	g.shopping = false
	g.cds.fill(0.0)
	var a := _foe(g, Vector2(120, 0), 500)
	var b := _foe(g, Vector2(200, 0), 500)
	g._attack(DT)
	assert(a.life < 500 and b.life < 500, "LASER_PEN should pierce all enemies in line")

	# 3. DRUM + evolution (3 staggered beats + burn)
	g = Game.new(712)
	g.graphics = false
	g.gear.fill(0)
	g.gear[Item.DRUM] = 3
	g.gear[Item.BADGE] = 1
	g.shopping = true
	assert(g.evolve(Item.DRUM))
	g.shopping = false
	g.spawn_index = g.spawn_queue.size()
	g.cds.fill(0.0)
	var dfoe := _foe(g, Vector2(90, 0), 1000)
	dfoe.speed = 0.0
	g._attack(DT)
	assert(g.drum_pulses.size() == 2)
	for i in 25: g._passives(DT, false)
	assert(dfoe.hits >= 3 and dfoe.burn > 0.0, "Evolved DRUM should deal 3 beats and burn")

	# 4. VIP_CARD + evolution (3-card fan, crit grants corn & hype)
	g = Game.new(713)
	g.graphics = false
	g.gear.fill(0)
	g.gear[Item.VIP_CARD] = 3
	g.gear[Item.HYPE_BODY] = 1
	g.shopping = true
	assert(g.evolve(Item.VIP_CARD))
	g.shopping = false
	g.hype.pose_crit_left = 3.0
	g.money = 100
	g.cds.fill(0.0)
	var vfoe := _foe(g, Vector2(110, 0), 1000)
	vfoe.speed = 0.0
	var m0 := g.money
	var h0 := g.hype.heat
	g._attack(DT)
	assert(g.shots.size() == 3)
	for i in 20: g._projectiles(DT)
	assert(g.money > m0 and g.hype.heat > h0, "Evolved VIP_CARD crit should grant corn and hype")

	# 5. ICE_SKATE + FROST_CORE shatter BD
	g = Game.new(714)
	g.graphics = false
	g.gear.fill(0)
	g.gear[Item.ICE_SKATE] = 1
	g.gear[Item.FROST_CORE] = 1
	g.cds.fill(0.0)
	var f1 := _foe(g, Vector2(70, 0), 1000)
	g._attack(DT)
	var first_dmg := 1000 - f1.life
	assert(f1.slow > 0.0)
	f1.life = 1000
	g.cds[Item.ICE_SKATE] = 0.0
	g._attack(DT)
	var shatter_dmg := 1000 - f1.life
	assert(shatter_dmg > first_dmg, "ICE_SKATE + FROST_CORE must deal higher shatter damage on slowed foe")

	# 6. FAN_TURRET + TURRET_CHIP summon tower BD
	g = Game.new(715)
	g.graphics = false
	g.gear.fill(0)
	g.gear[Item.FAN_TURRET] = 1
	g.gear[Item.TURRET_CHIP] = 1
	g.spawn_index = g.spawn_queue.size()
	for i in 4:
		g.cds[Item.FAN_TURRET] = 0.0
		g._attack(DT)
	assert(g.turrets.size() == 3, "TURRET_CHIP should raise turret cap to 3, got %d" % g.turrets.size())
	var tfoe := _foe(g, Vector2(140, 0), 500)
	tfoe.speed = 0.0
	for i in 30:
		g._passives(DT, false)
		g._projectiles(DT)
	assert(tfoe.life < 500, "FAN_TURRET should auto-fire and damage enemy")

func _test_bd_accessories() -> void:
	# CRIT_RING + POSE_MIRROR + BLOOD_MIC + BURN_OIL + DASH_SPARK + GOLD_MAGNET
	var g := Game.new(720)
	g.graphics = false
	g.spawn_index = g.spawn_queue.size()
	g.cds.fill(99.0)
	g.gear[Item.CRIT_RING] = 1
	g.gear[Item.BLOOD_MIC] = 1
	g.gear[Item.BURN_OIL] = 1
	g.gear[Item.DASH_SPARK] = 1
	g.gear[Item.GOLD_MAGNET] = 1
	g.gear[Item.POSE_MIRROR] = 1
	var p_full := g.power()
	g.hp = 2
	assert(g.power() > p_full, "BLOOD_MIC must boost power when missing HP")
	# POSE_MIRROR grants +15 heat and extends pose crit
	var h0 := g.hype.heat
	assert(g.hype.try_pose(g))
	assert(g.hype.heat >= h0 + 15.0 and is_equal_approx(g.pose_crit_duration(), 4.0))
	# DASH_SPARK zaps nearby enemies on dash
	g.hype.pose_left = 0.0
	var z1 := _foe(g, Vector2(110, 0), 500)
	var z2 := _foe(g, Vector2(150, 0), 500)
	g.step(DT, Vector2.RIGHT, true)
	assert(z1.life < 500 and z2.life < 500, "DASH_SPARK should chain-zap enemies on dash")
	# BURN_OIL explodes burning enemy on death
	var b1 := _foe(g, Vector2(100, 100), 10)
	var b2 := _foe(g, Vector2(140, 100), 500)
	b1.burn = 1.0
	g._apply_damage(b1, -1, 50, false, 0.0, false)
	assert(b2.life < 500, "BURN_OIL should explode nearby enemies when burning enemy dies")
	# GOLD_MAGNET charges after 10 pickups
	for i in 10:
		var d := Game.Kernel.new()
		d.pos = g.player
		d.amount = 1
		d.age = 0.5
		g.drops.append(d)
	g._pickup(DT)
	assert(g.gold_charged, "GOLD_MAGNET should charge after 10 pickups")

func _initialize() -> void:
	_test_4_new_enemies()
	_test_6_weapons_and_4_evolutions()
	_test_bd_accessories()
	print("PASS: expansion_v11 (4 new enemies, 6 weapons, 4 evolutions, 8 BD accessories)")
	quit()
