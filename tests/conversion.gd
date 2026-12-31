extends SceneTree

const Game := preload("res://scripts/match.gd")
const Heroes := Game.Heroes
const Item := Game.Item
const DT := 1.0 / 60.0

func _foe(g: Game, offset: Vector2, life := 100, max_life := 100, kind := Game.Kind.RED, affix := Game.Affix.NONE) -> Game.Chick:
	g._spawn(kind)
	var e := g.enemies.back() as Game.Chick
	e.pos = g.player + offset
	e.max_life = max_life
	e.life = life
	e.affix = affix
	return e

func _eligibility_guards() -> void:
	var g := Game.new(301, Heroes.Id.TRAINEE)
	g.graphics = false
	var full_hp := _foe(g, Vector2(90, 0), 100, 100)
	var low_hp := _foe(g, Vector2(100, 0), 40, 100)
	var elite := _foe(g, Vector2(110, 0), 40, 100, Game.Kind.RED, Game.Affix.GIANT)
	var undercover := _foe(g, Vector2(120, 0), 40, 100)
	undercover.undercover = true
	g.stage = 4
	g._enter_guard()
	g.boss.life = 100
	assert(not g.can_convert(full_hp), "Full-HP enemy must not convert")
	assert(g.can_convert(low_hp), "Low-HP normal enemy must be eligible")
	assert(not g.can_convert(elite), "Elite enemy must not convert")
	assert(not g.can_convert(undercover), "Undercover fan must not convert")
	assert(not g.can_convert(g.boss), "Boss must not convert")
	assert(g._convert_enemy(low_hp))
	assert(not g.can_convert(low_hp), "Already converted enemy must not convert twice")

func _hype_and_spotlight_triggers() -> void:
	var g := Game.new(302, Heroes.Id.TRAINEE)
	g.graphics = false
	assert(g.convert_chance() == 0.0)
	# Tier 2 viral hype unlocks conversion on low-HP hit
	g.hype.heat = 90.0
	g.hype.tier = 2
	assert(g.convert_chance() > 0.0)
	for i in 40:
		var e := _foe(g, Vector2(140, i * 4), 45, 100)
		g._apply_damage(e, Item.BASKETBALL, 5, false, 0.0, true)
	assert(g.converted_count > 0, "Viral hype hits on low-HP enemies should trigger conversions")
	# Spotlight + high combo (>=8) also unlocks conversion even at tier 0
	var h := Game.new(303, Heroes.Id.TRAINEE)
	h.graphics = false
	h.hype.in_spotlight = true
	h.combo = 8
	assert(h.convert_chance() > 0.0)
	for i in 40:
		var e := _foe(h, Vector2(140, i * 4), 45, 100)
		h._apply_damage(e, Item.BASKETBALL, 5, false, 0.0, true)
	assert(h.converted_count > 0, "Spotlight + combo>=8 should trigger conversions")

func _fan_flyers_trigger() -> void:
	var g := Game.new(304, Heroes.Id.FAN)
	g.graphics = false
	var near_low: Array[Game.Chick] = []
	for i in 12:
		near_low.append(_foe(g, Vector2(80, -30 + i * 5), 35, 100))
	var near_full := _foe(g, Vector2(60, 0), 100, 100)
	var far_low := _foe(g, Vector2(450, 0), 30, 100)
	var count_before := g.enemies.size()
	g._hurt()
	# Must NOT mutate enemies list synchronously inside _hurt
	assert(g.enemies.size() == count_before, "Flyers must not erase enemies inside _hurt")
	assert(g.converted_count > 0, "Fan flyers should convert nearby low-HP enemies")
	assert(not near_full.converted, "Flyers must not convert full-HP enemies")
	assert(not far_low.converted, "Flyers must not convert out-of-range enemies")

func _detonation_rewards_and_no_duplicates() -> void:
	var g := Game.new(305, Heroes.Id.TRAINEE)
	g.graphics = false
	g.spawn_index = g.spawn_queue.size()
	g.cds.fill(99.0)
	# Place a splitter enemy with stolen corn, plus a healthy neighbor right next to it
	var defector := _foe(g, Vector2(12, 0), 30, 100, Game.Kind.SPLITTER)
	defector.stolen = 4
	var neighbor := _foe(g, Vector2(110, 0), 200, 200, Game.Kind.RED)
	neighbor.speed = 0.0
	assert(g._convert_enemy(defector))
	# Immune to weapons, excluded from targeting, and harmless to player on contact
	var hp_before := g.hp
	var dmg_before := g.damage_done[Item.BASKETBALL]
	g._apply_damage(defector, Item.BASKETBALL, 999, false, 0.0, true)
	assert(defector.life == 30 and g.damage_done[Item.BASKETBALL] == dmg_before, "Converted enemy must ignore weapon damage")
	assert(g._nearest(g.player, 50.0) == null, "Converted enemy must not be targeted")
	# Step through 0.55s fuse (35 frames)
	var score_before := g.score
	var xp_before := g.xp
	for i in 36:
		g.step(DT, Vector2.ZERO, false)
	assert(g.hp == hp_before, "Converted enemy and its promo blast must never hurt player")
	assert(defector.life == 0 and not g.enemies.has(defector))
	assert(g.converted_detonations == 1)
	assert(g.score == score_before + 1 and g.xp == xp_before + 1, "Exact single kill attribution")
	assert(g.kills_by_kind[Game.Kind.SPLITTER] == 1)
	assert(g.enemies.size() == 1 and g.enemies[0] == neighbor, "Converted splitter must not spawn mini-chicks")
	assert(neighbor.life < 200 and neighbor.frozen > 0.0, "Promo blast must damage and stun nearby enemies")
	# Verify double corn + stolen recovery dropped once (or already picked up since player was at 12px)
	var total_corn := g.money
	for d in g.drops:
		total_corn += d.amount
	assert(total_corn >= 6, "Expected >= 2 (double base) + 4 (stolen) = 6 corn, got %d" % total_corn)
	# Calling _detonate_converted again must be a strict no-op (no duplicate rewards!)
	var drops_before := g.drops.size()
	g._detonate_converted(defector)
	assert(g.converted_detonations == 1 and g.score == score_before + 1 and g.xp == xp_before + 1 and g.drops.size() == drops_before)

func _finish_mid_fuse_cleanup() -> void:
	var g := Game.new(306, Heroes.Id.TRAINEE)
	g.graphics = false
	var e := _foe(g, Vector2(90, 0), 30, 100)
	e.stolen = 3
	assert(g._convert_enemy(e))
	var money_before := g.money
	g._finish()
	assert(g.enemies.is_empty() and g.converted_detonations == 0)
	assert(g.money == money_before + roundi(g.StageCfg.clear_bonus(0)*2.0/3))

func _initialize() -> void:
	_eligibility_guards()
	_hype_and_spotlight_triggers()
	_fan_flyers_trigger()
	_detonation_rewards_and_no_duplicates()
	_finish_mid_fuse_cleanup()
	print("PASS: conversion (eligibility, hype/spotlight, fan flyers, detonation stun/double corn, no duplicate rewards, stage cleanup)")
	quit()
