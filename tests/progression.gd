extends SceneTree
const Game := preload("res://scripts/match.gd")
const T := Game.Talent
const I := Game.Item

func _initialize() -> void:
	growth()
	stock()
	merges()
	interactions()
	print("PASS: progression")
	quit()

func growth() -> void:
	var g := Game.new(42)
	var queue: Array[int] = []
	var times: Array[float] = []
	var previous := 0
	for i in 25:
		g.StageCfg.prepare_waves(i,g.rng,queue,times)
		assert(queue.size()>previous and queue.size()==times.size())
		assert(queue.size()==g.StageCfg.wave_count(i) and times.back()<g.StageCfg.stage_duration(i))
		previous = queue.size()
	assert(g.reach(0)==188 and g.hit_damage(0,false)==12)
	g._spawn(0)
	var enemy: Game.Chick = g.enemies.back()
	enemy.pos = g.player+Vector2(180,0)
	g.cds[0]=0
	g._attack(0.02)
	assert(not g.shots.is_empty())
	enemy.frozen=1
	enemy.life=1000
	enemy.max_life=1000
	enemy.defense=0
	g.learn_talent(T.FROST_LORD)
	g._damage(enemy,0,0,1,false,Vector2.INF,true)
	assert(1000-enemy.life==g.hit_damage(0,true,1.3))
	g = Game.new(42)
	g.xp=g.xp_for_level(9)
	g.roll()
	var before := g.ranks.duplicate()
	for i in 8:
		assert(g.options.size()==3 and g.options.count(g.options[0])==1 and g.options[1]!=g.options[2])
		g.options[0]=i
		g.choose(0)
		assert(g.growth[i]==g.STATS[i][1] and g.ranks==before)
	assert(g.level==9 and g.options.is_empty() and g.hp==120 and g.defense()==4)
	assert(g.reach(0)>210 and g.speed()>255 and g.crit_rate()>0.12 and g.crit_multiplier()>2.2)
	assert(g.power()>1.11 and g.haste()>1.09)

func stock() -> void:
	var g := Game.new(17)
	g._finish()
	var shop := g.shop
	assert(shop.offers.size()==8 and shop.talents.size()==3)
	var first := shop.talents.duplicate()
	g.money=0
	assert(not shop.buy_talent(g,0))
	g.money=1000
	for index in 3:
		var id: int=first[index]
		var balance := g.money
		var price := shop.talent_price(g,id)
		assert(shop.buy_talent(g,index) and not shop.buy_talent(g,index))
		assert(g.ranks[id]==1 and g.money==balance-price)
	for i in 8: assert(shop.toggle_lock(i))
	var slots := shop.offers.duplicate(true)
	assert(shop.reroll(g))
	assert(shop.offers==slots and shop.purchased.is_empty())
	for id in first: assert(id not in shop.talents)
	g=Game.new(42)
	g._finish()
	var offered: Dictionary={}
	for stage in 24:
		g.stage=stage
		for trial in 40:
			g.shop.roll_shop(g)
			assert(g.shop.talents.size()==3)
			for id in g.shop.talents:
				assert(g.shop.talents.count(id)==1)
				assert(id not in [T.FIRE_UP,T.PYRO_MANIAC,T.BURN_SPREAD,T.ICE_FIRE_SYN,T.FROST_LORD,T.STUN_EXEC,T.SUMMON_CAP,T.RELIC_AFFINITY])
			var high:=0
			var new_weapon:=false
			for slot in g.shop.offers:
				if slot.id not in g.WEAPON_IDS: continue
				if not g.gear[slot.id]: new_weapon=true
				high=maxi(high,slot.tier)
				if stage<5: assert(slot.tier==1)
				if stage>=15: assert(slot.tier>=2)
			if stage>=10: assert(high>=2)
			if stage>=19 and new_weapon: assert(high==3)
	g.gear[I.ICE]=1
	g.gear[I.FIRE]=1
	for i in 200:
		g.shop._roll_talents(g)
		for id in g.shop.talents: offered[id]=true
	assert(offered.has(T.ICE_FIRE_SYN) and offered.has(T.FROST_LORD))

func merges() -> void:
	for sequence in [[1,1,1,1],[1,2,1],[2,1,1],[2,2],[3]]:
		var g := Game.new(42)
		g._finish()
		g.money=1000
		g.configure_slots(2)
		var units:=0
		for tier in sequence:
			g.shop.offers[0]=g.shop._make_offer(g,1,tier)
			var projected:=g.projected_purchase(1,tier)
			assert(g.shop.buy_offer(g,0))
			units+=1<<(tier-1)
			assert(g.gear[1]==(3 if units==4 else (2 if units>=2 else 1)))
			assert(g.spare.has(1)==(units==3))
			assert(g.gear==projected.gear and g.money==projected.money and g.spare==projected.spare)
		assert(g.weapon_units(1)==4 and g.money==924)
		assert(g.sell(1) and g.weapon_units(1)==0)

func interactions() -> void:
	var g:=Game.new(17)
	var seen: Array[StringName]=[]
	var pickups: Array[int]=[]
	g.event_started.connect(func(id): seen.append(id))
	g.bonus_taken.connect(func(): pickups.append(1))
	for id in g.events.EVENTS:
		assert(g.events.start(g,id))
		assert(seen.back()==id)
		if id==&"airdrop":
			g.hp=95
			g.player=g.events.zones[0].p
			g.events._step_zones(g,2.1)
			assert(g.hp==100 and g.drops.back().amount==7 and g.effects.back().label.contains("+5"))
		if id==&"rescue":
			g.hp=10
			g.events._step_zones(g,3)
			assert(g.hp==90)
		g.events.clear_stage(g)
	assert(seen.size()==g.events.EVENTS.size() and pickups.size()>=5)
	g.hp=g.max_hp()
	g.special._take(g,1)
	assert(g.special.message=="生命已满")
	g.hype.heat=98
	g.special._take(g,2)
	assert(g.special.message.ends_with("+2"))
	g.special._take(g,2)
	assert(g.special.message=="热度已满")
	g.effects.clear()
	g.hp=91
	g.events._drop(g,g.player,3,true)
	g.collect_drop(g.drops.size()-1)
	assert(g.hp==100 and g.effects.back().label=="生命 +9")
	g.extra_fx=false
	g.effects.clear()
	g.hp=50
	g.special._take(g,1)
	assert(g.effects.is_empty() and g.hp==70 and pickups.size()==9)
	g.extra_fx=true
	for i in 2:
		g.events._drop(g,g.player,1,true)
		g.collect_drop(g.drops.size()-1)
	assert(g.hp==100 and g.effects.size()==4 and g.effects[1].p.y<g.effects[3].p.y)
