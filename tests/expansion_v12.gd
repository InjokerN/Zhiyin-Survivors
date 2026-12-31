extends SceneTree

const Game := preload("res://scripts/match.gd")
const Catalog := Game.Catalog
const Item := Catalog.Item
const Talent := Catalog.Talent
const K := Game.Kind
const Affix := Game.Affix
const Motion := preload("res://scripts/motion.gd")
const DT := 1.0 / 60.0

func _foe(g: Game, offset: Vector2, life := 600, kind := K.RED) -> Game.Chick:
	g._spawn(kind)
	var e := g.enemies.back() as Game.Chick
	e.pos = g.player + offset
	e.max_life = life
	e.life = life
	return e

func _test_enemies_and_affixes() -> void:
	# MIMIC: fires shot and blinks sideways
	var g := Game.new(801)
	g.graphics = false
	var mm := _foe(g, Vector2(240, 0), 300, K.MIMIC)
	mm.timer = 0.0
	var p0 := mm.pos
	g._advance(mm, DT)
	assert(g.shots.size() == 1 and absf(mm.pos.y - p0.y) > 40.0, "MIMIC should shoot and blink laterally")

	# VAMPIRE: gains barrier and heals nearby ally
	g = Game.new(802)
	g.graphics = false
	var vp := _foe(g, Vector2(180, 0), 300, K.VAMPIRE)
	var ally := _foe(g, Vector2(230, 0), 200, K.RED)
	ally.life = 100
	vp.timer = 0.0
	g._advance(vp, DT)
	assert(vp.barrier and ally.life > 100, "VAMPIRE should gain barrier and heal nearby ally")

	# SNIPER: winds up then fires fast shot
	g = Game.new(803)
	g.graphics = false
	var sn := _foe(g, Vector2(360, 0), 300, K.SNIPER)
	sn.timer = 0.0
	for i in 70: g._advance(sn, DT)
	assert(g.shots.size() == 1 and g.shots[0].velocity.length() > Game.ENEMY_PEA_SPEED * 1.4, "SNIPER should fire high-speed shot")

	# TANK: 30% damage reduction and wall-stun on charge
	g = Game.new(804)
	g.graphics = false
	var tk := _foe(g, Vector2(160, 0), 1000, K.TANK)
	var red := _foe(g, Vector2(200, 0), 1000, K.RED)
	g.rng.seed = 99
	g._damage(tk, Item.BASKETBALL, 0.0, 1.0, true)
	var tk_dmg := 1000 - tk.life
	g.rng.seed = 99
	g._damage(red, Item.BASKETBALL, 0.0, 1.0, true)
	var red_dmg := 1000 - red.life
	assert(tk_dmg < red_dmg, "TANK should reduce incoming direct damage")
	tk.pos = Vector2(Game.PLAY_MAX.x - 10.0, g.player.y)
	tk.aim = Vector2.RIGHT
	tk.rush = 0.3
	g._advance(tk, 0.1)
	assert(tk.frozen > 0.0, "TANK should stun itself when ramming into arena wall")

	# Affix SPLIT: fires 4 diagonal shots on death
	g = Game.new(805)
	g.graphics = false
	var sp := _foe(g, Vector2(180, 0), 20, K.RED)
	g._promote(sp, Affix.SPLIT)
	g._apply_damage(sp, Item.BASKETBALL, 999, false, 0.0, false)
	assert(g.shots.size() == 4, "SPLIT affix should release 4 diagonal shots on death")

	# Affix GRAVITY: pulls player closer and yields +5 elite XP
	g = Game.new(806)
	g.graphics = false
	var gv := _foe(g, Vector2(150, 0), 20, K.RED)
	g._promote(gv, Affix.GRAVITY)
	var d0 := g.player.distance_to(gv.pos)
	gv.speed = 0.0
	g._advance(gv, 0.2)
	assert(g.player.distance_to(gv.pos) < d0, "GRAVITY affix should pull player toward elite")
	var xp0 := g.xp
	g._apply_damage(gv, Item.BASKETBALL, 999, false, 0.0, false)
	assert(g.xp - xp0 >= 6, "GRAVITY elite kill should grant bonus XP")

