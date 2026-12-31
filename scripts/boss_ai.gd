extends RefCounted

# Shared simulation state for the UI and encounter modules.
enum Phase { ENTRY, AIM, DASH, CALL, WINDUP, WAVE, REST }
const FRENZY_AFTER := 15.0
const INTRO := 1.35
const PRESSURE_INTERVAL := 18.0

var kind: StringName = &"guard"
var attack: StringName = &""
var phase := Phase.ENTRY
var left := INTRO
var duration := INTRO
var angry := false
var idle_hit := 0.0
var frenzied := false
var hat_time := 0.0
var hat_origin := Vector2.ZERO
var origin := Vector2.ZERO
var target := Vector2.ZERO
var marks: Array[Vector2] = []
var hazards: Array[Dictionary] = []
var radius := 0.0
var speed_mult := 1.0
var death_left := 0.0
var pressure_left := PRESSURE_INTERVAL
var pressure := false
var captured = null

func movement_mult(game) -> float:
	return speed_mult * game.hype.pressure()

func _begin(game, next: int, seconds: float) -> void:
	phase = next
	left = seconds
	duration = seconds
	if game.graphics: game.guard_cue.emit(next)

func _track_hits(dt: float) -> void:
	if phase == Phase.ENTRY: return
	idle_hit += dt
	frenzied = idle_hit >= FRENZY_AFTER

func _track_pressure(game, dt: float) -> void:
	if phase == Phase.ENTRY: return
	pressure_left -= dt
	if game.hype.in_spotlight or pose_spotlight(game.player):
		note_hit()
	else:
		_track_hits(dt)

func _take_pressure() -> bool:
	if pressure_left > 0.0: return false
	pressure_left += PRESSURE_INTERVAL
	return true

func is_airborne(foe) -> bool:
	return captured == foe and attack == &"toss" and phase == Phase.DASH

func note_hit() -> void:
	idle_hit = 0.0
	frenzied = false

func enrage(game, at: Vector2) -> void:
	if angry: return
	angry = true
	hat_time = 0.95
	hat_origin = at
	if game.graphics: game.guard_cue.emit(-1)

func on_health_changed(game, foe) -> void:
	if foe.life * 10 < foe.max_life * 3: enrage(game, foe.pos)

func on_defeated(game, _foe) -> void:
	clear()
	game.hype.push_topic("#保安帽子离家出走#", game)

func clear() -> void:
	marks.clear()
	hazards.clear()
	captured = null

func skill_label() -> String:
	return ""

func entry_hint() -> String:
	return ""

func pose_spotlight(_at: Vector2) -> bool:
	return false

func on_pose(_game) -> void:
	pass

func spawn_reserve() -> int:
	return 0

func modify_damage(_game, _foe, amount: int) -> int:
	return amount

func reflect_projectile(_game, _shot) -> bool:
	return false

func in_oil(at: Vector2) -> bool:
	for hazard in hazards:
		if hazard.kind == &"oil" and at.distance_squared_to(hazard.p) <= float(hazard.radius) ** 2:
			return true
	return false

func advance(_game, _foe, _dt: float) -> void:
	pass

func _swept_contact(game, from: Vector2, to: Vector2, width: float) -> bool:
	var nearest := from if from == to else Geometry2D.get_closest_point_to_segment(game.player, from, to)
	return nearest.distance_to(game.player) <= width + game.hero_radius()

func _new_hazard(type: StringName, from: Vector2, to: Vector2, seconds: float, width: float, velocity := Vector2.ZERO) -> void:
	hazards.append({"kind": type, "p": from, "origin": from, "target": to, "left": seconds,
		"duration": seconds, "radius": width, "v": velocity})

func _step_hazards(game, dt: float) -> void:
	for index in range(hazards.size() - 1, -1, -1):
		var hazard := hazards[index]
		var travel := minf(dt, hazard.left)
		hazard.left = maxf(0.0, hazard.left - dt)
		match hazard.kind:
			&"wall", &"reflect":
				var last: Vector2 = hazard.p
				hazard.p += hazard.v * travel
				if _swept_contact(game, last, hazard.p, hazard.radius):
					game._hurt(game.boss.atk)
					hazards.remove_at(index)
					continue
			&"egg", &"toss", &"ball":
				hazard.p = hazard.origin.lerp(hazard.target, 1.0 - hazard.left / hazard.duration)
				if hazard.left <= 0.0:
					if game.player.distance_to(hazard.target) <= float(hazard.radius) + game.hero_radius():
						game._hurt(game.boss.atk)
					if hazard.kind == &"toss":
						_release_toss(game, hazard.target)
			&"oil":
				pass
		if hazard.left <= 0.0:
			hazards.remove_at(index)

func _release_toss(_game, _at: Vector2) -> void:
	pass
