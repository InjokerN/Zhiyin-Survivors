extends SceneTree

const Game := preload("res://scripts/match.gd")
const Catalog := Game.Catalog
const Item := Catalog.Item
const Syn := Catalog.Synergy
const Heroes := Game.Heroes
const DT := 1.0 / 60.0

func _foe(g: Game, offset: Vector2, life := 5000, affix := Game.Affix.NONE) -> Game.Chick:
	g._spawn(Game.Kind.RED)
	var e := g.enemies.back() as Game.Chick
	e.pos = g.player + offset
	e.life = life
	e.max_life = life
	e.affix = affix
	return e

func _counting_and_evolution() -> void:
	var g := Game.new(101, Heroes.Id.TRAINEE)
	g.graphics = false
	g.shopping = true
	g.money = 1000
	# Starter basketball = 1 SPORT
	assert(g.synergy_count(Syn.SPORT) == 1 and g.synergy_tier(Syn.SPORT) == 0)
	# Stacking same accessory counts only ONCE
	assert(g.buy(Item.SNEAKERS))
	assert(g.synergy_count(Syn.SPORT) == 2 and g.synergy_tier(Syn.SPORT) == 2)
	assert(g.buy(Item.SNEAKERS))
	assert(g.gear[Item.SNEAKERS] == 2 and g.synergy_count(Syn.SPORT) == 2, "Duplicate accessory must count once")
	# Selling 1 of 2 sneakers keeps count at 2; selling last drops to 1
	assert(g.sell(Item.SNEAKERS) and g.synergy_count(Syn.SPORT) == 2)
	assert(g.sell(Item.SNEAKERS) and g.synergy_count(Syn.SPORT) == 1 and g.synergy_tier(Syn.SPORT) == 0)
	# Evolution retains consumed accessory synergy (Basketball SPORT + Necklace HYPE_CAP)
	g.gear[Item.BASKETBALL] = 3
	assert(g.buy(Item.NECKLACE))
	assert(g.synergy_count(Syn.SPORT) == 1 and g.synergy_count(Syn.HYPE_CAP) == 1)
	assert(g.evolve(Item.BASKETBALL))
	assert(g.gear[Item.NECKLACE] == 0)
	assert(g.synergy_count(Syn.SPORT) == 1 and g.synergy_count(Syn.HYPE_CAP) == 1, "Evolution must keep both synergies")
	# Same-synergy evolution (Paddle ANTI_BLACK + Sunglasses ANTI_BLACK) keeps 2 layers (no tier drop)
	g.gear[Item.PADDLE] = 3
	assert(g.buy(Item.SUNGLASSES))
	assert(g.synergy_count(Syn.ANTI_BLACK) == 2 and g.synergy_tier(Syn.ANTI_BLACK) == 2)
	assert(g.evolve(Item.PADDLE))
	assert(g.synergy_count(Syn.ANTI_BLACK) == 2 and g.synergy_tier(Syn.ANTI_BLACK) == 2, "Same-synergy evolution must preserve 2 layers")
	# Leader hero innate +1 IKUN + starter Drone (IKUN) = 2 IKUN out of the box
	var leader := Game.new(102, Heroes.Id.LEADER)
	assert(leader.synergy_count(Syn.IKUN) == 2 and leader.synergy_tier(Syn.IKUN) == 2)

func _idol_synergy() -> void:
	var g := Game.new(201, Heroes.Id.ROCKER)
	g.graphics = false
	g.shopping = true
	g.money = 1000
	# Rocker starts with Guitar (1 IDOL)
	assert(is_equal_approx(g.area_scale(), 1.0))
	assert(g.buy(Item.MIC)) # 2 IDOL
	assert(g.synergy_tier(Syn.IDOL) == 2 and is_equal_approx(g.area_scale(), 1.18))
	assert(g.buy(Item.MINI)) # 3 IDOL
	assert(g.buy(Item.CHILI)) # 4 IDOL
	assert(g.synergy_tier(Syn.IDOL) == 4)
	g.shopping = false
	g.invincible = 20.0
	g.cds.fill(99.0)
	g.spawn_index = g.spawn_queue.size()
	var e := _foe(g, Vector2(300, 0), 5000)
	# Pose triggers immediate full-screen wave
	g.step(DT, Vector2.ZERO, false, true)
	assert(g.synergy.idol_waves == 1 and e.life < 5000, "IDOL 4 pose wave should hit enemy")
	var hp_after_pose := e.life
	# 7 seconds triggers timed wave
	for i in 420:
		g.step(DT, Vector2.ZERO, false)
	assert(g.synergy.idol_waves == 2 and e.life < hp_after_pose, "IDOL 4 7s wave should hit enemy")
	# Sell back below 4 and below 2 -> stops waves and removes area bonus
	g.shopping = true
	assert(g.sell(Item.CHILI) and g.synergy_tier(Syn.IDOL) == 2)
	g.shopping = false
	g.hype.pose_cd = 0.0
	g.hype.pose_left = 0.0
	g.step(DT, Vector2.ZERO, false, true)
	assert(g.synergy.idol_waves == 2, "Selling below 4 IDOL must disable pose wave")
	g.shopping = true
	assert(g.sell(Item.MINI) and g.sell(Item.MIC))
	assert(g.synergy_tier(Syn.IDOL) == 0 and is_equal_approx(g.area_scale(), 1.0))

