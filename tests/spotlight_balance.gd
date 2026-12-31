extends SceneTree

const Game = preload("res://scripts/match.gd")

func starters() -> void:
	for hero in Game.Heroes.STARTERS.size():
		var g := Game.new(42, hero)
		g.shopping = true
		g.money = 2000
		var id: int = Game.Heroes.STARTERS[hero]
		var other := 1 if id == 0 else 0
		assert(g.buy(other))
		for level in range(1,4):
			if level == 2: assert(g.buy(id))
			if level == 3:
				g.shop.enter_shop(g)
				g.shop.offers[0] = {"id":id,"tier":2,"locked":false,"sold":false}
				assert(g.shop.buy_offer(g,0))
			var cash := g.money
			assert(not g.can_sell(id) and not g.sell(id))
			assert(g.money == cash and g.gear[id] == level)
		if Game.Catalog.RECIPES.has(id):
			assert(g.buy(Game.Catalog.RECIPES[id][0]) and g.evolve(id))
			assert(not g.sell(id))
		var expected := g.money + g.refund(other)
		assert(g.sell(other) and g.money == expected)

func lottery() -> void:
	# Stage starts without a spotlight; rolls at 0.1%/sec and vanishes upon leaving after entering.
	var spawns := 0
	var g := Game.new(42)
	assert(not g.hype.has_spot and g.bounty.active_kind != g.bounty.Kind.SPOTLIGHT)
	for i in 30: assert(g.events._pick(false) != &"spotlight_boom")
	for sec in 20000:
		g.hype.step(g, 1.0)
		if g.hype.has_spot:
			spawns += 1
			assert(g.hype.spot_pos.distance_to(g.player) >= 215 and not g.hype.contains_player(g))
			var saved := g.player
			g.player = g.hype.spot_pos
			g.hype.step(g, 0.05)
			assert(g.hype.in_spotlight and g.hype.entered_spot)
			g.player = saved
			g.hype.step(g, 0.05)
			assert(not g.hype.has_spot and not g.hype.in_spotlight and not g.hype.entered_spot)
	assert(spawns >= 8 and spawns <= 40, "Expected ~20 spawns at 0.1%%/s over 20000s, got %d" % spawns)
	print("Spotlight 0.1%/s spawns=", spawns, "/20000s")

func _spawn_spot(g) -> void:
	g.hype.has_spot = true
	g.hype.entered_spot = false
	g.hype._place(g, true)

func pressure() -> void:
	var g := Game.new(42)
	_spawn_spot(g)
	for inside in [false,true,false]:
		if not g.hype.has_spot: _spawn_spot(g)
		g.player = g.hype.spot_pos if inside else g.hype.spot_pos + Vector2(160,0)
		g.hype.step(g,0.01)
		var factor := 1.5 if inside else 1.0
		var e := Game.Chick.new()
		e.pos = g.player + Vector2.LEFT * 330
		e.kind = Game.Kind.RED
		e.timer = 3.0
		e.speed = 100
		var before := e.pos
		g._advance(e,0.1)
		assert(absf(e.pos.distance_to(before)-factor*10.0)<0.01)
		for kind in Game.RANGED_ATTACKERS:
			e = Game.Chick.new()
			e.kind = kind
			e.pos = g.player + Vector2.LEFT * 240
			e.timer = 3.0
			g._advance(e,0.1)
			assert(is_equal_approx(e.timer,3.0-0.1*factor),str(kind))
		var clock := g.spawn_clock
		g.step(0.1,Vector2.ZERO,false)
		assert(is_equal_approx(g.spawn_clock-clock,0.1*factor))
	var n := g.spawn_times.size()
	g.spawn_index = n
	g.spawn_clock = Game.StageCfg.stage_duration(0) - 0.05
	g.step(0.1,Vector2.ZERO,false)
	assert(g.spawn_times.size()>n and g.spawn_index>n)
	assert(g.spawn_times.back() < 1.5 * Game.StageCfg.stage_duration(0))

func ranged_cycle() -> void:
	# Compare actual PEA projectile launches, including the aim wind-up.
	var intervals := []
	for inside in [false,true]:
		var g := Game.new(42)
		if inside:
			_spawn_spot(g)
			g.player = g.hype.spot_pos
		g.hype.step(g,0.01)
		var e := Game.Chick.new()
		e.pos = g.player + Vector2.LEFT * 260
		e.kind = Game.Kind.PEA
		var first := -1
		for frame in 240:
			g._advance(e,1.0/60)
			if g.shots.size() == 1 and first < 0: first = frame
			if g.shots.size() == 2:
				assert(is_equal_approx(g.shots.back().velocity.length(),g.ENEMY_PEA_SPEED))
				intervals.append(frame-first)
				break
	assert(intervals.size() == 2 and absf(float(intervals[0])/intervals[1]-1.5)<0.03)
	print("PEA interval frames outside/inside=",intervals)

func economy() -> void:
	var g := Game.new(42)
	for i in 300: g.income(1)
	assert(g.money == 200 and g.earned == 200)
	g.gear[g.Item.WALLET] = 1
	g.hype.add_heat(45,g)
	assert(g.income(150) == 225)
	assert(g.income(150,false) == 100)
	g = Game.new(42)
	assert(g.hit_damage(0,false)==12 and g.hit_damage(0,true)==24)

func _initialize() -> void:
	starters()
	lottery()
	pressure()
	ranged_cycle()
	economy()
	print("PASS: spotlight_balance")
	quit()
