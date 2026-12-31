extends SceneTree

const MatchSim := preload("res://scripts/match.gd")
const DT := 1.0 / 60.0
const IDS: Array[StringName] = [
	&"awake", &"bus", &"rescue", &"viral", &"shoulder", &"corn", &"echo",
	&"blackout", &"mini", &"storm", &"airdrop", &"whistle",
]

func _initialize() -> void:
	_schedule()
	for id in IDS:
		var run := _run()
		var twin := _run()
		var battle_rng := run.rng.state
		run.events.start(run,id)
		twin.events.start(twin,id)
		assert(run.events.active == id and run.events.left > 0.0 and run.events.left <= run.events.duration, "%s starts with a duration" % id)
		assert(run.events.active == twin.events.active and run.events.left == twin.events.left and run.events.zones == twin.events.zones, "%s seeded start" % id)
		assert(run.rng.state == battle_rng, "%s does not consume the battle RNG on start" % id)
		var held_for := run.events.left
		var other: StringName = &"blackout" if id != &"blackout" else &"mini"
		run.events.start(run,other)
		assert(run.events.active == id and run.events.left == held_for, "%s excludes %s" % [id,other])
		_test_effect(run,id)
		run._finish()
		if id!=&"awake":
			var gap:=run.events.random_due-run.events.combat_time
			assert(gap>=15 and gap<=24, "gap %s %f"%[id,gap])
		assert(run.events.active == &"" and run.events.zones.is_empty(), "%s clears at shop" % id)
		run.next_stage()
		assert(run.events.active == &"" and run.events.left == 0.0 and run.events.zones.is_empty(), "%s clears at next stage" % id)
		var restart := _run()
		assert(restart.events.active == &"" and restart.events.left == 0.0 and restart.events.zones.is_empty(), "%s clears at restart" % id)
	var expired := _run()
	expired.events.start(expired,&"blackout")
	expired.events.left = DT
	expired.step(2.0*DT,Vector2.ZERO,false)
	assert(expired.events.active == &"" and expired.events.zones.is_empty(), "Expired event clears all world overlays")
	print("PASS: events (12 effects, fixed seed, exclusion, expiry and reset)")
	quit(0)

func _run() -> MatchSim:
	var run := MatchSim.new(991)
	run.graphics = false
	run.spawn_index = run.spawn_queue.size()
	return run

func _foe(g: MatchSim, pos: Vector2) -> MatchSim.Chick:
	g._spawn(g.Kind.RED)
	var e := g.enemies.back() as MatchSim.Chick
	e.pos = pos
	e.life = 100
	return e

