extends SceneTree

const Court := preload("res://court.tscn")
var c

func _initialize() -> void:
	call_deferred("run")

func snap(label:String) -> void:
	await process_frame
	c.queue_redraw()
	await RenderingServer.frame_post_draw
	var img := root.get_texture().get_image()
	assert(img.get_size()==Vector2i(1280,720))
	assert(img.save_png("res://build/v112-"+label+".png")==OK)

func run() -> void:
	c = Court.instantiate()
	c.persist = false
	root.add_child(c)
	c.sound.muted = true
	c.set_physics_process(false)
	c.set_process(false)
	c.clock = 1.2
	c._start(42,9)
	var g = c.game
	c.transition = 0
	g.gear[0] = 2
	g.gear[1] = 3
	g.gear[2] = 1
	for id in g.ACCESSORY_IDS.slice(0,28):
		g.gear[id] = 1
	for id in [0,13,20,21,32,35,39,44,56,61]:
		g.ranks[id] = 1
	g.ranks[0] = 3
	g.stage = 12
	g.events.combat_time = 426.0
	g.level = 12
	g.xp = g.xp_for_level(g.level)
	g.hp = g.max_hp()
	g.score = 713
	g.peak_combo = 37
	g.gear[5] = 2
	g.money = 159
	c.mode = c.Mode.PAUSE
	await snap("pause")
	c.mode = c.Mode.PLAY
	g._finish()
	g.relic_options.clear()
	c.mode = c.Mode.SHOP
	c.sweep_time = 0
	c.notice_time = 0
	await snap("shop")
	print("PASS: difficulty preview")
	quit()

