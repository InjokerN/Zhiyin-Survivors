extends SceneTree

const Court := preload("res://court.tscn")
var c

func _initialize() -> void:
	call_deferred("run")

func snap(name: String) -> Image:
	await process_frame
	if c.mode == c.Mode.PAUSE: c._activate("pause")
	c.queue_redraw()
	await RenderingServer.frame_post_draw
	var img := root.get_texture().get_image()
	assert(img.get_size()==Vector2i(1280,720))
	assert(img.save_png("res://build/v180-"+name+".png")==OK)
	return img

func run() -> void:
	c = Court.instantiate()
	c.persist = false
	root.add_child(c)
	c.sound.muted = true
	c.set_process(false)
	c.set_physics_process(false)
	c.clock = 1.2
	c._start(42)
	var g = c.game
	g.xp=g.xp_for_level(2)
	g.roll()
	c.mode=c.Mode.TALENT
	await snap("growth")
	c._activate(c._button_at(c.card(1).get_center()))
	assert(c.mode==c.Mode.PLAY)
	g.stage=19
	g.gear[0]=2
	g.gear[1]=3
	g.gear[2]=1
	g.money=159
	g._finish()
	g.relic_options.clear()
	c.mode=c.Mode.SHOP
	c.sweep_time=0
	c.notice_time=0
	await snap("shop")
	var first:int=g.shop.talents[0]
	c._activate(c._button_at(c.talent_rect(0).get_center()))
	assert(g.ranks[first]==1)
	c._activate(c._button_at(c.SHOP_REROLL.get_center()))
	assert(first not in g.shop.talents)
	c._start(42)
	g=c.game
	g.player=g.WORLD_CENTER+Vector2(380,110)
	c.cam_pos=c._target_cam()
	g.hp=54
	g.special.supplies.append({"kind":1,"pos":g.player,"left":1.0})
	g.special.step(g,1.0/60)
	g._passives(0.16,false)
	g.events._drop(g,g.player,6)
	g.collect_drop(0)
	assert((c.sparks.back().anchor-g.player).length()<140)
	g.gear[0]=2
	g.gear[2]=3
	for id in [0,2]:
		var dir := Vector2.RIGHT if id==0 else Vector2.LEFT
		g._fire(id,g.player+dir*160,dir)
		for k in 6: g.shots.back().trail.append(g.shots.back().pos-dir*(k+1)*12)
	assert(c._tier_color(0)==Color("72e2ff") and c._tier_color(2)==Color("d193ff"))
	await snap("pickup")
	g.gear[0]=1
	g.stage=3
	g.level=4
	g.money=17
	g.score=52
	g.events.combat_time=86.0
	for id in [1,2,3]: g.gear[id]=1
	for id in [8,45,79]: g.ranks[id]=1
	g.hp=0
	c._tick(1.0/60,Vector2.ZERO,false)
	c.transition=0
	assert(c.mode==c.Mode.LOST)
	c._activate(c._button_at(c.DETAILS.get_center()))
	await snap("details")
	g.ranks.fill(1)
	for id in g.ACCESSORY_IDS: g.gear[id]=1
	g.gear[1]=2
	g.gear[2]=3
	await snap("full")
	c._activate(c._button_at(c.TRAIT_NEXT.get_center()))
	assert(c.trait_page==1)
	c._activate(c._button_at(c.TRAIT_BACK.get_center()))
	assert(c.trait_page==0)
	c._activate(c._button_at(c.DETAILS.get_center()))
	assert(not c.result_details)
	print("PASS: progression_preview")
	c.queue_free()
	quit()
