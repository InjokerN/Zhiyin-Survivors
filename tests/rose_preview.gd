extends SceneTree

const Court = preload("res://court.tscn")
const Game = preload("res://scripts/match.gd")
const I = Game.Item
var c

func _initialize() -> void:
	call_deferred("run")

func snap(label:String) -> void:
	await process_frame
	if c.mode==c.Mode.PAUSE: c._activate("pause")
	c.queue_redraw()
	await RenderingServer.frame_post_draw
	var image := root.get_texture().get_image()
	assert(image.get_size()==Vector2i(1280,720))
	assert(image.save_png("res://build/v111-"+label+".png")==OK)

func run() -> void:
	c = Court.instantiate()
	c.persist = false
	root.add_child(c)
	c.sound.muted = true
	c.set_process(false)
	c.set_physics_process(false)
	c._locker()
	c.locker.choose(Game.Heroes.Id.ROSE,0.0)
	c.clock = 1.2
	c.transition = 0
	await snap("locker")
	c._activate("action")
	var g:Game = c.game
	assert(g.hero_id==Game.Heroes.Id.ROSE)
	c._start(111,Game.Heroes.Id.ROSE)
	g = c.game
	c.transition = 0
	c.cam_pos = c._target_cam()
	g.special.available = false
	g.hype.has_spot = false
	g.elapsed = 2.7
	await snap("garden")
	assert(c.farm.art.size()==3)
	var mover = g.props.items[4]
	g.player = mover.pos+Vector2(0,105)
	c.cam_pos = c._target_cam()
	await snap("cart")
	g.player = g.WORLD_CENTER
	c.cam_pos = c._target_cam()
	for i in 8:
		g._spawn(Game.Kind.RED)
		var enemy:Game.Chick = g.enemies.back()
		enemy.pos = g.player+Vector2.from_angle(i*TAU/8+0.32)*(105+i*20)
		enemy.life = 500
	g.cds[I.ROSE_SHEARS] = 0
	g._attack(1.0/60)
	assert(g.effects.any(func(fx):return fx.kind=="shears"))
	for fx in g.effects: fx.life *= 0.74
	await snap("shears")
	g.effects.clear()
	g.shopping = true
	g.money = 500
	assert(g.buy(I.ROSE_SHEARS) and g.buy(I.ROSE_SHEARS) and g.buy(I.LACE_CUFF))
	assert(g.evolve(I.ROSE_SHEARS))
	g.shopping = false
	g.cds[I.ROSE_SHEARS] = 0
	g._attack(1.0/60)
	for fx in g.effects: fx.life *= 0.74
	await snap("bloom")
	g.effects.clear()
	g.special.available = true
	g.special.point = g.player+Vector2(55,0)
	g.special.hold = 1.8
	await snap("circle")
	g.special.step(g,0.21)
	g.special.perform(g,0.66)
	await snap("dance")
	g.special.perform(g,0.8)
	g.evolved.clear()
	g.money = 318
	g._finish()
	g.relic_options.clear()
	c.mode = c.Mode.SHOP
	c.sweep_time = 0
	c.notice_time = 0
	g.gear[I.ROSE_SHEARS] = 3
	g.gear[I.LACE_CUFF] = 1
	await snap("shop")
	print("PASS: rose_preview")
	quit()
