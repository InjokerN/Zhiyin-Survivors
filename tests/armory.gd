extends SceneTree

const Game=preload("res://scripts/match.gd")
const C=Game.Catalog
const T:=1.0/60
var checks:=0
var failed:=0

func check(ok:bool,reason:String) -> void:
	checks+=1
	if not ok:
		push_error(reason)
		failed+=1

func setup() -> Game:
	var g:=Game.new(16)
	g.money=2000
	g.shopping=true
	return g

func dummy(g:Game,x:float,y:=0.0) -> Game.Chick:
	var e:=Game.Chick.new()
	e.pos=g.player+Vector2(x,y)
	e.max_life=5000
	e.life=5000
	g.enemies.append(e)
	return e

func _initialize() -> void:
	var all:Array=[]
	for page in C.PAGES:
		for id in page:
			check(id not in all and id in C.SHOP_IDS,"shelf "+str(id))
			all.append(id)
	check(all.size() == C.SHOP_IDS.size(), "shelf coverage")
	check(C.WEAPON_IDS.size() > 0 and C.ACCESSORY_IDS.size() > 0 and C.RECIPES.size() > 0, "nonempty catalog")
	for w: int in C.WEAPON_IDS:
		check(not C.NAMES[w].is_empty(), "weapon name " + str(w))
		check(C.DAMAGE[w].size() == 3, "weapon damage " + str(w))
		check(C.GAP[w].size() == 3, "weapon gap " + str(w))
		check(C.REACH[w].size() == 3, "weapon reach " + str(w))
		check(C.item_tags(w) != 0, "weapon tags " + str(w))
		check(C.synergy_of(w) > 0, "weapon synergy " + str(w))
	for a: int in C.ACCESSORY_IDS:
		check(not C.NAMES[a].is_empty(), "accessory name " + str(a))
		check(C.synergy_of(a) > 0, "accessory synergy " + str(a))
	for w: int in C.RECIPES:
		check(w in C.WEAPON_IDS and C.RECIPES[w][0] in C.ACCESSORY_IDS, "recipe refs " + str(w))
	for w:int in C.WEAPON_IDS:
		for tier in range(1,4):
			var g:=setup()
			while g.gear[w]<tier:
				if not g.buy(w): break
			check(g.gear[w]==tier,"tier "+str(w))
			g.next_stage()
			for i in 6: dummy(g,42+i*40,0)
			for frame in 260:
				g._passives(T,false)
				g._attack(T)
				g._projectiles(T)
			check(g.damage_done[w]>0,"actual attack %s tier %d"%[C.NAMES[w],tier])
			g.shopping=true
			if w!=0:
				check(g.sell(w) and g.gear[w]==0,"sale "+str(w))
	for a:int in C.ACCESSORY_IDS:
		var g:=setup()
		var cost:=g.price(a)
		var first_buy := g.buy(a)
		var second_buy := g.buy(a)
		if a in C.UNIQUE_ACCESSORIES:
			check(first_buy and not second_buy,"unique buy "+str(a))
		elif first_buy and not second_buy and g.hp_loss_of(a) > 0 and not g.can_afford_hp(a):
			check(g.gear[a]==1,"hp gate "+str(a))
		else:
			check(first_buy and second_buy and g.gear[a]==2,"stack buy "+str(a))
			check(g.sell(a) and g.gear[a]==1,"stack sell one "+str(a))
		check(g.sell(a) and g.gear[a]==0 and not g.can_sell(a),"refund "+str(a))
		if a in C.UNIQUE_ACCESSORIES:
			check(g.money==2000-cost+cost/2,"unique money "+str(a))
		check(g.power()==1.0 and g.speed()==255 and g.max_hp()==100 and g.price(2)==27,"restore "+str(a))
	for w:int in C.RECIPES:
		var g:=setup()
		var a:int=C.RECIPES[w][0]
		while g.gear[w]<3:
			if not g.buy(w): break
		check(not g.can_evolve(w) and g.buy(a),"ingredient "+str(w))
		if w==21: check(g.price(2)==36,"wallet curse active")
		var before:=g.money
		check(g.evolve(w) and not g.evolve(w) and g.money==before,"fuse "+str(w))
		if w==21: check(g.price(2)==27,"wallet curse stripped")
		check(g.gear[a]==0 and not g.sell(w),"consume and lock "+str(w))
		if a in [C.Item.SPRING, C.Item.POSE_CAPE]:
			check(not g.buy(a) and g.unavailable(a)=="已并入","merged unique lock "+str(w))
		else:
			check(g.buy(a) and g.sell(a) and g.gear[a]==0,"rebuy sell "+str(w))
		before=g.money
		g.next_stage()
		dummy(g,60)
		var side:=dummy(g,60,95)
		var far:=dummy(g,-500)
		if w==1: g._fire(4,g.player+Vector2(100,0),Vector2.LEFT)
		g._passives(T,false)
		g._attack(T)
		if w==20: check(g.drone_count()==3 and g.shots.filter(func(b):return b.id==w).size()==3,"drone trio")
		if w==13: check(g.shots.filter(func(b):return b.id==w).size()==5,"guitar fan")
		if w==3: check(not g.patches.is_empty(),"fire hoop")
		if w==17: check(g.enemies[0].frozen>0,"cola freeze")
		if w==12: check(far.hits==1,"global mic")
		if w==11:
			var ball:Game.Shot=g.shots.filter(func(b):return b.id==w)[0]
			ball.pos.x=g.PLAY_MAX.x+5
			g._projectiles(T)
			check(g.shots.filter(func(b):return b.id==w).size()==2,"split football")
		for frame in 25:
			g._passives(T,false)
			g._projectiles(T)
		if w==2: check(side.hits>0 and g.damage_done[2]>0,"lightning")
		if w==1: check(g.shots.is_empty() and g.enemies[0].hits>=2,"reflect and wave")
		if w==16: check(g.buckets.size()==4,"split bucket")
		if w==10: check(g.enemies[0].hits>=2,"bowl shock")
		if w==21:
			for i in 6:
				g._fire(21,g.player,Vector2.RIGHT)
				for frame in 6: g._projectiles(T)
			check(g.money>before,"bead income")
		g._finish()
		g.next_stage()
		check(g.evolved.has(w) and g.gear[a]==0,"persistent "+str(w))
	var full:=setup()
	for w in [0,2,3,1]:
		while full.gear[w]<3:
			if not full.buy(w): break
		check(full.buy(C.RECIPES[w][0]) and full.evolve(w),"multi")
	check(full.evolved.size()==4 and not full.buy(14) and full.owned_slots(C.ACCESSORY_IDS)==0,"four slots")
	var g:=setup()
	g.buy(32)
	check(g.hp==65 and g.max_hp()==65 and is_equal_approx(g.power(),1.6),"contract")
	g.buy(26)
	g.buy(33)
	var before_hp:=g.hp
	g._hurt()
	check(g.hp<before_hp and g.crit_multiplier()==3.5,"glass")
	g.hp=1
	g.invincible=0
	g._hurt()
	check(g.hp==33 and g.revived and not g.buy(26),"one revival")
	g=setup()
	g.buy(34)
	check(g.income(10)==12 and g.price(1)==32,"wallet")
	g.buy(30)
	g.buy(31)
	g.buy(38)
	check(is_equal_approx(g.interval(0),0.56) and is_equal_approx(g.hero_radius(),12.8) and g.pickup_radius()==200,"cooldown and body")
	g=setup()
	g.buy(29)
	g.buy(35)
	g.next_stage()
	var e:=dummy(g,40)
	g.step(T,Vector2.RIGHT,true)
	for i in 12: g.step(T,Vector2.ZERO,false)
	check(e.hits>0,"dash burst")
	g.bomb_cd=1.1
	g._passives(T,false)
	check(g.bomb_armed,"bomb warning")
	g.invincible=0
	var hp_before_bomb:=g.hp
	g._passives(1.2,false)
	check(g.hp<hp_before_bomb and not g.bomb_armed,"self damage")
	_passive_tests()
	_unlimited_and_tooltip_tests()
	print("ARMORY checks=",checks," failed=",failed)
	quit(int(failed>0))

