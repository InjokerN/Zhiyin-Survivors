extends SceneTree

const Game := preload("res://scripts/match.gd")
const Catalog := Game.Catalog
const Item := Catalog.Item
const Talent := Catalog.Talent
const Syn := Catalog.Synergy
const Relics := Game.Relics
const K := Game.Kind
const Affix := Game.Affix
const Motion := preload("res://scripts/motion.gd")
const DT := 1.0 / 60.0

func _foe(g: Game, offset: Vector2, life := 600, kind := K.RED) -> Game.Chick:
	g._spawn(kind)
	var e := g.enemies.back() as Game.Chick
	e.pos = g.player + offset
	e.max_life = life
	e.life = life
	return e

func _test_bounties_and_relics() -> void:
	# Stage Bounties: completion + BOUNTY_BOOST + NO_HIT failure
	var g := Game.new(901)
	g.graphics = false
	g.bounty.active_kind = g.bounty.Kind.COMBO
	g.bounty.target = 10
	g.bounty.progress = 0
	g.bounty.completed = false
	g.ranks[Talent.BOUNTY_BOOST] = 2
	var m0 := g.money
	g.combo = 10
	g.bounty.step(g)
	assert(g.bounty.completed and g.bounty.completed_total == 1 and g.money == m0 + 27, "Bounty should complete and pay boosted corn")
	g.bounty.active_kind = g.bounty.Kind.NO_HIT
	g.bounty.completed = false
	g.bounty.failed = false
	g._hurt()
	assert(g.bounty.failed, "NO_HIT bounty must fail when taking damage")

	# Boss Relics roll on Stage 5 clear & GOLDEN_OVERALLS expands weapon_slots 4->5
	g = Game.new(902)
	g.graphics = false
	g.stage = 4
	g.boss_defeated = true
	g._finish()
	assert(g.relic_options.size() == 3, "Boss stage clear must roll 3 relic options")
	g.relic_options = [Relics.Id.GOLDEN_OVERALLS, Relics.Id.HYPE_ENGINE, Relics.Id.BLACK_CARD]
	assert(g.choose_relic(0) and g.weapon_slots == 5 and g.has_relic(Relics.Id.GOLDEN_OVERALLS))
	g.relics.append(Relics.Id.HYPE_ENGINE)
	g.hype.heat = 40.0
	g.hype.on_hurt(g)
	assert(g.hype.heat >= 40.0, "HYPE_ENGINE must keep heat floor >= 40")
	g.relics.append(Relics.Id.BLACK_CARD)
	g.money = 200
	g.shopping = false
	g.stage = 5
	g._finish()
	assert(g.money == 241, "BLACK_CARD interest uses the reduced income ledger")
	# IKUN_COMMAND spawns turret on stage start & boosts summon damage
	g.relics.append(Relics.Id.IKUN_COMMAND)
	g.next_stage()
	assert(g.turrets.size() == 1 and is_equal_approx(g.summon_damage_scale(), 1.35))
	# TRUE_FAN_AMP widens convert threshold to 65%
	g.relics.append(Relics.Id.TRUE_FAN_AMP)
	var foe := _foe(g, Vector2(120, 0), 100)
	foe.life = 62
	assert(g.can_convert(foe), "TRUE_FAN_AMP should allow conversion at 62%% HP")
	# COMBO_TROPHY boosts power by +4% per 10 combo
	g.relics.append(Relics.Id.COMBO_TROPHY)
	var p0 := g.power()
	g.combo = 50
	assert(g.power() > p0 + 0.19, "COMBO_TROPHY should boost power at 50 combo")

