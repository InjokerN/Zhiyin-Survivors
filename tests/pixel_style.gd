extends SceneTree

const Court := preload("res://court.tscn")
const Profile := preload("res://scripts/profile.gd")
var c

func _initialize() -> void:
	call_deferred("run")

func press(rect:Rect2,expected:String) -> void:
	var action:String = c._button_at(rect.get_center())
	assert(action==expected)
	c._activate(action)

func run() -> void:
	var dir := ProjectSettings.globalize_path("res://build/style-test-%d"%Time.get_ticks_usec())
	assert(DirAccess.make_dir_recursive_absolute(dir)==OK)
	var path := dir.path_join("save.json")
	var old := FileAccess.open(path,FileAccess.WRITE)
	old.store_string(JSON.stringify({"best":321,"feathers":34,"effects":false}))
	old.close()
	c = Court.instantiate()
	c.config_path = dir.path_join("court.cfg")
	root.add_child(c)
	c.set_physics_process(false)
	c.set_process(false)
	c.sound.muted = true
	assert(c.best==321 and not c.fx_enabled and c.profile.feathers==34)
	assert(not c.profile.pixel_mode and c.profile.pixel_size==1 and c.profile.retro_color)
	c._activate("settings")
	press(c.style_rect(1),"style_pixel")
	assert(c.profile.pixel_mode)
	press(c.style_rect(0),"style_original")
	assert(not c.profile.pixel_mode)
	for i in 3:
		press(c.style_rect(i+3),["style_fine","style_standard","style_retro"][i])
		assert(c.profile.pixel_mode and c.profile.pixel_size==i)
	press(c.style_rect(2),"style_color")
	assert(not c.profile.retro_color)
	c.profile.reset_defaults()
	c._load_config()
	assert(c.profile.pixel_mode and c.profile.pixel_size==2 and not c.profile.retro_color)
	assert(c.best==321 and c.profile.feathers==34 and not c.fx_enabled)
	var p := Profile.new()
	p._apply_dict({"pixel_size":-4,"retro_color":"bad","pixel_mode":null,"best":70})
	assert(p.pixel_size==0 and p.retro_color and not p.pixel_mode and p.best==70)
	p._apply_dict({"pixel_size":8})
	assert(p.pixel_size==2)
	c._activate("settings_tab1")
	assert(c._button_at(c.style_rect(0).get_center())=="")
	c._activate("settings_close")
	c.persist = false
	c._start(113)
	var g = c.game
	var pos:Vector2 = g.player
	var rng_state:int = g.rng.state
	var key := InputEventKey.new()
	key.keycode = KEY_F6
	key.pressed = true
	for i in 12:
		c._input(key)
		assert(c.profile.pixel_mode==(i%2==1))
		key.echo = true
		c._input(key)
		assert(c.profile.pixel_mode==(i%2==1))
		key.echo = false
		assert(c.mode==c.Mode.PLAY and c.game==g and g.player==pos and g.rng.state==rng_state)
	c._activate("pause")
	press(c.preference_rect(3),"style_toggle")
	assert(c.mode==c.Mode.PAUSE and not c.profile.pixel_mode)
	c._activate("pause")
	assert(c.mode==c.Mode.PLAY and c.game==g)
	c.queue_free()
	await process_frame
	for f in ["court.cfg","save.json","save.json.bak"]:
		if FileAccess.file_exists(dir.path_join(f)): DirAccess.remove_absolute(dir.path_join(f))
	assert(DirAccess.remove_absolute(dir)==OK)
	print("PASS: pixel style (old save, persistence, feedback controls, pause, F6 and simulation stability)")
	quit()