func _test_weapons_and_evolutions() -> void:
	var m := Motion.new()
	for id in range(63, 77):
		var clip := "item" + str(id)
		assert(m.has_animation(clip) and m.get_frame_texture(clip, 0) != null, "Missing icon " + clip)
	for clip in ["mimic_chase", "vampire_chase", "sniper_chase", "tank_chase"]:
		assert(m.has_animation(clip) and m.get_frame_count(clip) == 12, "Missing enemy clip " + clip)

	# 1. CHAIN_WHIP + evo (tip stun + chain lightning)
	var g := Game.new(810)
	g.graphics = false
	g.gear.fill(0)
	g.gear[Item.CHAIN_WHIP] = 3
	g.gear[Item.DASH_SPARK] = 1
	g.shopping = true
	assert(g.evolve(Item.CHAIN_WHIP))
	g.shopping = false
	g.cds.fill(0.0)
	var tip := _foe(g, Vector2(190, 0), 800)
	var side := _foe(g, Vector2(190, 95), 800)
	g._attack(DT)
	assert(tip.life < 800 and tip.frozen > 0.0 and side.life < 800, "Evolved CHAIN_WHIP should stun tip and chain lightning")

	# 2. CORN_CANNON + evo (blast + 6 splinters)
	g = Game.new(811)
	g.graphics = false
	g.gear.fill(0)
	g.gear[Item.CORN_CANNON] = 3
	g.gear[Item.GOLD_MAGNET] = 1
	g.shopping = true
	assert(g.evolve(Item.CORN_CANNON))
	g.shopping = false
	g.cds.fill(0.0)
	var c1 := _foe(g, Vector2(160, 0), 1000)
	var c2 := _foe(g, Vector2(240, 0), 1000)
	g._attack(DT)
	assert(c1.life < 1000 and c2.life < 1000, "Evolved CORN_CANNON should blast primary and splinter targets")

	# 3. ORBIT_MIC + evo (clears enemy shot, damages close foe, fires drone note)
	g = Game.new(812)
	g.graphics = false
	g.gear.fill(0)
	g.gear[Item.ORBIT_MIC] = 3
	g.gear[Item.TURRET_CHIP] = 1
	g.shopping = true
	assert(g.evolve(Item.ORBIT_MIC))
	g.shopping = false
	g.cds.fill(0.0)
	g._fire(Game.ENEMY_PEA_ID, g.player + Vector2(60, 0), Vector2.LEFT)
	var om := _foe(g, Vector2(85, 0), 500)
	g._attack(DT)
	assert(om.life < 500 and g.shots.size() == 1 and g.shots[0].id == Item.DRONE, "Evolved ORBIT_MIC should clear pea and fire drone note")

	# 4. METEOR_BALL + evo (2 impacts + 2 fire patches)
	g = Game.new(813)
	g.graphics = false
	g.gear.fill(0)
	g.gear[Item.METEOR_BALL] = 3
	g.gear[Item.BURN_OIL] = 1
	g.shopping = true
	assert(g.evolve(Item.METEOR_BALL))
	g.shopping = false
	g.cds.fill(0.0)
	var mt := _foe(g, Vector2(170, 0), 1000)
	g._attack(DT)
	assert(mt.life < 1000 and g.patches.size() == 2, "Evolved METEOR_BALL should spawn 2 fire patches")

	# 5. MIRROR_SHARD (splits into 2 shards on hit)
	g = Game.new(814)
	g.graphics = false
	g.gear.fill(0)
	g.gear[Item.MIRROR_SHARD] = 1
	g.cds.fill(0.0)
	var ms1 := _foe(g, Vector2(80, 0), 500)
	var ms2 := _foe(g, Vector2(140, 60), 500)
	ms1.speed = 0.0
	ms2.speed = 0.0
	g._attack(DT)
	var saw_split := false
	for i in 20:
		g._projectiles(DT)
		for b in g.shots:
			if b.id == Item.MIRROR_SHARD and b.split:
				saw_split = true
	assert(ms1.life < 500 and saw_split, "MIRROR_SHARD should split on impact")

	# 6. VAMP_CHORD (heals 1 HP every 15 hits)
	g = Game.new(815)
	g.graphics = false
	g.gear.fill(0)
	g.gear[Item.VAMP_CHORD] = 1
	g.hp = 50
	g.vamp_hits = 14
	g.cds.fill(0.0)
	var vc := _foe(g, Vector2(80, 0), 500)
	g._attack(DT)
	assert(vc.life < 500 and g.hp == 56 and g.vamp_hits == 0, "VAMP_CHORD should heal 6 HP on 15th hit")

	# 7. ICE_SKATE + FAN_TURRET evolutions
	g = Game.new(816)
	g.graphics = false
	g.gear.fill(0)
	g.gear[Item.ICE_SKATE] = 3
	g.gear[Item.FROST_CORE] = 1
	g.shopping = true
	assert(g.evolve(Item.ICE_SKATE))
	g.shopping = false
	g.cds.fill(0.0)
	var sk := _foe(g, Vector2(90, 0), 1000)
	g._attack(DT)
	assert(sk.frozen > 0.0 and sk.slow > 0.0, "Evolved ICE_SKATE should freeze and slow")

	g = Game.new(817)
	g.graphics = false
	g.gear.fill(0)
	g.gear[Item.FAN_TURRET] = 3
	g.gear[Item.POSE_MIRROR] = 1
	g.shopping = true
	assert(g.evolve(Item.FAN_TURRET))
	g.shopping = false
	g.cds.fill(0.0)
	g._attack(DT)
	assert(g.turrets.size() == 1)
	var tf := _foe(g, Vector2(120, 0), 500)
	g.turrets[0].cd = 0.0
	g._passives(DT, false)
	assert(tf.life < 500, "Evolved FAN_TURRET should fire piercing beam at foe")

