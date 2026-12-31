extends "res://scripts/panels.gd"

const PixelStage = preload("res://scripts/pixel_stage.gd")
var pixel_stage: PixelStage
var locker := Locker.new()

func _locker() -> void:
	locker.prepare(motion)
	locker.choose(locker.selected,clock)
	locker.focus_since = clock
	mode = Mode.LOCKER
	hover = ""
	_sync_bgm()
	sound.play("click")

var config_path := "user://court.cfg"
var sweep_time := 0.0

const FUSION_SECONDS := 1.6
var fusion_left := 0.0
var confirm_evolution := false
var pose_queued := false

func _target_cam() -> Vector2:
	return (game.player - Vector2(640, 360)).clamp(Vector2.ZERO, game.WORLD_SIZE - Vector2(1280, 720))

func _ready() -> void:
	setup_art()
	# Prewarm only the selected default outfit before accepting Start.
	motion.prepare_hero(0,0,0)
	add_child(sound)
	_load_config()
	_sync_bgm()
	get_window().min_size = Vector2i(800,450)

func _sync_bgm() -> void:
	match mode:
		Mode.TITLE, Mode.WON, Mode.LOST:
			sound.play_bgm("title")
		Mode.LOCKER:
			sound.play_bgm("locker")
		Mode.PLAY, Mode.PAUSE, Mode.TALENT, Mode.RELIC, Mode.SHOP:
			if game != null and game.guard != null and not game.boss_defeated and mode != Mode.SHOP:
				sound.play_bgm("boss")
			else:
				sound.play_bgm("battle")
	sound.set_bgm_ducked(settings_open or codex_open or mode in [Mode.PAUSE, Mode.TALENT, Mode.RELIC, Mode.SHOP])

func _load_config() -> void:
	profile.legacy_path = config_path
	if config_path != "user://court.cfg":
		profile.save_path = config_path.get_base_dir().path_join("save.json")
	profile.enforce_locks = persist
	profile.load_data(persist)
	best = profile.best
	sound.muted = profile.muted
	sound.bgm_volume = profile.bgm_volume
	sound.sfx_volume = profile.sfx_volume
	sound.bgm_muted = profile.bgm_muted
	sound.sfx_muted = profile.sfx_muted
	shake_enabled = profile.shake
	numbers_enabled = profile.numbers
	fx_enabled = profile.effects

func _save() -> void:
	if not persist:
		return
	profile.best = best
	profile.muted = sound.muted
	profile.bgm_volume = sound.bgm_volume
	profile.sfx_volume = sound.sfx_volume
	profile.bgm_muted = sound.bgm_muted
	profile.sfx_muted = sound.sfx_muted
	profile.shake = shake_enabled
	profile.numbers = numbers_enabled
	profile.effects = fx_enabled
	if not profile.save_data(true): return
	var config := ConfigFile.new()
	config.load(config_path)
	config.set_value("stats", "best3", best)
	config.set_value("audio", "mute", sound.muted)
	config.set_value("display","shake",shake_enabled)
	config.set_value("display","numbers",numbers_enabled)
	config.set_value("display","effects",fx_enabled)
	config.set_value("display","pixel_mode",profile.pixel_mode)
	config.set_value("display","pixel_size",profile.pixel_size)
	config.set_value("display","retro_color",profile.retro_color)
	config.save(config_path)

func _start(seed_value := -1, character := 0) -> void:
	profile.enforce_locks = persist
	locker.choose(character,clock)
	motion.prepare_hero(character,0,0)
	game=MatchSim.new(seed_value,character,profile.danger,profile.locked_shop_weapons())
	game.impact.connect(_on_impact)
	game.hurt.connect(_on_hit)
	game.thrown.connect(_on_shot)
	game.dashed.connect(_on_dash)
	game.collected.connect(_collect)
	game.sweeping.connect(_sweep)
	game.bonus_taken.connect(func(): sound.play("boost"))
	game.guard_cue.connect(_guard_cue)
	game.pose_triggered.connect(_on_pose)
	game.event_started.connect(_event_cue)
	_enter_court()

func _event_cue(id: StringName) -> void:
	match id:
		&"bus": sound.play("horn")
		&"whistle": sound.play("whistle")
		&"awake":
			motion.prepare_training()
			sound.play("boost")
		&"airdrop", &"rescue", &"fan_parade": sound.play("swoosh")
		_: sound.play("boost",1.12)

func _guard_cue(phase:int) -> void:
	if phase in [Phase.ENTRY,Phase.CALL]: sound.play("whistle")
	elif phase==Phase.DASH: sound.play("swoosh",0.74)
	elif phase in [-1,Phase.WAVE]: sound.play("hit",0.66)
	if shake_enabled and phase in [-1,Phase.ENTRY,Phase.WAVE]: shake_left=0.17

