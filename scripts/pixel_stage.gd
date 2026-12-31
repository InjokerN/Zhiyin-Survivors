extends "res://scripts/theatre.gd"

# The world draws into one off-screen texture. Only the world goes through
# the shader. Labels and health bars are replayed above it in logical units.
const Paint = preload("res://scripts/paint.gd")
const PixelShader = preload("res://scripts/pixel_style.gdshader")
const BLOCKS := [2.0,3.0,4.0]
var viewport := SubViewport.new()
var display := TextureRect.new()
var labels := Paint.new()
var shader_mat := ShaderMaterial.new()
var words: Array[Array] = []
var bars: Array[Array] = []
var sweep := 0.0
var crown := false
var locker
var profile

func attach(court) -> void:
	motion = court.motion
	locker = court.locker
	profile = court.profile
	farm = court.farm
	texture_filter = court.texture_filter
	labels.font = court.font
	labels.heavy = court.heavy
	labels.texture_filter = court.texture_filter
	viewport.size = Vector2i(1280,720)
	viewport.disable_3d = true
	viewport.gui_disable_input = true
	court.add_child(viewport)
	viewport.add_child(self)
	shader_mat.shader = PixelShader
	display.material = shader_mat
	display.mouse_filter = Control.MOUSE_FILTER_IGNORE
	display.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	display.texture_repeat = CanvasItem.TEXTURE_REPEAT_DISABLED
	display.texture = viewport.get_texture()
	display.size = Vector2(viewport.size)
	display.z_index = -2
	labels.z_index = -1
	court.add_child(display)
	court.add_child(labels)
	labels.draw.connect(_draw_labels)

func suspend() -> void:
	display.hide()
	labels.hide()
	viewport.render_target_update_mode = SubViewport.UPDATE_DISABLED
	game = null
	words.clear()
	bars.clear()

func present(court) -> void:
	game = court.game
	mode = court.mode
	clock = court.clock
	cam_pos = court.cam_pos.round()
	flash = court.flash
	recoil = court.recoil
	stride_time = court.stride_time
	spot_dim = court.spot_dim
	fx_enabled = court.fx_enabled
	numbers_enabled = court.numbers_enabled
	dust = court.dust
	sparks = court.sparks
	sweep = court.sweep_time
	crown = court.wears_crown()
	var block:float = BLOCKS[court.profile.pixel_size]
	shader_mat.set_shader_parameter("block",block)
	shader_mat.set_shader_parameter("retro",court.profile.retro_color)
	shader_mat.set_shader_parameter("origin",Vector2.ZERO if mode in [Mode.TITLE,Mode.LOCKER] else cam_pos)
	viewport.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	display.show()
	queue_redraw()

func wears_crown() -> bool:
	return crown

func word(s:String,center:Vector2,size:int,tint:Color=INK,outline:=0,numeric:=false) -> void:
	words.append([s,center+draw_origin,size,tint,outline,numeric])

func _health_line(a:Vector2,b:Vector2,width:float,tint:Color) -> void:
	bars.append([a+draw_origin,b+draw_origin,width,tint])

# Occluded actors must not give away their positions through the crisp UI layer.
func _blackout(t:float) -> void:
	var center:Vector2 = game.guard.target+draw_origin
	var radius:float = game.guard.radius
	words = words.filter(func(label): return center.distance_to(label[1])<radius)
	bars = bars.filter(func(bar): return center.distance_to((bar[0]+bar[1])*0.5)<radius)
	super._blackout(t)

func _draw() -> void:
	words.clear()
	bars.clear()
	if not display.visible: return
	if mode==Mode.LOCKER: locker.draw_actors(self,clock)
	else: _draw_scene(sweep)
	labels.show()
	labels.queue_redraw()

func _draw_labels() -> void:
	for bar in bars:
		labels.flat_line(bar[0],bar[1],bar[2],bar[3])
	for info in words:
		labels.word(info[0],info[1],info[2],info[3],maxi(int(info[4]), 2),info[5])

