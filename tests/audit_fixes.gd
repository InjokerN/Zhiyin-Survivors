extends SceneTree
const Sim=preload("res://scripts/match.gd")
const Prof=preload("res://scripts/profile.gd")

func fresh():
	var g=Sim.new(238)
	g.graphics=false
	return g

func target(g,hp=9999):
	g._spawn(0)
	var e=g.enemies.back()
	e.pos=g.player+Vector2(28,0)
	e.life=hp
	e.max_life=hp
	return e

func _initialize():
	_check_rewards()
	_check_combat()
	_check_synergies()
	_check_status()
	_check_bounty()
	_check_profile()
	print("PASS: audit_fixes (combat, rewards, status, bounty, achievements and crown)")
	quit()

func _check_rewards():
	for heat in [0,50,90]:
		var g=fresh()
		g.hype.heat=heat
		g.hype.tier=g.hype.tier_of()
		var a=g.money
		for i in 100: g.income(1)
		assert(g.money-a==roundi((100+g.panel_stats().income)*2.0/3))
		var single=fresh()
		single.hype.heat=heat
		single.hype.tier=single.hype.tier_of()
		assert(single.income(100)==g.money-a)
		g._finish()
		g.next_stage()
		assert(g.hype.heat==heat)
	for r in 3:
		var g=fresh()
		g.ranks[g.Talent.XP_UP]=r
		for i in 100: g._apply_damage(target(g,1),0,1,false,0,false)
		assert(g.xp==100+25*r)
	for initial in [0,40,90]:
		var g=fresh()
		g.hype.heat=initial
		g.hype.tier=g.hype.tier_of()
		g._finish()
		g.relic_options.assign([1])
		g.choose_relic(0)
		g.next_stage()
		assert(g.hype.heat==maxi(40,initial))
	for kind in [Sim.Kind.LEECH, Sim.Kind.SPAMMER]:
		for engine in [false,true]:
			var g=fresh()
			if engine: g.relics.append(g.Relics.Id.HYPE_ENGINE)
			g.hype.heat=40
			g.hype.tier=1
			g._spawn(kind)
			var enemy=g.enemies.back()
			enemy.pos=g.player+Vector2(60,0)
			enemy.timer=0
			g._advance(enemy,1.0/60)
			assert(g.hype.heat==(40 if engine else (35 if kind==Sim.Kind.LEECH else 38)))
			assert(g.hype.tier==int(engine))
	var g=fresh()
	g.gear[90]=1
	g.hp=g.max_hp()
	g.shopping=true
	g.sell(90)
	assert(g.hp==100 and g.hp==g.max_hp() and not g.unavailable(7).is_empty())
	g.money=1000
	for i in 2: assert(not g.buy(7))
	assert(g.hp==100)
	g=fresh()
	g.gear[88]=1
	g.money=300
	assert(is_equal_approx(g.haste(),1.36))
	g.gear[88]=2
	assert(is_equal_approx(g.haste(),1.60))

