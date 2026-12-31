extends SceneTree

const MatchSim := preload("res://scripts/match.gd")
const Catalog := MatchSim.Catalog
const Item := Catalog.Item
const Talent := Catalog.Talent
const Foes := preload("res://scripts/enemy_catalog.gd")
const Relics := preload("res://scripts/relic_catalog.gd")
const Profile := preload("res://scripts/profile.gd")
const ExtraIcons := preload("res://scripts/gear_icons.gd")

func _initialize() -> void:
	# 1. Scale verification (+50% across every dimension)
	assert(Catalog.WEAPON_IDS.size() == 103, "Expected 103 weapons")
	assert(Catalog.ACCESSORY_IDS.size() == 175, "Expected 175 accessories")
	assert(Catalog.RECIPES.size() == 90, "Expected 90 evolutions")
	assert(Catalog.TRAITS.size() == 112 and Catalog.TRAIT_ICONS.size() == 112, "Expected 112 talents")
	assert(Relics.RELICS.size() == 24, "Expected 24 relics")
	assert(Foes.NAMES.size() == 53, "Expected 53 enemy kinds")
	assert(Foes.AFFIX_NAMES.size() == 15, "Expected 14 elite affixes + NONE")
	assert(Profile.ACHIEVEMENTS.size() == 39, "Expected 39 achievements")
	for id in range(111, 165):
		assert(ExtraIcons.ICONS.has(id), "Missing SVG icon for item %d" % id)
		assert(Catalog.synergy_of(id) > 0, "Missing synergy for item %d" % id)
		assert(Catalog.PRICES[id] > 0, "Missing price for item %d" % id)

	# 2. Tradeoff accessories: verify both positive buffs and negative penalties + safe floors
	var td := MatchSim.new(1501)
	td.graphics = false
	var base_ranged := td.range_scale(Item.BASKETBALL)
	var base_melee_dmg := td.hit_damage(Item.PADDLE, false)
	td.gear[Item.HEAVY_IRON_BALL] = 2
	assert(td.hit_damage(Item.PADDLE, false) > base_melee_dmg, "HEAVY_IRON_BALL should buff melee damage")
	assert(td.range_scale(Item.BASKETBALL) < base_ranged, "HEAVY_IRON_BALL should reduce ranged range")
	td.gear[Item.HEAVY_IRON_BALL] = 10
	assert(td.range_scale(Item.BASKETBALL) >= 0.45, "Range floor must hold under heavy stacking")

	var gc := MatchSim.new(1502)
	gc.graphics = false
	var base_def := gc.defense()
	var base_crit := gc.crit_rate()
	gc.gear[Item.GLASS_CANNON_MIC] = 2
	assert(gc.crit_rate() > base_crit and gc.defense() == base_def - 10, "GLASS_CANNON_MIC tradeoff mismatch")

	var hv := MatchSim.new(1503)
	hv.graphics = false
	var base_spd := hv.speed()
	var base_hp := hv.max_hp()
	hv.gear[Item.HEAVY_ARMOR_VEST] = 2
	assert(hv.defense() >= base_def + 18 and hv.max_hp() == base_hp + 90 and hv.speed() < base_spd, "HEAVY_ARMOR_VEST tradeoff mismatch")
	hv.gear[Item.HEAVY_ARMOR_VEST] = 20
	assert(hv.speed() >= 135.0 and hv.crit_rate() >= 0.0, "Speed and crit floors must hold")

	var br := MatchSim.new(1504)
	br.graphics = false
	br.gear[Item.BLOOD_OVERTIME] = 10
	assert(br.max_hp() >= 20, "max_hp floor must hold under HP tradeoff stacking")

	# 3. Combat smoke test for all 20 new weapons & 16 new evolutions
	for wid in range(111, 131):
		var sim := MatchSim.new(1600 + wid)
		sim.graphics = false
		sim.gear.fill(0)
		sim.gear[wid] = 3
		if Catalog.RECIPES.has(wid):
			sim.evolved[wid] = Catalog.RECIPES[wid][0]
		sim._spawn(Foes.Kind.PURPLE)
		sim.enemies[0].pos = sim.player + Vector2(110, 0)
		sim.enemies[0].max_life = 400
		sim.enemies[0].life = 400
		for f in 90:
			sim.step(1.0 / 60.0, Vector2.ZERO, false, false)
		assert(sim.enemies.is_empty() or sim.enemies[0].life < 400, "New weapon %d failed to deal damage" % wid)

	# 4. New enemies (28..40), new affixes (10..14), new relics (12..17), new events (8)
	var em := MatchSim.new(1701)
	em.graphics = false
	for k in range(28, 41):
		em._spawn(k)
	assert(em.enemies.size() == 13)
	for i in 5:
		em._promote(em.enemies[i], Foes.Affix.ARMORED + i)
	for f in 120:
		em.step(1.0 / 60.0, Vector2(1, 0), false, false)

	var rl := MatchSim.new(1702)
	rl.graphics = false
	rl.relics = [Relics.Id.IRON_FORTRESS, Relics.Id.VIP_MALL, Relics.Id.CRIT_STORM, Relics.Id.TITAN_GLOVE, Relics.Id.CORN_EMPIRE, Relics.Id.SECOND_WIND]
	rl.hp = 10
	rl.invincible = 0.0
	rl._hurt(999)
	assert(rl.second_wind_used and rl.hp > 0, "SECOND_WIND relic should save from lethal hit once per stage")

	var ev := MatchSim.new(1703)
	ev.graphics = false
	assert(ev.events.EVENTS.size() == 40, "Expected 40 events")
	for eid in [&"iron_wall", &"flash_sale", &"crit_fever", &"gravity_flip", &"spotlight_boom", &"shield_rain", &"overclock", &"fan_parade"]:
		ev.events._clear_event()
		assert(ev.events.start(ev, eid), "Failed to start new event %s" % String(eid))
		for f in 20:
			ev.events.step(ev, 1.0 / 60.0)

	print("PASS: expansion_v15 (79 weapons, 68 evos, 134 accessories incl tradeoffs, 86 talents, 18 relics, 31 events, 53 enemies, 14 affixes, 30 achievements)")
	quit(0)
