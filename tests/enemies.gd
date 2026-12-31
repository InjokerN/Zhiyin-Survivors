extends SceneTree
const Game = preload("res://scripts/match.gd")
const K = Game.Kind
const C = Game.Foes
const DT := 1.0/60
var checks := 0
var failed := 0

func verify(ok: bool, label: String) -> void:
	checks += 1
	if not ok:
		failed += 1
		push_error(label)

func arena() -> Game:
	var g := Game.new(42)
	g.spawn_index = g.spawn_queue.size()
	g.cds.fill(100)
	return g

func spawn(g: Game, k: int, offset: Vector2) -> Game.Chick:
	g._spawn(k)
	var e: Game.Chick = g.enemies.back()
	e.pos = g.player + offset
	e.aim = e.pos.direction_to(g.player)
	return e

func first_batch() -> void:
	var g := arena()
	var e := spawn(g,K.SHIELD,Vector2(90,0))
	e.defense = 0
	g._damage(e,0)
	var front := e.max_life - e.life
	e.life = e.max_life
	g.player = e.pos + Vector2(90,0)
	g._advance(e,DT)
	g._damage(e,0)
	verify(front == 5 and e.max_life-e.life == 12,"shield front and back")
	for i in 135: g._advance(e,DT)
	verify(e.aim.x > 0,"shield turns")
	g = arena()
	e = spawn(g,K.BOMB,Vector2(40,0))
	var hp_bomb := g.hp
	g.step(DT,Vector2.ZERO,false)
	verify(e.rush == C.FUSE and g.hp==hp_bomb,"bomb warning")
	e.frozen = 0.5
	g.step(DT,Vector2.ZERO,false)
	verify(e.rush == C.FUSE,"frozen fuse")
	e.frozen = 0
	for i in 65: g.step(DT,Vector2.ZERO,false)
	verify(g.hp<hp_bomb and g.score==0 and g.enemies.is_empty() and g.xp==0,"detonate once without rewards")
	g = arena()
	e = spawn(g,K.BOMB,Vector2(40,0))
	hp_bomb = g.hp
	g._advance(e,DT)
	g._damage(e,0,0,100)
	for i in 80: g.step(DT,Vector2.ZERO,false)
	verify(g.hp==hp_bomb and g.score==1 and g.xp==1,"disarm by killing")
	g = arena()
	e = spawn(g,K.BOMB,Vector2(50,0))
	e.life = 80
	g._advance(e,DT)
	g._damage(e,0,12)
	g._advance(e,DT)
	verify(e.rush==0 and e.timer>0 and e.life>0,"push interrupts fuse with grace")
	g = arena()
	e = spawn(g,K.BOMB,Vector2(60,0))
	hp_bomb = g.hp
	g._advance(e,DT)
	g.player.x -= 180
	for i in 66: g._advance(e,DT)
	verify(g.hp==hp_bomb and g.enemies.is_empty(),"escape blast")
	g = arena()
	var nurse := spawn(g,K.MEDIC,Vector2(200,0))
	var near := spawn(g,K.POT,Vector2(160,0))
	var far := spawn(g,K.POT,Vector2(-180,0))
	near.life -= 1
	far.life = 1
	nurse.timer = 0
	nurse.life = 1
	g._advance(nurse,DT)
	verify(near.life == near.max_life and far.life==1 and nurse.life==1,"heal range and cap")
	near.life = 1
	g._advance(nurse,DT)
	verify(near.life==1,"heal cooldown")
	g = arena()
	e = spawn(g,K.SPLITTER,Vector2.ZERO)
	g._damage(e,0,0,100)
	g._damage(e,0,0,100)
	verify(g.enemies.size()==3 and g.score==1,"exactly three offspring")
	for child in g.enemies.duplicate():
		verify(child.kind==K.CHICK,"offspring type")
		g._advance(child,DT)
		g._damage(child,0,0,100)
	verify(g.hp==g.max_hp() and g.score==4 and g.xp==4 and g.kills_by_kind[K.CHICK]==3,"spawn grace and rewards")
	verify(g.enemies.is_empty() and g.drops.size()==2,"no recursive split")
	spawn(g,K.SPLITTER,Vector2.ZERO)
	g._finish()
	verify(g.score==4 and g.enemies.is_empty() and g.money==7,"sweep does not split")