func _check_combat():
	for w in [1,3]:
		var g=Sim.new(238)
		g.graphics=false
		g.gear.fill(0)
		g.gear[w]=1
		g.gear[57]=1
		for i in 3:
			g._spawn(0)
			var e=g.enemies.back()
			e.pos=g.player+Vector2(40,2*i)
			e.life=1
			e.burn=1
		g._attack(0.016)
		assert(g.enemies.is_empty() and g.cds[w]>0)
	var g
	for owned in 2:
		g=fresh()
		g.relics.append(7)
		g._finish()
		g.gear[54]=owned
		g.next_stage()
		var e=target(g)
		for tick in 60:
			g._passives(1.0/60,false)
			g._projectiles(1.0/60)
		assert(g.turrets.size()==1 and e.life<9999)
	for w in [0,1,2,3,19]:
		g=fresh()
		g.gear.fill(0)
		g.gear[w]=1
		g.gear[89]=1
		var e=target(g)
		for tick in 8:
			g.cds.fill(0.0)
			e.pos=g.player+Vector2(28,0)
			e.ring=0
			g._attack(0.016)
		assert(g.attack_counter==8 and g.attack_scale==1.0)
		if w==0:
			for i in 8: assert(g.shots[i].beat_scale==(2.0 if i%4==3 else 1.0))
	g=fresh()
	g.gear[79]=3
	g.gear[71]=1
	g.shopping=true
	var ok=g.evolve(79)
	g.gear[0]=0
	target(g)
	g._attack(0.016)
	assert(ok and g.gear[71]==0 and g.rage_stacks==2 and is_equal_approx(g.haste(),1.04))
	g.gear[71]=1
	assert(g.haste()>1.04)
	for w in [0,1]:
		var hits=[]
		for counter in [0,3]:
			g=fresh()
			g.gear.fill(0)
			g.gear[w]=1
			g.gear[89]=1
			g.cds.fill(0.0) # The starter normally waits 0.22 seconds.
			g.attack_counter=counter
			var enemy=target(g)
			g._attack(0.016)
			g.attack_counter=5 # An unrelated attack before the projectile lands.
			for frame in 3: g._projectiles(1.0/60)
			hits.append(9999-enemy.life)
		assert(hits[0]>0 and hits[1]==g.hit_damage(w,false,2.0) and hits[0]==g.hit_damage(w,false))

func _check_synergies():
	var g
	g=fresh()
	for id in [22,25,26,30,38,54]: g.gear[id]=1
	target(g)
	g.turrets.append({"pos":g.player,"life":9.0,"cd":0.0})
	g._passives(0.016,false)
	assert(is_equal_approx(g.turrets[0].cd,0.92/(g.haste()*1.45)))
	for state in 3:
		g=fresh()
		for id in [22,25,26,30]: g.gear[id]=1
		g.hp=1
		if state==1: g.invincible=1.0
		if state==2: g.shield_charges=1
		g._fire(g.ENEMY_PEA_ID,g.player,Vector2.RIGHT)
		g._projectiles(0.001)
		assert(g.synergy.ikun_shield_blocks==int(state==0) and g.shield_charges==0)
	g=fresh()
	for id in [3,5,23,29,37,47]: g.gear[id]=1
	var foe=target(g)
	foe.ring=1.0
	g.cds[0]=1.0
	g.cds[3]=1.0
	g.synergy.on_dash(g)
	assert(g.synergy_tier(2)==6 and g.cds[0]==0 and foe.ring==0)
	g=fresh()
	g.relics.append(11)
	g.gear[95]=1
	g.firework_kills=9
	g.ranks[g.Talent.SHIELD_RECHARGE]=1
	g.shield_kills=59
	var c=target(g,100)
	c.life=40
	g._convert_enemy(c)
	g._detonate_converted(c)
	assert(g.score==1 and g.combo_time==3 and g.shield_charges==1 and g.shots.size()==6)
	g=fresh()
	for id in [5,23,29,37,47]: g.gear[id]=1
	g.shopping=true
	assert(g.sell(47))
	assert(g.sell(5))
	assert(g.sell(23))
	var profile=Prof.new()
	profile.settle_run(g,false)
	assert(profile.achievements.has("synergy6") and profile.achievements.has("synergy4"))
	for kind in [0,1]:
		g=fresh()
		g.gear[61]=1
		g.gear[94]=1
		for i in 10:
			var coin=Sim.Kernel.new()
			coin.pos=g.player
			coin.age=1
			coin.amount=1
			g.drops.append(coin)
		if kind==0: g._pickup(0.016)
		else:
			for id in [22,25,26,30]: g.gear[id]=1
			g.synergy.ikun_pos=g.player
			g.synergy.step(g,0.016)
		assert(g.money==8 and g.hype.heat==5 and g.gold_charged and g.drops.is_empty())
	g=fresh()
	g.gear[73]=1
	g.gear[82]=1
	g.gear[20]=1
	g.cds[82]=1.0
	g.cds[20]=1.0
	g._spawn(0)
	var e=g.enemies.back()
	e.life=2
	g._convert_enemy(e)
	g._detonate_converted(e)
	assert(g.cds[20]==0 and g.cds[82]==0)