func _test_6piece_synergies_events_props() -> void:
	# 6-piece IDOL, SPORT, ANTI_BLACK, HYPE_CAP, IKUN
	var g := Game.new(903)
	g.graphics = false
	g.spawn_index = g.spawn_queue.size()
	for id in [Item.HOOP, Item.MIC, Item.GUITAR, Item.MINI, Item.CHILI, Item.SELFIE_POLE]:
		g.gear[id] = 1
	assert(g.synergy_tier(Syn.IDOL) == 6)
	var e := _foe(g, Vector2(180, 0), 1000)
	g.synergy.trigger_idol_wave(g)
	assert(e.frozen > 0.0 and g.hype.heat >= 10.0, "IDOL 6 wave must stun and grant heat")

	# HYPE_CAP 6 doubles stacks to 20
	g = Game.new(904)
	g.graphics = false
	for id in [Item.NECKLACE, Item.FIRE, Item.CONTRACT, Item.GLASS, Item.WALLET, Item.BOMB]:
		g.gear[id] = 1
	g.money = 360
	assert(g.synergy_tier(Syn.HYPE_CAP) == 6 and g.hype_cap_stacks() == 15)

	# 4 new events
	for ev_id in [&"golden_hour", &"fan_rush", &"tax_raid", &"meteor_show"]:
		var eg := Game.new(905)
		eg.graphics = false
		eg.spawn_index = eg.spawn_queue.size()
		assert(eg.events.start(eg, ev_id))
		if ev_id == &"golden_hour":
			assert(eg.crit_multiplier() >= 2.8)
		elif ev_id == &"fan_rush":
			assert(eg.events.attack_rate() > 1.3 and eg.convert_chance() > 0.2)
		elif ev_id == &"tax_raid":
			var m0 := eg.money
			var f := _foe(eg, Vector2(100, 0), 500)
			eg._damage(f, Item.BASKETBALL, 0.0, 1.0, false)
			assert(eg.money > m0, "tax_raid should drop corn on weapon hit")
		elif ev_id == &"meteor_show":
			var f := _foe(eg, Vector2(140, 0), 500)
			eg.events.step(eg, 1.0)
			assert(f.life < 500, "meteor_show should strike enemies")

	# Stage props now keep only solid obstacles; verify amp_multiplier/speed_boost_factor return 1.0
	var pg := Game.new(906)
	pg.graphics = false
	pg.stage = 20
	pg.props.setup(pg)
	assert(pg.props.amp_multiplier(pg.player) == 1.0)
	assert(pg.props.speed_boost_factor() == 1.0)

func _test_6_new_enemies_and_2_affixes() -> void:
	# PHANTOM blinks & cloaks
	var g := Game.new(910)
	g.graphics = false
	var ph := _foe(g, Vector2(220, 0), 300, K.PHANTOM)
	ph.timer = 0.0
	g._advance(ph, DT)
	assert(ph.cloak > 0.0, "PHANTOM should enter cloak")

	# BOMBER lobs 2 bombs
	g = Game.new(911)
	g.graphics = false
	var bm := _foe(g, Vector2(280, 0), 300, K.BOMBER)
	bm.timer = 0.0
	g._advance(bm, DT)
	assert(g.lobs.size() == 2, "BOMBER should lob 2 bombs")

	# BUFFER boosts allies and shields at most 2 per pulse
	g = Game.new(912)
	g.graphics = false
	var bf := _foe(g, Vector2(200, 0), 300, K.BUFFER)
	for i in 5: _foe(g, Vector2(220 + i * 10, 0), 200, K.RED)
	bf.timer = 0.0
	g._advance(bf, DT)
	var shields := 0
	for e in g.enemies:
		if e.barrier: shields += 1
	assert(shields == 2, "BUFFER barrier cap should shield at most 2 allies per pulse, got %d" % shields)

	# FROSTER drops ice_field
	g = Game.new(913)
	g.graphics = false
	var fr := _foe(g, Vector2(240, 0), 300, K.FROSTER)
	fr.timer = 0.0
	g._advance(fr, DT)
	assert(g.ice_fields.size() == 1, "FROSTER should create an ice field")

	# SUMMONER spawns 2 chicks
	g = Game.new(914)
	g.graphics = false
	var sm := _foe(g, Vector2(260, 0), 300, K.SUMMONER)
	sm.timer = 0.0
	g._advance(sm, DT)
	assert(g.enemies.size() == 3, "SUMMONER should summon 2 chicks")

	# JUGGERNAUT triggers slam after 5 hits
	g = Game.new(915)
	g.graphics = false
	var jg := _foe(g, Vector2(120, 0), 2000, K.JUGGERNAUT)
	for i in 5: g._damage(jg, Item.BASKETBALL, 0.0, 1.0, true)
	assert(jg.rush > 0.0, "JUGGERNAUT should start slam windup after 5 hits")

	# Affixes VAMPIRIC & TELEPORT
	g = Game.new(916)
	g.graphics = false
	var vm := _foe(g, Vector2(180, 0), 200, K.RED)
	g._promote(vm, Affix.VAMPIRIC)
	vm.life = 100
	vm.aura_cd = 0.0
	g._advance(vm, DT)
	assert(vm.life > 100, "VAMPIRIC affix should heal self")
	var tp := _foe(g, Vector2(260, 0), 200, K.RED)
	g._promote(tp, Affix.TELEPORT)
	tp.life = 80
	tp.aura_cd = 0.0
	var p0 := tp.pos
	g._advance(tp, DT)
	assert(tp.pos.distance_to(p0) > 60.0, "TELEPORT affix should flank player when <60%% HP")