func _sweep() -> void:
	sweep_time=1.05
	notice_time=0

func _sync_appearance() -> void:
	var mask := int(game.gear[GEAR.Item.SUNGLASSES] > 0)
	mask |= int(game.gear[GEAR.Item.SNEAKERS] > 0) << 1
	mask |= int(game.gear[GEAR.Item.NECKLACE] > 0) << 2
	motion.dress(mask)

func _enter_court() -> void:
	spot_dim = 0.0
	trait_page=0
	result_details=false
	sweep_time=0
	fusion_left=0
	confirm_evolution=false
	mode=Mode.PLAY
	game.extra_fx=fx_enabled
	shake_left=0
	stop_left=0
	stop_cd=0
	position=Vector2.ZERO
	inspect_shop=false
	sparks.clear()
	dust.clear()
	flash=0
	recoil=0
	notice_time=0
	stride_time=0
	dash_queued=false
	pose_queued=false
	last_hit=-1
	cam_pos = _target_cam()
	_sync_appearance()
	if game.events.awake_saved > 0: motion.prepare_training()
	_sync_bgm()
	sound.play("deploy")

func _on_impact(p: Vector2,kind:int,amount:int,crit:bool,killed:bool) -> void:
	if crit and shake_enabled: shake_left=maxf(shake_left,0.065)
	if fx_enabled and stop_cd<=0 and (crit and killed or amount>=90):
		stop_left=0.032
		stop_cd=0.45
	if sparks.size()>=48: sparks.pop_front()
	var label:=str(amount)+"!" if crit else str(amount)
	var stamp:=""
	match game.impact_weapon_id:
		2: stamp="函!"
		15: stamp="已存证"
		12: stamp=["鸡","你","太","美"][game.hit_count%4]
	sparks.append({"p":p,"life":FLOAT_TIME,"kind":kind,"crit":crit,"dead":killed,"label":label,"stamp":stamp,"anchor":_label_origin(p,crit),"angle":randf()*TAU,"golden":game.golden_ball and game.impact_weapon_id==0})
	if crit: sound.play("critical",randf_range(0.97,1.06))
	elif game.elapsed-last_hit>0.05:
		sound.play("clang" if kind==2 else "pop",randf_range(0.93,1.18))
		last_hit=game.elapsed

func _on_hit() -> void:
	flash=0.31
	if shake_enabled: shake_left=0.13
	sound.play("shatter" if game.gear[33]>0 else "hit")
	if game.last_hurt_damage > 0:
		game._fx("dmg", game.player + Vector2(0, -48), game.player + Vector2(0, -82), game.last_hurt_damage, "ff4d4d", 0.75)

func _on_dash() -> void:
	sound.play("swoosh")

func _on_pose(_in_spotlight: bool) -> void:
	sound.play("dribble", 1.15)
	sound.play("boost")
	if shake_enabled:
		shake_left = maxf(shake_left, 0.08)

func _on_shot(id:int) -> void:
	if id==0:
		recoil=0.17
		sound.play("dribble" if game.golden_ball else "bounce",randf_range(0.90,1.10))
	elif id==game.Item.ROSE_SHEARS:
		if game.hero_id==game.Heroes.Id.ROSE: recoil=0.17
		sound.play("swoosh",1.32)
	elif id==1: sound.play("slap",randf_range(0.94,1.08))
	elif id in [15,43,50,67,81]: sound.play("shutter",randf_range(0.95,1.08))
	elif id in [10,11,42,51,64,66,78,84]: sound.play("boing",randf_range(0.92,1.12))
	elif id in [41,53,65,77,83]: sound.play("dribble",randf_range(1.1,1.25))
	elif id in [52,80]: sound.play("kernel",randf_range(1.05,1.2))
	elif id in [44,68,82]: sound.play("cluck",randf_range(0.95,1.1))
	elif id in [63,79]: sound.play("slap",randf_range(0.95,1.12))
	elif id >= 216 and id <= 251: sound.play("swoosh" if id % 2 == 0 else "boing",randf_range(0.92,1.12))
	else: sound.play("swoosh",1.55 if id==2 else 0.86)

func _collect(n:int) -> void:
	if n<=0:
		sound.play("kernel",randf_range(0.9,1.12))
		return
	if sparks.size()>=48: sparks.pop_front()
	sparks.append({"p":game.player+Vector2(34,3),"life":FLOAT_TIME,"kind":-1,"crit":false,"dead":false,"anchor":_label_origin(game.player+Vector2(36,0),false),"label":"+"+str(n),"angle":randf()*TAU})
	sound.play("kernel",randf_range(0.9,1.12))