func _check_status():
	var g=Sim.new(238)
	g.graphics=false
	g.gear[87]=1
	g.stage=4
	g._enter_guard()
	g.guard.phase=g.Guard.Phase.REST
	g._damage(g.boss,0)
	for t in 240: g._advance(g.boss,1.0/60)
	assert(g.boss.fragile==0)
	g=Sim.new(238)
	g._spawn(24)
	g._spawn(0)
	var a=g.enemies[0]
	var b=g.enemies[1]
	a.pos=g.player+Vector2(135,0)
	b.pos=g.player+Vector2(145,0)
	a.timer=0
	g._advance(a,1.0/60)
	assert(b.boosted and b.barrier)
	g._rally()
	assert(b.boosted)
	g.enemies.reverse()
	g._rally()
	assert(b.boosted)
	for t in 360: g._advance(b,1.0/60)
	g._rally()
	assert(not b.boosted)

func _check_bounty():
	var g
	g=fresh()
	g.stage=2
	g.elapsed=8.0
	g.bounty.active_kind=g.bounty.Kind.ELITE
	g._spawn(0)
	g._roll_elite(g.enemies.back())
	assert(g.enemies.back().affix!=g.Affix.NONE)
	g=fresh()
	g.stage=4
	g.elapsed=20
	g._enter_guard()
	g.guard.phase=g.Guard.Phase.REST
	g.boss.life=1
	g.boss.pos=g.player+Vector2(25,0)
	g.gear[1]=1
	g.bounty.active_kind=g.bounty.Kind.KILLS
	g.bounty.target=14
	g.bounty.start_kills=0
	g.score=13
	g.step(1.0/60,Vector2.ZERO,false)
	assert(g.score==14 and g.bounty.completed)
	g=fresh()
	g.stage=9
	g.elapsed=20
	g._enter_guard()
	g.guard.phase=g.Guard.Phase.REST
	g.boss.life=1
	g.boss.pos=g.player+Vector2(25,0)
	g.gear[1]=1
	g.bounty.active_kind=g.bounty.Kind.KILLS
	g.bounty.target=32
	g.bounty.start_kills=0
	g.score=31
	for i in 150: g.step(1.0/60,Vector2.ZERO,false)
	assert(g.score==32 and g.bounty.completed and g.shopping and g.bounty.completed_total==1)
	g=fresh()
	g.stage=24
	g.elapsed=25
	g._enter_guard()
	g.guard.phase=g.Guard.Phase.REST
	g.guard.form=3
	g.boss.life=1
	g.boss.pos=g.player+Vector2(25,0)
	g.gear[1]=1
	g.bounty.active_kind=g.bounty.Kind.KILLS
	g.bounty.target=55
	g.score=54
	for i in 150: g.step(1.0/60,Vector2.ZERO,false)
	assert(g.score==55 and g.bounty.completed_total==1 and g.won and g.stage_outcome==&"kill")

func _check_profile():
	var g=fresh()
	g.shopping=true
	g.money=999
	g.relics.append(0)
	g.weapon_slots=5
	for id in [1,2,3,10]: g.buy(id)
	var p=Prof.new()
	assert(g.owned_slots(g.WEAPON_IDS)==5)
	g.sell(1)
	p.settle_run(g,false)
	assert(p.achievements.has("arsenal_master"))
	var c=load("res://court.tscn").instantiate()
	c.persist=false
	c.add_child(c.sound) # _ready normally parents this node when entering the tree.
	for i in Prof.ACHIEVEMENTS.size(): assert(Rect2(140,42,1000,636).encloses(c.achievement_rect(i)))
	c.profile.feathers=30
	assert(not c.wears_crown())
	assert(c.profile.unlock_skin(1,false) and c.wears_crown())
	c.free()