func _unlimited_and_tooltip_tests() -> void:
	var g := setup()
	g.money = 50000
	check(g.accessory_slots == -1, "default unlimited accessory slots")
	for a in C.ACCESSORY_IDS:
		check(g.buy(a), "buy all 22 accessories " + str(a))
	for extra in [4, 5, 6, 23, 24]:
		check(g.buy(extra), "stack extra accessory " + str(extra))
	check(g.total_accessories() >= 25, "total accessories >= 25")

	var cap := setup()
	cap.money = 5000
	for i in 4:
		cap.buy(C.Item.MINI)
		cap.buy(C.Item.BATTERY)
	check(cap.body_scale() >= 0.45, "mini body_scale floor")
	check(cap.interval(0) >= C.GAP[0][0] * 0.4 - 0.001, "battery interval floor")
	check(cap.buy(C.Item.CONTRACT) and cap.max_hp() == 65, "contract down to 65 hp")
	check(not cap.buy(C.Item.CONTRACT), "contract blocked when next max_hp < 35")

	var evo := setup()
	evo.money = 5000
	while evo.gear[0] < 3: evo.buy(0)
	evo.buy(6); evo.buy(6); evo.buy(6)
	check(evo.gear[6] == 3 and evo.evolve(0) and evo.gear[6] == 2, "evolve consumes 1 stacked accessory")

	var custom := setup()
	custom.money = 5000
	custom.configure_slots(6, 3)
	for w in [1, 2, 3, 10, 11]:
		check(custom.buy(w), "custom 6 weapon slots buy " + str(w))
	check(custom.owned_slots(C.WEAPON_IDS) == 6, "6 weapons equipped")
	check(custom.buy(4) and custom.buy(5) and custom.buy(6) and not custom.buy(23), "custom 3 accessory slots cap")

	var sell_test := setup()
	check(not sell_test.can_sell(0), "cannot sell only basketball")
	check(sell_test.buy(1) and not sell_test.can_sell(0) and not sell_test.sell(0), "starter stays protected with 2nd weapon")
	check(sell_test.sell(1) and not sell_test.can_sell(0), "can sell secondary only")

	var tip_g := setup()
	tip_g.money = 5000
	tip_g.buy(4); tip_g.buy(4)
	tip_g.damage_done[0] = 123.0
	var w_tip := tip_g.item_tooltip(0)
	check(w_tip.has("title") and w_tip.has("badge") and w_tip.has("lines"), "weapon tooltip keys")
	check("\n".join(w_tip["lines"]).contains("123"), "weapon tooltip dealt damage")
	var a_tip := tip_g.item_tooltip(4)
	check(a_tip["title"].contains("×2") and "\n".join(a_tip["lines"]).contains("当前总生效"), "accessory tooltip stack and total")