func _notification(what: int) -> void:
	if what == NOTIFICATION_APPLICATION_FOCUS_OUT and mode == Mode.PLAY:
		mode = Mode.PAUSE
		dash_queued = false
		pose_queued = false

func _physics_process(dt: float) -> void:
	clock += dt
	transition = maxf(0,transition - dt)
	position=Vector2.ZERO
	if settings_open or codex_open or mode != Mode.PLAY: return
	shake_left=maxf(0,shake_left-dt)
	if shake_enabled and shake_left>0:
		position=Vector2(sin(clock*154),cos(clock*121))*shake_left*32
	stop_cd=maxf(0,stop_cd-dt)
	if stop_left>0:
		stop_left=maxf(0,stop_left-dt)
		return
	var dir := Input.get_vector("ui_left","ui_right","ui_up","ui_down")
	dir.x += float(Input.is_physical_key_pressed(KEY_D)) - float(Input.is_physical_key_pressed(KEY_A))
	dir.y += float(Input.is_physical_key_pressed(KEY_S)) - float(Input.is_physical_key_pressed(KEY_W))
	_tick(dt, dir, dash_queued, pose_queued)
	dash_queued = false
	pose_queued = false

func _age_fx(dt:float) -> void:
	for i in range(sparks.size()-1,-1,-1):
		sparks[i].life -= dt
		if sparks[i].life<=0: sparks.remove_at(i)
	for i in range(dust.size()-1,-1,-1):
		dust[i].life -= dt*3.2
		if dust[i].life<=0: dust.remove_at(i)

func _tick(dt: float, dir: Vector2, dash: bool, pose := false) -> void:
	recoil=maxf(0,recoil-dt)
	_age_fx(dt)
	var prev_conv: int = game.converted_detonations
	game.step(dt,dir,dash,pose)
	if game.converted_detonations > prev_conv:
		sound.play("cluck", randf_range(0.95, 1.12))
	cam_pos = cam_pos.lerp(_target_cam(), minf(1.0, dt * 8.0))
	if game.moving and game.dash_left<=0:
		stride_time+=dt
	if fx_enabled and ((game.moving and game.frame%6==0) or game.dash_left>0):
		dust.append({"p":game.player+Vector2(randf_range(-13,13),34)-game.heading*17,"life":1.0})
	if game.hp<=0 or game.won:
		trait_page=0
		result_details=false
		mode=Mode.WON if game.won else Mode.LOST
		transition=0.35
		best=maxi(best,game.score)
		profile.settle_run(game, false)
		sound.play("fanfare" if not profile.last_new_achievements.is_empty() else ("finish" if game.won else "lose"))
		_save()
	elif not game.options.is_empty():
		mode=Mode.TALENT
		sound.play("boost")
	elif game.shopping:
		page=0
		more_stats=false
		_auto_select_recipe()
		mode = Mode.RELIC if not game.relic_options.is_empty() else Mode.SHOP
		notice_time=0
		sell_pending=-1
		_sync_appearance()
		sound.play("finish")

func _auto_select_recipe() -> void:
	for w in GEAR.RECIPES:
		if game.can_evolve(w):
			recipe_id = w
			return
	for w in GEAR.RECIPES:
		if game.gear[w] > 0 and not game.evolved.has(w):
			recipe_id = w
			return
	recipe_id = 0

