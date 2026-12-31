extends SpriteFrames

const ExtraIcons = preload("res://scripts/gear_icons.gd")
const Art = preload("res://scripts/chick_art.gd")
const BossArt = preload("res://scripts/boss_art.gd")
# Clip name -> [frame count, FPS, loops]. Throw poses follow the same
# footfall clock as the underlying run to avoid sliding on each shot.
const CLIPS := {
	"idle":[20,10,true], "run":[12,24,true], "menu":[12,14,true],
	"gather":[12,24,true], "release":[12,24,true], "follow":[12,24,true],
	"signature":[14,16,true], "stand_shot":[6,24,false], "dash":[6,37.5,false], "hurt":[7,24,false],
	"chase":[12,20,true], "warn":[9,18.75,false], "rush":[8,21,false],
	"pop":[6,24,false], "ball":[1,1,true],
}

var outfit := 0
const HERO_CLIPS := ["idle","run","gather","release","follow","stand_shot","dash","hurt","signature"]
const TYPES := ["","red_","pan_","pea_","shield_","bomb_","medic_","split_","ninja_","magnet_","shooter_","captain_","chick_","guard_","troll_","leech_","spammer_","heckler_","mimic_","vampire_","sniper_","tank_","phantom_","bomber_","buffer_","froster_","summoner_","juggernaut_","clickbait_","copyright_","toxic_","doxxer_","clonebot_","armorbear_","dronehater_","rumor_","cancelmob_","paywall_","lasertroll_","icebreaker_","megahater_","weaver_","pinwheel_","patcher_","skipper_","scissors_","ferry_","mine_","magnetar_","splitshot_","marshal_","frost_rail_","gong_"]

# Shared clips live on this SpriteFrames resource. A hero entry owns its
# textures, including the optional training set. Publishing only adds references.
const HERO_LIMIT := 2
const BATCH_SIZE := 48
class HeroBank extends SpriteFrames:
	var accents := SpriteFrames.new()
	var heads: Dictionary[StringName, Array] = {}

var _heroes: Dictionary[Vector2i, HeroBank] = {}
var _active := Vector2i(-1,-1)
var look := Art.Style.Look.NEAT
var _pending: Array[RasterJob] = []
var generated_frames := 0

class RasterJob:
	var clip: StringName
	var svg: String
	var scale: float
	var image: Image

	func rasterize() -> void:
		var img := Image.new()
		if img.load_svg_from_string(svg,scale) != OK: return
		img.fix_alpha_edges()
		img.generate_mipmaps()
		image = img

func _rasterize(index: int) -> void:
	_pending[index].rasterize()

func _flush(target: SpriteFrames) -> void:
	if _pending.is_empty(): return
	# Each worker operates on a separate Image. Only the main thread creates
	# textures and appends them in clip order, independent of completion order.
	var group := WorkerThreadPool.add_group_task(_rasterize,_pending.size(),mini(4,_pending.size()))
	WorkerThreadPool.wait_for_group_task_completion(group)
	for job in _pending:
		if job.image == null:
			push_error("SVG render failed for "+String(job.clip))
			continue
		target.add_frame(job.clip,ImageTexture.create_from_image(job.image))
		generated_frames += 1
	_pending.clear()

func _cache(key: String, svg: String, scale := 0.75, target: SpriteFrames = self) -> void:
	var job := RasterJob.new()
	job.clip = key
	job.svg = svg
	job.scale = scale
	_pending.append(job)
	if _pending.size() >= BATCH_SIZE: _flush(target)

func dress(mask: int) -> void:
	prepare_hero(maxi(0,_active.x),look,mask)

func prepare_hero(hero_id: int, hair_state: int, mask: int) -> void:
	# All four looks share the same animation bank, even during awakening.
	look = hair_state
	var key := Vector2i(hero_id,mask)
	if key == _active: return
	if _heroes.has(_active):
		for clip in _heroes[_active].get_animation_names():
			remove_animation(clip)
	# Dictionary insertion order is the LRU order. The active entry is newest.
	var bank: HeroBank = _heroes.get(key)
	if bank != null:
		_heroes.erase(key)
	else:
		if _heroes.size() >= HERO_LIMIT:
			_heroes.erase(_heroes.keys()[0])
		bank = HeroBank.new()
		bank.remove_animation("default")
		_build_hero(bank,key,false)
	_heroes[key] = bank
	_active = key
	outfit = mask
	for clip in bank.get_animation_names():
		_publish(bank,clip)

func prepare_training() -> void:
	if not _heroes.has(_active): dress(0)
	var bank := _heroes[_active]
	if bank.has_animation("training_idle"): return
	_build_hero(bank,_active,true)
	for key in HERO_CLIPS:
		_publish(bank,"training_"+key)

func _publish(bank: SpriteFrames, clip: StringName) -> void:
	add_animation(clip)
	set_animation_speed(clip,bank.get_animation_speed(clip))
	set_animation_loop(clip,bank.get_animation_loop(clip))
	for i in bank.get_frame_count(clip):
		add_frame(clip,bank.get_frame_texture(clip,i))