func _test_accessories_and_talents() -> void:
	var g := Game.new(820)
	g.graphics = false
	g.spawn_index = g.spawn_queue.size()
	g.cds.fill(99.0)

	# ECHO_STONE + ECHO_MASTER
	g.gear[Item.ECHO_STONE] = 1
	g.ranks[Talent.ECHO_MASTER] = 2
	assert(is_equal_approx(g.echo_chance(), 0.46), "echo_chance mismatch")

	# GOLDEN_WHISTLE true damage on fresh stun
	g.gear[Item.GOLDEN_WHISTLE] = 1
	var gw := _foe(g, Vector2(140, 0), 500)
	g.apply_stun(gw, 0.6)
	assert(gw.life == 460, "GOLDEN_WHISTLE should deal 8%% current-HP true damage (40), got life=%d" % gw.life)

	# RAGE_GLOVE melee haste stack
	g.gear[Item.RAGE_GLOVE] = 1
	var h0 := g.haste()
	g._damage(gw, Item.PADDLE, 0.0, 1.0, false)
	assert(g.rage_stacks == 1 and g.haste() > h0, "RAGE_GLOVE should stack haste on melee hit")

	# HYPE_BATTERY extends star mode to 13s and keeps heat at 75
	g.gear[Item.HYPE_BATTERY] = 1
	g.hype.has_spot = true
	g.hype._place(g,true)
	g.player = g.hype.spot_pos
	g.hype.add_heat(100.0, g)
	assert(g.hype.star_active, "HYPE_BATTERY should enter star mode")
	g.hype.step(g, 10.5)
	assert(g.hype.star_active, "HYPE_BATTERY should keep star mode active past 10s")
	g.hype.step(g, 2.6)
	assert(not g.hype.star_active and is_equal_approx(g.hype.heat, 75.0), "HYPE_BATTERY should end at 13s and retain 75 heat, got %.1f" % g.hype.heat)

	# FAN_BANNER refreshes turret & drone cooldown on converted detonation
	g.gear[Item.FAN_BANNER] = 1
	g.turrets.append({"pos": g.player, "life": 5.0, "cd": 2.0})
	g.cds[Item.DRONE] = 3.0
	var conv := _foe(g, Vector2(110, 0), 100)
	conv.life = 40
	assert(g._convert_enemy(conv))
	g._detonate_converted(conv)
	assert(g.turrets[0].cd == 0.0 and g.cds[Item.DRONE] == 0.0, "FAN_BANNER should refresh summon cooldowns")

	# GLASS_PRISM + LUCKY_CORN
	g.gear[Item.GLASS_PRISM] = 1
	g.gear[Item.LUCKY_CORN] = 1
	assert(g.extra_pierce() == 1 and is_equal_approx(g.bounce_damage_scale(), 1.15))
	assert(is_equal_approx(g.clear_bonus_scale(), 1.35))
	assert(g.shop.reroll_cost(4, 1) < g.shop.reroll_cost(4, 0), "LUCKY_CORN should halve first shop reroll")

	# POSE_CAPE grants speed burst and shield that blocks _hurt
	g.gear[Item.POSE_CAPE] = 1
	g.hype.pose_cd = 0.0
	assert(g.hype.try_pose(g))
	assert(g.pose_speed_left > 0.0 and g.shield_charges >= 1)
	var hp0 := g.hp
	g.invincible = 0.0
	g._hurt()
	assert(g.hp == hp0 and g.shield_charges == 0, "POSE_CAPE shield should block one hit")

	# Remaining 7 talents: STUN_EXEC, SHIELD_WALL, TURRET_LIFE, BURN_SPREAD, BOSS_HUNTER, DASH_HEAL, CAPITAL_CRIT
	g.ranks[Talent.STUN_EXEC] = 2
	assert(is_equal_approx(g.frost_bonus_scale(), 1.44))
	g.ranks[Talent.TURRET_LIFE] = 2
	assert(g.ikun_duration_scale() >= 1.59)
	g.ranks[Talent.BURN_SPREAD] = 2
	assert(is_equal_approx(g.burn_mult(), 1.70) and g.burn_duration_base() > 2.8)
	g.ranks[Talent.SHIELD_WALL] = 1
	g.shopping = true
	g.next_stage()
	assert(g.shield_charges == 1, "SHIELD_WALL should grant 1 shield on stage start")

	# BOSS_HUNTER increases damage vs boss
	g._enter_guard()
	g.guard.phase = g.Guard.Phase.REST
	g.boss.life = 2000
	g.ranks[Talent.BOSS_HUNTER] = 0
	g.rng.seed = 123
	g._damage(g.boss, Item.BASKETBALL, 0.0, 1.0, false)
	var d_base := 2000 - g.boss.life
	g.boss.life = 2000
	g.ranks[Talent.BOSS_HUNTER] = 2
	g.rng.seed = 123
	g._damage(g.boss, Item.BASKETBALL, 0.0, 1.0, false)
	var d_hunter := 2000 - g.boss.life
	assert(d_hunter > d_base, "BOSS_HUNTER should increase damage vs boss")

	# DASH_HEAL heals 12 HP on 12th dash
	g.hp = 50
	g.ranks[Talent.DASH_HEAL] = 1
	g.dash_heal_count = 11
	g.dash_cd = 0.0
	g.hype.pose_left = 0.0
	g.step(DT, Vector2.RIGHT, true)
	assert(g.hp == 62 and g.dash_heal_count == 0, "DASH_HEAL should heal 12 HP on 12th dash")

	# CAPITAL_CRIT grants corn on crit
	g.ranks[Talent.CAPITAL_CRIT] = 2
	g.hype.pose_crit_left = 3.0
	var money0 := g.money
	var dummy := _foe(g, Vector2(180, 0), 5000)
	for i in 20:
		g._damage(dummy, Item.BASKETBALL, 0.0, 1.0, false)
	assert(g.money > money0, "CAPITAL_CRIT should grant corn on crits")

func _initialize() -> void:
	_test_enemies_and_affixes()
	_test_weapons_and_evolutions()
	_test_accessories_and_talents()
	print("PASS: expansion_v12 (4 enemies, 2 affixes, 6 weapons, 6 evolutions, 8 accessories, 8 talents)")
	quit()