func _button_at(p:Vector2) -> String:
	if sweep_time>0 or fusion_left>0: return ""
	if confirm_evolution:
		if EVOLVE_OK.has_point(p): return "fuse"
		if EVOLVE_CANCEL.has_point(p): return "cancel"
		return ""
	if SETTINGS.distance_to(p)<26: return "settings"
	if AUDIO.distance_to(p)<26: return "sound"
	if SECOND.distance_to(p)<26: return "pause" if mode in [Mode.PLAY,Mode.PAUSE] else "full"
	if settings_open:
		if SETTINGS_CLOSE.has_point(p): return "settings_close"
		for i in 2:
			if settings_tab_rect(i).has_point(p): return "settings_tab" + str(i)
		if settings_tab == 0:
			for row in 2:
				if settings_audio_toggle_rect(row).has_point(p): return "settings_toggle" + str(row)
				if settings_audio_minus_rect(row).has_point(p): return "settings_minus" + str(row)
				if settings_audio_plus_rect(row).has_point(p): return "settings_plus" + str(row)
			for i in STYLE_ACTIONS.size():
				if style_rect(i).has_point(p): return STYLE_ACTIONS[i]
			for i in 4:
				if settings_display_rect(i).has_point(p): return "settings_disp" + str(i)
		return ""
	if codex_open:
		if CODEX_CLOSE.has_point(p): return "codex_close"
		for i in 3:
			if codex_tab_rect(i).has_point(p): return "codex_tab" + str(i)
		if codex_tab in [0,1]:
			if CODEX_PREV.has_point(p): return "codex_prev"
			if CODEX_NEXT.has_point(p): return "codex_next"
		elif codex_tab == 2:
			var entries := _codex_unlock_entries()
			for i in entries.size():
				if codex_unlock_rect(i).has_point(p): return String(entries[i].action)
		return ""
	if mode==Mode.LOCKER: return locker.at(p)
	if mode in [Mode.WON,Mode.LOST] and Locker.CHANGE.has_point(p): return "change"
	if mode==Mode.TITLE:
		if START.has_point(p): return "action"
		if TITLE_CODEX.has_point(p): return "codex0"
		if TITLE_ACHIEVE.has_point(p): return "codex1"
		if TITLE_UNLOCK.has_point(p): return "codex2"
	if mode==Mode.TALENT:
		for i in 3:
			if card(i).has_point(p): return "pick"+str(i)
	if mode==Mode.RELIC:
		for i in game.relic_options.size():
			if card(i).has_point(p): return "relic"+str(i)
	if mode==Mode.SHOP and not inspect_shop:
		if MORE_STATS.has_point(p): return "more_stats"
		for i in game.shop.talents.size():
			if talent_rect(i).has_point(p) and game.shop.talents[i] not in game.shop.purchased:
				return "talent"+str(i)
		if NEXT.has_point(p): return "next"
		if SHOP_REROLL.has_point(p): return "reroll"
		for i in game.shop.offers.size():
			var slot: Dictionary = game.shop.offers[i]
			if slot.is_empty() or bool(slot.sold): continue
			if lock_rect(i).has_point(p): return "lock" + str(i)
			if offer_rect(i).has_point(p): return "offer" + str(i)
		var w_slot := 0
		for id in game.WEAPON_IDS:
			if game.gear[id] <= 0: continue
			if w_slot >= game.weapon_slots: break
			if owned_weapon_rect(w_slot).has_point(p):
				if game.can_evolve(id): return "evolve_w" + str(id)
				if game.can_sell(id): return "sell" + str(id)
			w_slot += 1
		var acc_ids: Array[int] = []
		for id in game.ACCESSORY_IDS:
			if game.gear[id] > 0: acc_ids.append(id)
		var acc_pages := maxi(1, ceili(float(acc_ids.size()) / 45.0))
		shop_acc_page = clampi(shop_acc_page, 0, acc_pages - 1)
		if acc_pages > 1:
			if ACC_PREV.has_point(p): return "acc_prev"
			if ACC_NEXT.has_point(p): return "acc_next"
		var start_idx := shop_acc_page * 45
		for k in range(start_idx, mini(start_idx + 45, acc_ids.size())):
			var id := acc_ids[k]
			var ar := owned_acc_rect(k - start_idx)
			if ar.has_point(p) and game.can_sell(id):
				return "sell" + str(id)
	if mode==Mode.PAUSE:
		for i in 4:
			if preference_rect(i).has_point(p): return "style_toggle" if i==3 else "pref"+str(i)
	if mode in [Mode.PAUSE,Mode.WON,Mode.LOST] or inspect_shop:
		if not inspect_shop and mode in [Mode.WON,Mode.LOST] and DETAILS.has_point(p): return "details"
		if (mode==Mode.PAUSE or result_details or inspect_shop) and _trait_pages()>1:
			if TRAIT_BACK.has_point(p): return "trait_back"
			if TRAIT_NEXT.has_point(p): return "trait_next"
		if RETURN.has_point(p): return "action"
		if HOME.has_point(p) and not inspect_shop: return "back"
	return ""

func _say(s:String, bad := false) -> void:
	notice_bad=bad
	notice=s
	notice_time=1.4

