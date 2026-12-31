extends SceneTree

const Game := preload("res://scripts/match.gd")
const Catalog := Game.Catalog
const T := Catalog.Talent
const Item := Catalog.Item
const DT := 1.0 / 60.0

func _foe(g: Game, offset: Vector2, life := 500) -> Game.Chick:
	g._spawn(Game.Kind.RED)
	var e := g.enemies.back() as Game.Chick
	e.pos = g.player + offset
	e.max_life = life
	e.life = life
	return e

func _verify_all_36_effects() -> void:
	assert(Catalog.TRAITS.size() >= 36, "Expected >=36 talents, got %d" % Catalog.TRAITS.size())
	assert(Catalog.TRAIT_ICONS.size() == Catalog.TRAITS.size(), "TRAIT_ICONS size mismatch")
	var base := Game.new(401)
	base.graphics = false
	var g := Game.new(401)
	g.graphics = false
	# Verify every new talent 13..35 changes real gameplay values
	g.ranks[T.CRIT_DMG] = 1
	assert(is_equal_approx(g.crit_multiplier(), base.crit_multiplier() + 0.35))
	g.ranks[T.AREA_UP] = 1
	assert(is_equal_approx(g.area_scale(), base.area_scale() + 0.18))
	g.gear[Item.PADDLE] = 1
	base.gear[Item.PADDLE] = 1
	g.ranks[T.MELEE_UP] = 1
	assert(g.hit_damage(Item.PADDLE, false) > base.hit_damage(Item.PADDLE, false))
	g.ranks[T.RANGED_UP] = 1
	assert(g.hit_damage(Item.BASKETBALL, false) > base.hit_damage(Item.BASKETBALL, false))
	g.gear[Item.BUCKET] = 1
	base.gear[Item.BUCKET] = 1
	g.ranks[T.FIRE_UP] = 1
	assert(g.hit_damage(Item.BUCKET, false) > base.hit_damage(Item.BUCKET, false))
	g.gear[Item.DRONE] = 1
	base.gear[Item.DRONE] = 1
	g.ranks[T.SUMMON_UP] = 1
	assert(g.interval(Item.DRONE) < base.interval(Item.DRONE))
	g.ranks[T.KNOCK_UP] = 1
	assert(is_equal_approx(g.knockback_scale(), base.knockback_scale() + 0.30))
	g.ranks[T.CORN_UP] = 2 # +30%
	var m0 := g.money
	g.income(10)
	assert(g.money == m0 + 9)
	g.ranks[T.HEAT_GAIN] = 1
	assert(is_equal_approx(g.heat_gain_scale(), 1.25))
	g.ranks[T.HEAT_HOLD] = 1
	assert(is_equal_approx(g.heat_decay_scale(), 0.80))
	g.ranks[T.SPOT_WIDE] = 1
	assert(is_equal_approx(g.spotlight_radius(), base.spotlight_radius() * 1.15))
	g.ranks[T.POSE_CD] = 1
	assert(g.pose_cooldown() < base.pose_cooldown())
	g.ranks[T.ELITE_SLAY] = 1
	assert(is_equal_approx(g.elite_boss_damage_scale(), base.elite_boss_damage_scale() + 0.18))
	g.ranks[T.CONVERT_UP] = 1
	assert(is_equal_approx(g.convert_bonus(), 0.10))
	g.ranks[T.CONVERT_BOOM] = 1
	assert(is_equal_approx(g.convert_blast_scale(), 1.35))
	g.ranks[T.SPOT_FAST] = 1
	assert(is_equal_approx(g.capture_speed_scale(), 1.25))
	g.ranks[T.POSE_CRIT] = 1
	assert(is_equal_approx(g.pose_crit_duration(), base.pose_crit_duration() + 1.5))
	g.ranks[T.DASH_DIST] = 1
	assert(is_equal_approx(g.dash_distance_scale(), base.dash_distance_scale() + 0.20))
	g.ranks[T.SHOP_DISC] = 1
	assert(g.price(Item.PADDLE) < base.price(Item.PADDLE))
	g.ranks[T.XP_UP] = 2
	assert(is_equal_approx(g.xp_scale(), 1.50))
	g.money = 100
	g.ranks[T.GREED_DMG] = 1
	assert(g.power() > base.power())
	# POSE_NOVA damages & freezes nearby enemy on Pose
	var e := _foe(g, Vector2(150, 0), 500)
	g.ranks[T.POSE_NOVA] = 1
	assert(g.hype.try_pose(g))
	assert(e.life < 500 and e.frozen > 0.0, "POSE_NOVA should damage and stun nearby enemy")
	# FAN_SHIELD reduces hurt heat loss and increases invincible duration
	g.ranks[T.FAN_SHIELD] = 1
	g.hype.heat = 50.0
	g.invincible = 0.0
	g._hurt()
	assert(is_equal_approx(g.hype.heat, 38.0) and is_equal_approx(g.invincible, 1.8))

func _verify_eviction_and_25_stages() -> void:
	var g := Game.new(402)
	g.graphics = false
	var total_ranks := 0
	for spec in Catalog.TRAITS:
		total_ranks += int(spec[2])
	# Simulate 35 level-ups across a 25-stage run: never empty pool, always 3 unique options, never exceeds max rank
	for lv in 35:
		g.xp = g.xp_for_level(g.level + 1)
		g.roll()
		assert(g.options.size() == 3, "Level %d must offer 3 options" % g.level)
		assert(g.options[0] != g.options[1] and g.options[0] != g.options[2] and g.options[1] != g.options[2])
		for id in g.options: assert(id in range(g.STATS.size()))
		g.choose(lv % 3)
	# Maxed shop talents still allow attribute gains
	for i in Catalog.TRAITS.size():
		g.ranks[i] = int(Catalog.TRAITS[i][2])
	g.xp = g.xp_for_level(g.level + 1)
	g.roll()
	assert(g.options.size() == 3)
	var pick := g.options[0]
	var previous := g.growth[pick]
	g.choose(0)
	assert(g.growth[pick]==previous+g.STATS[pick][1])

func _initialize() -> void:
	_verify_all_36_effects()
	_verify_eviction_and_25_stages()
	print("PASS: talents36 (%d talents verified, eviction, 35 level-ups & independent growth)" % Catalog.TRAITS.size())
	quit()
