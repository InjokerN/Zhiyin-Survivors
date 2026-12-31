extends SceneTree

const MatchSim = preload("res://scripts/match.gd")

func _initialize() -> void:
	var g:=MatchSim.new(901)
	g.graphics=false
	for i in 5:
		g.stage=i
		g._prepare_waves()
		var dur: float = g.StageCfg.stage_duration(i)
		assert(g.spawn_queue.size() > 0)
		var last:float=-1
		for t in g.spawn_times:
			assert(t>=last and t<dur)
			last=t
	g=MatchSim.new(19)
	g.graphics=false
	g.money=500
	assert(not g.buy(1))
	g.shopping=true
	assert(not g.sell(0))
	assert(g.buy(1) and g.buy(1) and g.buy(1) and not g.buy(1))
	assert(g.buy(2) and g.buy(10) and not g.buy(3))
	assert(not g.can_sell(0) and g.refund(1)==38)
	assert(g.sell(1) and g.buy(3))
	g.configure_slots(4, 4)
	assert(g.buy(4) and g.buy(6) and g.buy(23) and g.buy(24) and not g.buy(5))
	assert(g.sell(4) and g.buy(5))
	assert(g.cooldown()<2.0 and g.speed()>290)
	assert(not g.buy(7))
	g.hp=1
	assert(not g.buy(7))
	var before:=g.money
	for i in 10: g.income(1)
	assert(g.money==before+9)
	for n in 150:
		var test:=MatchSim.new(n)
		test.xp=750
		test.roll()
		for j in 9:
			var cards:=test.options
			assert(cards.size()==3 and cards[0]!=cards[1] and cards[0]!=cards[2] and cards[1]!=cards[2])
			for id in cards: assert(id in range(test.STATS.size()) and test.ranks[id]==0)
			test.choose(n%3)
		assert(test.level==10 and test.options.is_empty())
	var hit:=MatchSim.new(3)
	hit.graphics=false
	hit._spawn(2)
	hit._damage(hit.enemies[0],0)
	assert(hit.enemies.size()==1 and hit.enemies[0].life<hit.enemies[0].max_life)
	while not hit.enemies.is_empty(): hit._damage(hit.enemies[0],0)
	assert(hit.xp==3 and hit.drops.size()==1 and hit.drops[0].amount==2)
	for j in 2:
		hit._spawn(1)
		while not hit.enemies.is_empty(): hit._damage(hit.enemies[0],0)
	assert(hit.drops.size()==2 and hit.score==3 and hit.money==0)
	var raw_corn := hit.drops[0].amount+hit.drops[1].amount
	hit._finish()
	print("Settlement ",hit.money," ignored ", hit.missed_corn," raw ",raw_corn)
	assert(hit.money==7 and hit.missed_corn==raw_corn and hit.drops.is_empty() and hit.shopping)
	hit.next_stage()
	hit.gear[1]=3
	hit._fire(4,hit.player+Vector2(74,0),Vector2.LEFT)
	hit._swing()
	assert(hit.shots.is_empty())
	hit._spawn(0)
	hit.enemies[0].pos=hit.player+Vector2(68,0)
	hit._spawn(0)
	hit.enemies[1].pos=hit.player+Vector2(162,0)
	for target in hit.enemies: target.life = 15 # isolate the kill-and-bounce chain
	hit.gear[0]=3
	hit.ranks[0]=4
	hit._fire(0,hit.player,Vector2.RIGHT)
	for i in 20: hit._projectiles(1.0/60)
	assert(hit.enemies.is_empty())
	print("PASS: 3 schedules, inventory limits, sale value, healing, fractional bonus, 1350 card rolls, XP, drops, discard uncollected corn, deflection, bounce")
	quit()
