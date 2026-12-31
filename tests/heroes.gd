extends SceneTree

const Game = preload("res://scripts/match.gd")
const Court = preload("res://court.tscn")
const Heroes = Game.Heroes
const Id = Heroes.Id
const Item = Game.Item
const DT := 1.0/60
var flyers := 0

func _initialize() -> void:
	call_deferred("run")

func foe(g: Game, offset: Vector2, life := 5000) -> Game.Chick:
	g._spawn(Game.Kind.RED)
	var e := g.enemies.back() as Game.Chick
	e.pos = g.player+offset
	e.life = life
	e.max_life = life
	return e

func trainee() -> void:
	for id in [Id.TRAINEE,Id.ROCKER]:
		for rank in 3:
			var g := Game.new(77,id)
			g.gear.fill(0)
			g.gear[Item.BASKETBALL] = 1
			g.ranks[Game.Talent.BOUNCE] = rank
			for j in 6: foe(g,Vector2(70+j*68,0),1)
			g._fire(0,g.player,Vector2.RIGHT)
			for j in 60: g._projectiles(DT)
			assert(g.score==2+rank+int(id==Id.TRAINEE),"Unexpected basketball hit count")
			g.gear[Item.BASKETBALL] = 3
			g.gear[Item.NECKLACE] = 1
			g.shopping = true
			assert(g.evolve())
			assert(g.bounce_reach()==145+25*(rank+int(id==Id.TRAINEE)))
			g.hype.has_spot = true
			g.hype._place(g,true)
			g.player = g.hype.spot_pos
			g.hype.add_heat(10,g)
			assert(is_equal_approx(g.hype.heat,12 if id==Id.TRAINEE else 10))
			g.player += Vector2(200,0)
			g.hype.add_heat(10,g)
			assert(is_equal_approx(g.hype.heat,22 if id==Id.TRAINEE else 20))

func fighter() -> void:
	var g := Game.new(41,Id.FIGHTER)
	assert(g.hit_damage(Item.CHUCK,false)==roundi(g.DAMAGE[Item.CHUCK][0]*1.35))
	g.gear[Item.BASKETBALL]=1
	assert(is_equal_approx(g.reach(0),188*0.85))
	assert(g.range_scale(Item.CHUCK)==1.0 and g.range_scale(Item.DRONE)==1.0)
	assert(g.projected_purchase(Item.SNEAKERS).panel_stats().ranged_range==85)
	g.cds.fill(5)
	var e := foe(g,Vector2(50,0))
	var far := foe(g,Vector2(-130,0))
	g.step(DT,Vector2.RIGHT,true)
	assert(e.pos.x>g.player.x+110 and e.stun>0 and not g.passive.bumped.has(far))
	var first := e.pos
	for j in 7: g.step(DT,Vector2.RIGHT,false)
	assert(e.pos==first and g.passive.bumped.size()==1)

func rocker() -> void:
	var g := Game.new(41,Id.ROCKER)
	assert(g.hp==80 and g.max_hp()==80)
	var e := foe(g,Vector2(80,0))
	g.cds.fill(0)
	for i in 7:
		g.cds[Item.GUITAR] = 0
		g._attack(DT)
	assert(g.passive.beats==7 and e.hits==0 and g.shots.size()==21)
	g._attack(DT)
	assert(g.passive.beats==7)
	g.cds[Item.GUITAR] = 0
	g._attack(DT)
	assert(e.hits==1 and g.passive.beats==0 and g.shots.size()==24)
	g.gear.fill(0)
	g.gear[Item.HOOP]=1
	g.passive.beats=7
	e.pos=g.player+Vector2(30,0)
	foe(g,Vector2(-60,0),1)
	g._attack(DT)
	assert(g.passive.waves_pending==0 and e.hits==3)

