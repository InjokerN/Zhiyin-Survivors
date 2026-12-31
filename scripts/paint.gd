extends Node2D


const Motion = preload("res://scripts/motion.gd")
# A second render surface can share the court's already rasterized animation bank.
var motion:
	get:
		if motion == null: motion = Motion.new()
		return motion
const LOGO = preload("res://assets/logo.png")
const INK := Color("462115")
const PAPER := Color("fffae5")
const GOLD := Color("ffda36")
const RED := Color("f64346")
const MINT := Color("54efc5")
const SHADE := Color(0.31,0.12,0.03,0.24)
var font := SystemFont.new()
var heavy := SystemFont.new()
var boxes := {}
var draw_origin := Vector2.ZERO

func reset_xform() -> void:
	draw_set_transform(draw_origin)

func xform(pos: Vector2, rot := 0.0, scale := Vector2.ONE) -> void:
	draw_set_transform(draw_origin + pos, rot, scale)

func setup_art() -> void:
	texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	font.font_names = ["Microsoft YaHei", "Noto Sans CJK SC", "SimHei"]
	font.font_weight = 700
	heavy.font_names = ["Arial Black", "Arial"]
	heavy.font_weight = 900

func word(s: String, center: Vector2, size: int, tint: Color = INK, outline := 0, numeric := false) -> void:
	var f := heavy if numeric else font
	var w := f.get_string_size(s, HORIZONTAL_ALIGNMENT_LEFT, -1, size).x
	var at := (center + Vector2(-w * 0.5, (f.get_ascent(size) - f.get_descent(size)) * 0.5)).round()
	if outline > 0:
		draw_string_outline(f, at, s, HORIZONTAL_ALIGNMENT_LEFT, -1, size, outline, INK)
	draw_string(f, at, s, HORIZONTAL_ALIGNMENT_LEFT, -1, size, tint)

func rounded(rect: Rect2, radius: int, tint: Color, line := 0, edge: Color = INK) -> void:
	var key := [radius, tint, line, edge]
	if not boxes.has(key):
		var shape := StyleBoxFlat.new()
		shape.bg_color = tint
		shape.set_corner_radius_all(radius)
		shape.set_border_width_all(line)
		shape.border_color = edge
		shape.corner_detail = 12
		boxes[key] = shape
	draw_style_box(boxes[key], rect)

func shadow(pos: Vector2, w: float, h: float) -> void:
	xform(pos, 0, Vector2(w, h))
	draw_circle(Vector2.ZERO, 1, SHADE, true, -1, true)
	reset_xform()

func pose(clip: StringName, time: float, pos: Vector2, size: float, flip := false, rot := 0.0, tint := Color.WHITE, stretch := Vector2.ONE) -> void:
	var dim := stretch * size
	xform(pos, rot, Vector2(-1 if flip else 1, 1))
	draw_texture_rect(motion.sample_frame(clip,time),Rect2(-dim/2,dim),false,tint)
	reset_xform()

# Draw the head layer in the very same animation frame, including mirror and camera.
func wears_crown() -> bool:
	return false

func draw_crown(tint := Color.WHITE) -> void:
	var outline := PackedVector2Array([Vector2(91,14), Vector2(112,27), Vector2(128,3), Vector2(144,27), Vector2(165,14), Vector2(157,48), Vector2(99,48), Vector2(91,14)])
	draw_colored_polygon(outline.slice(0,7), GOLD*tint)
	draw_polyline(outline,INK*tint,5.0,true)
	for i in [0,2,4]:
		draw_circle(outline[i],6,INK*tint)
		draw_circle(outline[i],3.5,Color("fff6ac")*tint)
	draw_line(Vector2(99,40),Vector2(157,40),Color("ed921d")*tint,6,true)
	draw_circle(Vector2(128,32),9,INK*tint)
	draw_circle(Vector2(128,32),6,RED*tint)
	draw_circle(Vector2(126,30),2,PAPER*tint)

