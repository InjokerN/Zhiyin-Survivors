extends SceneTree

const Game = preload("res://scripts/match.gd")
const C = Game.Catalog
const K = Game.Kind
const I = C.Item
const Icons = preload("res://scripts/gear_icons.gd")
const Motion = preload("res://scripts/motion.gd")
const DT := 1.0/60

func spawn(g:Game, kind:int, x:float) -> Game.Chick:
	g._spawn(kind)
	var e:Game.Chick=g.enemies.back()
	e.pos=g.player+Vector2(x,0)
	e.timer=0
	e.life=1000
	e.max_life=1000
	e.affix=0
	e.barrier=false
	return e

func _initialize() -> void:
	assert(C.SHOP_IDS.size()==278 and C.RECIPES.size()==90)
	assert(Game.Foes.NAMES.size()==53 and Motion.TYPES.size()==53)
	for row in Game.Foes.HP: assert(row.size()==53)
	for id in range(I.BATON,I.CROWN+1):
		var img:=Image.new()
		assert(img.load_svg_from_string(Icons.document(id))==OK and img.get_used_rect().has_area())
		assert(not C.ITEM_INFO[id].is_empty() and not C.labels(id).is_empty())
		var g:=Game.new(110)
		g.shopping=true
		g.money=5000
		if id in C.ACCESSORY_IDS:
			var base:=stats(g)
			assert(g.buy(id) and stats(g)!=base,C.NAMES[id])
			assert(g.sell(id) and stats(g)==base)
			continue
		var mat:int=C.RECIPES[id][0]
		for i in 3: assert(g.buy(id))
		assert(g.gear[id]==3 and g.buy(mat) and g.can_evolve(id))
		var count:=g.synergy_counts()
		assert(g.evolve(id) and g.gear[mat]==0 and g.synergy_counts()==count)
		g.shopping=false
		var friend:=spawn(g,K.RED,80)
		friend.converted=true
		for i in 6: spawn(g,K.PURPLE,90+i*32)
		g.gear[0]=0
		g._attack(DT)
		assert(g.damage_done[id]>0 and friend.life==1000,C.NAMES[id])
	test_foes()
	test_events()
	print("PASS: tour 18 evolutions, 31 buy/sell, 49 icons, 12 foe behaviors, 7 event effects")
	quit()

func stats(g:Game) -> Array:
	return [g.crit_rate(),g.crit_multiplier(),g.max_hp(),g.power(),g.defense(),g.haste(),g.speed(),
		g.dodge_pct(),g.cooldown(),g.range_scale(),g.area_scale(),g.elite_boss_damage_scale(),
		g.knockback_scale(),g.frost_bonus_scale(),g.burn_mult(),g.explosive_area_scale(),
		g.thorns_damage(),g.convert_bonus(),g.summon_damage_scale(),g.pose_cooldown(),g.heat_gain_scale(),
		g.pickup_radius(),g.echo_chance(),g.beat_fourth_mult(),g.clear_bonus_scale(),g.xp_scale(),
		g.bounty_reward_scale(),g._gear_income_pct(),g.hit_damage(I.PADDLE,false),g.hit_damage(0,false)]

func test_foes() -> void:
	var gates:=[6,7,8,9,10,11,12,13,14,16,18,20]
	for kind in range(K.WEAVER,K.GONG+1):
		var gate:int=gates[kind-K.WEAVER]
		for stage in 25:
			var present:=false
			for row in Game.StageCfg._weighted_pool(stage,2):
				if row[0]==kind: present=true
			assert(present==(stage+1>=gate))
		var g:=Game.new(77)
		var e:=spawn(g,kind,128)
		var ally:=spawn(g,K.PEA,185)
		ally.life=200
		ally.timer=3.0
		var pos:=e.pos
		var hero:=g.player
		g.invincible=0.0
		var hp:=g.hp
		g._advance(e,DT)
		if kind in Game.TourFoes.RANGE_LIMIT:
			assert(e.rush>0 and g.hp==hp and g.shots.is_empty())
			for frame in 53: g._advance(e,DT)
			assert(e.rush<=0)
		match kind:
			K.WEAVER: assert(e.pos.y!=pos.y)
			K.PINWHEEL: assert(g.shots.size()==4)
			K.PATCHER: assert(ally.life>200)
			K.SKIPPER: assert(e.pos.distance_to(pos)>140)
			K.SCISSORS: assert(g.shots.size()==2 and g.shots[0].pos!=g.shots[1].pos)
			K.FERRY: assert(ally.timer<3.0 and ally.drum_boost_left>0)
			K.MINE,K.GONG: assert(g.hp<hp)
			K.MAGNETAR: assert(g.player!=hero)
			K.SPLITSHOT: assert(g.shots.size()==3)
			K.MARSHAL: assert(ally.barrier)
			K.FROST_RAIL: assert(g.ice_fields.size()==3)
	var safe:=Game.new(77)
	var gong:=spawn(safe,K.GONG,63)
	gong.rush=0.001
	safe.invincible=0
	safe._advance(gong,DT)
	assert(safe.hp==safe.max_hp())

func test_events() -> void:
	for id in [&"mute",&"collect",&"encore",&"checkin",&"thaw",&"crack",&"relay"]:
		var g:=Game.new(81)
		var e:=spawn(g,K.PURPLE,120)
		var other:=spawn(g,K.RED,160)
		g.dash_cd=1.0
		g.cds[0]=1.0
		e.barrier=id==&"crack"
		g._fire(g.ENEMY_PEA_ID,e.pos,Vector2.LEFT)
		g._fire(0,g.player,Vector2.RIGHT)
		g.events._drop(g,e.pos,2)
		var d:=g.player.distance_to(g.drops[0].pos)
		assert(g.events.start(g,id))
		g.events.step(g,DT)
		match id:
			&"mute": assert(g.shots.size()==1 and g.shots.front().id==0)
			&"collect": assert(g.player.distance_to(g.drops[0].pos)<d)
			&"encore": assert(g.dash_cd==0 and g.cds[0]<0.5)
			&"checkin":
				g.player=g.events.zones.front().p
				var cash:=g.money
				for i in 3: g.events.step(g,DT)
				assert(g.money==cash+6 and g.events.zones.is_empty())
			&"thaw":
				assert(e.frozen>0)
				for i in 91: g.events.step(g,DT)
				assert(e.burn>0)
				g._passives(DT,false)
				assert(e.life<1000)
			&"crack": assert(not e.barrier and e.fragile>0)
			&"relay": assert(other.life<e.life and e.life<1000)
		for i in 610: g.events.step(g,DT)
		assert(g.events.active==&"" and g.events.zones.is_empty())
