extends SceneTree
const Sim = preload("res://scripts/match.gd")
const BUILDS = ["idle","random","orbit","ranged","melee","wealth","dodge"]
const ORDER = [
	[1,0,3,0,3,1,5],[2,0,3,0,2,3,4],[0,2,1,0,1,2,4],
	[2,0,4,0,2,2,1],[3,1,3,1,5,3,1],[6,0,2,0,4,2],[1,0,5,2,0,1,2]]
const PRIORITY = [[0,1,3,6,8,9,7],[3,10,0,2,1],[7,0,10,1,8],[10,7,6,1,0,9],[9,8,1,3,2],[10,6,0,1,3],[2,1,9,3,0]]
var dice := RandomNumberGenerator.new()

func shop(g:Sim, build:int) -> void:
	if g.hp <= 2 and g.unavailable(7) == "":
		g.buy(7)
	# Evolve any ready weapon
	for w in Sim.Catalog.RECIPES:
		if g.can_evolve(w):
			g.evolve(w)
	# Buy from real random shop offers
	for pass_i in 2:
		for idx in g.shop.offers.size():
			if g.shop.offer_unavailable(g, idx) == "":
				g.shop.buy_offer(g, idx)
		if pass_i == 0 and g.money >= g.shop.reroll_cost(g.stage) + 20 and build >= 2:
			g.shop.reroll(g)
	if g.hp < g.max_hp() and g.unavailable(7) == "":
		g.buy(7)
	g.next_stage()

func run_batch(build:int, n:int, fps:int, seed_offset:int) -> void:
	var st_count := Sim.StageCfg.stage_count()
	var clears := []
	var heart := []
	var income := []
	var levels := []
	var kills := []
	for k in st_count:
		clears.append(0)
		heart.append(0)
		income.append(0)
		levels.append(0)
		kills.append(0)
	var dmg := PackedInt64Array()
	dmg.resize(int(Sim.WEAPON_IDS.max())+1)
	var kos := PackedInt32Array()
	kos.resize(Sim.Foes.NAMES.size())
	var singles := kos.duplicate()
	var hits := 0
	var crits := 0
	for seed_id in n:
		var g := Sim.new(seed_id+seed_offset)
		dice.seed = 845+seed_id+seed_offset
		g.graphics = false
		var move := Vector2.ZERO
		while g.hp>0 and g.frame<fps*1800:
			if not g.options.is_empty():
				var pick := 0
				for id in PRIORITY[build]:
					if g.options.has(id):
						pick = g.options.find(id)
						break
				g.choose(pick)
				continue
			if g.shopping or g.won:
				var k := g.stage
				clears[k]+=1
				heart[k]+=g.hp
				income[k]+=g.stage_earned
				levels[k]+=g.level
				kills[k]+=g.score
				if g.won: break
				shop(g,build)
			var dash := false
			if build==1:
				if g.frame%int(fps*0.75)==0: move=Vector2.from_angle(dice.randf_range(0,TAU))
			elif build>=2:
				var t := g.elapsed*0.78+seed_id+seed_offset
				move = g.player.direction_to(Vector2(g.WORLD_CENTER.x+390*sin(t),g.WORLD_CENTER.y+190*cos(t)))
				if build==6 and g.dash_cd<=0 and g.frame%4==0:
					var near = g._nearest(g.player,83)
					if near:
						move=move.lerp(near.pos.direction_to(g.player),0.7)
						dash = true
			g.step(1.0/fps,move,dash)
		hits+=g.hit_count
		crits+=g.crit_count
		for id in Sim.WEAPON_IDS:
			dmg[id]+=int(g.damage_done[id])
		for i in g.kills_by_kind.size():
			kos[i]+=g.kills_by_kind[i]
			singles[i]+=g.singles_by_kind[i]
	for k in st_count:
		var denom := maxf(1,clears[k])
		for a in [heart,income,levels,kills]: a[k]=snappedf(a[k]/denom,0.1)
	for id in Sim.WEAPON_IDS: dmg[id]=int(dmg[id]/n)
	print(BUILDS[build]," n=",n," hz=",fps," seeds=",seed_offset," pass=",clears," hp=",heart," corn=",income," level=",levels," kills=",kills," hits=",hits," crits=",crits)

func _initialize() -> void:
	var args := OS.get_cmdline_user_args()
	var n := int(args[0]) if args.size()>0 else 5
	var fps := int(args[1]) if args.size()>1 else 60
	var what := int(args[2]) if args.size()>2 else -1
	var seed_offset := int(args[3]) if args.size()>3 else 0
	for i in BUILDS.size():
		if what<0 or what==i:
			run_batch(i,n,fps,seed_offset)
	quit()
