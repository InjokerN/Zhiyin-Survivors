extends SceneTree

# Test through the same purchases, choices, hit resolution and signals as play.
const Game=preload("res://scripts/match.gd")
const T:=1.0/60
var checks:=0
var failures:=0

func verify(ok:bool, what:String) -> void:
	checks+=1
	if not ok:
		failures+=1
		push_error(what)

func new_game() -> Game:
	var g:=Game.new(2026)
	g.spawn_index=g.spawn_queue.size()
	return g

func pick(g:Game,id:int) -> void:
	verify(g.learn_talent(id) and g.ranks[id]>0,"choose "+str(id))

func equip(g:Game,id:int) -> void:
	g.shopping=true
	g.money+=g.price(id)
	verify(g.buy(id),"purchase "+str(id))
	g.shopping=false

func enemy(g:Game,kind:int,x:float,y:=0.0) -> Game.Chick:
	g._spawn(kind)
	var e:=g.enemies.back() as Game.Chick
	e.pos=g.player+Vector2(x,y)
	return e

func _initialize() -> void:
	critical()
	progress()
	weapons()
	cadence()
	foes()
	choice_and_shop()
	print("AUDIT checks=",checks," failures=",failures)
	quit(int(failures>0))

func critical() -> void:
	for cfg in [[0,0,0.05],[1,0,0.20],[0,1,0.20],[3,1,0.65]]:
		var g:=new_game()
		if cfg[1]: equip(g,4)
		for i in cfg[0]: pick(g,6)
		verify(is_equal_approx(g.crit_rate(),cfg[2]),"critical probability")
		var e:=enemy(g,2,90)
		e.defense=0
		e.life=9999999
		var bad:=[0]
		g.impact.connect(func(_p:Vector2,_k:int,a:int,c:bool,_kill:bool):
			if a!=((30 if cfg[1] else 24) if c else 12): bad[0]+=1)
		for i in 100000: g._damage(e,0)
		var freq:=float(g.crit_count)/g.hit_count
		print("critical ranks=",cfg[0]," glasses=",cfg[1]," expected=",cfg[2]," measured=",freq," hits=",g.hit_count," critical hits=",g.crit_count," mismatches=",bad[0])
		verify(bad[0]==0 and absf(freq-cfg[2])<0.005,"critical roll and hit signal")
		verify(9999999-e.life==1200000+g.crit_count*(18 if cfg[1] else 12),"damage subtracted")
		for id in [0,1,2,3]:
			var test:=new_game()
			if id: equip(test,id)
			if cfg[1]: equip(test,4)
			for i in cfg[0]: pick(test,6)
			var dummy:=enemy(test,2,70)
			dummy.defense=0
			dummy.life=100000
			var normal:int=[12,16,18,10][id]
			for i in 120:
				var life:=dummy.life
				var prior:=test.crit_count
				test._damage(dummy,id)
				var expected:=roundi(normal*(2.5 if cfg[1] else 2.0)) if prior<test.crit_count else normal
				verify(life-dummy.life==expected,"weapon crit "+str(id))

