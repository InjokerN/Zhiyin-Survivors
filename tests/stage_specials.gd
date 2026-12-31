extends SceneTree
const Game := preload("res://scripts/match.gd")
const S := Game.Specials
const DT := 1.0/60

func supplies() -> void:
	var g := Game.new(42)
	var s := g.special
	var counts := [0,0,0]
	for i in 100000:
		var kind := s.roll()
		if kind>=0: counts[kind]+=1
	print("Rolls /100000 magnet, heart, heat=",counts)
	assert(counts[0]>1300 and counts[1]>550 and counts[2]>550 and counts.reduce(func(a,b):return a+b,0) in range(2800,3201))
	g.graphics = true
	g.player = g.PLAY_MIN
	for at in [g.PLAY_MIN,g.PLAY_MAX,g.WORLD_CENTER]:
		var drop := Game.Kernel.new()
		drop.pos = at
		drop.amount = 3
		g.drops.append(drop)
	s.supplies.append({"kind":S.Supply.MAGNET,"pos":g.player,"left":1.0})
	s.step(g,DT)
	assert(g.money==6 and g.drops.is_empty() and s.flights.size()==3)
	var late := Game.Kernel.new()
	late.pos = g.PLAY_MAX
	late.amount = 39
	g.drops.append(late)
	for i in 50: g.step(DT,Vector2.ZERO,false)
	assert(s.flights.is_empty() and g.money==6 and late.pos==g.PLAY_MAX and g.drops.has(late))
	g.hp=35
	s._take(g,S.Supply.HEART)
	assert(g.hp==55)
	s._take(g,S.Supply.HEAT)
	assert(g.hype.heat==18)
	g._finish()
	assert(g.missed_corn==39 and g.drops.is_empty() and g.money==13)
	g.next_stage()
	assert(g.missed_corn==0 and s.supplies.is_empty() and s.message_left==0)

func cameos() -> void:
	var count := 0
	for i in 100:
		var g := Game.new(i,i%Game.Heroes.NAMES.size())
		var s := g.special
		assert(s.stages.size() in [2,3])
		var seen := {}
		for stage in s.stages:
			g.stage = stage
			g._prepare_waves()
			g.hype.start_stage(g)
			assert(stage in range(25) and not seen.has(stage))
			assert(s.available and g.props.free_at(s.point,s.RADIUS) and s.point.distance_to(g.player)>s.RADIUS)
			seen[stage] = true
			count+=1
	print("Special stages /100 runs=",count)
	assert(count in range(226,276))
	for hero in Game.Heroes.NAMES.size():
		for stage in [0,24]:
			var g := Game.new(1,hero)
			g.stage = stage
			var s := g.special
			s.stages.assign([stage])
			g._prepare_waves()
			g.hype.has_spot=false
			g.player = s.point
			for i in 119: s.step(g,DT)
			assert(not s.performing)
			g.player+=Vector2(120,0)
			s.step(g,DT)
			assert(s.hold==0)
			g.player=s.point
			for i in 120: s.step(g,DT)
			assert(s.performing and not s.available and g.invincible>0)
			var hp := g.hp
			g._hurt(99)
			assert(g.hp==hp)
			for i in 84: g.step(DT,Vector2.RIGHT,true,true)
			assert(not s.performing and g.player==s.point and g.elapsed==0)
			assert(g.money==(8 if stage==0 else 32) and g.hype.heat>=12+stage)
			var cash := g.money
			for i in 150: s.step(g,DT)
			assert(not s.performing and g.money==cash)

func timing_and_rewards() -> void:
	# Each full second uses one shared roll, independent of simulation step size.
	for fps in [30,60,120]:
		var g := Game.new(123)
		var s := g.special
		s.available = false
		var expected := Game.new(123)
		for second in 120:
			for frame in fps-1: s.step(g,1.0/fps)
			assert(s.loot_rng.state == expected.special.loot_rng.state)
			s.step(g,1.0/fps)
			expected.special.step(expected,1.0)
			assert(s.loot_rng.state == expected.special.loot_rng.state)
	var sim := Game.new(42)
	sim.hype.has_spot = false
	sim.hype.add_heat(sim.Hype.MAX_HEAT-1,sim)
	sim.special.available = true
	sim.special.point = sim.player
	sim.special.step(sim,2.0)
	sim.step(1.4,Vector2.ZERO,false)
	assert(sim.special.message.ends_with("热度 +1"))

func _initialize() -> void:
	timing_and_rewards()
	supplies()
	cameos()
	print("PASS: stage_specials")
	quit()
