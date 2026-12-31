extends "res://scripts/boss_ai.gd"

# Only the simulation advances these phases. Rendering reads the same locked targets.
const AT := 18.0
const RADIUS := 250.0
const BAND := 12.0
const WAVE_TIME := 0.82
const MAX_CALLS := 3
const NAMES := ["防伪保安登场","野蛮冲撞","野蛮冲撞","吹哨召水军","防伪棍横扫","冲击波","喘息"]
var charges := 0
var calls := 0
var ring_hit := false

func skill_label() -> String:
	if phase in [Phase.AIM, Phase.DASH]:
		return "冲撞 %d/3" % clampi(charges + int(phase == Phase.AIM), 1, 3)
	return NAMES[phase]

func entry_hint() -> String:
	return "避开冲撞路线，冲击波到来时用冲刺穿过。"

func _aim(game, e) -> void:
	origin = e.pos
	var dir:Vector2 = origin.direction_to(game.player)
	if dir.is_zero_approx(): dir = origin.direction_to(game.WORLD_CENTER)
	if dir.is_zero_approx(): dir = Vector2.RIGHT
	var distance:float = clampf(origin.distance_to(game.player)+105,250,620)
	target = (origin+dir*distance).clamp(game.PLAY_MIN,game.PLAY_MAX)
	e.aim = origin.direction_to(target)
	_begin(game,Phase.AIM,0.61 if angry else (0.84 * 0.85 if frenzied else 0.84))

func _call(game, e) -> void:
	marks.clear()
	for i in mini(4, game.Hype.MAX_ENEMIES-game.enemies.size()):
		var spot:Vector2 = e.pos+Vector2.from_angle(i*PI/2+PI/4)*155
		marks.append(spot.clamp(game.PLAY_MIN,game.PLAY_MAX))
	_begin(game,Phase.CALL,1.0)

func advance(game,e,dt:float) -> void:
	hat_time = maxf(0,hat_time-dt)
	left = maxf(0,left-dt)
	_track_pressure(game,dt)
	match phase:
		Phase.DASH:
			var before:Vector2 = e.pos
			e.pos = origin.lerp(target,1.0-left/duration)
			var nearest := before if before==e.pos else Geometry2D.get_closest_point_to_segment(game.player,before,e.pos)
			if nearest.distance_to(game.player)<=e.radius()+game.hero_radius(): game._hurt(game.boss.atk)
		Phase.WAVE:
			var previous := radius
			radius = RADIUS*(1.0-left/duration)
			var d:float = e.pos.distance_to(game.player)
			if not ring_hit and d>=previous-BAND and d<=radius+BAND:
				ring_hit = true
				game._hurt(game.boss.atk)
		Phase.REST:
			e.pos = e.pos.move_toward(game.player,(132.0 if angry else 78.0)*(1.15 if frenzied else 1.0)*movement_mult(game)*dt)
	if left>0: return
	match phase:
		Phase.ENTRY,Phase.REST:
			charges=0
			_aim(game,e)
		Phase.AIM:
			charges+=1
			_begin(game,Phase.DASH,maxf(0.18,origin.distance_to(target)/((990 if angry else (800 * 1.15 if frenzied else 800))*movement_mult(game))))
		Phase.DASH:
			if charges<3: _aim(game,e)
			elif calls<MAX_CALLS: _call(game,e)
			else: _begin(game,Phase.WINDUP,0.85)
		Phase.CALL:
			calls+=1
			for i in marks.size():
				if game.enemies.size() >= game.Hype.MAX_ENEMIES: break
				game._summon(i%2,marks[i])
			marks.clear()
			_begin(game,Phase.WINDUP,0.85 if angry else (1.1 * 0.85 if frenzied else 1.1))
		Phase.WINDUP:
			ring_hit=false
			radius=0
			_begin(game,Phase.WAVE,WAVE_TIME)
		Phase.WAVE:
			_begin(game,Phase.REST,0.85 if angry else (1.55 * 0.85 if frenzied else 1.55))
