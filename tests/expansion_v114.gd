extends SceneTree

const MatchSim := preload("res://scripts/match.gd")
const Catalog := MatchSim.Catalog
const Heroes := MatchSim.Heroes
const Id := Heroes.Id
const Venues := preload("res://scripts/venues.gd")
const Relics := preload("res://scripts/relic_catalog.gd")
const Profile := preload("res://scripts/profile.gd")
const Icons := preload("res://scripts/gear_icons.gd")
const Foes := preload("res://scripts/enemy_catalog.gd")
const DT := 1.0 / 60.0

func _initialize() -> void:
	# 1. Scale verification for v1.14.0
	assert(Heroes.NAMES.size() == 13, "Expected 13 heroes")
	assert(Venues.NAMES.size() == 13, "Expected 13 venues")
	assert(Catalog.WEAPON_IDS.size() == 103, "Expected 103 weapons")
	assert(Catalog.RECIPES.size() == 90, "Expected 90 evolutions")
	assert(Catalog.ACCESSORY_IDS.size() == 175, "Expected 175 accessories")
	assert(Catalog.TRAITS.size() == 112 and Catalog.TRAIT_ICONS.size() == 112, "Expected 112 talents")
	assert(Relics.RELICS.size() == 24, "Expected 24 relics")
	assert(Profile.ACHIEVEMENTS.size() == 39, "Expected 39 achievements")
	var ev_check := MatchSim.new(1140)
	assert(ev_check.events.EVENTS.size() == 40, "Expected 40 events")
	for id in range(216, 281):
		assert(Icons.ICONS.has(id), "Missing SVG icon for item %d" % id)

	# 2. Verify new hero passives & venues
	var alch := MatchSim.new(1141)
	alch.graphics = false
	Heroes.equip(alch, Id.ALCHEMIST)
	alch._spawn(Foes.Kind.PURPLE)
	var e_alch := alch.enemies[0]
	e_alch.pos = alch.player + Vector2(80, 0)
	Venues.reward(alch, Id.ALCHEMIST, alch.player)
	assert(e_alch.burn >= 2.9, "ALCHEMIST venue should burn nearby enemy")

	var dj := MatchSim.new(1142)
	dj.graphics = false
	Heroes.equip(dj, Id.DJ)
	dj.attack_counter = 2
	assert(dj.next_beat_scale() > 1.0, "DJ should trigger beat bonus on every 3rd attack")
	var base_heat: float = dj.hype.heat
	dj._spawn(Foes.Kind.PURPLE)
	var e_dj := dj.enemies[0]
	e_dj.pos = dj.player + Vector2(80, 0)
	e_dj.life = 200
	Venues.reward(dj, Id.DJ, dj.player)
	assert(e_dj.life < 200 and dj.hype.heat >= base_heat, "DJ venue should shock enemy and add heat")

	var mar := MatchSim.new(1143)
	mar.graphics = false
	Heroes.equip(mar, Id.MARSHAL)
	mar.shield_charges = 0
	for _i in 14:
		mar.passive.attack(mar)
	assert(mar.shield_charges == 1, "MARSHAL should gain 1 shield after 14 attacks")
	mar._spawn(Foes.Kind.PURPLE)
	var e_mar := mar.enemies[0]
	e_mar.pos = mar.player + Vector2(80, 0)
	Venues.reward(mar, Id.MARSHAL, mar.player)
	assert(e_mar.fragile >= 2.9, "MARSHAL venue should mark enemy fragile")

	# 3. Verify stun & burn regression checks
	var reg := MatchSim.new(1144)
	reg.graphics = false
	reg._spawn(Foes.Kind.PURPLE)
	var e_reg := reg.enemies[0]
	e_reg.life = 500
	e_reg.max_life = 500
	e_reg.stun = 0.9
	reg._apply_damage(e_reg, 0, 10, false, 0.0, false)
	assert(e_reg.stun > 0.5, "Long stun must not be overwritten by 0.14s hit stun")
	e_reg.burn = 2.5
	e_reg.burn_tick = 0.01
	e_reg.burn_source = 0
	reg.gear[Catalog.Item.FIRE] = 5
	reg._apply_damage(e_reg, 0, 5, false, 0.0, true)
	assert(e_reg.burn > 2.0, "Long burn must not be shortened by Item.FIRE hit")
	reg.knee_charged = true
	reg.gold_charged = true
	reg._passives(0.05, false)
	assert(reg.knee_charged and reg.gold_charged, "Background burn tick must not consume knee_charged/gold_charged")
	reg.gear[Catalog.Item.TALLOW_BRICK] = 3
	var total_txt: String = reg._accessory_total_text(Catalog.Item.TALLOW_BRICK, 3)
	assert("60%" in total_txt and "72%" in total_txt, "TALLOW_BRICK x3 total text mismatch: " + total_txt)

	print("PASS: expansion_v114")
	quit(0)
