extends SceneTree
const Court := preload("res://court.tscn")
var c
var contact := Image.create(1440,810,false,Image.FORMAT_RGB8)
var details := Image.create(1050,900,false,Image.FORMAT_RGB8)

func _initialize() -> void:
	call_deferred("run")

func capture() -> Image:
	await process_frame
	if c.mode==c.Mode.PAUSE: c._activate("pause")
	c.queue_redraw()
	await RenderingServer.frame_post_draw
	var img := root.get_texture().get_image()
	img.convert(Image.FORMAT_RGB8)
	assert(img.get_size()==Vector2i(1280,720))
	return img

func run() -> void:
	c = Court.instantiate()
	c.persist = false
	root.add_child(c)
	c.sound.muted = true
	c.set_process(false)
	c.set_physics_process(false)
	for i in 9:
		c._start(190+i,i)
		var g = c.game
		g.elapsed = 2.7
		g.hype.has_spot = false
		g.special.available = false
		c.transition = 0
		c.cam_pos = c._target_cam()
		var img := await capture()
		assert(c.farm.current==i and c.farm.art.size()==3)
		assert(img.save_png("res://build/v190-map%d.png"%i)==OK)
		img.resize(480,270,Image.INTERPOLATE_LANCZOS)
		contact.blit_rect(img,Rect2i(0,0,480,270),Vector2i(i%3*480,i/3*270))
		var mover = g.props.items[4]
		assert(mover.kind==&"truck")
		g.player = mover.pos+Vector2(0,105)
		c.cam_pos = c._target_cam()
		var edge := await capture()
		var point := Vector2i(mover.pos-c.cam_pos)
		details.blit_rect(edge,Rect2i(point-Vector2i(175,125),Vector2i(350,300)),Vector2i(i%3*350,i/3*300))
		g.stage=24
		g.player=g.WORLD_CENTER
		g._prepare_waves()
		c.cam_pos=c._target_cam()
		await capture()
	c._locker()
	c.transition=0
	var locker := await capture()
	assert(locker.save_png("res://build/v190-locker.png")==OK)
	assert(contact.save_png("res://build/v190-all.png")==OK)
	assert(details.save_png("res://build/v190-movers.png")==OK)
	print("PASS: venue_preview")
	quit(0)