func _passive_tests() -> void:
	var g:=setup()
	g.buy(1)
	g.buy(16)
	g.buy(23)
	g.buy(24)
	g.buy(36)
	g.buy(37)
	check(g.hit_damage(1,false)==21 and g.hit_damage(16,false)==39,"melee and chili")
	check(g.reach(1)==156.25,"area bonus")
	var enemy:=dummy(g,50)
	var start:=enemy.pos
	g._damage(enemy,1,20)
	check(is_equal_approx(enemy.pos.x-start.x, 35.0),"gloves")
	g=setup()
	g.buy(22)
	g.buy(27)
	g.buy(28)
	g.hp=1
	for n in 240:
		var e:=dummy(g,10)
		e.life=1
		g._damage(e,0)
	check(g.hp==9 and g.heal_cd>0,"fang cooldown")
	enemy=dummy(g,100)
	for i in 100: g._damage(enemy,0)
	check(enemy.frozen>0 and enemy.burn>0,"status procs")
	var life:=enemy.life
	g._passives(T,false)
	check(enemy.life<life,"burn damage")
	var rare_count:=[0,0]
	for index in 2:
		for n in 250:
			var sample:=Game.new(n)
			sample.gear[25]=index
			sample.shop.enter_shop(sample)
			for opt in sample.shop.talents:
				if C.TRAITS[opt][3]==1: rare_count[index]+=1
	check(rare_count[1]>rare_count[0],"clover")
	g=setup()
	g.buy(1)
	var base_r:=g.reach(0)
	var base_m:=g.reach(1)
	var base_h:=g.haste()
	g.buy(39)
	check(is_equal_approx(g.reach(0),base_r*1.40) and is_equal_approx(g.reach(1),base_m),"telescope range")
	g.buy(40)
	check(is_equal_approx(g.reach(0),base_r*1.65) and is_equal_approx(g.reach(1),base_m*1.25) and is_equal_approx(g.haste(),base_h+0.08),"selfie pole range and haste")
