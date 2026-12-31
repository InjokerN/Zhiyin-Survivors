extends SceneTree

const Game := preload("res://scripts/match.gd")
const Item := Game.Item
const Talent := Game.Talent
const DT := 1.0 / 60.0

func _initialize() -> void:
	_shop_and_stage()
	_damage_chain()
	_bounce_deadline()
	_precision_talent()
	print("PASS: evolution requirements, slot and gold accounting, sale lock, stage persistence, golden hit order, criticals, damage cap and deadline")
	quit()

func _shop_and_stage() -> void:
	var game := Game.new(20)
	game.money = 76
	assert(not game.can_evolve() and not game.evolve())
	game.shopping = true
	assert(not game.evolve())
	assert(game.buy(Item.BASKETBALL) and game.buy(Item.BASKETBALL))
	assert(not game.evolve())
	assert(game.buy(Item.NECKLACE))
	game.gear[Item.PADDLE] = 1
	game.gear[Item.SHUTTLECOCK] = 1
	game.gear[Item.SNEAKERS] = 1
	game.gear[Item.HOOP] = 1
	game.gear[Item.AMP] = 1
	game.gear[Item.BAND] = 1
	assert(game.money == 0 and game.can_evolve() and game.evolve())
	assert(game.golden_ball and game.owned_slots(game.WEAPON_IDS) == game.WEAPON_SLOTS)
	assert(game.owned_slots(game.ACCESSORY_IDS) == 3)
	assert(game.gear[Item.NECKLACE] == 0)
	var sy := game.weapon_synergies(Item.BASKETBALL)
	assert(sy.size() == 2 and sy.has(game.Catalog.synergy_of(Item.BASKETBALL)) and sy.has(game.Catalog.synergy_of(Item.NECKLACE)))
	assert(not game.evolve() and not game.sell(Item.BASKETBALL) and game.money == 0)
	game.money = 100
	assert(game.buy(Item.NECKLACE) and game.sell(Item.NECKLACE) and game.gear[Item.NECKLACE] == 0)
	assert(game.can_sell(Item.SNEAKERS) and game.sell(Item.SNEAKERS))
	game.next_stage()
	assert(game.stage == 1 and game.golden_ball and game.gear[Item.NECKLACE] == 0)
	game._finish()
	assert(game.shopping and not game.evolve() and not game.sell(Item.NECKLACE))
	game.next_stage()
	assert(game.stage == 2 and game.golden_ball)
	game._fire(Item.BASKETBALL,game.player,Vector2.RIGHT)
	assert(game.shots[0].id == Item.BASKETBALL and game.shots[0].golden)

func _damage_chain() -> void:
	var game := _evolved_game()
	game.gear[Item.SUNGLASSES] = 1
	game.ranks[Talent.CRIT] = 2
	game.income(13)
	var targets: Array[Game.Chick] = []
	for i in 9:
		targets.append(_target(game,Vector2(150+i*65,350)))
	game.rng.seed = 92026
	var oracle := RandomNumberGenerator.new()
	oracle.seed = game.rng.seed
	game._fire(Item.BASKETBALL,Vector2(90,350),Vector2.RIGHT)
	var shot := game.shots[0]
	for frame in 120:
		game._projectiles(DT)
		if game.shots.is_empty():
			break
	assert(game.shots.is_empty() and shot.hit == targets)
	var crits := 0
	var sum_damage := 0
	for i in targets.size():
		var crit := oracle.randf() < game.crit_rate()
		crits += int(crit)
		var expected := roundi(22.0*(1.0+minf(0.15*i,0.9))*(2.5 if crit else 1.0))
		assert(targets[i].hits == 1 and targets[i].life == 200-expected)
		sum_damage += expected
	assert(crits > 0 and crits < targets.size() and game.crit_count == crits)
	assert(game.hit_count == targets.size() and game.damage_done[Item.BASKETBALL] == sum_damage)
	assert(game.impact_weapon_id == Item.BASKETBALL)
	assert(game.damage_done[Item.SHUTTLECOCK] == 0)

func _bounce_deadline() -> void:
	var game := _evolved_game()
	var first := _target(game,Vector2(120,100))
	var next := _target(game,Vector2(200,100))
	game._fire(Item.BASKETBALL,Vector2(100,100),Vector2.RIGHT)
	var shot := game.shots[0]
	game._projectiles(DT)
	assert(first.hits == 1 and shot.bounce_left == 1.5 and shot.bounce_target == next)
	next.pos = Vector2(1300,710)
	for i in 89:
		game._projectiles(DT)
	assert(game.shots.size() == 1 and next.hits == 0)
	next.pos = shot.pos
	game._projectiles(DT)
	assert(game.shots.is_empty() and next.hits == 0)

func _precision_talent() -> void:
	for rank in 3:
		var game:=_evolved_game()
		game.ranks[Talent.BOUNCE]=rank
		assert(game.bounce_reach()==145+25*rank)
		assert(game.trait_description(Talent.BOUNCE).contains("+25"))
		_target(game,Vector2(120,100))
		var far:=_target(game,Vector2(275,100))
		game._fire(Item.BASKETBALL,Vector2(100,100),Vector2.RIGHT)
		for frame in 30: game._projectiles(DT)
		assert(far.hits==int(rank>0))
	var normal:=Game.new(10)
	normal.ranks[Talent.BOUNCE]=2
	assert(normal.bounce_reach()==145 and normal.trait_description(Talent.BOUNCE).contains("次数"))

func _evolved_game() -> Game:
	# Baseline without the trainee's extra bounce. Check that bonus in heroes.gd.
	var game := Game.new(33,Game.Heroes.Id.ROCKER)
	game.gear.fill(0)
	game.graphics = false
	game.shopping = true
	game.gear[Item.BASKETBALL] = 3
	game.gear[Item.NECKLACE] = 1
	assert(game.evolve())
	game.next_stage()
	game.props.items.clear() # controlled shot trajectories, collisions covered by props.gd
	return game

func _target(game: Game, position: Vector2) -> Game.Chick:
	var enemy := Game.Chick.new()
	enemy.kind = 0
	enemy.pos = position
	enemy.life = 200
	enemy.max_life = 200
	game.enemies.append(enemy)
	return enemy