func _sport_synergy() -> void:
	var g := Game.new(202, Heroes.Id.TRAINEE)
	g.graphics = false
	g.shopping = true
	g.money = 1000
	# Starter Basketball (1 SPORT). Preview buying Sneakers (2 SPORT) shows combined boost.
	var diff := g.preview_buy_diff(Item.SNEAKERS)
	assert(diff.get("speed", 0) > 40 and diff.get("cooldown", 0.0) < -0.5)
	assert(g.buy(Item.SNEAKERS)) # 2 SPORT
	assert(g.synergy_tier(Syn.SPORT) == 2)
	assert(is_equal_approx(g.speed(), 255.0 * 1.25))
	assert(is_equal_approx(g.cooldown(), 2.4 * 0.65))
	assert(g.buy(Item.BAND) and g.buy(Item.GLOVE)) # 4 SPORT
	assert(g.synergy_tier(Syn.SPORT) == 4)
	g.shopping = false
	g.spawn_index = g.spawn_queue.size()
	g.cds.fill(5.0)
	_foe(g, Vector2(120, 0), 5000)
	g.step(DT, Vector2.RIGHT, true)
	assert(g.synergy.sport_refreshes == 1 and g.synergy.sport_last_weapon == Item.BASKETBALL)
	assert(g.shots.size() >= 1, "SPORT 4 dash refresh must fire weapon on dash frame")
	# Sell back below 4 and 2
	g.shopping = true
	assert(g.sell(Item.GLOVE) and g.synergy_tier(Syn.SPORT) == 2)
	assert(g.sell(Item.BAND) and g.sell(Item.SNEAKERS) and g.synergy_tier(Syn.SPORT) == 0)
	assert(is_equal_approx(g.speed(), 255.0) and is_equal_approx(g.cooldown(), 2.4))

func _anti_black_synergy() -> void:
	var g := Game.new(203, Heroes.Id.FAN)
	g.graphics = false
	g.shopping = true
	g.money = 1000
	# Fan starts with Paddle (1 ANTI_BLACK)
	assert(is_equal_approx(g.elite_boss_damage_scale(), 1.0) and is_equal_approx(g.knockback_scale(), 1.0))
	assert(g.buy(Item.AMP)) # 2 ANTI_BLACK
	assert(g.synergy_tier(Syn.ANTI_BLACK) == 2)
	assert(is_equal_approx(g.elite_boss_damage_scale(), 1.15) and is_equal_approx(g.knockback_scale(), 1.25))
	# Verify elite takes +15% damage vs normal enemy (zero crit)
	g.shopping = false
	g.rng.seed = 999
	var normal_e := _foe(g, Vector2(80, 0), 5000, Game.Affix.NONE)
	var elite_e := _foe(g, Vector2(80, 0), 5000, Game.Affix.GIANT)
	var base_dmg := g.hit_damage(Item.PADDLE, false)
	g._apply_damage(normal_e, Item.PADDLE, base_dmg, false, 0.0, false)
	g._apply_damage(elite_e, Item.PADDLE, roundi(base_dmg * g.elite_boss_damage_scale()), false, 0.0, false)
	assert(5000 - elite_e.life > 5000 - normal_e.life)
	# Reach 4 ANTI_BLACK -> 12 kills fire a tracking lawyer letter
	g.shopping = true
	assert(g.buy(Item.ICE) and g.buy(Item.TELESCOPE)) # 4 ANTI_BLACK
	assert(g.synergy_tier(Syn.ANTI_BLACK) == 4)
	g.shopping = false
	g.enemies.clear()
	g.shots.clear()
	var target := _foe(g, Vector2(360, 40), 5000)
	for i in 12:
		var m := _foe(g, Vector2(-120, i * 2), 1)
		g._apply_damage(m, -1, 10, false, 0.0, false)
	assert(g.synergy.anti_letters == 1 and g.shots.size() == 1 and g.shots[0].homing)
	for frame in 60:
		g._projectiles(DT)
		if target.life < 5000: break
	assert(target.life < 5000, "ANTI_BLACK 4 tracking lawyer letter should hit target")
	# Sell back below 4 and 2
	g.shopping = true
	assert(g.sell(Item.TELESCOPE) and g.sell(Item.ICE) and g.sell(Item.AMP))
	assert(g.synergy_tier(Syn.ANTI_BLACK) == 0 and is_equal_approx(g.elite_boss_damage_scale(), 1.0))

