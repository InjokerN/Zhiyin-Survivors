extends SceneTree

const Game := preload("res://scripts/match.gd")
const Props := preload("res://scripts/stage_props.gd")
const Item := Game.Item

func _initialize() -> void:
	_economy()
	_waves()
	_scenery()
	_weapons()
	print("PASS: difficulty (25 waves, 5 bosses, %d solids, economy and weapon hits)"%Props.SOLID.size())
	quit()

func _economy() -> void:
	var g := Game.new(112)
	assert(g.price(Item.PADDLE)==24 and g.price(Item.SUNGLASSES)==22)
	assert(g.price(Item.BASKETBALL)==20)
	var other := Game.new(112,9)
	assert(other.shop.offer_price(other,Item.BASKETBALL)==2)
	for id in g.TRAITS.size():
		assert(g.shop.talent_price(g,id)==[36,56,84][g.TRAITS[id][3]])
	var last := 0
	for lv in range(2,101):
		var delta := g.xp_for_level(lv)-g.xp_for_level(lv-1)
		assert(delta>last)
		last = delta
	assert(g.xp_for_level(2)==12 and g.xp_for_level(10)==684)

func _waves() -> void:
	var counts := []
	for stage in 25:
		var g := Game.new(112)
		g.stage = stage
		g._prepare_waves()
		assert(g.spawn_times.size()==g.spawn_queue.size())
		assert(counts.is_empty() or g.spawn_queue.size()>counts.back())
		counts.append(g.spawn_queue.size())
		g._summon(0,g.player)
		assert(is_equal_approx(g.enemies[0].defense,1.2*(g.Foes.BASE_DEF[0]+floori(stage/6.0))))
		if stage%5!=4: continue
		var act := floori(stage/5.0)
		g._enter_guard()
		assert(g.boss.life==[1620,4320,7800,12880,21750][act])
		assert(is_equal_approx(g.boss.defense,[5.4,8.4,10.4,12.6,16.5][act]))
		assert(g.boss.atk==[27,41,53,67,82][act])
	print("Planned enemies ",counts)

func _scenery() -> void:
	var seen := {}
	for hero in Game.Heroes.NAMES.size():
		for stage in [0,6,12,18,24]:
			var g := Game.new(112+stage,hero)
			g.stage = stage
			g._prepare_waves()
			for prop in g.props.items:
				var e: Game.Chick = prop.target
				assert(e.life==Props.durability(prop.kind,stage) and e.life>=120)
				assert(e.obstacle_radius==prop.radius and e not in g.enemies)
				assert(g.weapon_target(prop.pos,1)==e)
				g._damage(e,Item.BASKETBALL)
				assert(not prop.used and e.life>0 and e.life<e.max_life and prop.hit_flash>0)
				g._apply_damage(e,-1,e.life,false,0.0,false)
				assert(prop.used and e.life==0 and e not in g.weapon_targets())
				assert(g.weapon_target(prop.pos,1)==null)
				seen[prop.kind] = true
			assert(g.score==0 and g.xp==0 and g.combo==0)
	for kind in Props.SOLID: assert(seen.has(kind))

func _weapons() -> void:
	var g := Game.new(112)
	var prop := g.props.items[0]
	g.player = prop.pos-Vector2(90,0)
	g.cds[Item.BASKETBALL] = 0
	g._attack(0.02)
	assert(not g.shots.is_empty())
	for i in 20: g._projectiles(1.0/60)
	assert(prop.target.hits==1 and not prop.used)
	g._summon(0,g.player-Vector2(105,0))
	var foe := g.enemies[0]
	assert(g.weapon_target(g.player,200)==foe)
	g._burst(g.player,150,Item.BASKETBALL,1.0,"ffcf37")
	assert(prop.target.hits==2 and foe.life<foe.max_life)
	g.enemies.clear()
	g.gear[Item.BASKETBALL] = 0
	g.gear[Item.PADDLE] = 1
	g.cds[Item.PADDLE] = 0
	g._attack(0.02)
	assert(prop.target.hits==3)

