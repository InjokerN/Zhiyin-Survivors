extends "res://scripts/field.gd"

const VELVET := Color("301832")
const HONEY := Color("ffbd4d")
const MILK := Color("fff5db")
const PLUM := Color("581f3d")

func _oval(at:Vector2,rx:float,ry:float,col:Color) -> void:
	xform(at,0,Vector2(1,ry/rx))
	draw_circle(Vector2.ZERO,rx,col,true,-1,true)
	reset_xform()

func _stage_backdrop(center_x:float, floor_y:float, warm:=false) -> void:
	var top := Color("331933") if warm else Color("211936")
	var base := Color("ac3645") if warm else Color("743359")
	draw_polygon(PackedVector2Array([Vector2.ZERO,Vector2(1280,0),Vector2(1280,720),Vector2(0,720)]),PackedColorArray([top,top,base,base]))
	for i in 20:
		var x := i*69-20
		draw_rect(Rect2(x,0,16,720),Color("160e2a29"))
		draw_rect(Rect2(x+19,0,4,720),Color("ffe5970b"))
	for side: int in [-1,1]:
		var origin := Vector2(640+side*425,-50)
		var foot := Vector2(640-side*240+sin(clock*0.53)*75,730)
		draw_polygon(PackedVector2Array([origin-Vector2(25,0),origin+Vector2(25,0),foot+Vector2(178,0),foot-Vector2(178,0)]),
			PackedColorArray([Color("ffdea53a"),Color("ffdea53a"),Color("ffe59202"),Color("ffe59202")]))
	draw_rect(Rect2(0,floor_y-20,1280,760-floor_y),Color("30192e"))
	for i in 18:
		draw_line(Vector2(640+(i-9)*74,floor_y-20),Vector2(640+(i-9)*130,730),Color("603049"),3)
	for y in [0,28,70,124,190]:
		draw_line(Vector2(0,floor_y+y),Vector2(1280,floor_y+y),Color("502544"),3)
	for side: int in [-1,1]:
		for j in 6:
			var x := 640+side*(610-j*33)
			var out := side*54
			var y := 530-j*76
			var curve := Curve2D.new()
			curve.add_point(Vector2(x-side*100,-12),Vector2.ZERO,Vector2(0,y*0.65))
			curve.add_point(Vector2(x+out,y),Vector2(-side*98,-60))
			var edge := curve.get_baked_points()
			var shape := edge.duplicate()
			shape.append(Vector2(640+side*690,y+105))
			shape.append(Vector2(640+side*690,-12))
			draw_colored_polygon(shape,Color("872039") if j%2 else Color("b63043"))
			draw_polyline(edge,Color("530f33"),11,true)
			draw_polyline(edge,Color("f7604c"),3,true)
			if j==5: draw_polyline(edge,HONEY,5,true)
	for j in 32:
		var pos := Vector2(45+fmod(j*193.7,1190),fmod(780+j*73.1-clock*(5+j%9),720))
		glint(pos,3+(j%4),Color("ffd98296"),j+clock*0.43)
	if center_x < 0: return
	var center := Vector2(center_x,floor_y)
	var r := 219.0 if warm else 175.0
	var light := Color("ffdb7e")
	var apex := Vector2(center_x+45*sin(clock*0.58),-65)
	draw_polygon(PackedVector2Array([apex-Vector2(48,0),apex+Vector2(48,0),center+Vector2(r,0),center-Vector2(r,0)]),
		PackedColorArray([Color(light,0.36),Color(light,0.36),Color(light,0.12),Color(light,0.12)]))
	_oval(center+Vector2(0,32),r+18,46,VELVET)
	_oval(center+Vector2(0,22),r+14,44,Color("a3394a"))
	_oval(center+Vector2(0,6),r+14,47,INK)
	_oval(center+Vector2(0,4),r+10,43,HONEY)
	_oval(center+Vector2(0,1),r+4,39,Color("f48347"))
	_oval(center,r,35,Color("ffbf65"))
	for j in 11:
		var a := 0.19+2.76*j/10.0
		var p := center+Vector2(cos(a)*(r+11),sin(a)*42+16)
		draw_circle(p,6,INK)
		draw_circle(p,4,Color("fffbbd") if (j+int(clock*4))%3 else HONEY)