func leader() -> void:
	var g := Game.new(13,Id.LEADER)
	assert(g.support_count==1 and is_equal_approx(g.speed(),255*0.92))
	for i in 899: g.passive.step(g,DT)
	assert(g.passive.wall_left==0)
	g.step(DT,Vector2.ZERO,false)
	assert(g.passive.wall_left==4)
	g._fire(g.ENEMY_PEA_ID,g.player+Vector2(113,0),Vector2.LEFT)
	g._fire(0,g.player,Vector2.RIGHT)
	g._projectiles(DT)
	assert(g.shots.size()==1 and g.shots[0].id==0 and g.hp==100)
	for i in 241: g.passive.step(g,DT)
	g._fire(g.ENEMY_PEA_ID,g.player,Vector2.LEFT)
	g._projectiles(DT)
	assert(g.hp<100)
	g.passive.wall_left = 1.0
	g._finish()
	var saved := g.passive.timer
	g.step(2,Vector2.ZERO,false)
	assert(g.passive.timer==saved and g.passive.wall_left==0)
	g.next_stage()
	assert(g.passive.timer==saved)

func grinder() -> void:
	var g := Game.new(41,Id.GRINDER)
	var interval := g.interval(Item.ABACUS)
	for i in 16:
		var e := foe(g,Vector2(100,0),1)
		g._damage(e,Item.ABACUS)
		assert(is_equal_approx(g.haste(),1.0+mini(i+1,15)*0.03))
	assert(is_equal_approx(g.interval(Item.ABACUS),interval/1.45))
	g.xp = 0
	g.drops.clear()
	g.options.clear()
	g.combo_time=DT
	g.step(DT,Vector2.ZERO,false)
	assert(g.combo==0 and g.haste()==1)
	g.passive.timer=20.0-DT
	g.dash_cd=1.8
	g.events.start(g,&"whistle")
	g.step(DT,Vector2.LEFT,false)
	assert(g.dash_left==0)
	g.events.clear_stage(g)
	g.step(DT,Vector2.LEFT,false,true)
	assert(g.dash_left==0 and g.hype.pose_left>0)
	for i in 43: g.step(DT,Vector2.LEFT,false)
	assert(g.dash_left>0 and g.invincible>0 and g.dash_cd<1.8 and g.dash_cd>0 and g.heading==Vector2.LEFT)
	var h := Game.new(54,Id.GRINDER)
	for i in 1199: assert(not h.passive.step(h,DT))
	var start := h.player
	h.step(DT,Vector2.DOWN,false)
	assert(h.dash_left>0 and h.player.y>start.y+10 and h.invincible>0 and h.dash_cd==0)

func fan() -> void:
	var g := Game.new(13,Id.FAN)
	assert(g.hp==140 and g.max_hp()==140 and is_equal_approx(g.body_scale(),1.15))
	assert(is_equal_approx(g.hero_radius(),g.HERO_RADIUS*1.15))
	g.passive.flyers_sent.connect(func(at,radius):
		assert(at==g.player and radius>0)
		flyers+=1)
	g.extra_fx=false
	g._hurt()
	g._hurt()
	assert(flyers==1 and g.hp<140 and g.passive.flyers_left>0)
	g.invincible = 0
	g._hurt()
	assert(flyers==2)
	g.configure_slots(2,1)
	var preview := g.projected_purchase(Item.MINI)
	assert(preview.weapon_slots==2 and preview.accessory_slots==1 and preview.max_hp()==140)
	assert(is_equal_approx(preview.body_scale(),0.92) and g.gear[Item.MINI]==0)

func key(c, code: Key) -> void:
	var event := InputEventKey.new()
	event.keycode = code
	event.pressed = true
	c._input(event)

