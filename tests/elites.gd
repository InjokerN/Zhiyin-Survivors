extends SceneTree

const Game = preload("res://scripts/match.gd")
const A = Game.Affix
const K = Game.Kind
const DT := 1.0/60
var checks := 0
var failures := 0

func check(ok:bool, label:String) -> void:
	checks += 1
	if not ok:
		failures += 1
		push_error(label)

func arena(affix:int, kind:=K.RED) -> Game:
	var g:=Game.new(7)
	g.spawn_index=g.spawn_queue.size()
	g.cds.fill(200)
	g._spawn(kind)
	var e:=g.enemies[0]
	e.pos=g.player+Vector2(350,0)
	g._promote(e,affix)
	return g

func _initialize() -> void:
	var g:=arena(A.RAGE)
	var e:=g.enemies[0]
	var start:=e.pos
	g._advance(e,DT)
	check(absf(start.distance_to(e.pos)-e.speed*DT)<0.001,"full speed")
	e.life=1
	start=e.pos
	g._advance(e,DT)
	check(absf(start.distance_to(e.pos)-e.speed*DT*1.55)<0.001,"rage")
	g=arena(A.GIANT)
	e=g.enemies[0]
	check(e.life==36 and e.radius()>g.SIZE[e.kind],"giant size and life")
	var hp_before_giant := g.hp
	e.pos=g.player+Vector2(40,0)
	g._advance(e,DT)
	check(g.hp<hp_before_giant,"giant contact")
	g=arena(A.BARRIER,K.POT)
	e=g.enemies[0]
	g._damage(e,0)
	check(e.life==e.max_life and not e.barrier and g.hit_count==0,"shield absorbs")
	g._damage(e,0)
	check(e.life<e.max_life,"next hit")
	for i in 235: g._advance(e,DT)
	check(not e.barrier,"cooldown")
	for i in 7: g._advance(e,DT)
	check(e.barrier,"shield regenerated")
	g=arena(A.FROST)
	g.extra_fx=false
	g.step(DT,Vector2.ZERO,false)
	check(g.ice_fields.size()==1,"ice without particles")
	g.player=g.ice_fields[0].p
	start=g.player
	g.step(DT,Vector2.DOWN,false)
	check(g.chilled and absf(start.distance_to(g.player)-g.speed()*DT*0.68)<0.001,"slow")
	g._ice(3)
	check(g.ice_fields.is_empty() and not g.chilled,"ice expires")
	g=arena(A.REVENGE,K.SPLITTER)
	e=g.enemies[0]
	g._damage(e,0,0,100)
	g._damage(e,0,0,100)
	check(g.shots.size()==8 and g.xp==3 and g.drops[0].amount==3 and g.elite_kills==1,"unique kill rewards")
	check(g.enemies.size()==3 and g.enemies[0].affix==A.NONE,"plain children")
	start=g.shots[0].pos
	g._projectiles(0.4)
	check(g.shots[0].pos==start,"revenge warning")
	g._projectiles(0.05)
	check(g.shots[0].pos.x>start.x,"revenge fires")
	for child in g.enemies.duplicate(): g._damage(child,0,0,100)
	check(g.combo==4 and g.peak_combo==4,"combo")
	g._finish()
	check(g.shots.is_empty() and g.money==7 and g.missed_corn>0 and g.combo==0,"sweep")
	g=arena(A.REVENGE,K.BOMB)
	e=g.enemies[0]
	e.pos=g.player
	e.rush=0.01
	g._advance(e,DT)
	check(g.elite_kills==0 and g.shots.is_empty() and g.xp==0,"self destruction")
	g=Game.new(77)
	g.stage=4
	for i in 200: 
		g._spawn(K.RED)
		g._roll_elite(g.enemies.back())
	check(g.enemies.filter(func(foe): return foe.affix!=0).size()==2,"elite cap")
	g.enemies.clear()
	g._enter_guard()
	for i in 200:
		g._spawn(K.RED)
		g._roll_elite(g.enemies.back())
	check(g.enemies.filter(func(foe): return foe.affix!=0).size()==1,"elite cap boss")
	print("ELITES checks=",checks," failed=",failures)
	quit(int(failures>0))
