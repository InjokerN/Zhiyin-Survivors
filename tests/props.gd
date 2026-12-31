extends SceneTree

const MatchSim := preload("res://scripts/match.gd")
const Props := preload("res://scripts/stage_props.gd")

func _initialize() -> void:
	var kinds := {}
	var patterns := {}
	for seed_id in 100:
		var game := _game(seed_id%25,seed_id)
		var twin := _game(seed_id%25,seed_id)
		assert(game.props.items.size() == twin.props.items.size() and game.props.items.size()>=9)
		var distinct := {}
		for i in game.props.items.size():
			var first: Props.Prop = game.props.items[i]
			var second: Props.Prop = twin.props.items[i]
			assert(first.kind == second.kind and first.pos == second.pos and first.phase == second.phase)
			assert(Rect2(game.PLAY_MIN,game.PLAY_MAX-game.PLAY_MIN).has_point(first.pos))
			assert(first.kind in Props.SOLID)
			distinct[first.kind] = true
			kinds[first.kind] = true
			first.used = true
			assert(game.props.free_at(first.pos,first.radius+100,153 if first.kind==&"truck" else 0))
			first.used = false
		assert(distinct.size()>=2 and game.props.free_at(game.WORLD_CENTER,180))
		patterns[game.props.items[0].pos] = true
	assert(patterns.size()==100 and kinds.size()==9)

	var village := _with(0,[&"crate"])
	assert(village.props.basketball_multiplier(village.WORLD_CENTER) == 1.0)
	assert(village.props.amp_multiplier(village.WORLD_CENTER) == 1.0)
	assert(village.props.speed_boost_factor() == 1.0)
	var crate := _prop(village,&"crate")
	var before_crate := crate.pos + Vector2(60,0)
	assert(village.props.adjust_move(village,before_crate,crate.pos,0.1) == before_crate)
	village.dash_left = 0.2
	assert(village.props.adjust_move(village,before_crate,crate.pos,0.1) == before_crate)
	assert(not crate.used and crate.target.life==crate.target.max_life-45)
	village._apply_damage(crate.target,-1,crate.target.life,false,0.0,false)
	assert(crate.used and village.drops.size() == 3)

	var market := _with(5,[&"crate",&"truck"])
	var truck := _prop(market,&"truck")
	market.props.step(market,1.0)
	assert(truck.pos != truck.origin)
	var shot := MatchSim.Shot.new()
	var market_crate := _prop(market,&"crate")
	shot.id = market.ENEMY_PEA_ID
	assert(market.props.projectile_blocked(market,shot,market_crate.pos-Vector2(40,0),market_crate.pos+Vector2(40,0)))
	assert(not market_crate.used)
	shot.id = market.Item.BASKETBALL
	assert(market.props.projectile_blocked(market,shot,market_crate.pos-Vector2(40,0),market_crate.pos+Vector2(40,0)))
	assert(not market_crate.used and market_crate.target.life<market_crate.target.max_life)
	market._apply_damage(market_crate.target,-1,market_crate.target.life,false,0.0,false)
	assert(market_crate.used)

	var carpet := _with(15,[&"barrier"])
	var fence := _prop(carpet,&"barrier")
	shot.id = carpet.ENEMY_PEA_ID
	assert(carpet.props.projectile_blocked(carpet,shot,fence.pos-Vector2(60,0),fence.pos+Vector2(60,0)))
	assert(not fence.used)

	_test_undercover()
	_test_cleanup()
	print("PASS: props (100 seeded layouts, 9 prop types, crate break/truck/barrier, undercover hits/Pose/escape, cleanup)")
	quit(0)

func _with(stage: int, required: Array) -> MatchSim:
	for i in 100:
		var game := _game(stage,i)
		if required.all(func(kind): return _prop(game,kind)!=null): return game
	assert(false)
	return null

func _game(stage: int, seed_value := 237) -> MatchSim:
	var game := MatchSim.new(seed_value)
	game.graphics = false
	game.stage = stage
	game._prepare_waves()
	game.enemies.clear()
	return game

func _prop(game: MatchSim, kind: StringName) -> Props.Prop:
	for prop in game.props.items:
		if prop.kind == kind: return prop
	return null

func _enemy(game: MatchSim, point: Vector2) -> MatchSim.Chick:
	var e := MatchSim.Chick.new()
	e.kind = game.Kind.PURPLE
	e.pos = point
	e.life = 40
	e.max_life = 40
	e.speed = 100.0
	game.enemies.append(e)
	return e

func _test_hazard(game: MatchSim, kind: StringName) -> void:
	var prop := _prop(game,kind)
	prop.phase = 0.0
	game.player = prop.pos
	game.props.clock = 1.0
	game.invincible = 0
	game.props.step(game,0.1)
	assert(not prop.warning and not prop.active and game.hp == 5)
	game.props.clock = 2.9
	game.props.step(game,0.1)
	assert(prop.warning and not prop.active and game.hp == 5)
	game.props.clock = 3.8
	game.props.step(game,0.1)
	assert(not prop.warning and prop.active and game.hp == 4)

func _test_undercover() -> void:
	var game := _game(0,238)
	assert(game.props.undercover_spawn == 15)
	var twin := _game(0,238)
	assert(twin.props.undercover_spawn == game.props.undercover_spawn)
	var revealed: MatchSim.Chick
	for i in game.props.undercover_spawn + 5:
		var enemy := _enemy(game,game.player+Vector2(40,0))
		game.props.consider_spawn(enemy)
		if enemy.undercover:
			assert(revealed == null)
			revealed = enemy
	assert(revealed != null and not revealed.undercover_revealed)
	game.invincible = 0.0
	game._advance(revealed,0.1)
	assert(game.hp == game.max_hp())
	game._apply_damage(revealed,-1,500,false,0.0,false)
	assert(revealed.life == 40 and revealed.undercover_hits == 1 and not revealed.undercover_revealed)
	game._apply_damage(revealed,-1,500,false,0.0,false)
	assert(revealed.undercover_revealed and game.drops.size() == 12)
	game._apply_damage(revealed,-1,500,false,0.0,false)
	assert(game.drops.size() == 12)
	assert(game.drops.all(func(d): return d.amount==2))
	game.enemies.assign([revealed])
	assert(game._nearest(game.player,500)==null)
	var poser := _enemy(twin,twin.player+Vector2(80,0))
	poser.undercover = true
	twin.step(1.0/60.0,Vector2.ZERO,false,true)
	assert(poser.undercover_revealed and twin.drops.size() >= 12)
	poser.pos = twin.PLAY_MAX+Vector2(12,0)
	twin.step(0.1,Vector2.ZERO,false)
	assert(not twin.enemies.has(poser))

func _test_cleanup() -> void:
	var game := _with(0,[&"crate"])
	_prop(game,&"crate").used = true
	game.props.clock = 5.0
	game._finish()
	assert(game.props.items.is_empty())
	game.next_stage()
	assert(game.props.stage == 1 and game.props.clock == 0.0 and game.props.items.all(func(p): return not p.used))
	var restart := _game(0)
	assert(restart.props.stage == 0 and restart.props.clock == 0.0 and restart.props.spawn_count == 0)