func _hype_cap_synergy() -> void:
	var g := Game.new(204, Heroes.Id.GRINDER)
	g.graphics = false
	g.shopping = true
	g.money = 1000
	# Grinder starts with Abacus (1 HYPE_CAP)
	assert(g.buy(Item.FIRE)) # 2 HYPE_CAP
	assert(g.synergy_tier(Syn.HYPE_CAP) == 2)
	var before := g.money
	g.income(10)
	assert(g.money == before + 8, "HYPE_CAP 2 should boost corn income by +20%")
	# Heat decay -30% (2.1/s instead of 3.0/s)
	g.shopping = false
	g.hype.heat = 50.0
	g.hype.spot_pos = g.player + Vector2(600, 0)
	g.hype.step(g, 1.0)
	assert(is_equal_approx(g.hype.heat, 47.9), "HYPE_CAP 2 should cut heat decay by 30%%, got %f" % g.hype.heat)
	# 4 HYPE_CAP: per 15 corn -> +3% crit, +4% power, capped at 10 stacks (150 corn)
	g.hype.heat = 0.0
	g.hype.tier = 0
	g.shopping = true
	assert(g.buy(Item.BUCKET) and g.buy(Item.SAUCE)) # 4 HYPE_CAP
	assert(g.synergy_tier(Syn.HYPE_CAP) == 4)
	g.money = 60 # 4 stacks -> +12% crit, +16% power
	assert(g.hype_cap_stacks() == 4)
	assert(is_equal_approx(g.crit_rate(), 0.05 + 0.12) and is_equal_approx(g.power(), 1.16))
	g.money = 500 # capped at 10 stacks -> +30% crit, +40% power
	assert(g.hype_cap_stacks() == 10)
	assert(is_equal_approx(g.crit_rate(), 0.05 + 0.30) and is_equal_approx(g.power(), 1.40))
	# Sell back below 4 and 2
	assert(g.sell(Item.SAUCE) and g.synergy_tier(Syn.HYPE_CAP) == 2 and g.hype_cap_stacks() == 0)
	assert(g.sell(Item.BUCKET) and g.sell(Item.FIRE) and g.synergy_tier(Syn.HYPE_CAP) == 0)
	assert(is_equal_approx(g.power(), 1.0) and is_equal_approx(g.crit_rate(), 0.05))

func _ikun_synergy() -> void:
	var g := Game.new(205, Heroes.Id.LEADER)
	g.graphics = false
	# Leader already has 2 IKUN (Drone + support_count=1)
	assert(g.synergy_tier(Syn.IKUN) == 2)
	assert(is_equal_approx(g.spotlight_radius(), g.Hype.SPOT_RADIUS * 1.2))
	assert(is_equal_approx(g.ikun_duration_scale(), 1.15))
	g.shopping = true
	g.money = 1000
	assert(g.buy(Item.FANG) and g.buy(Item.MAGNET)) # 4 IKUN
	assert(g.synergy_tier(Syn.IKUN) == 4)
	g.shopping = false
	g.spawn_index = g.spawn_queue.size()
	g.cds.fill(99.0)
	# Squad auto-collects drop outside player pickup radius? Place drop at 260px (>200px pickup with magnet)
	var drop := Game.Kernel.new()
	drop.pos = g.player + Vector2(260, 0)
	drop.amount = 5
	drop.age = 0.5
	g.drops.append(drop)
	var money_before := g.money
	var foe := _foe(g, Vector2(220, 0), 5000)
	g.synergy.ikun_toss_cd = 0.05
	for i in 90:
		g.step(DT, Vector2.ZERO, false)
	assert(g.synergy.ikun_collected >= 1 and g.money == money_before + 3, "IKUN 4 squad should auto-collect corn")
	assert(g.synergy.ikun_stuns >= 1 and foe.life < 5000, "IKUN 4 squad should toss lightstick and stun")
	# Non-fatal shot is NOT blocked by fatal shield
	g.hp = 50
	g.invincible = 0.0
	g.passive.wall_left = 0.0
	g.shots.clear()
	g._fire(g.ENEMY_PEA_ID, g.player, Vector2.LEFT)
	g._projectiles(DT)
	assert(g.hp < 50 and g.hp > 0 and not g.synergy.ikun_shield_used, "Non-fatal shot must not consume IKUN fatal shield")
	# Fatal shot IS blocked once per stage
	g.hp = 1
	g.invincible = 0.0
	g._fire(g.ENEMY_PEA_ID, g.player, Vector2.LEFT)
	g._projectiles(DT)
	assert(g.hp == 1 and g.synergy.ikun_shield_used and g.synergy.ikun_shield_blocks == 1, "IKUN 4 must block 1 fatal projectile")
	# Second fatal shot in same stage hits normally
	g.invincible = 0.0
	g._fire(g.ENEMY_PEA_ID, g.player, Vector2.LEFT)
	g._projectiles(DT)
	assert(g.hp == 0, "Second fatal shot in same stage should not be blocked")
	# Next stage resets shield
	g.hp = 1
	g._finish()
	g.next_stage()
	assert(not g.synergy.ikun_shield_used, "New stage must reset IKUN fatal shield")

func _initialize() -> void:
	_counting_and_evolution()
	_idol_synergy()
	_sport_synergy()
	_anti_black_synergy()
	_hype_cap_synergy()
	_ikun_synergy()
	print("PASS: synergies (5 bonds 2/4 tiers, counting, evolution inheritance, buy/sell thresholds)")
	quit()