func player_pose(clip: StringName, time: float, pos: Vector2, size: float, flip := false, tint := Color.WHITE) -> void:
	var frame: int = motion.frame_index(clip,time)
	var scale_xy := Vector2(-1 if flip else 1,1) * (size/256.0)
	var transform_body := Transform2D(0.0,draw_origin+pos).scaled_local(scale_xy).translated_local(Vector2(-128,-128))
	var rect := Rect2(0,0,256,256)
	draw_set_transform_matrix(transform_body)
	draw_texture_rect(motion.get_frame_texture(clip,frame),rect,false,tint)
	var layer: Texture2D = motion.accent_texture()
	if layer or wears_crown():
		draw_set_transform_matrix(transform_body * motion.head_pose(clip,frame))
		if layer: draw_texture_rect(layer,rect,false,tint)
		if wears_crown(): draw_crown(tint)
	reset_xform()

func glint(p: Vector2, radius: float, tint: Color, spin := 0.0) -> void:
	var pts := PackedVector2Array()
	for i in 8:
		pts.append(p + Vector2.from_angle(spin + i * PI / 4) * radius * (1.0 if i % 2 == 0 else 0.31))
	draw_colored_polygon(pts, tint)

func heart(p: Vector2, filled: bool) -> void:
	var pts := PackedVector2Array()
	for i in 41:
		var t := TAU * i / 40
		pts.append(p + Vector2(16 * pow(sin(t), 3), -13*cos(t)+5*cos(2*t)+2*cos(3*t)+cos(4*t)-2))
	draw_colored_polygon(pts, RED if filled else Color("b5997c"))
	draw_polyline(pts, INK, 3, true)
	if filled:
		draw_circle(p + Vector2(-8,-7), 3.1, PAPER, true, -1, true)

func flat_line(a: Vector2, b: Vector2, width: float, tint: Color = INK) -> void:
	draw_line(a,b,tint,width,true)
	draw_circle(a,width/2,tint,true,-1,true)
	draw_circle(b,width/2,tint,true,-1,true)

func disc(p: Vector2, hover: bool) -> void:
	draw_circle(p + Vector2(0,3), 24, INK, true, -1, true)
	draw_circle(p, 23.5, GOLD if hover else PAPER, true, -1, true)
	draw_circle(p, 23.5, INK, false, 3.6, true)

func speaker(p: Vector2, muted: bool) -> void:
	var pts := PackedVector2Array()
	for a in [Vector2(-13,-5),Vector2(-8,-5),Vector2(0,-11),Vector2(0,11),Vector2(-8,5),Vector2(-13,5)]:
		pts.append(p+a)
	draw_colored_polygon(pts,INK)
	if muted:
		flat_line(p+Vector2(5,-4),p+Vector2(13,4),3)
		flat_line(p+Vector2(5,4),p+Vector2(13,-4),3)
	else:
		draw_arc(p, 7,-0.85,0.85,12,INK,3,true)
		draw_arc(p,13,-0.85,0.85,12,INK,3,true)

func gear_icon(p: Vector2) -> void:
	var outer := PackedVector2Array()
	for i in 16:
		var a := i * TAU / 16.0 - PI / 2.0
		var r := 12.5 if i % 2 == 0 else 9.0
		outer.append(p + Vector2.from_angle(a) * r)
	draw_colored_polygon(outer, INK)
	draw_circle(p, 8.5, INK, true, -1, true)
	draw_circle(p, 4.2, PAPER, true, -1, true)

func primary_button(rect: Rect2, caption: String, hover: bool) -> void:
	var p := rect.get_center()
	rounded(Rect2(rect.position+Vector2(0,7),rect.size),36,INK)
	if hover:
		rect.position.y -= 3
		p.y -= 3
	rounded(rect,36,Color("f48a1f"),5)
	rounded(Rect2(rect.position+Vector2(5,5),rect.size-Vector2(10,18)),31,Color("ffe95a") if hover else GOLD)
	flat_line(rect.position + Vector2(35,10),rect.position + Vector2(rect.size.x-35,10),4,Color("fff6a1"))
	word(caption, p + Vector2(0,-3), 34, INK, 1)


