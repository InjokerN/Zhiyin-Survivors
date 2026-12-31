extends SceneTree

const Game = preload("res://scripts/match.gd")
const Id = Game.Heroes.Id
const Item = Game.Item
const DT := 1.0 / 60.0

func foe(g: Game, offset: Vector2) -> Game.Chick:
	var e := Game.Chick.new()
	e.kind = Game.Kind.RED
	e.pos = g.player + offset
	e.life = 5000
	e.max_life = e.life
	g.enemies.append(e)
	return e

func starter(id: int, weapon: int, material: int) -> void:
	var g := Game.new(67, id)
	assert(g.hero_id == id and g.gear[weapon] == 1)
	assert(g.owned_slots(Game.WEAPON_IDS) == 1 and g.total_accessories() == 0)
	var e := foe(g, Vector2(80, 0))
	for i in 60: g.step(DT, Vector2.ZERO, false)
	assert(e.hits > 0 and g.damage_done[weapon] > 0)
	g._finish()
	g.money = 500
	assert(g.buy(weapon) and g.buy(weapon) and g.buy(material))
	var def_before := g.defense()
	assert(g.evolve(weapon) and g.gear[material] == 0 and g.hp <= g.max_hp())
	g.next_stage()
	assert(g.stage == 1 and g.hero_id == id and g.evolved.has(weapon))
	var second := foe(g, Vector2(75, 0))
	var before := g.damage_done[weapon]
	g._attack(DT)
	match weapon:
		Item.SPOTLIGHT_BEAM:
			assert(g.crit_count >= 1 and g.hype.heat >= 8)
		Item.IRON_SHOULDER:
			assert(g.defense() == def_before and g.defense() == 13 and g.max_hp() == 115)
			assert(g.hit_damage(weapon, false) == 29 + 6 * g.defense())
		Item.FAN_GLIDER:
			assert(g.shots.size() == 5)
			for i in 15: g._projectiles(DT)
			assert(g.hype.heat >= 10)
	assert(second.hits > 0 and g.damage_done[weapon] > before)

func photographer() -> void:
	var g := Game.new(41, Id.PHOTOGRAPHER)
	assert(g.hp == 85 and g.defense() == 0 and g.panel_stats().ranged_range == 120)
	assert(is_equal_approx(g.reach(Item.SPOTLIGHT_BEAM), 312.0))
	assert(g.projected_purchase(Item.SNIPER_MONO).panel_stats().ranged_range == 162)
	assert(g.range_scale(Item.CHUCK) == 1.0)
	# Disable random crits to compare both sides of the distance threshold in one beam.
	g.gear[Item.STAGE_EARPIECE] = 1
	var near := foe(g, Vector2(179, 0))
	var far := foe(g, Vector2(180, 0))
	g.cds.fill(0)
	g._attack(DT)
	assert(near.max_life - near.life == 18 and far.max_life - far.life == 25)
	var before := far.life
	g._damage(far, Item.CHUCK)
	assert(before - far.life == g.hit_damage(Item.CHUCK, false))

func stagehand() -> void:
	var g := Game.new(12, Id.STAGEHAND)
	assert(g.hp == 115 and g.defense() == 4 and is_equal_approx(g.speed(), 229.5))
	assert(g.shield_charges == 1 and g.max_shield_charges() == 2)
	assert(g.hit_damage(Item.IRON_SHOULDER, false) == 26)
	var near := foe(g, Vector2.ZERO)
	var far := foe(g, Vector2(280, 0))
	var fan := foe(g, Vector2(55, 0))
	fan.converted = true
	g.cds.fill(0)
	g._attack(DT)
	assert(near.hits == 1)
	g._hurt()
	assert(g.shield_charges == 0 and g.hp == 115 and near.pos.x > g.player.x)
	assert(fan.pos == g.player + Vector2(55, 0) and far.pos == g.player + Vector2(280, 0))
	g.invincible = 0.0
	g._hurt()
	assert(g.hp < 115)
	g._finish()
	g.ranks[Game.Talent.SHIELD_WALL] = 1
	g.gear[Item.KEVLAR_VEST] = 1
	g.next_stage()
	assert(g.shield_charges == 3 and g.max_shield_charges() == 3)

func pilot() -> void:
	var g := Game.new(13, Id.PILOT)
	assert(g.hp == 90 and is_equal_approx(g.speed(), 270.3))
	g.gear[Item.DRONE] = 1
	g.gear[Item.CHUCK] = 1
	g.cds.fill(1.0)
	g.turrets.append({"pos": g.player, "life": 9.0, "cd": 0.6, "gift": true})
	g.step(DT, Vector2.RIGHT, true)
	assert(is_equal_approx(g.cds[Item.FAN_GLIDER], 0.5 - DT))
	assert(is_equal_approx(g.cds[Item.DRONE], 0.5 - DT))
	assert(is_equal_approx(g.cds[Item.CHUCK], 1.0 - DT))
	assert(is_equal_approx(g.turrets[0].cd, 0.3 - DT))
	g.step(DT, Vector2.RIGHT, true)
	assert(is_equal_approx(g.cds[Item.FAN_GLIDER], 0.5 - 2 * DT))
	g.hype.add_heat(50.0, g)
	g.invincible = 0.0
	g._hurt()
	assert(g.hype.heat == 20.0 and g.hype.tier == 0)
	var flight := Game.new(13, Id.PILOT)
	var first := foe(flight, Vector2(100, 0))
	var next := foe(flight, Vector2(0, 140))
	flight.cds.fill(0)
	flight._attack(DT)
	assert(flight.shots.size() == 2)
	first.converted = true
	flight._projectiles(DT)
	assert(flight.shots[0].bounce_target == next)
	for i in 20: flight._projectiles(DT)
	assert(first.hits == 0 and next.hits == 2)

func first_stage(id: int, danger: int) -> void:
	var g := Game.new(17, id, danger)
	g.graphics = false
	for frame in 1600:
		if g.shopping or g.hp <= 0: break
		if not g.options.is_empty():
			g.choose(0)
			continue
		g.step(DT, Vector2.from_angle(g.elapsed * 0.85), frame % 160 == 0)
	assert(g.shopping and g.hp > 0 and g.damage_done[Game.Heroes.STARTERS[id]] > 0)
	print("stage1 id=", id, " danger=", danger, " hp=", g.hp, " kills=", g.score, " coins=", g.money)

func _initialize() -> void:
	starter(Id.PHOTOGRAPHER, Item.SPOTLIGHT_BEAM, Item.SPOTLIGHT_EGO)
	starter(Id.STAGEHAND, Item.IRON_SHOULDER, Item.HEAVY_ARMOR_VEST)
	starter(Id.PILOT, Item.FAN_GLIDER, Item.FAN_CONTRACT)
	photographer()
	stagehand()
	pilot()
	for id in [Id.PHOTOGRAPHER, Id.STAGEHAND, Id.PILOT]:
		for danger in [0, 5]: first_stage(id, danger)
	print("PASS: backstage_combat (3 starters, evolutions, passives, penalties and targeting)")
	quit()