func _activate(action:String) -> void:
	if sweep_time>0 or fusion_left>0: return
	if confirm_evolution:
		if action=="cancel":
			confirm_evolution=false
			sound.play("click")
		elif action=="fuse" and game.evolve(recipe_id):
			confirm_evolution=false
			fusion_left=FUSION_SECONDS
			_sync_appearance()
			game.shop.refresh_offers(game)
			sound.play("swoosh")
		return
	if action=="style_toggle" or (settings_open and settings_tab==0 and action in STYLE_ACTIONS):
		match action:
			"style_toggle": profile.pixel_mode = not profile.pixel_mode
			"style_original": profile.pixel_mode = false
			"style_pixel": profile.pixel_mode = true
			"style_color": profile.retro_color = not profile.retro_color
			_:
				profile.pixel_size = STYLE_ACTIONS.find(action)-3
				profile.pixel_mode = true
		_save()
		sound.play("click")
		queue_redraw()
		return
	if action == "settings":
		settings_open = not settings_open
		if settings_open: codex_open = false
		sound.play("click")
		return
	if settings_open:
		if action == "settings_close":
			settings_open = false
			sound.play("click")
		elif action.begins_with("settings_tab"):
			settings_tab = int(action.trim_prefix("settings_tab"))
			sound.play("click")
		elif action == "settings_toggle0":
			sound.bgm_muted = not sound.bgm_muted
			_save()
			sound.play("click")
		elif action == "settings_toggle1":
			sound.sfx_muted = not sound.sfx_muted
			_save()
			sound.play("click")
		elif action == "settings_minus0":
			sound.bgm_volume = clampf(snappedf(sound.bgm_volume - 0.1, 0.05), 0.0, 1.0)
			_save()
			sound.play("click")
		elif action == "settings_plus0":
			sound.bgm_volume = clampf(snappedf(sound.bgm_volume + 0.1, 0.05), 0.0, 1.0)
			_save()
			sound.play("click")
		elif action == "settings_minus1":
			sound.sfx_volume = clampf(snappedf(sound.sfx_volume - 0.1, 0.05), 0.0, 1.0)
			_save()
			sound.play("click")
		elif action == "settings_plus1":
			sound.sfx_volume = clampf(snappedf(sound.sfx_volume + 0.1, 0.05), 0.0, 1.0)
			_save()
			sound.play("click")
		elif action == "settings_disp0":
			var win := get_window()
			win.mode = Window.MODE_FULLSCREEN if win.mode == Window.MODE_WINDOWED else Window.MODE_WINDOWED
			sound.play("click")
		elif action in ["settings_disp1", "settings_disp2", "settings_disp3"]:
			var idx := int(action.trim_prefix("settings_disp")) - 1
			match idx:
				0:
					shake_enabled = not shake_enabled
					shake_left = 0
				1: numbers_enabled = not numbers_enabled
				2:
					fx_enabled = not fx_enabled
					if game != null: game.extra_fx = fx_enabled
					stop_left = 0
					if game != null: game.effects.clear()
					dust.clear()
			_save()
			sound.play("click")
		return
	if action in ["codex", "codex0", "codex1", "codex2"]:
		profile.enforce_locks = persist
		codex_open = true
		if action != "codex":
			codex_tab = int(action.trim_prefix("codex"))
		codex_page = 0
		notice_time = 0
		sound.play("click")
		return
	if codex_open:
		if action == "codex_close":
			codex_open = false
			sound.play("click")
		elif action.begins_with("codex_tab"):
			codex_tab = int(action.trim_prefix("codex_tab"))
			codex_page = 0
			notice_time = 0
			sound.play("click")
		elif action == "codex_prev":
			codex_page = posmod(codex_page-1,_pages())
			sound.play("click")
		elif action == "codex_next":
			codex_page = (codex_page+1)%_pages()
			sound.play("click")
		elif action.begins_with("unlock_hero_"):
			var hid := int(action.trim_prefix("unlock_hero_"))
			if profile.unlock_hero(hid, persist): _say("已解锁 " + Locker.Heroes.NAMES[hid]); sound.play("boost")
			else: _say("金羽毛不足或已解锁", true)
		elif action.begins_with("unlock_weapon_"):
			var wid := int(action.trim_prefix("unlock_weapon_"))
			if profile.unlock_weapon(wid, persist): _say("已解锁 " + GEAR.NAMES[wid]); sound.play("boost")
			else: _say("金羽毛不足或已解锁", true)
		elif action == "unlock_skin_1":
			if profile.unlock_skin(1, persist): _say("已解锁顶流金冠皮肤"); sound.play("boost")
			else: _say("金羽毛不足或已解锁", true)
		elif action == "unlock_danger":
			if profile.unlock_next_danger(persist): _say("已解锁出道考核 %d 级"%profile.max_danger_unlocked); sound.play("boost")
			else: _say("金羽毛不足或已满级", true)
		return
	if mode==Mode.LOCKER:
		if action.begins_with("hero"):
			locker.choose(int(action.trim_prefix("hero")),clock)
			sound.play("hero_select")
			return
		if action in ["danger-", "danger+"]:
			profile.select_danger(profile.danger + (1 if action == "danger+" else -1))
			sound.play("click")
			return
	if mode in [Mode.WON,Mode.LOST] and action=="change" and transition<=0:
		_locker()
		return
	if mode==Mode.TALENT and action.begins_with("pick"):
		var i:=int(action.right(1))
		if i<0 or i>=game.options.size(): return
		var id:=game.options[i]
		game.choose(i)
		if game.options.is_empty(): mode=Mode.PLAY
		var stat: Array = game.STATS[id]
		_say("%s  +%d%s"%[stat[0],stat[1],stat[2]])
		sound.play("click")
		return
	if mode==Mode.RELIC and (action.begins_with("relic") or action.begins_with("pick")):
		var i := int(action.right(1))
		if game.choose_relic(i):
			mode = Mode.SHOP
			_say("已获得圣物  " + String(game.Relics.RELICS[game.relics.back()][0]))
			sound.play("boost")
		return
	if mode==Mode.SHOP and not inspect_shop:
		if not action.begins_with("sell"): sell_pending=-1
		if action.begins_with("talent"):
			var idx := int(action.trim_prefix("talent"))
			if idx<0 or idx>=game.shop.talents.size(): return
			var id: int = game.shop.talents[idx]
			if game.shop.buy_talent(game,idx):
				_say("%s   第 %d 层"%[game.TRAITS[id][0],game.ranks[id]])
				sound.play("boost")
			elif id not in game.shop.purchased: _say("玉米不足",true)
			return
		if action=="more_stats":
			more_stats=not more_stats
			return
		if action.begins_with("page"):
			page=int(action.trim_prefix("page"))
			notice_time=0
			sound.play("click")
			return
		if action.begins_with("locate_"):
			var id:int=recipe_id if action=="locate_weapon" else GEAR.RECIPES[recipe_id][0]
			for i in GEAR.PAGES.size():
				if id in GEAR.PAGES[i]: page=i
			_say("已定位  "+game.NAMES[id])
			sound.play("click")
			return
		if action.begins_with("evolve_w"):
			var id := int(action.trim_prefix("evolve_w"))
			if game.can_evolve(id):
				recipe_id = id
				confirm_evolution = true
				notice_time = 0
				sound.play("click")
			return
		if action == "acc_prev":
			shop_acc_page = maxi(0, shop_acc_page - 1)
			sound.play("click")
			return
		if action == "acc_next":
			shop_acc_page += 1
			sound.play("click")
			return
		if action=="reroll":
			if game.shop.reroll(game):
				_say("装备与天赋已刷新")
				sound.play("click")
			else:
				_say("玉米不足",true)
			return
		if action.begins_with("lock"):
			var idx := int(action.trim_prefix("lock"))
			if game.shop.toggle_lock(idx):
				_say("已锁定" if bool(game.shop.offers[idx].locked) else "已解锁")
				sound.play("click")
			return
		if action.begins_with("offer"):
			var idx := int(action.trim_prefix("offer"))
			if idx >= 0 and idx < game.shop.offers.size():
				var id := int(game.shop.offers[idx].id)
				var old_tier := game.gear[id]
				if game.shop.buy_offer(game, idx):
					_auto_select_recipe()
					_sync_appearance()
					var action_text := "已购入"
					if id in game.WEAPON_IDS and old_tier>0:
						if game.spare.has(id): action_text = "Ⅱ 级 + Ⅰ 级备用"
						else: action_text = "已合成 "+ROMAN[game.gear[id]]+" 级"
					_say(game.NAMES[id] + "  "+action_text)
					sound.play("kernel")
				else:
					_say(game.shop.offer_unavailable(game, idx),true)
			return
		if action.begins_with("buy"):
			var id:=int(action.trim_prefix("buy"))
			if game.buy(id):
				_auto_select_recipe()
				_sync_appearance()
				game.shop.refresh_offers(game)
				_say(game.NAMES[id]+("  +35 生命" if id==7 else "  已装备"))
				sound.play("kernel")
			else: _say(game.unavailable(id),true)
			return
		if action.begins_with("sell"):
			var id:=int(action.trim_prefix("sell"))
			if not game.can_sell(id): return
			if sell_pending==id:
				if game.sell(id):
					_auto_select_recipe()
					_sync_appearance()
					game.shop.refresh_offers(game)
					_say("已出售 "+game.NAMES[id])
				sell_pending=-1
			else:
				sell_pending=id
				_say("再点出售 %s · 返 %d 玉米"%[game.NAMES[id], game.refund(id)],true)
			sound.play("click")
			return
		if action=="stats":
			inspect_shop=true
			_sync_appearance()
			return
		if action=="next":
			game.next_stage()
			_enter_court()
			return
	if mode in [Mode.PAUSE,Mode.WON,Mode.LOST] or inspect_shop:
		if action=="details" and mode in [Mode.WON,Mode.LOST]:
			result_details = not result_details
			trait_page=0
			return
		if action in ["trait_back","trait_next"] and (mode==Mode.PAUSE or result_details or inspect_shop):
			trait_page = posmod(trait_page+(1 if action=="trait_next" else -1),_trait_pages())
			return
	if mode==Mode.PAUSE and action in ["pref0","pref1","pref2"]:
		match action:
			"pref0":
				shake_enabled=not shake_enabled
				shake_left=0
			"pref1": numbers_enabled=not numbers_enabled
			"pref2":
				fx_enabled=not fx_enabled
				game.extra_fx=fx_enabled
				stop_left=0
				game.effects.clear()
				dust.clear()
		_save()
		sound.play("click")
		return
	match action:
		"sound":
			sound.muted = not sound.muted
			sound.play("click")
			_save()
		"full":
			var win := get_window()
			win.mode = Window.MODE_FULLSCREEN if win.mode == Window.MODE_WINDOWED else Window.MODE_WINDOWED
		"pause":
			if mode in [Mode.PLAY,Mode.PAUSE]:
				mode = Mode.PAUSE if mode == Mode.PLAY else Mode.PLAY
				dash_queued = false
				pose_queued = false
				sound.play("click")
		"back":
			mode = Mode.TITLE
			_sync_bgm()
			sound.play("click")
		"action":
			if inspect_shop:
				inspect_shop = false
			elif mode == Mode.PAUSE:
				_activate("pause")
			elif mode == Mode.PLAY:
				dash_queued = true
			elif mode==Mode.TITLE:
				_locker()
			elif mode==Mode.LOCKER:
				profile.enforce_locks = persist
				if not profile.is_hero_unlocked(locker.selected):
					if profile.unlock_hero(locker.selected, persist):
						sound.play("boost")
				else:
					_start(-1,locker.selected)
			elif transition<=0 and mode in [Mode.WON,Mode.LOST]:
				_start(-1,game.hero_id)

