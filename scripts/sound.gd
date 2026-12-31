extends Node

# Studio-synthesized SFX pool + seamless crossfading stereo BGM engine.
const SFX_IDS := [
	"hover", "click", "hero_select", "deploy",
	"bounce", "dribble", "pop", "critical", "clang",
	"hit", "shatter", "swoosh", "boost", "kernel",
	"finish", "fanfare", "lose", "horn", "whistle",
	"slap", "shutter", "boing", "cluck",
]

const BGM_PATHS := {
	"title": "res://assets/audio/bgm_title.ogg",
	"locker": "res://assets/audio/bgm_locker.ogg",
	"battle": "res://assets/audio/bgm_battle.ogg",
	"boss": "res://assets/audio/bgm_boss.ogg",
}

# Per-clip mix balance (dB) so frequent combat hits sit warmly under key cues.
const SFX_GAIN_DB := {
	"hover": -4.0,
	"click": -3.5,
	"hero_select": -1.5,
	"deploy": -1.5,
	"bounce": -4.5,
	"dribble": -5.0,
	"pop": -7.5,
	"critical": -2.5,
	"clang": -4.5,
	"hit": -3.0,
	"shatter": -1.0,
	"swoosh": -3.5,
	"boost": -2.5,
	"kernel": -6.5,
	"finish": -2.0,
	"fanfare": -2.0,
	"lose": -4.5,
	"horn": -6.5,
	"whistle": -6.5,
	"slap": -0.5,
	"shutter": -0.5,
	"boing": -3.5,
	"cluck": -5.0,
}

# Minimum retrigger gap (ms) for rapid-fire combat SFX to prevent overlap clipping.
const SFX_COOLDOWN_MS := {
	"pop": 38,
	"kernel": 32,
	"bounce": 42,
	"dribble": 42,
	"clang": 45,
	"critical": 42,
	"slap": 45,
	"boing": 50,
	"shutter": 55,
	"swoosh": 50,
	"cluck": 65,
}

const BGM_BASE_DB := -7.0
const BGM_DUCK_DB := -5.5
const SILENT_DB := -80.0

var clips := {}
var bgm_tracks := {}
var voices: Array[AudioStreamPlayer] = []
var index := 0

var muted := false:
	set(v):
		muted = v
		apply_volumes()
var bgm_muted := false:
	set(v):
		bgm_muted = v
		apply_volumes()
var sfx_muted := false:
	set(v):
		sfx_muted = v
var bgm_volume := 0.75:
	set(v):
		bgm_volume = clampf(v, 0.0, 1.0)
		apply_volumes()
var sfx_volume := 0.85:
	set(v):
		sfx_volume = clampf(v, 0.0, 1.0)

var current_bgm := ""
var _bgm_players: Array[AudioStreamPlayer] = []
var _bgm_active := 0
var _bgm_fade := 0.0
var _bgm_fade_dur := 0.45
var _bgm_ducked := false
var _bgm_duck_amt := 0.0
var _last_played_ms := {}
var _initialized := false

func _ready() -> void:
	if _initialized:
		return
	_initialized = true
	for i in 16:
		var voice := AudioStreamPlayer.new()
		add_child(voice)
		voices.append(voice)
	for i in 2:
		var player := AudioStreamPlayer.new()
		player.volume_db = SILENT_DB
		add_child(player)
		_bgm_players.append(player)
	for id in SFX_IDS:
		var path := "res://assets/audio/sfx_%s.wav" % id
		if ResourceLoader.exists(path):
			var stream := load(path)
			if stream is AudioStreamWAV:
				clips[id] = stream
	for id in BGM_PATHS.keys():
		var path: String = BGM_PATHS[id]
		if ResourceLoader.exists(path):
			var stream := load(path)
			if stream is AudioStreamOggVorbis:
				stream.loop = true
				bgm_tracks[id] = stream
			elif stream is AudioStreamWAV:
				stream.loop_mode = AudioStreamWAV.LOOP_FORWARD
				bgm_tracks[id] = stream
	apply_volumes()
	if not current_bgm.is_empty():
		var pending := current_bgm
		current_bgm = ""
		play_bgm(pending, 0.0)