func progress() -> void:
	var g:=new_game()
	g.cds[0]=0.70
	pick(g,0)
	verify(g.hit_damage(0,false)==14 and g.hit_damage(0,true)==28,"damage talent")
	pick(g,1)
	verify(is_equal_approx(g.cds[0],0.70/1.15) and is_equal_approx(g.interval(0),0.70/1.15),"active reload rescale")
	pick(g,2)
	var start:=g.player
	g.step(T,Vector2(1,1),false)
	verify(absf(start.distance_to(g.player)-255*1.12*T)<0.001,"movement")
	g.hp=50
	pick(g,3)
	verify(g.hp==75 and g.max_hp()==125,"heart upgrade")
	var drop:=Game.Kernel.new()
	drop.age=1
	drop.amount=1
	drop.pos=g.player+Vector2(160,0)
	g.drops.append(drop)
	g._pickup(T)
	verify(g.money==0 and is_equal_approx(drop.pos.distance_to(g.player),160),"outside magnet")
	pick(g,4)
	for i in 18: g._pickup(T)
	verify(g.money==1 and g.drops.is_empty(),"magnet")
	g.dash_cd=2.4
	pick(g,5)
	verify(is_equal_approx(g.dash_cd,2.04),"active dash rescale")
	equip(g,5)
	g.dash_cd=0
	start=g.player
	for i in 10: g.step(T,Vector2.RIGHT,i==0)
	# Basketball + Sneakers activates 2-piece SPORT (+10% speed, -15% dash cooldown).
	verify(absf(g.player.x-start.x-161)<0.001 and is_equal_approx(g.cooldown(),1.2) and is_equal_approx(g.speed(),349.35),"shoe speed dash and cooldown")
	for i in 2: pick(g,5)
	verify(is_equal_approx(g.cooldown(),0.96),"dash cap")
	var regen:=new_game()
	regen.hp=30
	pick(regen,11)
	verify(regen.hit_damage(0,false)==18 and is_equal_approx(regen.haste(),1.3),"low HP")
	pick(regen,8)
	for i in 54: regen._damage(enemy(regen,1,80),0,0,2.0)
	verify(regen.hp==30 and regen.heal_count==54,"regen counter")
	regen._damage(enemy(regen,1,80),0,0,2.0)
	verify(regen.hp==42 and regen.power()==1.0 and regen.haste()==1 and regen.heal_count==0,"regen clears low HP")
	var gold:=new_game()
	equip(gold,6)
	for i in 10: gold.income(1)
	verify(gold.money==9 and is_equal_approx(gold.power(),1.0),"chain bonus and damage")
	gold.income(90,false)
	verify(gold.money==69 and is_equal_approx(gold.power(),1.24),"chain cap and fixed award")
	gold.shopping=true
	verify(gold.sell(6) and gold.money==81 and gold.power()==1.0,"remove chain")
	gold.income(10)
	verify(gold.money==87,"bonus stops after sale")

func weapons() -> void:
	for id in 4:
		var g:=new_game()
		for tier in 3:
			if id!=0 or tier!=0: equip(g,id)
			var gap:float=[[0.70,0.64,0.58],[1.72,1.54,1.34],[1.80,1.60,1.40],[1.10,0.92,0.76]][id][tier]
			var damage:int=[[12,16,22],[16,22,30],[18,24,33],[10,15,20]][id][tier]
			var dist:int=[[188,190,196],[125,140,160],[184,193,205],[95,108,121]][id][tier]
			verify(g.hit_damage(id,false)==damage and is_equal_approx(g.interval(id),gap) and g.reach(id)==dist,"tier stats "+str(id)+"/"+str(tier))
			if id==0 or id==2:
				for j in 6:
					var d:=enemy(g,1,70+j*70)
					d.life=8
				var before:=g.score
				g._fire(id,g.player,Vector2.RIGHT)
				for j in 42: g._projectiles(T)
				verify(g.score-before==tier+2+int(id==0),"bounce/pierce "+str(id)+"/"+str(tier))
				g.enemies.clear()
				g.shots.clear()
			if id==1:
				var front:=enemy(g,1,30)
				front.life=10
				var left:=enemy(g,1,-80)
				var edge:=enemy(g,1,0,84)
				edge.life=10
				var pea:=Game.Shot.new()
				pea.pos=g.player+Vector2(20,0)
				pea.id=4
				g.shots.append(pea)
				g._swing()
				print("racket ",tier," ",front.life," ",left.life," ",edge.life," cos=",cos(g.arc_angle()))
				verify(front.life==0 and left.life>0 and (edge.life==0)==(tier==2),"racket arc")
				verify(g.shots.is_empty()==(tier==2),"pea deflection")
				g.enemies.clear()
				g.shots.clear()
			if id==3:
				var close:=enemy(g,2,40)
				var far:=enemy(g,1,dist+22)
				g._attack(T)
				g._attack(T)
				verify(close.hits==1 and far.hits==0 and is_equal_approx(close.ring,gap),"ring per target")
				g.enemies.clear()
	var bounce:=new_game()
	pick(bounce,7)
	for i in 5:
		var d:=enemy(bounce,1,70+i*68)
		d.life=8
	bounce._fire(0,bounce.player,Vector2.RIGHT)
	for j in 54: bounce._projectiles(T)
	verify(bounce.score==4,"trainee plus extra bounce")
	var duel:=new_game()
	equip(duel,2)
	pick(duel,10)
	enemy(duel,1,68)
	enemy(duel,2,0,180)
	var extra:=[0,0]
	for i in 10000:
		duel.shots.clear()
		duel.cds.fill(0)
		duel._attack(T)
		var ball:=0
		for shot in duel.shots:
			if shot.id==0: ball+=1
		extra[0]+=ball-1
		extra[1]+=duel.shots.size()-ball-1
		if i==0: verify(duel.shots[0].velocity.x>0 and duel.shots[ball].velocity.y>0,"target nearest and highest HP")
	print("double shots basketball and shuttle over 10000 each ",extra)
	for n in extra: verify(absi(n-3000)<160,"double shot probability")
	var big:=new_game()
	equip(big,1)
	equip(big,3)
	for j in 3:
		var k:=1+j*0.25
		verify(big.scale_factor()==k and big.reach(0)==188*k and big.reach(1)==125*k and big.reach(3)==95*k,"size per tier")
		verify(big.projectile_radius(0)==16*k and big.projectile_radius(2)==11*k,"projectile radii")
		var target:=enemy(big,2,0,47)
		big._fire(0,big.player,Vector2.RIGHT)
		big._projectiles(0)
		verify((target.hits==1)==(j>0),"projectile contact edge")
		big.enemies.clear()
		big.shots.clear()
		if j<2: pick(big,9)