func _input(event: InputEvent) -> void:
	if codex_open and not settings_open and _pages()>1:
		if event is InputEventMouseButton and event.pressed and event.button_index in [MOUSE_BUTTON_WHEEL_UP,MOUSE_BUTTON_WHEEL_DOWN]:
			_activate("codex_prev" if event.button_index==MOUSE_BUTTON_WHEEL_UP else "codex_next")
			return
		if event is InputEventKey and event.pressed and event.keycode in [KEY_LEFT,KEY_RIGHT]:
			_activate("codex_prev" if event.keycode==KEY_LEFT else "codex_next")
			return
	if mode==Mode.LOCKER and not settings_open and not codex_open:
		if event is InputEventMouseMotion:
			var old_preview := locker.preview
			var action := locker.at(get_local_mouse_position())
			locker.point(int(action.trim_prefix("hero")) if action.begins_with("hero") else -1,clock)
			if locker.preview != old_preview and locker.preview >= 0:
				sound.play("hover")
		if event is InputEventKey and event.pressed and not event.echo:
			match event.keycode:
				KEY_ESCAPE:
					_activate("back")
					return
				KEY_A, KEY_LEFT, KEY_D, KEY_RIGHT, KEY_W, KEY_UP, KEY_S, KEY_DOWN:
					var step := -1 if event.keycode in [KEY_LEFT,KEY_A] else 1
					if event.keycode in [KEY_W,KEY_UP]: step = -3
					if event.keycode in [KEY_S,KEY_DOWN]: step = 3
					locker.navigate(step,clock)
					sound.play("hero_select")
					return
				KEY_0:
					_activate("hero"+str(Locker.Id.ROSE))
					return
				KEY_Z:
					_activate("hero"+str(Locker.Id.ALCHEMIST))
					return
				KEY_X:
					_activate("hero"+str(Locker.Id.DJ))
					return
				KEY_C:
					_activate("hero"+str(Locker.Id.MARSHAL))
					return
				KEY_1, KEY_2, KEY_3, KEY_4, KEY_5, KEY_6, KEY_7, KEY_8, KEY_9:
					_activate("hero"+str(event.keycode-KEY_1))
					return
				KEY_ENTER, KEY_KP_ENTER, KEY_SPACE:
					locker.choose(locker.focused(),clock)
					_activate("action")
					return
	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		_activate(_button_at(get_local_mouse_position()))
	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_RIGHT and mode == Mode.PLAY and not settings_open and not codex_open:
		pose_queued = true
	if event is InputEventKey and event.pressed and not event.echo:
		match event.keycode:
			KEY_E:
				if mode == Mode.PLAY and not settings_open and not codex_open: pose_queued = true
			KEY_F11: _activate("full")
			KEY_F6: _activate("style_toggle")
			KEY_F1, KEY_F2, KEY_F3: _activate("pref"+str(event.keycode-KEY_F1))
			KEY_M: _activate("sound")
			KEY_ESCAPE, KEY_P:
				if settings_open: settings_open = false
				elif codex_open: codex_open = false
				elif confirm_evolution: _activate("cancel")
				elif inspect_shop: inspect_shop=false
				elif result_details and mode in [Mode.LOST,Mode.WON]: result_details=false
				else: _activate("pause")
			KEY_1, KEY_2, KEY_3: _activate("pick"+str(event.keycode-KEY_1))
			KEY_KP_1, KEY_KP_2, KEY_KP_3: _activate("pick"+str(event.keycode-KEY_KP_1))
			KEY_SPACE: _activate("action")
			KEY_ENTER, KEY_KP_ENTER:
				if mode != Mode.PLAY:
					_activate("action")
			KEY_C:
				if mode in [Mode.WON,Mode.LOST]: _activate("change")
			KEY_R:
				if mode in [Mode.WON,Mode.LOST]:
					_activate("action")