func _test_effect(g: MatchSim, id: StringName) -> void:
	var ev := g.events
	var base := _run()
	match id:
		&"awake":
			_foe(g,g.player+Vector2(150,0))
			g.cds.fill(0.0)
			g._attack(DT)
			assert(is_equal_approx(g.haste(),base.haste()*1.75))
			assert(g.shots.size()==2 and g.shots.back().event_ball)
		&"bus":
			var e := _foe(g,g.player)
			g.hp = 1
			for i in 180: ev.step(g,DT)
			assert(e.life==0 and g.hp==1)
			var food := g.drops[0]
			assert(food.heal)
			g.player = food.pos
			g._pickup(0.3)
			assert(g.hp==16 and g.money==1)
		&"rescue":
			g.hp=1
			var e := _foe(g,g.player)
			assert(ev.zones.size()==4)
			for i in 200: ev.step(g,DT)
			assert(e.frozen>0 and g.hp==81 and g.hype.heat==40)
		&"viral":
			g.hype.add_heat(5,g)
			assert(g.hype.heat==10 and ev.elite_factor()==2)
			g.score=1
			g._apply_damage(_foe(g,g.player),-1,100,false,0,false)
			assert(g.drops.back().amount==2)
		&"shoulder":
			g.step(DT,Vector2.RIGHT,true)
			assert(is_equal_approx(g.dash_cd,base.cooldown()*0.5))
			var e := _foe(g,g.player+Vector2(40,0))
			g._apply_damage(e,-1,1,false,25,false)
			assert(e.pos.x==g.player.x+90)
			e.pos=Vector2(g.PLAY_MAX.x-2,g.player.y)
			g._apply_damage(e,-1,1,false,25,false)
			assert(e.pos.x==g.PLAY_MAX.x and e.frozen>0)
		&"corn":
			for i in 140: ev.step(g,DT)
			assert(g.drops.size()==3 and g.drops[0].amount==2)
		&"echo":
			var near := _foe(g,g.player)
			var far := _foe(g,g.player+Vector2(400,0))
			ev.step(g,DT)
			assert(near.frozen>0 and far.frozen==0)
		&"blackout":
			g.step(DT,Vector2.RIGHT,false)
			ev.step(g,DT)
			assert(ev.zones[0].p==g.player and ev.zones[0].kind==id)
		&"mini":
			assert(is_equal_approx(g.hero_radius(),base.hero_radius()*0.65))
			g.step(DT,Vector2.RIGHT,false)
			assert(absf(g.player.x-base.player.x-base.speed()*DT*1.18)<0.001)
		&"storm":
			_foe(g,g.player+Vector2(200,0))
			for i in 60: ev.step(g,DT)
			assert(g.shots.size()==2 and g.shots[0].event_ball)
			# Verify a real projectile hit and retarget without an equipped basketball.
			g.gear[0]=0
			var next := _foe(g,g.player+Vector2(260,0))
			g.shots.resize(1)
			g.shots[0].pos=g.enemies[0].pos
			g._projectiles(0)
			assert(g.shots.size()==1 and g.shots[0].velocity.x>0 and g.enemies[0].life<100)
			g.shots[0].pos=next.pos
			g._projectiles(0)
			assert(next.life<100 and g.shots.is_empty())
		&"airdrop":
			g.hp=1
			g.player=ev.zones[0].p
			for i in 120: ev.step(g,DT)
			assert(g.drops.size()==1 and g.drops[0].amount==7 and g.hp==31)
		&"whistle":
			g.step(DT,Vector2.RIGHT,true)
			assert(g.dash_cd==0 and g.dash_left==0 and g.speed()>base.speed())
			for i in 418: g.step(DT,Vector2.ZERO,true)
			assert(g.dash_left==0 and ev.active==&"whistle")
			g.step(DT,Vector2.RIGHT,true)
			assert(g.dash_left>0 and g.speed()==base.speed())
		_:
			assert(false,"Missing event coverage")

func _schedule() -> void:
	var g := _run()
	var other := _run()
	for i in 1079: g.step(DT,Vector2.ZERO,false)
	assert(g.events.active==&"")
	g.step(DT,Vector2.ZERO,false)
	assert(g.events.random_count==1)
	var seen := {}
	var seq := []
	for i in 11:
		var id := g.events.active
		assert(id!=&"" and id!=&"awake" and not seen.has(id))
		seen[id]=true
		seq.append(id)
		var gap := g.events.random_due-g.events.combat_time-g.events.duration
		assert(gap>=15 and gap<=24, "gap %s %f"%[id,gap])
		g.events._clear_event()
		g.events.awake_triggered=true
		g.events.combat_time=g.events.random_due
		g.events.step(g,DT)
	other.events.awake_triggered=true
	for id in seq:
		other.events.combat_time=other.events.random_due
		other.events.step(other,DT)
		assert(other.events.active==id)
		other.events._clear_event()
	g=_run()
	g.stage=3
	g.elapsed=30-DT
	g.events.combat_time=150-DT
	g.events.start(g,&"whistle")
	g.step(DT,Vector2.ZERO,false)
	assert(g.shopping and g.events.awake_saved==12 and g.events.can_dash())
	g.step(5,Vector2.ZERO,true)
	assert(is_equal_approx(g.events.combat_time,150) and g.events.awake_saved==12)
	g.next_stage()
	g.invincible=100
	g.spawn_index=g.spawn_queue.size()
	for i in 720:
		g.step(DT,Vector2.ZERO,false)
		assert(g.events.active==&"awake")
	g.step(DT,Vector2.ZERO,false)
	assert(g.events.active==&"" and g.events.awake_saved==0)
	g=_run()
	g.events.start(g,&"blackout")
	g.hp=1
	g.invincible=0
	g._hurt()
	g.step(1,Vector2.ZERO,false)
	assert(g.hp<=0 and g.events.zones.is_empty() and g.events.active==&"" and g.events.combat_time==0)