# Time real impacts, including flight and the per-target ring timer.
func cadence() -> void:
	var largest_error:=0.0
	for id in 4:
		for tier in range(1,4):
			for boosts in [0,1,4]:
				var g:=new_game()
				for i in tier-int(id==0): equip(g,id)
				for i in boosts: pick(g,1)
				g.cds[0]=0 if id==0 else 500
				var target:=enemy(g,2,72)
				target.life=100000
				target.speed=0
				var last:=-1
				var seen:=0
				for frame in 540:
					target.pos=g.player+Vector2(72,0)
					var prev:=g.hit_count
					g.step(T,Vector2.ZERO,false)
					if g.hit_count==prev: continue
					if last>=0:
						var error:=(frame-last)*T-g.interval(id)
						largest_error=maxf(largest_error,absf(error))
						verify(error>=-0.00001 and error<=T+0.00001,"cadence weapon %d tier %d boost %d"%[id,tier,boosts])
					last=frame
					seen+=1
				verify(seen>=4 and g.damage_done[id]>0,"live attacks")
	print("Live cadence 36 configurations, maximum deviation in frames ",largest_error/T)

func foes() -> void:
	for stage in [0, 4, 14, 24]:
		var g:=new_game()
		g.stage=stage
		for k in 4:
			var e:=enemy(g,k,120)
			verify(e.max_life==g.StageCfg.enemy_hp(stage,k) and e.life==e.max_life,"enemy stage HP")
			verify(is_equal_approx(e.speed,g.Foes.SPEED[k]*g.StageCfg.walk_scale(stage)),"walk speed")
	var g:=new_game()
	g.invincible=2.0
	var purple:=enemy(g,0,156)
	purple.timer=0
	g._advance(purple,T)
	var start:=purple.pos
	for i in 30: g._advance(purple,T)
	verify(purple.pos==start and purple.rush>0.5,"purple warning")
	for i in 33: g._advance(purple,T)
	print("rush ",start.distance_to(purple.pos))
	verify(absf(start.distance_to(purple.pos)-190)<0.01,"purple rush distance")
	var red:=enemy(g,1,200)
	red.timer=0
	start=red.pos
	g._advance(red,T)
	print("red ",red.rush," moved ",start.distance_to(red.pos))
	verify(is_equal_approx(red.rush,0.36-T) and absf(start.distance_to(red.pos)-red.speed*1.55*T)<0.001,"red burst")
	for i in 21: g._advance(red,T)
	verify(red.rush==0.0 and red.timer>1.7,"red ends burst")
	var pot:=enemy(g,2,160)
	start=pot.pos
	g._damage(pot,0,80)
	verify(start.distance_to(pot.pos)==20 and pot.life>0,"pot damage and resistance")
	var pea:=enemy(g,3,250)
	pea.timer=0
	g._advance(pea,T)
	verify(pea.rush>0 and g.shots.is_empty(),"pea warning")
	for i in 43: g._advance(pea,T)
	verify(g.shots.size()==1 and g.shots[0].velocity.x==-215 and pea.timer>2,"pea fired")
	var collision:=new_game()
	pick(collision,9)
	pick(collision,9)
	collision.invincible=0
	var near:=enemy(collision,0,39)
	collision._advance(near,0)
	verify(collision.hp==collision.max_hp(),"growth keeps hurtbox")
	near.pos=collision.player+Vector2(37,0)
	collision._advance(near,0)
	collision._hurt()
	var after_contact := collision.hp
	verify(after_contact<collision.max_hp() and collision.invincible==1.2,"contact and immunity")
	collision.invincible=0
	collision._fire(4,collision.player,Vector2.LEFT)
	collision._projectiles(T)
	verify(collision.hp<after_contact and collision.shots.is_empty(),"pea contact")
	var cap:=new_game()
	cap.spawn_times.assign([0.0,0.0,0.0,0.0,0.0,0.0])
	cap.spawn_queue.assign([3,3,3,3,3,3])
	cap.spawn_index=0
	cap.step(T,Vector2.ZERO,false)
	verify(cap.pea_count==5 and cap.enemies.back().kind==0,"ranged cap")