func _process(_dt: float) -> void:
	flash=maxf(0,flash-_dt)
	if fusion_left>0:
		var before:=fusion_left
		fusion_left=maxf(0,fusion_left-_dt)
		if before>0.8 and fusion_left<=0.8: sound.play("boost")
	if sweep_time>0: _age_fx(_dt)
	sweep_time=maxf(0,sweep_time-_dt)
	if codex_open or mode in [Mode.PLAY,Mode.SHOP]: notice_time=maxf(0,notice_time-_dt)
	var new_hover := _button_at(get_local_mouse_position())
	if hover != new_hover:
		hover = new_hover
		Input.set_default_cursor_shape(Input.CURSOR_POINTING_HAND if hover else Input.CURSOR_ARROW)
	_sync_bgm()
	queue_redraw()

func _draw() -> void:
	draw_origin = Vector2.ZERO
	reset_xform()
	if mode not in [Mode.LOCKER,Mode.TITLE,Mode.SHOP] and sweep_time<=0:
		spot_dim = move_toward(spot_dim,1.0 if game.hype.in_spotlight else 0.0,get_process_delta_time()*4.2)
	if profile.pixel_mode:
		if not pixel_stage:
			pixel_stage = PixelStage.new()
			pixel_stage.attach(self)
		pixel_stage.present(self)
	else:
		if pixel_stage and pixel_stage.display.visible: pixel_stage.suspend()
		if mode!=Mode.LOCKER: _draw_scene(sweep_time)
	if mode==Mode.LOCKER:
		locker.draw(self,clock,profile.pixel_mode)
	elif mode==Mode.TITLE:
		_title()
	else:
		if sweep_time<=0:
			if mode==Mode.SHOP: _shop()
			elif mode==Mode.PLAY:
				_hit_flash()
				_hud()
		draw_origin = Vector2.ZERO
		reset_xform()
		if mode==Mode.TALENT: _talent()
		if mode==Mode.RELIC: _relic_screen()
		if sweep_time<=0 and (mode in [Mode.PAUSE,Mode.WON,Mode.LOST] or inspect_shop): _summary()
	draw_origin = Vector2.ZERO
	reset_xform()
	_controls()
	if confirm_evolution: _evolution_prompt()
	if fusion_left>0: _draw_evolution(1.0-fusion_left/FUSION_SECONDS)
	if codex_open: _codex()
	if settings_open: _settings()
	if not profile.storage_notice.is_empty() and (mode == Mode.TITLE or profile.save_failed or mode in [Mode.WON,Mode.LOST]):
		word(profile.storage_notice,Vector2(640,697),16,PAPER,4)

