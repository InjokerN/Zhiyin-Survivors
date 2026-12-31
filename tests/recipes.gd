extends SceneTree
# Buy from real drops and rewards across Act 1 (stages 1-5). No balance overrides or injected talents.
const Game=preload("res://scripts/match.gd")
const C=Game.Catalog

static func _bot_steer(g: Game, seed_id: int) -> Array:
	var t := g.elapsed * 0.72 + seed_id
	var goal := g.WORLD_CENTER + Vector2(520 * sin(t), 260 * cos(t))
	var steer := g.player.direction_to(goal) * 0.45
	# Loose drops expire at the end of the stage. Detour for nearby rewards.
	var nearest := 450.0
	var target := goal
	for d in g.drops:
		var dist := g.player.distance_to(d.pos)
		if dist < nearest:
			target = d.pos
			nearest = dist
	for s in g.special.supplies:
		if g.player.distance_to(s.pos)<470: target = s.pos
	if target != goal: steer = g.player.direction_to(target) * 0.9
	var danger := false
	for e in g.enemies:
		var delta := g.player - e.pos
		var d := delta.length()
		if d < 210.0 and d > 0.01:
			steer += delta / (d * d) * 180.0
		if d < 88.0:
			danger = true
	if steer.length_squared() < 0.01:
		steer = Vector2.RIGHT
	return [steer.normalized(), danger]

func _initialize() -> void:
	var reached:=0
	var act1_clears:=0
	for w in C.RECIPES:
		var found:=false
		for seed_id:int in [449,747,367,161,236,42,2,19,5,10,31,67,88]:
			var g:=Game.new(seed_id)
			g.graphics=false
			var balances:Array[int]=[]
			var cleared_act1:=false
			for frame in 15000:
				if g.hp<=0 or g.won: break
				if not g.options.is_empty():
					var pick:=0
					for rank in [0,1,5,3,4,6]:
						if g.options.has(rank):
							pick=g.options.find(rank)
							break
					g.choose(pick)
					continue
				if g.shopping:
					balances.append(g.money)
					if g.stage >= 4:
						cleared_act1 = true
						if g.evolved.has(w): break
					if g.hp <= 3: g.buy(C.Item.SHIN_GUARD)
					var a:int=C.RECIPES[w][0]
					if w!=0 and not g.gear[w]: g.buy(w)
					if a!=34 and not g.gear[a]: g.buy(a)
					while g.gear[w]<3 and g.buy(w): pass
					if not g.gear[a]: g.buy(a)
					if g.can_evolve(w): g.evolve(w)
					if g.evolved.has(w):
						for id in [0,0,4,3]: g.buy(id)
					if cleared_act1: break
					g.next_stage()
				var cmd := _bot_steer(g, seed_id)
				var pose := g.bounty.active_kind==g.bounty.Kind.POSE and not g.bounty.completed and g.hype.pose_cd<=0
				if g.special.available and g.elapsed<7 and g.dash_left<=0:
					cmd[0] = g.player.direction_to(g.special.point) if g.special.hold<=0 else Vector2.ZERO
					cmd[1] = false
				g.step(1.0/60,cmd[0],cmd[1],pose)
			if not g.evolved.has(w):
				print("MISS ",C.RECIPES[w][1]," seed=",seed_id," balances=",balances," stage=",g.stage+1," hp=",g.hp," cash=",g.money," tier=",g.gear[w])
			if g.evolved.has(w):
				print(C.RECIPES[w][1]," seed=",seed_id," balances=",balances," act1_clear=",cleared_act1," kills=",g.score)
				found=true
				act1_clears+=int(cleared_act1)
				break
		if found: reached+=1
	print("ROUTES reached=",reached," act1_clears=",act1_clears)
	quit(int(reached!=C.RECIPES.size()))