func _build_hero(bank: HeroBank, key: Vector2i, training: bool) -> void:
	var art := Art.new()
	art.hero_id = key.x
	art.glasses = bool(key.y & 1)
	art.sneakers = bool(key.y & 2)
	art.necklace = bool(key.y & 4)
	if not training:
		for state in range(1,Art.Style.Look.size()):
			_cache("default",art.document(Art.Style.accent(key.x,state)),1.0,bank.accents)
		_flush(bank.accents)
	art.training = training
	for action in HERO_CLIPS:
		var name: String = ("training_" if training else "") + action
		_render_frames(art,name,action,CLIPS[action],0.55 if training else 0.75,bank)
	_flush(bank)

func _init() -> void:
	remove_animation("default")
	var art := Art.new()
	for key in CLIPS:
		if key not in HERO_CLIPS:
			_render_frames(art,key,key,CLIPS[key],2.0 if key in ["menu","ball"] else 0.75,self)
	add_animation("golden_ball")
	_cache("golden_ball",art.document(art.golden_ball()),1.5)
	for i in range(1,10):
		var key := "item"+str(i)
		add_animation(key)
		_cache(key,art.document(art.item(i)),1.5 if i==6 else 0.75)
	for id in ExtraIcons.ICONS:
		var clip:="item"+str(id)
		add_animation(clip)
		_cache(clip,ExtraIcons.document(id),1.0)
	for j in range(1,TYPES.size()):
		if j == 13: continue
		for action in ["chase","warn","rush","pop"]:
			if j>=4 and action in ["warn","rush"] and j!=8: continue
			var key: String = TYPES[j]+action
			var count: int = CLIPS[action][0]
			add_animation(key)
			set_animation_speed(key,CLIPS[action][1])
			set_animation_loop(key,CLIPS[action][2])
			for i in count:
				var u := float(i)/(count if action=="chase" else count-1)
				_cache(key,art.document(art.enemy(j,action,u)))
	add_animation("guard")
	set_animation_speed("guard",12)
	for i in 12:
		_cache("guard",art.document(art.guard_body(i/12.0)),1.0)
	for clip in ["editor", "editor_broken", "chef"]:
		add_animation(clip)
		set_animation_speed(clip, 12)
		for i in 12:
			var u := i / 12.0
			_cache(clip, art.document(BossArt.chef(u) if clip == "chef" else BossArt.editor(u, clip == "editor_broken")), 1.0)
	for clip in ["paparazzi", "paparazzi_broken", "king", "king_fan"]:
		add_animation(clip)
		set_animation_speed(clip, 12)
		for i in 12:
			var u := i / 12.0
			var drawing := BossArt.paparazzi(u, clip == "paparazzi_broken") if clip.begins_with("paparazzi") else BossArt.king(u, clip == "king_fan")
			_cache(clip, art.document(drawing), 1.0)
	add_animation("guard_cap")
	_cache("guard_cap",art.document(art.guard_cap()),1.0)
	add_animation("keeper")
	set_animation_speed("keeper",7)
	for i in 12:
		_cache("keeper",art.document(art.keeper(i/12.0)),1.0)

	_flush(self)

func _render_frames(art: Art, clip: String, key: String, spec: Array, scale: float, bank: SpriteFrames) -> void:
	var count: int = spec[0]
	bank.add_animation(clip)
	bank.set_animation_speed(clip, spec[1])
	bank.set_animation_loop(clip, spec[2])
	var transforms: Array[Transform2D] = []
	for i in count:
		var u := float(i) / maxi(1, count if spec[2] else count - 1)
		var drawing: String
		match key:
			"signature": drawing = art.signature(u)
			"ball": drawing = art.ball()
			"chase", "warn", "rush", "pop": drawing = art.rival(key, u)
			"gather", "release", "follow": drawing = art.hero("run", u, ["", "gather", "release", "follow"].find(key))
			"stand_shot": drawing = art.hero("idle", u * 0.46, [1, 1, 2, 2, 3, 3][i])
			_: drawing = art.hero(key, u)
		if bank is HeroBank: transforms.append(art.head_transform)
		_cache(clip, art.document(drawing), scale, bank)
	if bank is HeroBank: bank.heads[StringName(clip)] = transforms

func head_pose(clip: StringName, frame: int) -> Transform2D:
	return _heroes[_active].heads[clip][frame]

func accent_texture() -> Texture2D:
	if look == Art.Style.Look.NEAT: return null
	return _heroes[_active].accents.get_frame_texture("default",look-1)

func sample_frame(clip: StringName, time: float) -> Texture2D:
	return get_frame_texture(clip,frame_index(clip,time))

func frame_index(clip: StringName, time: float) -> int:
	var n := get_frame_count(clip)
	var idx := int(maxf(0,time)*get_animation_speed(clip))
	return idx % n if get_animation_loop(clip) else mini(n-1,idx)