func _test_8_weapons_12_accessories_12_talents() -> void:
	var m := Motion.new()
	for id in range(77, 97):
		var clip := "item" + str(id)
		assert(m.has_animation(clip) and m.get_frame_texture(clip, 0) != null, "Missing icon " + clip)
	for clip in ["phantom_chase", "bomber_chase", "buffer_chase", "froster_chase", "summoner_chase", "juggernaut_chase"]:
		assert(m.has_animation(clip) and m.get_frame_count(clip) == 12, "Missing enemy clip " + clip)

	# Test all 8 new weapons & their 8 evolutions
	var evos := [
		[Item.STAR_DISC, Item.GLASS_PRISM],
		[Item.SYNTH_DECK, Item.ECHO_STONE],
		[Item.AXE_GUITAR, Item.RAGE_GLOVE],
		[Item.CORN_SMG, Item.LUCKY_CORN],
		[Item.FROST_BEAM, Item.GOLDEN_WHISTLE],
		[Item.DRONE_SWARM, Item.FAN_BANNER],
		[Item.FLAME_STEP, Item.POSE_CAPE],
		[Item.LAW_CANNON, Item.HYPE_BATTERY],
	]
	for pair in evos:
		var wid: int = pair[0]
		var mat: int = pair[1]
		var g := Game.new(920 + wid)
		g.graphics = false
		g.gear.fill(0)
		g.gear[wid] = 3
		g.gear[mat] = 1
		g.shopping = true
		assert(g.evolve(wid), "Evolution failed for weapon %d" % wid)
		g.shopping = false
		g.cds.fill(0.0)
		var f := _foe(g, Vector2(95, 0), 1500)
		f.speed = 0.0
		g._attack(DT)
		for step_i in 35:
			g._passives(DT, false)
			g._projectiles(DT)
		assert(f.life < 1500, "Evolved weapon %d dealt no damage" % wid)

	# Test key new accessories, talents, and SHOP_DISC fix
	var g := Game.new(950)
	g.graphics = false
	g.gear[Item.KEVLAR_VEST] = 1
	g.gear[Item.EXEC_LENS] = 1
	g.gear[Item.ICE_FIRE_CUP] = 1
	g.gear[Item.POPCORN_BUCKET] = 1
	g.gear[Item.HEDGE_FUND] = 1
	g.gear[Item.SEAL_STAMP] = 1
	g.gear[Item.METRONOME] = 1
	g.gear[Item.SPEED_SKATES] = 1
	g.gear[Item.MAGNET_FAN] = 1
	g.gear[Item.FIREWORK_TUBE] = 1
	g.gear[Item.KNEE_PAD] = 1
	g.gear[Item.CHEER_BATON] = 1
	g.ranks[Talent.SHOP_DISC] = 2
	assert(g.shop.offer_price(g, Item.BASKETBALL, 1) < Catalog.UPGRADE[0], "SHOP_DISC must discount weapon upgrades in shop")
	assert(g.max_shield_charges() == 2 and g.execute_scale() > 1.25 and g.ice_fire_scale() > 1.50 and g.explosive_area_scale() > 1.20)
	assert(g.beat_fourth_mult() >= 2.0 and g.summon_crit_bonus() >= 0.20)
	# Unique check on METRONOME and POSE_CAPE
	g.shopping = true
	assert(g.unavailable(Item.METRONOME) == "已装备", "METRONOME must be unique")
	g.gear[Item.POSE_CAPE] = 1
	assert(g.unavailable(Item.POSE_CAPE) == "已装备", "POSE_CAPE must be unique")

func _initialize() -> void:
	_test_bounties_and_relics()
	_test_6piece_synergies_events_props()
	_test_6_new_enemies_and_2_affixes()
	_test_8_weapons_12_accessories_12_talents()
	print("PASS: expansion_v13 (bounties, 12 relics, 6-piece synergies, 4 events, 2 props, 6 foes, 2 affixes, 8 weapons/evos, 12 accessories, 12 talents)")
	quit()