func choice_and_shop() -> void:
	var g:=new_game()
	g.xp=11
	g.step(T,Vector2.ZERO,false)
	verify(g.options.is_empty(),"level lower bound")
	g.xp=12
	g.step(T,Vector2.ZERO,false)
	var elapsed:=g.elapsed
	g.step(1,Vector2.RIGHT,true)
	verify(g.options.size()==3 and g.elapsed==elapsed and g.dash_cd==0,"choice freeze")
	g.choose(0)
	g.xp=684
	g.roll()
	var count:=0
	while not g.options.is_empty() and count<10:
		g.choose(0)
		count+=1
	verify(count==8 and g.level==10,"chained levels cap")
	var shop:=new_game()
	shop.shopping=true
	verify(not shop.buy(2) and not shop.sell(0),"shop guards")
	shop.money=500
	for i in [26,29,35]:
		verify(shop.buy(i) and not shop.buy(i),"unique accessory single")
	shop.sell(26); shop.sell(29); shop.sell(35)
	shop.configure_slots(4, 4)
	verify(shop.buy(4) and shop.buy(5) and shop.buy(24) and shop.buy(25) and not shop.buy(6),"four accessory cap")
	verify(shop.sell(4) and shop.crit_rate()==0.05 and shop.crit_multiplier()==2.0,"glasses reset")
	verify(shop.sell(5) and shop.speed()==255 and shop.cooldown()==2.4,"shoe reset")
	for i in 3: verify(shop.buy(2),"buy shuttle")
	verify(shop.refund(2)==39 and shop.sell(2) and shop.gear[2]==0,"sale all tiers")
	shop.hp=1
	shop.buy(7)
	shop.buy(7)
	shop.next_stage()
	print("stage ",shop.stage," heals ",shop.heals," shopping ",shop.shopping)
	verify(shop.heals==0 and shop.stage==1 and not shop.shopping and not shop.buy(7),"stage reset")
	shop.elapsed=shop.StageCfg.stage_duration(shop.stage)
	shop.xp=12
	shop.roll()
	shop.step(T,Vector2.ZERO,false)
	verify(not shop.shopping and not shop.options.is_empty(),"choice before settlement")
	shop.choose(0)
	shop.step(T,Vector2.ZERO,false)
	verify(shop.shopping and shop.stage_earned==8 and shop.heals==0,"settlement after choice")
	shop.hp=2
	verify(not shop.buy(7),"egg removed from shop")