func second_batch() -> void:
	var g := arena()
	var e := spawn(g,K.NINJA,Vector2(190,0))
	e.timer = 0
	g._advance(e,DT)
	verify(e.cloak>0 and g._nearest(g.player,300)==null,"cloak and evade targeting")
	for i in 42: g._advance(e,DT)
	verify(e.rush>C.STRIKE and g._nearest(g.player,300)==e,"visible warning")
	var mark:=e.pos
	var aim:=e.aim
	g.player.y+=180
	for i in 30: g._advance(e,DT)
	verify(mark==e.pos and aim==e.aim,"locked aim")
	for i in 21: g._advance(e,DT)
	verify(e.pos.distance_to(mark+aim*C.STRIKE*C.STRIKE_SPEED)<2 and g.hp==g.max_hp(),"ninja dodge")
	g = arena()
	e = spawn(g,K.MAGNET,Vector2(200,0))
	for offset in [10,200]:
		var d:=Game.Kernel.new()
		d.amount=2
		d.pos=e.pos+Vector2(offset,0)
		g.drops.append(d)
	e.timer=0
	g._steal(e)
	verify(g.drops.size()==2,"fresh drops protected")
	for d in g.drops: d.age=1.0
	g.money=20
	e.timer=0
	g._advance(e,DT)
	verify(e.stolen==2 and g.money==20 and g.drops.size()==1,"ground theft only")
	g._damage(e,0,0,100)
	verify(g.drops.size()==2 and g.drops.back().amount==2,"recover stolen corn")
	g._finish()
	verify(g.money==27 and g.missed_corn>0,"ground theft discarded")
	g = arena()
	e = spawn(g,K.MAGNET,Vector2(80,0))
	e.stolen=7
	g._finish()
	g._finish()
	verify(g.money==7 and g.score==0 and e.stolen==0 and g.missed_corn==7,"living magnet forfeits corn")
	g = arena()
	e = spawn(g,K.SHOOTER,Vector2(220,0))
	e.timer=0
	g._advance(e,DT)
	verify(g.lobs.size()==1 and g.lobs[0].end==g.player,"lob target")
	for i in 55: g._landings(DT)
	verify(g.hp==g.max_hp(),"no early impact")
	g._landings(0.05)
	var after_lob := g.hp
	verify(after_lob<g.max_hp() and g.lobs.is_empty(),"lob impact")
	g.invincible=0
	e.timer=0
	g._advance(e,DT)
	g.player.y+=110
	g._landings(1.0)
	verify(g.hp==after_lob,"lob dodge")
	e.timer=0
	g._advance(e,DT)
	g._finish()
	verify(g.lobs.is_empty(),"lob cleared")
	g = arena()
	var a:=spawn(g,K.CAPTAIN,Vector2(200,0))
	var b:=spawn(g,K.CAPTAIN,Vector2(220,0))
	e=spawn(g,K.RED,Vector2(160,0))
	var far:=spawn(g,K.PURPLE,Vector2(-300,0))
	g._rally()
	var start:=e.pos
	g._advance(e,DT)
	verify(e.boosted and not far.boosted and absf(e.pos.distance_to(start)-e.speed*DT*C.BOOST)<0.001,"nonstacking speed aura")
	g._damage(a,0,0,100)
	b.frozen=1.0
	g._rally()
	verify(not e.boosted and not b.boosted,"aura gone after death and freeze")
	b.frozen=0
	g._rally()
	verify(e.boosted and not b.boosted,"no self buff")
	e.pos=g.player-Vector2(200,0)
	g._rally()
	verify(not e.boosted,"aura range exit")

func waves() -> void:
	for stage in [0, 1, 2, 3, 4, 24]:
		var g := Game.new(42)
		g.stage = stage
		g._prepare_waves()
		var dur: float = g.StageCfg.stage_duration(stage)
		verify(g.spawn_queue.size() > 0 and g.spawn_queue.size() == g.spawn_times.size(), "scheduled total")
		var prev_t := -1.0
		for t in g.spawn_times:
			verify(t >= prev_t and t < dur, "wave time monotonic")
			prev_t = t
		for k in K.CHICK:
			if k in g.spawn_queue:
				g._spawn(k)
				verify(g.enemies.back().life>0 and g.enemies.back().speed>0, "spawn")
		verify(K.CHICK not in g.spawn_queue, "offspring excluded")
		if stage >= 4:
			for k in K.CHICK: verify(k in g.spawn_queue,"all types unlocked")

func _initialize() -> void:
	first_batch()
	second_batch()
	waves()
	print("FOES checks=",checks," failed=",failed)
	quit(int(failed>0))