func _bgm_target_linear() -> float:
	if muted or bgm_muted or bgm_volume <= 0.001:
		return 0.0
	var duck_db := BGM_DUCK_DB * _bgm_duck_amt
	return db_to_linear(BGM_BASE_DB + duck_db) * bgm_volume

func _linear_to_safe_db(lin: float) -> float:
	if lin <= 0.0001:
		return SILENT_DB
	return linear_to_db(lin)

func _audio_active() -> bool:
	return is_inside_tree() and AudioServer.get_driver_name() != "Dummy" and DisplayServer.get_name() != "headless"

func _exit_tree() -> void:
	for p in _bgm_players:
		p.stop()
		p.stream = null
	for v in voices:
		v.stop()
		v.stream = null
	bgm_tracks.clear()
	clips.clear()

func apply_volumes() -> void:
	if _bgm_players.size() < 2:
		return
	var target := _bgm_target_linear()
	if _bgm_fade <= 0.0:
		var active_p := _bgm_players[_bgm_active]
		var other_p := _bgm_players[1 - _bgm_active]
		active_p.volume_db = _linear_to_safe_db(target)
		other_p.volume_db = SILENT_DB
		if target <= 0.0001:
			if active_p.playing:
				active_p.stream_paused = true
		else:
			if active_p.stream != null:
				if active_p.stream_paused:
					active_p.stream_paused = false
				elif not active_p.playing and _audio_active():
					active_p.play()
	else:
		var u := 1.0 - clampf(_bgm_fade / maxf(0.001, _bgm_fade_dur), 0.0, 1.0)
		var active_p := _bgm_players[_bgm_active]
		var other_p := _bgm_players[1 - _bgm_active]
		active_p.volume_db = _linear_to_safe_db(target * u)
		other_p.volume_db = _linear_to_safe_db(target * (1.0 - u))

func set_bgm_ducked(ducked: bool) -> void:
	_bgm_ducked = ducked

func play_bgm(track: String, fade := 0.45) -> void:
	if track == current_bgm:
		apply_volumes()
		return
	current_bgm = track
	if _bgm_players.size() < 2:
		return
	if track.is_empty() or not bgm_tracks.has(track):
		for p in _bgm_players:
			p.stop()
			p.stream = null
		_bgm_fade = 0.0
		return
	var next_idx := 1 - _bgm_active
	var next_p := _bgm_players[next_idx]
	var prev_p := _bgm_players[_bgm_active]
	next_p.stream = bgm_tracks[track]
	next_p.stream_paused = false
	_bgm_active = next_idx
	if fade > 0.01 and prev_p.playing and _audio_active():
		_bgm_fade_dur = fade
		_bgm_fade = fade
		next_p.volume_db = SILENT_DB
		next_p.play()
	else:
		prev_p.stop()
		_bgm_fade = 0.0
		if _audio_active():
			next_p.play()
	apply_volumes()

func _process(dt: float) -> void:
	var dirty := false
	var duck_goal := 1.0 if _bgm_ducked else 0.0
	if absf(_bgm_duck_amt - duck_goal) > 0.005:
		_bgm_duck_amt = move_toward(_bgm_duck_amt, duck_goal, dt * 4.5)
		dirty = true
	if _bgm_fade > 0.0:
		_bgm_fade = maxf(0.0, _bgm_fade - dt)
		if _bgm_fade <= 0.0:
			var prev_p := _bgm_players[1 - _bgm_active]
			prev_p.stop()
		dirty = true
	if dirty:
		apply_volumes()

func play(id: String, pitch := 1.0) -> void:
	if muted or sfx_muted or sfx_volume <= 0.001 or not clips.has(id) or voices.is_empty():
		return
	var min_gap: int = int(SFX_COOLDOWN_MS.get(id, 0))
	if min_gap > 0:
		var now := Time.get_ticks_msec()
		var last: int = int(_last_played_ms.get(id, -99999))
		if now - last < min_gap:
			return
		_last_played_ms[id] = now
	var v := voices[index]
	index = (index + 1) % voices.size()
	v.stream = clips[id]
	v.pitch_scale = clampf(pitch, 0.5, 2.0)
	var base_db: float = float(SFX_GAIN_DB.get(id, -3.0))
	v.volume_db = base_db + linear_to_db(sfx_volume)
	if _audio_active():
		v.play()