func run() -> void:
	trainee()
	fighter()
	rocker()
	leader()
	grinder()
	fan()
	print("PASS: 6 passive and penalty scenarios")
	var c := Court.instantiate()
	c.persist=false
	root.add_child(c)
	c.sound.muted=true
	c.set_physics_process(false)
	c._activate("action")
	var ready_frames: int = c.motion.generated_frames
	key(c,KEY_LEFT)
	assert(c.locker.selected==Id.FIGHTER)
	key(c,KEY_RIGHT)
	assert(c.locker.selected==0)
	key(c,KEY_ESCAPE)
	assert(c.mode==c.Mode.TITLE)
	c._activate("action")
	assert(c.motion.generated_frames==ready_frames)
	key(c,KEY_UP)
	assert(c.locker.selected==Id.LEADER)
	key(c,KEY_W)
	assert(c.locker.selected==Id.PHOTOGRAPHER)
	key(c,KEY_DOWN)
	key(c,KEY_S)
	assert(c.locker.selected==Id.TRAINEE)
	var keys := [KEY_1,KEY_2,KEY_3,KEY_4,KEY_5,KEY_6,KEY_7,KEY_8,KEY_9,KEY_0,KEY_Z,KEY_X,KEY_C]
	for i in Heroes.NAMES.size():
		key(c,keys[i])
		assert(c.locker.selected==i)
		for j in i: assert(not c.Locker.slot(i).intersects(c.Locker.slot(j)))
		assert(c._button_at(c.Locker.POS[i]+Vector2(0,78))=="hero"+str(i))
	for i in [1,2,3,4,5,6,7,8,Id.ROSE,Id.ALCHEMIST,Id.DJ,Id.MARSHAL,0]:
		var p: Vector2 = c.Locker.slot(i).get_center()
		c.locker.point(i,c.clock)
		assert(c.locker.focused()==i)
		c._activate(c._button_at(p))
		assert(c.locker.selected==i)
		c._activate(c._button_at(c.Locker.GO.get_center()))
		var g: Game = c.game
		var starter: int = Heroes.STARTERS[i]
		assert(c.mode==c.Mode.PLAY and g.hero_id==i and c.motion._active==Vector2i(i,0))
		assert(g.owned_slots(g.WEAPON_IDS)==1 and g.gear[starter]==1 and g.hp==Heroes.HEARTS[i])
		assert(g.weapon_slots==4 and g.accessory_slots==-1)
		assert(g.support_count==int(i==Id.LEADER))
		var e := foe(g,Vector2(60,0))
		for frame in 120:
			g._attack(DT)
			g._projectiles(DT)
			if e.hits>0: break
		assert(e.hits>0 and g.damage_done[starter]>0,"Starter did not hit: "+str(i))
		g._finish()
		g.money=1000
		assert(g.buy(Item.SUNGLASSES))
		c.mode=c.Mode.SHOP
		c.sweep_time=0
		c._activate("next")
		assert(c.game.hero_id==i and c.motion._active==Vector2i(i,1))
		c._activate("pause")
		var old_timer:=g.passive.timer
		c._physics_process(1)
		assert(g.passive.timer==old_timer)
		c._activate("pause")
		g.passive.wall_left=2
		g.passive.beats=6
		g.passive.timer=13
		g.passive.flyers_left=0.5
		g.combo=8
		g.hp=0
		c._tick(DT,Vector2.ZERO,false)
		c.transition=0
		key(c,KEY_R)
		assert(c.game!=g and c.game.hero_id==i and c.game.hp==Heroes.HEARTS[i] and c.motion.outfit==0)
		assert(c.game.passive.wall_left==0 and c.game.passive.timer==0 and c.game.passive.beats==0 and c.game.passive.flyers_left==0 and c.game.combo==0)
		c.mode=c.Mode.WON if i%2 else c.Mode.LOST
		c._activate(c._button_at(c.Locker.CHANGE.get_center()))
		assert(c.mode==c.Mode.LOCKER)
	key(c,KEY_6)
	key(c,KEY_ENTER)
	assert(c.game.hero_id==5)
	c.queue_free()
	await process_frame
	print("PASS: heroes (10 starters, keyboard, mouse targets, shop, pause, death, restart and change)")
	quit()
