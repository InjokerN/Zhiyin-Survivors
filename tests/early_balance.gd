extends "res://tests/recipes.gd"

# Same movement and purchase priorities for cross-version comparisons.
# Real income, direct catalogue purchases, no invulnerability or forced kills.
func _initialize() -> void:
	var runs := 0
	var kills := 0
	var corn := 0
	var clears := 0
	var damage_taken := 0
	for hero in Game.Heroes.STARTERS.size():
		for seed_id in [2,5,42]:
			var g := Game.new(seed_id,hero)
			g.graphics = false
			var starter: int = Game.Heroes.STARTERS[hero]
			for frame in 7000:
				if g.hp <= 0 or (g.shopping and g.stage == 2): break
				if not g.options.is_empty():
					g.choose(0)
					continue
				if g.shopping:
					while g.gear[starter] < 3 and g.buy(starter): pass
					if starter != 0: g.buy(0)
					else: g.buy(1)
					g.next_stage()
				var cmd := _bot_steer(g,seed_id)
				var hp := g.hp
				g.step(1.0/60,cmd[0],cmd[1])
				damage_taken += maxi(0,hp-g.hp)
			assert(g.hp <= 0 or (g.shopping and g.stage == 2))
			print("hero=",hero," seed=",seed_id," stage=",g.stage+1," hp=",g.hp," kills=",g.score," corn=",g.earned)
			runs += 1
			clears += int(g.hp>0)
			kills += g.score
			corn += g.earned
	print("Early runs=",runs," clears=",clears," kills=",kills," earned=",corn," hp lost=",damage_taken)
	quit()