func _controls() -> void:
	disc(SETTINGS, hover == "settings")
	gear_icon(SETTINGS)
	disc(AUDIO,hover == "sound")
	speaker(AUDIO,sound.muted)
	disc(SECOND, hover in ["pause","full"])
	if mode == Mode.PLAY:
		for x in [-5,5]:
			flat_line(SECOND+Vector2(x,-8),SECOND+Vector2(x,8),6)
	elif mode == Mode.PAUSE:
		draw_colored_polygon(PackedVector2Array([SECOND+Vector2(-7,-11), SECOND+Vector2(10,0),SECOND+Vector2(-7,11)]),INK)
	else:
		for x in [-1,1]:
			for y in [-1,1]:
				var tip := SECOND + Vector2(x,y) * 10
				flat_line(tip,tip-Vector2(x*6,0),3.5)
				flat_line(tip,tip-Vector2(0,y*6),3.5)

func _title() -> void:
	var logo_rect := Rect2(504,136+sin(clock*2)*4,680,227)
	draw_texture_rect(LOGO,logo_rect,false)
	primary_button(START, "开始游戏",hover == "action")
	_ticket(TITLE_CODEX,"codex0","图鉴",0,Color("9deaf6"),23)
	_ticket(TITLE_ACHIEVE,"codex1","成就",1,Color("ffb394"),23)
	_ticket(TITLE_UNLOCK,"codex2","解锁",2,Color("adf0c6"),23)
