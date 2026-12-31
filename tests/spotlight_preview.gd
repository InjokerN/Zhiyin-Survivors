extends SceneTree
const Court := preload("res://court.tscn")
var c

func _initialize() -> void:
	call_deferred("run")

func snap(label: String) -> Image:
	await process_frame
	if c.mode == c.Mode.PAUSE: c._activate("pause")
	c.queue_redraw()
	await RenderingServer.frame_post_draw
	var img := root.get_texture().get_image()
	assert(img.get_size()==Vector2i(1280,720))
	assert(img.save_png("res://build/spot-"+label+".png")==OK)
	return img

func run() -> void:
	c = Court.instantiate()
	c.persist = false
	root.add_child(c)
	c.sound.muted = true
	c.set_process(false)
	c.set_physics_process(false)
	c._start(42)
	var g = c.game
	assert(g.hype.has_spot)
	g.elapsed = 6
	c.clock = 6
	c.cam_pos = c._target_cam()
	var center: Vector2i = Vector2i(g.hype.spot_pos-c.cam_pos)
	for i in 11:
		g._spawn(g.Kind.RED if i%2 else g.Kind.PEA)
		g.enemies.back().pos = g.player+Vector2.from_angle(i*TAU/11)*Vector2(380,206)
	g._fire(g.ENEMY_PEA_ID,g.player+Vector2(148,60),Vector2.LEFT)
	g.hype.has_spot = false
	var off := await snap("off")
	g.hype.has_spot = true
	await snap("warmup")
	var outside := await snap("outside")
	var sample := Vector2i(160,480)
	print("Light center ",center," off=",off.get_pixelv(center).get_luminance()," on=",outside.get_pixelv(center).get_luminance())
	print("Floor off=",off.get_pixelv(sample).get_luminance()," outside=",outside.get_pixelv(sample).get_luminance())
	assert(outside.get_pixelv(center).get_luminance() > off.get_pixelv(center).get_luminance())
	assert(outside.get_pixelv(sample).get_luminance() < off.get_pixelv(sample).get_luminance())
	g.player = g.hype.spot_pos
	g.hype.step(g,0.1)
	c.spot_dim = 1
	c.cam_pos = c._target_cam()
	await snap("inside")
	g._finish()
	c.mode = c.Mode.SHOP
	c.sweep_time = 0
	g.money = 100
	assert(g.buy(0) and g.buy(1))
	await snap("shop")
	print("PASS: spotlight_preview")
	quit()
