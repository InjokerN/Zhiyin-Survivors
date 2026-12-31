extends SceneTree
const Game = preload("res://scripts/match.gd")
const C = Game.Catalog
const I = C.Item
const Card = preload("res://scripts/gear_card.gd")

func _initialize() -> void:
	var g := Game.new(183)
	var seen := {}
	assert(C.WEAPON_IDS.size()==103 and C.ACCESSORY_IDS.size()==175)
	for id in C.SHOP_IDS:
		assert(not seen.has(id) and C.synergy_of(id)>0 and not C.labels(id).is_empty())
		seen[id] = true
		assert(("闪避" in C.labels(id)) == (C.dodge_bonus(id,1)>0))
		g.gear[id] = 1
		assert(g.item_tooltip(id).labels==C.labels(id))
		g.gear[id] = 0
	assert(seen.size()==278 and C.ACCESSORY_LABELS.size()==175)
	for x in [34,230,426,622,1100]:
		var a := Rect2(x,516,160,44)
		var r := Card.bounds(a,470)
		assert(not r.intersects(a) and Rect2(0,0,1280,720).encloses(r))
	g = Game.new(183)
	assert(g.dodge_pct()==0)
	var state := g.dodge_rng.state
	g.invincible=0
	g._hurt(10)
	assert(g.dodge_rng.state==state and g.last_hurt_damage>0)
	g.options.assign([Game.Stat.DODGE,Game.Stat.HEALTH,Game.Stat.HASTE])
	g.choose(0)
	assert(g.dodge_pct()==4)
	for id in C.DODGE_WEAPONS:
		for tier in range(1,4):
			g.gear[id]=tier
			assert(g.dodge_pct()==4+C.DODGE_WEAPONS[id][tier-1])
		g.gear[id]=0
	g.money=1000
	g.shopping=true
	g.gear[I.ROPE]=1
	assert(g.preview_buy_diff(I.ROPE,1).dodge==2 and g.gear[I.ROPE]==1)
	for id in C.DODGE_ACCESSORIES:
		assert(g.preview_buy_diff(id).dodge==C.DODGE_ACCESSORIES[id])
		assert(g.gear[id]==0)
	g.gear[I.SNEAKERS]=2
	assert(g.dodge_pct()==12)
	assert(g.sell(I.SNEAKERS) and g.dodge_pct()==9)
	g.gear[I.SHUTTLECOCK]=3
	assert(g.evolve(I.SHUTTLECOCK) and g.dodge_pct()==6)
	assert(g.sell(I.ROPE) and g.dodge_pct()==4)
	g.gear[I.MINI]=1
	assert(g.buy(I.ROPE) and g.dodge_pct()==12)
	assert(g.buy(I.ROPE) and g.dodge_pct()==14)
	assert(g.sell(I.MINI) and g.dodge_pct()==8)
	g.gear[I.MINI]=6
	assert(g.panel_stats().dodge==40)
	g.xp = g.xp_for_level(40)
	for i in 30:
		g.options.clear()
		g.roll()
		assert(g.options.size()==3 and Game.Stat.DODGE not in g.options)
	g.gear[I.PR_ROD]=1
	g.graphics=true
	g.extra_fx=true
	var old_hp := g.hp
	var rng_state := g.rng.state
	for i in 10000:
		g.invincible=0.0
		g.shield_charges=1
		var prev := g.dodge_count
		g._hurt(99)
		if g.dodge_count>prev:
			assert(g.shield_charges==1 and g.last_hurt_damage==0 and is_equal_approx(g.invincible,0.35))
			var seed_state := g.dodge_rng.state
			g._hurt(99)
			assert(g.dodge_rng.state==seed_state)
		else: assert(g.shield_charges==0)
	assert(g.hp==old_hp and g.drops.is_empty() and rng_state==g.rng.state)
	assert(g.dodge_count>3800 and g.dodge_count<4200)
	print("Dodge rolls: ",g.dodge_count,"/10000")
	assert(g.bounty.stage_hits==1)
	var hit := false
	var avoided := false
	for i in 20:
		g.shield_charges=0
		g.invincible=0
		g.hp=old_hp
		g._hurt(10)
		if g.hp==old_hp: avoided=true
		else: hit=true
	assert(hit and avoided)
	assert(g.bounty.stage_hits>1)
	print("PASS: gear183 213 items, 9 dodge sources, 10000 shield checks")
	quit()
