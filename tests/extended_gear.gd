extends SceneTree

const Game := preload("res://scripts/match.gd")
const Catalog := Game.Catalog
const Item := Catalog.Item
const Motion := preload("res://scripts/motion.gd")
const DT := 1.0 / 60.0

func _foe(g: Game, offset: Vector2, life := 500, kind := Game.Kind.RED) -> Game.Chick:
	g._spawn(kind)
	var e := g.enemies.back() as Game.Chick
	e.pos = g.player + offset
	e.max_life = life
	e.life = life
	return e

func _initialize() -> void:
	# 1. Verify all 8 extended icons rasterize in Motion
	var motion := Motion.new()
	for id in [Item.ROPE, Item.DUNK_HOOP, Item.REPORT, Item.STATEMENT, Item.HOURGLASS, Item.HYPE_BODY, Item.BADGE, Item.LIGHTBOARD]:
		var clip := "item" + str(id)
		assert(motion.has_animation(clip) and motion.get_frame_texture(clip, 0) != null, "Missing icon: " + clip)

	# 2. Verify all 4 new weapons deal real damage & trigger unique behaviors
	# ROPE: moving bonus +25%
	var g1 := Game.new(501)
	g1.graphics = false
	g1.gear.fill(0)
	g1.gear[Item.ROPE] = 1
	g1.cds.fill(0.0)
	var e1 := _foe(g1, Vector2(70, 0), 500)
	g1.moving = false
	g1._attack(DT)
	var dmg_still := 500 - e1.life
	e1.life = 500
	g1.cds[Item.ROPE] = 0.0
	g1.moving = true
	g1._attack(DT)
	var dmg_move := 500 - e1.life
	assert(dmg_still > 0 and dmg_move > dmg_still, "ROPE should hit harder while moving")

	# DUNK_HOOP: pulls & roots enemy
	var g2 := Game.new(502)
	g2.graphics = false
	g2.gear.fill(0)
	g2.gear[Item.DUNK_HOOP] = 1
	g2.cds.fill(0.0)
	var e2 := _foe(g2, Vector2(120, 0), 500)
	var e2b := _foe(g2, Vector2(170, 0), 500)
	g2._attack(DT)
	assert(e2.life < 500 and e2.frozen >= 0.7 and e2b.pos.x < g2.player.x + 170.0, "DUNK_HOOP should root and pull")

	# REPORT: targeted shot interrupts rush and freezes
	var g3 := Game.new(503)
	g3.graphics = false
	g3.gear.fill(0)
	g3.gear[Item.REPORT] = 1
	g3.cds.fill(0.0)
	var e3 := _foe(g3, Vector2(110, 0), 500)
	e3.rush = 0.9
	g3._attack(DT)
	assert(g3.shots.size() == 1 and g3.shots[0].id == Item.REPORT)
	for i in 20: g3._projectiles(DT)
	assert(e3.life < 500 and e3.rush == 0.0 and e3.frozen > 0.0, "REPORT should interrupt rush and stun")

	# STATEMENT: clears nearby enemy projectiles and deflects heat
	var g4 := Game.new(504)
	g4.graphics = false
	g4.gear.fill(0)
	g4.gear[Item.STATEMENT] = 1
	g4.cds.fill(0.0)
	g4._fire(g4.ENEMY_PEA_ID, g4.player + Vector2(60, 0), Vector2.LEFT)
	var heat0 := g4.hype.heat
	g4._attack(DT)
	assert(g4.shots.is_empty() and g4.hype.heat > heat0, "STATEMENT should clear enemy shots and gain deflect heat")

	# 3. Verify all 4 new accessories & tooltips
	var g := Game.new(505)
	g.graphics = false
	g.shopping = true
	g.money = 1000
	var cd0 := g.pose_cooldown()
	var hs0 := g.haste()
	assert(g.buy(Item.HOURGLASS))
	assert(g.pose_cooldown() < cd0 and g.haste() > hs0)
	var hg0 := g.heat_gain_scale()
	var hl0 := g.hurt_heat_loss()
	assert(g.buy(Item.HYPE_BODY))
	assert(g.heat_gain_scale() > hg0 and g.hurt_heat_loss() < hl0)
	var pw0 := g.power()
	var sp0 := g.speed()
	assert(g.buy(Item.BADGE))
	assert(g.power() > pw0 and g.speed() > sp0)
	var cb0 := g.convert_bonus()
	var sr0 := g.spotlight_radius()
	assert(g.buy(Item.LIGHTBOARD))
	assert(g.convert_bonus() > cb0 and g.spotlight_radius() > sr0)
	for id in [Item.HOURGLASS, Item.HYPE_BODY, Item.BADGE, Item.LIGHTBOARD]:
		var tip := g.item_tooltip(id)
		assert(not tip.is_empty() and tip.lines.size() >= 2)

	print("PASS: extended_gear (4 new weapons, 4 new accessories, icons, combat & tooltips)")
	quit()
