extends SceneTree

const Style = preload("res://scripts/hero_style.gd")
const Court = preload("res://court.tscn")

class Board extends "res://scripts/paint.gd":
	const COLORS := ["8ecbff","ff8566","ce9afa","64e6c2","91adeb","ff9ab7","5edada","ff9d49","83d2ff","ff90b1"]
	const DARK := Color("382339")
	const CREAM := Color("fff6dc")
	const GRID := 112
	const LEFT := 160
	var page := 0
	var hero := 0
	var art: Array[Texture2D] = []
	var battle: Array[Texture2D] = []

	func _ready() -> void:
		setup_art()
		for id in Style.NAMES.size():
			var source := Motion.Art.new()
			source.hero_id = id
			var img := Image.new()
			assert(img.load_svg_from_string(source.document(source.hero("idle",0.04)),1.5)==OK)
			img.fix_alpha_edges()
			img.generate_mipmaps()
			art.append(ImageTexture.create_from_image(img))

	func _draw() -> void:
		draw_rect(Rect2(0,0,1280,720),CREAM)
		draw_rect(Rect2(0,0,1280,66),DARK)
		rounded(Rect2(27,14,58,38),12,GOLD)
		word("1.11",Vector2(56,33),21,DARK,0,true)
		word("只因幸存者",Vector2(183,32),30,CREAM)
		glint(Vector2(283,34),10,GOLD)
		var caption: String = ["十人阵容","发型四态","动作与穿戴"][page]
		word(caption,Vector2(385,33),27,GOLD)
		var label: String = ["练习生  /  I 坤  /  幕后组  /  EX","常服    /    无饰品","墨镜  +  球鞋  +  项链"][page]
		word(label,Vector2(1068,33),21,CREAM)
		if page==0:
			for id in Style.NAMES.size():
				var p := Vector2(144+248*(id%5),229+318*(id/5))
				var tone := Color(COLORS[id])
				var card := Rect2(p-Vector2(115,147),Vector2(230,294))
				rounded(Rect2(card.position+Vector2(0,5),card.size),27,DARK)
				rounded(card,27,tone,4,DARK)
				draw_circle(p-Vector2(0,14),88,tone.lerp(CREAM,0.42),true,-1,true)
				word("%02d"%(id+1),p+Vector2(-79,-115),24,DARK,0,true)
				glint(p+Vector2(81,-110),12,CREAM)
				glint(p+Vector2(65,-98),9,CREAM)
				shadow(p+Vector2(0,62),60,8)
				draw_texture_rect(art[id],Rect2(p-Vector2(90,104),Vector2(180,180)),false)
				rounded(Rect2(p+Vector2(-90,83),Vector2(179,45)),22,DARK)
				word(Style.NAMES[id],p+Vector2(0,105),23,CREAM)
			return
		var titles := ["满血丝滑","受伤微乱","残血炸毛","闪光理顺"] if page==1 else ["移动出手","受击","觉醒 Pose","实战原尺寸"]
		for row in 4:
			var y := 192+row*148
			rounded(Rect2(14,y-22,138,44),16,DARK)
			word(titles[row],Vector2(83,y),21,CREAM)
			if row<3: draw_line(Vector2(19,y+74),Vector2(1262,y+74),Color("decfae"),2)
		var x := LEFT+GRID*hero
		rounded(Rect2(x+4,76,GRID-8,40),14,Color(COLORS[hero]))
		word(Style.NAMES[hero],Vector2(x+GRID/2,95),17,DARK)
		for row in 4:
			var p := Vector2(x+GRID/2,192+148*row)
			if page==2 and row==3:
				draw_texture(battle[hero],p-Vector2(56,67))
				continue
			motion.look = row if page==1 else [0,2,3][row]
			var clip: String = "idle" if page==1 else ["release","hurt","training_signature"][row]
			var at: float = 0.0 if page==1 else [0.16,0.12,0.35][row]
			shadow(p+Vector2(0,56),42,5)
			player_pose(clip,at,p,120,page==2 and row==1)

func _initialize() -> void:
	call_deferred("render")

func render() -> void:
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path("res://build"))
	var court := Court.instantiate()
	court.persist = false
	root.add_child(court)
	court.set_physics_process(false)
	court.set_process(false)
	court.sound.muted = true
	var board := Board.new()
	board.motion = court.motion
	board.hide()
	root.add_child(board)
	var views: Array[Image] = []
	for page in 3:
		views.append(Image.create(1280,720,false,Image.FORMAT_RGB8))
	for id in Style.NAMES.size():
		board.hide()
		court.show()
		court._start(440+id,id)
		var game = court.game
		game.stage = id%5*5
		game._prepare_waves()
		game.cds.fill(120)
		game.hp = roundi(game.max_hp()*[1.0,0.75,0.2,0.2,0.6,1.0,1.0,0.75,0.2,1.0][id])
		game.face = -1 if id%2 else 1
		court.fx_enabled = id!=2
		court.motion.prepare_hero(id,0,7)
		court.motion.prepare_training()
		game.moving = true
		court.stride_time = id*0.07
		if id==3: game.hype.pose_left = 0.35
		if id==4: game.events.start(game,&"awake")
		if id==5: game.dash_left = 0.10
		await process_frame
		if court.mode==court.Mode.PAUSE: court._activate("pause")
		court.queue_redraw()
		await RenderingServer.frame_post_draw
		var image := root.get_texture().get_image()
		assert(image.get_size()==Vector2i(1280,720))
		assert(court.motion.look==[0,1,2,3,1,3,0,1,2,0][id])
		var center := Vector2i(game.player-court.cam_pos)
		board.battle.append(ImageTexture.create_from_image(image.get_region(Rect2i(center-Vector2i(56,67),Vector2i(112,134)))))
		court.hide()
		board.show()
		board.hero = id
		for page in [2,1,0] if id==0 else [2,1]:
			board.page = page
			if page==1: board.motion.prepare_hero(id,0,0)
			board.queue_redraw()
			await RenderingServer.frame_post_draw
			image = root.get_texture().get_image()
			image.convert(Image.FORMAT_RGB8)
			var area := Rect2i(0,0,1280,720) if id==0 else Rect2i(Board.LEFT+Board.GRID*id,70,Board.GRID,650)
			views[page].blit_rect(image,area,area.position)
	for page in 3:
		assert(views[page].save_png("res://build/v111-"+["lineup","looks","actions"][page]+".png")==OK)
	print("PASS: hero_preview")
	quit()
