extends SceneTree

const Game := preload("res://scripts/match.gd")
const Item := Game.Item
const Talent := Game.Talent
const Heroes := Game.Heroes
const Foes := Game.Foes

func _initialize() -> void:
	# 1. All heroes numeric BASE_HP and BASE_DEF
	for hid in Heroes.NAMES.size():
		var g := Game.new(100 + hid, hid)
		assert(g.max_hp() == Heroes.BASE_HP[hid] and g.hp == g.max_hp(), "Hero HP mismatch for %d" % hid)
		assert(g.defense() == Heroes.BASE_DEF[hid], "Hero DEF mismatch for %d" % hid)

	# 2. Unified mitigate() formula: positive, zero, negative defense
	assert(Game.mitigate(20.0, 0.0) == 20, "0 def should deal full damage")
	assert(Game.mitigate(20.0, 20.0) == 10, "20 def should halve damage")
	assert(Game.mitigate(20.0, -10.0) == 30, "-10 def should amplify damage by 50%")
	assert(Game.mitigate(1.0, 200.0) == 1, "damage never drops below 1")

	# 3. All 8 new Defense Accessories (97..104) + IRON_SKIN (56) talent
	var g := Game.new(777, Heroes.Id.TRAINEE)
	g.shopping = true
	g.money = 5000
	var base_def := g.defense()
	var base_hp := g.max_hp()

	# SHIN_GUARD (97): +3 def, +15 max_hp
	assert(g.buy(Item.SHIN_GUARD))
	assert(g.defense() == base_def + 3 and g.max_hp() == base_hp + 15)
	# BRIEFCASE (98): +4 def, +12% elite/boss dmg
	var elite_before := g.elite_boss_damage_scale()
	assert(g.buy(Item.BRIEFCASE))
	assert(g.defense() == base_def + 7 and g.elite_boss_damage_scale() > elite_before + 0.11)
	# THICK_MASK (99): +5 def, -40% hurt heat loss
	var heat_loss_before := g.hurt_heat_loss()
	assert(g.buy(Item.THICK_MASK))
	assert(g.defense() == base_def + 12 and g.hurt_heat_loss() < heat_loss_before * 0.65)
	# PADDED_OVERALLS (100): +4 def, +25 max_hp, -4% speed
	var spd_before := g.speed()
	assert(g.buy(Item.PADDED_OVERALLS))
	assert(g.defense() == base_def + 16 and g.max_hp() == base_hp + 40 and g.speed() < spd_before)
	# FAN_WALL_BADGE (101): +3 def + IKUN synergy bonus
	assert(g.buy(Item.FAN_WALL_BADGE))
	assert(g.defense() >= base_def + 20)
	# TEMPERED_GLASS (102): unique, +6 def, +1 shield cap
	var shield_before := g.max_shield_charges()
	assert(g.buy(Item.TEMPERED_GLASS) and not g.buy(Item.TEMPERED_GLASS))
	assert(g.max_shield_charges() == shield_before + 1)
	# GOLDEN_BELL (103): +8 def, +35 max_hp, +8% dash cd
	var cd_before := g.cooldown()
	assert(g.buy(Item.GOLDEN_BELL))
	assert(g.max_hp() == base_hp + 75 and g.cooldown() > cd_before)
	# PR_ROD (104): +5 def, +6% crit, drops 2 corn on hit
	var crit_before := g.crit_rate()
	assert(g.buy(Item.PR_ROD))
	assert(g.crit_rate() > crit_before + 0.05)

	# IRON_SKIN talent (56): +3 def, +15 max_hp
	var def_pre_t := g.defense()
	var hp_pre_t := g.max_hp()
	assert(g.learn_talent(Talent.IRON_SKIN))
	assert(g.defense() == def_pre_t + 3 and g.max_hp() == hp_pre_t + 15)

	# 4. Player defense actually reduces incoming damage, PR_ROD drops corn on hit
	var soft := Game.new(33, Heroes.Id.ROCKER) # 0 def
	soft.invincible = 0.0
	soft._hurt(20)
	var soft_dmg := soft.last_hurt_damage

	var tank := Game.new(33, Heroes.Id.TRAINEE)
	tank.shopping = true
	tank.money = 5000
	tank.buy(Item.GOLDEN_BELL)
	tank.buy(Item.GOLDEN_BELL)
	tank.buy(Item.PR_ROD)
	tank.invincible = 0.0
	tank.drops.clear()
	tank._hurt(20)
	var tank_dmg := tank.last_hurt_damage
	assert(tank_dmg < soft_dmg and tank_dmg >= 1, "High defense must reduce incoming damage (%d vs %d)" % [tank_dmg, soft_dmg])
	assert(tank.drops.size() == 2, "PR_ROD must drop 2 corn on hit")

	# 5. Monster ATK & DEF scale with stage, elite, and danger; monster defense mitigates weapon damage
	var e_early := Game.new(44)
	e_early._spawn(Foes.Kind.PURPLE)
	e_early._spawn(Foes.Kind.TANK)
	var fodder = e_early.enemies[0]
	var armored = e_early.enemies[1]
	assert(armored.defense > fodder.defense and armored.atk > fodder.atk, "Armored enemy should have higher ATK & DEF")
	var e_late := Game.new(44, 0, 2)
	e_late.stage = 18
	e_late._spawn(Foes.Kind.TANK)
	var late_tank = e_late.enemies[0]
	assert(late_tank.atk > armored.atk and late_tank.defense > armored.defense, "Stage & danger should scale enemy ATK & DEF")
	e_late._promote(late_tank, Game.Affix.RAGE)
	assert(late_tank.defense >= Foes.BASE_DEF[Foes.Kind.TANK] + 3, "Elite promotion increases defense")

	# Weapon damage against armored enemy is lower than against 0-def enemy
	var combat := Game.new(88)
	combat._spawn(Foes.Kind.PURPLE)
	combat._spawn(Foes.Kind.TANK)
	var d0 = combat.enemies[0]
	var d1 = combat.enemies[1]
	d0.defense = 0; d0.life = 1000; d0.max_life = 1000
	d1.defense = 20; d1.life = 1000; d1.max_life = 1000
	combat._apply_damage(d0, Item.BASKETBALL, 20, false, 0.0, false)
	combat._apply_damage(d1, Item.BASKETBALL, 20, false, 0.0, false)
	assert(1000 - d0.life == 20 and 1000 - d1.life == 10, "Enemy defense should halve damage at 20 DEF")
	# Crit pierces 35% of enemy defense
	d1.life = 1000
	combat._apply_damage(d1, Item.BASKETBALL, 20, true, 0.0, false)
	assert(1000 - d1.life > 10, "Crit should pierce 35% enemy defense")

	print("PASS: defense_hp (all heroes HP/DEF, mitigate, 8 defense accessories + IRON_SKIN, enemy ATK/DEF & armor pierce)")
	quit()