func _emblem(kind:int,p:Vector2,k:=1.0) -> void:
	xform(p,0,Vector2.ONE*k)
	var z := Vector2.ZERO
	match kind:
		0:
			for side: int in [-1,1]:
				var q := Vector2(-21 if side<0 else 0,-15)
				rounded(Rect2(q,Vector2(22,33)),4,Color("619bec"),3)
				rounded(Rect2(q+Vector2(2,-3),Vector2(19,29)),4,MILK,2)
				for j in 3: flat_line(Vector2(6*side,-10+j*6),Vector2(15*side,-10+j*6),2,Color("b16c43"))
			flat_line(Vector2(9,-16),Vector2(9,-6),5,RED)
		1:
			for side: int in [-1,1]:
				draw_circle(Vector2(14*side,-7),10,INK)
				draw_circle(Vector2(14*side,-7),7,HONEY)
				draw_circle(Vector2(14*side,-7),4,INK)
			flat_line(Vector2(0,4),Vector2(0,15),10)
			flat_line(Vector2(0,4),Vector2(0,15),5,HONEY)
			rounded(Rect2(-10,12,20,8),3,HONEY,3)
			rounded(Rect2(-15,-19,30,27),12,GOLD,3)
			flat_line(Vector2(-15,-17),Vector2(15,-17),6)
			flat_line(Vector2(-14,-17),Vector2(14,-17),3,HONEY)
			glint(Vector2(0,-6),9,Color("b45829"))
		2:
			var points := PackedVector2Array([Vector2(-12,12),Vector2(-13,-2),Vector2(-9,-10),Vector2(-5,-6),Vector2(-5,-14),Vector2(5,-20),Vector2(17,-21),Vector2(16,-7),Vector2(9,-1),Vector2(14,-1),Vector2(5,9),Vector2(-12,12)])
			draw_colored_polygon(points,GOLD)
			draw_polyline(points,INK,3,true)
			flat_line(Vector2(-19,20),Vector2(8,-9),4)
			flat_line(Vector2(-16,18),Vector2(8,-9),2,HONEY)
		3:
			rounded(Rect2(-14,-4,28,22),4,MILK,3)
			for side: int in [-1,1]: flat_line(Vector2(side*19,0),Vector2(0,-17),6)
			rounded(Rect2(-4,6,8,12),2,INK)
		4:
			for side: int in [-1,1]:
				draw_circle(Vector2(side*9,-8),10,INK)
				draw_circle(Vector2(side*9,-8),7,GOLD if side==1 else PAPER)
				rounded(Rect2(side*9-11,3,22,15),7,MINT if side==1 else PAPER,3)
		5:
			rounded(Rect2(-14,-18,28,36),5,PAPER,3)
			for i in 3: flat_line(Vector2(-7,i*7-8),Vector2(7,i*7-8),3)
		6:
			draw_arc(Vector2(0,-5),11,PI,TAU,20,INK,6,true)
			rounded(Rect2(-16,-6,32,24),5,HONEY,3)
			flat_line(z,Vector2(0,9),4)
	reset_xform()

func _ticket(r:Rect2,action:String,label:String,icon:int,tone:Color,size:=20,selected:=false) -> void:
	var lit := hover==action or selected
	var fill := GOLD if lit else tone
	rounded(Rect2(r.position+Vector2(0,5),r.size),17,VELVET)
	if hover==action: r.position.y-=3
	rounded(r,17,fill,3,INK)
	flat_line(r.position+Vector2(16,7),r.position+Vector2(r.size.x-16,7),2,Color(PAPER,0.78))
	var p := r.get_center()
	if icon>=0:
		var gap := 23 if r.size.x>142 else 14
		var span := font.get_string_size(label,HORIZONTAL_ALIGNMENT_LEFT,-1,size).x
		_emblem(icon,p-Vector2(span/2+6,0),0.77 if r.size.y<56 else 0.92)
		p.x+=gap
	word(label,p,size,INK)

func _headline(label:String,p:Vector2,size:int,col:Color) -> void:
	word(label,p+Vector2(0,5),size,Color("bc5034"),12)
	word(label,p,size,col,9)
	var space := font.get_string_size(label,HORIZONTAL_ALIGNMENT_LEFT,-1,size).x*0.5+34
	for side: int in [-1,1]:
		glint(p+Vector2(side*space,0),16,GOLD,0.2)
		glint(p+Vector2(side*(space+22),-13),7,MILK)

func _draw_scene(sweep:float) -> void:
	if mode==Mode.TITLE:
		draw_origin = Vector2.ZERO
		reset_xform()
		_stage_backdrop(292,550,true)
		_title_art()
		return
	draw_origin = -cam_pos
	reset_xform()
	farm.draw(self,game.stage,clock if mode==Mode.SHOP else game.elapsed)
	if sweep>0:
		_hero(game.elapsed)
		_sweep_art(sweep)
	elif mode!=Mode.SHOP:
		_arena(game.elapsed)
	draw_origin = Vector2.ZERO
	reset_xform()

func _sweep_art(sweep_time:float) -> void:
	var t:=1.05-sweep_time
	for i in 8:
		glint(game.player+Vector2.from_angle(i*PI/4+t)*53,6+sin(t*18+i)*3,GOLD,t)
	_effects()
	word("第 %d 关通过！"%[game.stage+1],cam_pos+Vector2(640,282),47,GOLD,9)

func _title_art() -> void:
	var phase := clock * TAU * 14 / 12
	var jump := absf(cos(phase))
	shadow(Vector2(299,548),166-jump*12,27)
	shadow(Vector2(471,548),61,15)
	for i in 3:
		var y := 329 + i*52
		flat_line(Vector2(80-i*14,y),Vector2(215,y-24),10-i*2,PAPER)
	pose("menu",clock,Vector2(262,366),462)
	var ball_y := 494 - 105 * absf(sin(phase))
	pose("ball",0,Vector2(457,ball_y),159,false,0.48*cos(phase))
	for p in [Vector2(127,212), Vector2(466,138), Vector2(118,510),Vector2(498,328)]:
		glint(p, 15+sin(p.x + clock*4)*4, INK)
		glint(p, 10+sin(p.x + clock*4)*4, Color("fff871"))
