extends SceneTree
class PreviewCourt extends "res://scripts/court.gd":
	var focus_id := -1
	func _shop() -> void:
		super._shop()
		if focus_id>=0: GearCard.draw(self,owned_weapon_rect(0),game,focus_id)

var c
func _initialize() -> void:
	call_deferred("run")

func snap(key: String) -> void:
	c.queue_redraw()
	await RenderingServer.frame_post_draw
	assert(root.get_texture().get_image().save_png("res://build/v183-"+key+".png")==OK)

func run() -> void:
	c = PreviewCourt.new()
	c.persist=false
	root.add_child(c)
	c.sound.muted=true
	c.set_process(false)
	c.set_physics_process(false)
	c._start(183)
	var g = c.game
	g.money=350
	g.stage=12
	g.gear[0]=3
	g.damage_done[0]=8642
	g.gear[41]=2
	g.gear[31]=1
	g._finish()
	g.relic_options.clear()
	c.mode=c.Mode.SHOP
	c.sweep_time=0
	c.notice_time=0
	c.more_stats=true
	g.shop.offers[0]=g.shop._make_offer(g,149,1)
	g.shop.offers[1]=g.shop._make_offer(g,53,2)
	g.shop.offers[2]=g.shop._make_offer(g,77,2)
	await process_frame
	c.hover=""
	c.focus_id=0
	await snap("weapon")
	c.focus_id=-1
	c.hover="offer0"
	await snap("accessory")
	c.hover="offer1"
	await snap("preview")
	c.hover=""
	for id in g.SHOP_IDS:
		g.gear[id]=3 if id in g.WEAPON_IDS else 2
	for id in g.SHOP_IDS:
		c.focus_id=id
		c.queue_redraw()
		await RenderingServer.frame_post_draw
	for id in g.Catalog.RECIPES:
		g.evolved[id]=g.Catalog.RECIPES[id][0]
		c.focus_id=id
		c.queue_redraw()
		await RenderingServer.frame_post_draw
	c.focus_id=-1
	c._start(183)
	g=c.game
	g.gear[31]=1
	c.mode=c.Mode.TALENT
	g.options.assign([0,g.Stat.DODGE,1])
	await snap("growth")
	print("PASS: gear183_preview ",g.SHOP_IDS.size()," items, ",g.Catalog.RECIPES.size()," evolutions")
	c.queue_free()
	quit()
