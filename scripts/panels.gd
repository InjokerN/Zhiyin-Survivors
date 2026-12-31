extends "res://scripts/theatre.gd"

const Locker = preload("res://scripts/locker_room.gd")
const Profile = preload("res://scripts/profile.gd")
const TITLE_CODEX := Rect2(599, 530, 150, 66)
const TITLE_ACHIEVE := Rect2(767, 530, 150, 66)
const TITLE_UNLOCK := Rect2(935, 530, 150, 66)
const SETTINGS_CLOSE := Rect2(936, 92, 114, 42)
const CODEX_CLOSE := Rect2(1002,126,110,50)
const CODEX_PREV := Rect2(416,608,123,42)
const CODEX_NEXT := Rect2(741,608,123,42)
const NEXT := Rect2(842,600,386,68)
const DETAILS := Rect2(702,522,276,48)
const RETURN := Rect2(475,602,330,73)
const HOME := Rect2(271,610,176,56)
const IVORY := Color("fff4cd")
const CARAMEL := Color("994d2b")
const PLANK := Color("9f5030")
const ROMAN := ["","Ⅰ","Ⅱ","Ⅲ"]
const SHOP_REROLL := Rect2(764,52,306,46)
const EVOLVE_OK := Rect2(626,439,278,65)
const EVOLVE_CANCEL := Rect2(376,439,222,65)
const GEAR := preload("res://scripts/gear_catalog.gd")
const GearCard := preload("res://scripts/gear_card.gd")
const BALL := GEAR.Item.BASKETBALL
const CHAIN := GEAR.Item.NECKLACE
const ACC_PREV := Rect2(692,491,32,20)
const ACC_NEXT := Rect2(764,491,32,20)
var shop_acc_page := 0
const SHELVES := ["基础装备","武器精选","武器与饰品","饰品精选","特殊饰品","扩展装备","扩展武库","BD 饰品","巅峰武库","终极饰品","超级武库","高阶饰品","秘宝饰品","防御饰品 I","防御饰品 II","商铺奇珍","狂欢武库 I","狂欢武库 II","狂欢武库 III","权衡饰品 I","权衡饰品 II","权衡饰品 III","权衡饰品 IV"]
var sound := Sound.new()
var profile := Profile.new()

func wears_crown() -> bool:
	return profile.equipped_skin == 1 and 1 in profile.unlocked_skins

func rounded(rect: Rect2, radius: int, tint: Color, line := 0, edge: Color = INK) -> void:
	if profile.pixel_mode and radius > 0:
		super.rounded(rect, mini(radius, 4), tint, line, edge)
	else:
		super.rounded(rect, radius, tint, line, edge)

func achievement_rect(i:int) -> Rect2:
	return Rect2(167+(i%2)*481,194+((i%10)/2)*81,465,71)

var codex_open := false
var codex_tab := 0
var codex_page := 0
var settings_open := false
var settings_tab := 0

func settings_tab_rect(i: int) -> Rect2:
	return Rect2(242 + i * 212, 148, 196, 42)

func settings_audio_toggle_rect(row: int) -> Rect2:
	return Rect2(380, 232 + row * 72, 92, 42)

func settings_audio_minus_rect(row: int) -> Rect2:
	return Rect2(492, 232 + row * 72, 48, 42)

func settings_audio_plus_rect(row: int) -> Rect2:
	return Rect2(948, 232 + row * 72, 48, 42)

func settings_display_rect(i: int) -> Rect2:
	return Rect2(242 + i * 202, 405, 190, 46)

const STYLE_ACTIONS := ["style_original","style_pixel","style_color","style_fine","style_standard","style_retro"]

func style_rect(i:int) -> Rect2:
	if i==2: return Rect2(824,477,196,44)
	if i<2: return Rect2(416+i*197,477,185,44)
	return Rect2(416+(i-3)*205,546,194,44)

func _style_settings() -> void:
	rounded(Rect2(242,463,796,144),16,Color("faebcd"),2)
	word("画面风格",Vector2(313,499),20)
	rounded(Rect2(365,486,36,26),6,INK)
	word("F6",Vector2(383,499),15,PAPER)
	word("像素颗粒",Vector2(313,568),20)
	var titles := ["原版","像素","复古调色 · "+("开" if profile.retro_color else "关"),"细腻","标准","复古"]
	for i in STYLE_ACTIONS.size():
		var r := style_rect(i)
		var active:bool = [not profile.pixel_mode,profile.pixel_mode,profile.retro_color][i] if i<3 else (profile.pixel_mode and profile.pixel_size==i-3)
		var hot:bool = hover==STYLE_ACTIONS[i]
		rounded(r,12,GOLD if hot else (MINT if active else IVORY),2)
		var at := r.get_center()
		if i>=3:
			var unit := i-1
			var start := (at-Vector2(45+2.5*unit,2.5*unit)).round()
			for k in [1,3,5,6,7,8,9,10,11,12,13,14,16,17,18,22]:
				draw_rect(Rect2(start+Vector2(k%5,k/5)*unit,Vector2.ONE*unit),INK)
			at.x+=12
		word(titles[i],at,18,INK)

func codex_tab_rect(i: int) -> Rect2:
	return Rect2(167+i*276,126,257,50)

func codex_unlock_rect(i: int) -> Rect2:
	return achievement_rect(i)

func offer_rect(i: int) -> Rect2:
	var col := i % 4
	var row := i / 4
	return Rect2(34 + col * 196, 116 + row * 140, 184, 132)

func lock_rect(i: int) -> Rect2:
	var r := offer_rect(i)
	return Rect2(r.position + Vector2(128, 6), Vector2(50, 22))

func owned_weapon_rect(slot: int) -> Rect2:
	var n: int = maxi(4, game.weapon_slots) if game != null else 4
	var gap := 8.0
	var w := floorf((752.0 - gap * (n - 1)) / n)
	return Rect2(44 + slot * (w + gap), 426, w, 44)

func owned_acc_rect(index: int) -> Rect2:
	var col := index % 15
	var row := index / 15
	return Rect2(46 + col * 49, 516 + row * 50, 44, 44)

func tab_rect(index:int) -> Rect2:
	return Rect2(96+218*index,133,212,35)

func _evolution_info() -> String:
	return GEAR.RECIPES[recipe_id][2]

func _evolution_prompt() -> void:
	var recipe:Array=GEAR.RECIPES[recipe_id]
	draw_rect(Rect2(0,0,1280,720),Color("201322cc"))
	_plate(Rect2(320,136,640,418),PAPER,36,6)
	word("进化为%s？"%recipe[1],Vector2(640,191),35)
	item(recipe_id,Vector2(461,281),88)
	word("+",Vector2(529,281),32,CARAMEL)
	item(recipe[0],Vector2(610,281),100)
	flat_line(Vector2(688,281),Vector2(731,281),5,CARAMEL)
	for sign_y in [-1,1]:
		flat_line(Vector2(716,281+sign_y*13),Vector2(731,281),5,CARAMEL)
	evolved_icon(recipe_id,Vector2(818,281),121)
	word(_evolution_info(),Vector2(640,363),18,INK)
	word("消耗%s ×1，剩余 %d 件。进化武器不可出售。"%[game.NAMES[recipe[0]],game.gear[recipe[0]]-1],Vector2(640,400),17,CARAMEL)
	rounded(EVOLVE_CANCEL,28,IVORY if hover=="cancel" else PAPER,3)
	word("取消",EVOLVE_CANCEL.get_center(),24)
	primary_button(EVOLVE_OK,"确认进化",hover=="fuse")

func _plate(r:Rect2, tint:Color, radius:=24, line:=4) -> void:
	rounded(Rect2(r.position+Vector2(0,5),r.size),radius,INK)
	rounded(r,radius,tint,line)

func _badge(p:Vector2,n:int) -> void:
	draw_circle(p,20,INK,true,-1,true)
	draw_circle(p,17,GOLD,true,-1,true)
	word(str(n),p-Vector2(0,1),19,INK,0,true)

func _hp_bar(rect: Rect2) -> void:
	var max_v := maxi(1, game.max_hp())
	var cur := clampi(game.hp, 0, max_v)
	var ratio := float(cur) / float(max_v)
	rounded(rect, 10, INK, 2, PAPER)
	var inner := Rect2(rect.position + Vector2(3, 3), Vector2(maxf(0.0, (rect.size.x - 6) * ratio), rect.size.y - 6))
	if inner.size.x > 0:
		rounded(inner, 7, Color("e54848"))
		if inner.size.x > 10:
			rounded(Rect2(inner.position + Vector2(2, 1), Vector2(inner.size.x - 4, maxf(3.0, inner.size.y * 0.35))), 4, Color("ff7a72"))
	if cur > 0 and ratio <= 0.25: draw_rect(rect.grow(1),RED,false,2)
	word("HP  %d / %d" % [cur, max_v], rect.get_center(), 14, PAPER, 3, true)
	if game.shield_charges > 0:
		var badge := Vector2(rect.end.x + 12, rect.get_center().y)
		draw_circle(badge, 10, INK)
		draw_circle(badge, 8, Color("6effd8"))
		word(str(game.shield_charges), badge, 12, INK, 0, true)

func _offscreen_arrow(world_pos: Vector2, label: String, col: Color) -> void:
	var screen_pos: Vector2 = world_pos - cam_pos
	if Rect2(20, 20, 1240, 680).has_point(screen_pos):
		return
	var center := Vector2(640, 360)
	var dir := center.direction_to(screen_pos)
	if dir.is_zero_approx():
		return
	var bounds := Rect2(44, 118, 1192, 500)
	if game.events.active != &"" and dir.x > 0:
		bounds = Rect2(44, 162, 1192, 456)
	var tx := (bounds.end.x - center.x) / dir.x if dir.x > 0 else ((bounds.position.x - center.x) / dir.x if dir.x < 0 else INF)
	var ty := (bounds.end.y - center.y) / dir.y if dir.y > 0 else ((bounds.position.y - center.y) / dir.y if dir.y < 0 else INF)
	var t := minf(tx, ty)
	var tip := (center + dir * t).clamp(bounds.position, bounds.end)
	var back := -dir
	var side := dir.orthogonal()
	var tri := PackedVector2Array([tip, tip + back * 22 + side * 12, tip + back * 22 - side * 12])
	draw_colored_polygon(tri, col)
	draw_polyline(PackedVector2Array([tri[0], tri[1], tri[2], tri[0]]), INK, 2.5, true)
	var dist := game.player.distance_to(world_pos)
	var text_pos := tip + back * 36
	word(label, text_pos - Vector2(0, 7), 14, col, 4)
	word("%dm" % roundi(dist / 50.0), text_pos + Vector2(0, 9), 12, PAPER, 3, true)

func _slot_pos(origin: Vector2, index: int, acc: bool, cols := 6, step := Vector2(44, -44)) -> Vector2:
	if not acc:
		return origin + Vector2(66 * index, 0)
	var col := index % cols
	var row := index / cols
	return origin + Vector2(step.x * col, step.y * row)

func _stack_badge(corner: Vector2, available: float, count: int) -> void:
	var label := "×%d" % count
	var size := 10
	var text_width := heavy.get_string_size(label,HORIZONTAL_ALIGNMENT_LEFT,-1,size).x
	while size > 1 and text_width + 6 > available:
		size -= 1
		text_width = heavy.get_string_size(label,HORIZONTAL_ALIGNMENT_LEFT,-1,size).x
	var width := maxf(19,ceilf(text_width)+6)
	var rect := Rect2(corner-Vector2(width,15),Vector2(width,15))
	rounded(rect,5,INK)
	word(label,rect.get_center(),size,GOLD,0,true)

func _slots(origin:Vector2,acc:bool,cool:=true,cols:=6,step:=Vector2(44,-44),box:=38.0,limit:=0) -> void:
	var n:=0
	var ids:=game.ACCESSORY_IDS if acc else game.WEAPON_IDS
	var count := game.owned_slots(ids)
	var icon_box := box if acc else 56.0
	var icon_half := icon_box * 0.5
	var icon_sz := (box - 8.0) if acc else 42.0
	for id in ids:
		if not game.gear[id]: continue
		var at := _slot_pos(origin, n, acc, cols, step)
		if limit > 0 and n == limit-1 and count > limit:
			rounded(Rect2(at-Vector2(icon_half,icon_half),Vector2(icon_box,icon_box)),9,INK,2,PAPER)
			word("+%d"%(count-n),at,16,GOLD)
			return
		rounded(Rect2(at-Vector2(icon_half,icon_half),Vector2(icon_box,icon_box)),9 if acc else 15,PAPER if acc else _tier_color(id).lightened(0.32),3 if not acc else 2)
		if game.evolved.has(id): evolved_icon(id,at-Vector2(0,1 if acc else 2),icon_sz)
		else: item(id,at-Vector2(0,1 if acc else 2),icon_sz,-0.36 if id==1 else 0)
		if id in game.WEAPON_IDS:
			rounded(Rect2(at+Vector2(5,2),Vector2(25,22)),8,INK)
			word("★" if game.evolved.has(id) else ROMAN[game.gear[id]],at+Vector2(17,13),15,_tier_color(id))
			if cool:
				var f:=clampf(1.0-game.cds[id]/game.interval(id),0,1)
				flat_line(at+Vector2(-20,25),at+Vector2(20,25),7,INK)
				flat_line(at+Vector2(-20,25),at+Vector2(-20+40*f,25),4,MINT)
		elif game.gear[id] > 1:
			_stack_badge(at+Vector2.ONE*(icon_half-1),icon_box-2,game.gear[id])
		n+=1
	var cap: int = game.accessory_slots if acc else game.weapon_slots
	while cap >= 0 and n < cap and (limit<=0 or n<limit):
		var at := _slot_pos(origin, n, acc, cols, step)
		rounded(Rect2(at-Vector2(icon_half-1,icon_half-1),Vector2(icon_box-2,icon_box-2)),8 if acc else 14,Color("61341fc0"),2 if acc else 3,IVORY)
		word("+",at,17 if acc else 23,IVORY,0,true)
		n+=1

# Keep short parenthetical qualifiers and signed numerical effects together.
var _tokens := RegEx.create_from_string("（[^（）]+）|(?:[+−×-]?\\d+(?:\\.\\d+)?%?|[A-Za-z]+|.)[，。；、：！？）]*")
func _wrap(text: String, width: float, size: int) -> PackedStringArray:
	var lines := PackedStringArray()
	for paragraph in text.split("\n"):
		if font.get_string_size(paragraph, HORIZONTAL_ALIGNMENT_LEFT, -1, size).x <= width:
			lines.append(paragraph)
			continue
		# Prefer a clause boundary when it fits without adding another line.
		var split_at := paragraph.find("　")
		if split_at < 0: split_at = paragraph.find("，")
		if split_at > 0 and split_at+1 < paragraph.length():
			var end := split_at + (1 if paragraph[split_at]=="，" else 0)
			var first := paragraph.left(end).strip_edges()
			var second := paragraph.substr(split_at+1).strip_edges()
			if font.get_string_size(first,HORIZONTAL_ALIGNMENT_LEFT,-1,size).x <= width and font.get_string_size(second,HORIZONTAL_ALIGNMENT_LEFT,-1,size).x <= width:
				lines.append(first)
				lines.append(second)
				continue
		var line := ""
		for token in _tokens.search_all(paragraph):
			var part := token.get_string()
			if not line.is_empty() and font.get_string_size(line+part,HORIZONTAL_ALIGNMENT_LEFT,-1,size).x > width:
				lines.append(line.strip_edges())
				line = ""
			line += part
		if not line.strip_edges().is_empty(): lines.append(line.strip_edges())
	return lines

func _draw_tooltip(anchor: Vector2, tip: Dictionary, sale := "") -> void:
	if tip.is_empty(): return
	var lines := PackedStringArray()
	var box_w := 374.0
	var size := 17 if _compact() else 15
	for line in tip.lines:
		lines.append_array(_wrap(line, box_w-32, size))
	var box_h := 70.0 + 23.0*lines.size() + (35 if sale else 0)
	var x := clampf(anchor.x-box_w/2, 12, 1268-box_w)
	var y := anchor.y-box_h-32
	if y < 12: y = anchor.y+32
	var rect := Rect2(x, clampf(y,12,708-box_h), box_w, box_h)
	_plate(rect, Color("241727"), 14, 3)
	rounded(rect.grow(-1), 13, Color.TRANSPARENT, 2, GOLD)
	var cx := rect.get_center().x
	word(tip.title, Vector2(cx, rect.position.y+21), 19, GOLD)
	word(tip.badge, Vector2(cx, rect.position.y+45), 15, MINT)
	for i in lines.size():
		word(lines[i], Vector2(cx,rect.position.y+70+i*23),size,PAPER)
	if sale:
		word(sale, Vector2(cx,rect.end.y-23), 17, GOLD)

func _compact() -> bool:
	var size := get_window().size
	return size.x < 1050 or size.y < 590

func _boss_bar() -> void:
	var ai:=game.guard
	if not ai: return
	var bname: String = game.StageCfg.boss_name(game.stage)
	if game.boss_defeated:
		var outcome := "黑金黑粉王  ·  真香谢幕" if ai.kind == &"king" else game.StageCfg.boss_short_name(game.stage)+"已击败"
		word(outcome,Vector2(640,95),18,GOLD,5)
		return
	var b:=game.boss
	var col:=Color("ff5445") if ai.angry or ai.frenzied else Color("ff9d44")
	rounded(Rect2(350,79,580,34),14,INK,2,PAPER)
	var ratio:=float(b.life)/b.max_life
	draw_rect(Rect2(365,86,550*ratio,20),col)
	if ai.kind in [&"guard",&"editor"]:
		var threshold := 640 if ai.kind == &"editor" else 530
		flat_line(Vector2(threshold,86),Vector2(threshold,106),2,GOLD)
	if ai.kind == &"king":
		for part in [1,2]:
			var x: float = 365 + 550*part/3.0
			flat_line(Vector2(x,86),Vector2(x,106),2,GOLD)
	var short_name := game.StageCfg.boss_short_name(game.stage)
	var title:="暴怒 · %s" % short_name if ai.angry else ("狂躁追击 · %s" % short_name if ai.frenzied else short_name)
	if ai.kind==&"king":
		title = "黑粉王  ·  %s"%ROMAN[ai.form]
	word(title,Vector2(456,95),17,PAPER,4)
	word("%d / %d"%[b.life,b.max_life],Vector2(640,95),16,PAPER,4,true)
	var skill: String = ai.skill_label()
	if ai.phase == Phase.ENTRY: skill = "登场"
	elif ai.phase == Phase.REST and ai.attack not in [&"break",&"mask_break",&"capital",&"shattered"]: skill = "调整中"
	if ai.kind == &"king" and ai.shield_hp > 0:
		word("护盾 %d  ·  %.1f 秒"%[ai.shield_hp,ai.shield_time],Vector2(640,136),17,MINT,4)
	word(skill,Vector2(824,95),17,GOLD,4)
	if ai.phase==Phase.ENTRY:
		word(bname,Vector2(640,190-ai.left*18),46,GOLD,9)
		word(ai.entry_hint(),Vector2(640,239-ai.left*18),20,PAPER,5)

func _event_panel() -> void:
	var ev = game.events
	if ev.active == &"": return
	var accent := GOLD if ev.active == &"awake" else MINT
	var box := Rect2(958,79,294,68)
	rounded(box,16,Color("28192bf2"),2,accent)
	var headline: String = "练习时长两年半" if ev.active==&"awake" else ev.title()
	var info: String = ev.description()
	word(headline,Vector2(1074,99),18,accent)
	word("%.1fs"%ev.left,Vector2(1206,99),16,PAPER,0,true)
	var font_size := 17 if _compact() else 16
	while font_size>13 and font.get_string_size(info,HORIZONTAL_ALIGNMENT_LEFT,-1,font_size).x>270:
		font_size -= 1
	word(info,Vector2(1105,123),font_size,PAPER)
	flat_line(Vector2(976,140),Vector2(1234,140),3,Color("705356"))
	var progress := clampf(float(ev.left)/maxf(0.001,ev.duration),0.0,1.0)
	flat_line(Vector2(976,140),Vector2(976+258*progress,140),3,accent)

func _hud() -> void:
	_boss_bar()
	rounded(Rect2(18,12,262,80),21,PAPER,4)
	_hp_bar(Rect2(32,22,202,24))
	word("Lv.%d  防%d"%[game.level, game.defense()],Vector2(68,69),14,INK,0,false)
	rounded(Rect2(114,59,146,21),10,INK)
	var low:int=game.xp_for_level(game.level)
	var top:int=game.xp_for_level(game.level+1)
	var fill:=clampf(float(game.xp-low)/float(maxi(1,top-low)),0.0,1.0)
	rounded(Rect2(117,62,140*fill,15),7,Color("17a585"))
	word("%d / %d"%[game.xp-low,top-low],Vector2(187,69),13,PAPER,3,true)
	rounded(Rect2(461,13,358,60),26,INK,3,PAPER)
	word(Farm.Venues.NAMES[game.hero_id],Vector2(566,29),18,Color(Farm.Venues.COLORS[game.hero_id]))
	word("%d/%d  %s"%[game.stage+1,game.StageCfg.stage_count(),game.StageCfg.stage_name(game.stage)],Vector2(566,54),16,PAPER)
	var dur: float = game.StageCfg.stage_duration(game.stage)
	var sec:=maxi(0,ceili(dur-game.elapsed))
	word("%02d:%02d"%[sec/60,sec%60],Vector2(738,41),32,GOLD if sec>10 else Color("ff8474"),0,true)
	rounded(Rect2(833,16,246,52),24,PAPER,4)
	pose("chase",0,Vector2(861,41),43,true)
	word(str(game.score),Vector2(915,41),21 if game.score>=1000 else 24,INK,0,true)
	flat_line(Vector2(956,29),Vector2(956,53),2,Color("e4b37c"))
	item(8,Vector2(981,41),36,-0.3)
	word(str(game.money),Vector2(1034,41),21 if game.money>=1000 else 24,INK,0,true)
	_slots(Vector2(52,668),false)
	_slots(Vector2(1027,668),true,true,6,Vector2(44,-44),38.0,12)
	var ready:=game.dash_cd<=0
	var dash_text := "冲刺就绪" if ready else "冲刺  %.1f 秒"%game.dash_cd
	word(dash_text if game.events.can_dash() else "黑哨 · 禁冲刺",Vector2(888,670),19,PAPER if ready else MINT,5)
	var pose_ready := game.hype.pose_cd <= 0.0 and game.hype.pose_left <= 0.0
	word("摆Pose就绪" if pose_ready else "Pose %.1fs"%game.hype.pose_cd,Vector2(735,670),17,GOLD if pose_ready else MINT,5)
	var heat_rect := Rect2(24,612,260,16)
	rounded(heat_rect,8,INK)
	var heat_ratio := clampf(game.hype.heat/game.Hype.MAX_HEAT,0.0,1.0)
	var heat_col := Color("ff4655") if game.hype.tier==2 else (Color("ff9d3b") if game.hype.tier==1 else Color("68a4d8"))
	if heat_ratio > 0.0:
		rounded(Rect2(26,614,256*heat_ratio,12),6,heat_col)
	word("%s  %d"%[game.Hype.TIER_NAMES[game.hype.tier],roundi(game.hype.heat)],heat_rect.get_center(),13,PAPER,3,true)
	if game.hype.star_active:
		var star_dur: float = game.Hype.OVERHEAT_TIME + 3.0 * float(game.gear[GEAR.Item.HYPE_BATTERY])
		var remaining := maxf(0.0, star_dur - game.hype.overheat_timer)
		rounded(Rect2(24,575,260,31),13,INK,2,GOLD)
		word("顶流觉醒   %.1fs   攻速与伤害提升"%remaining,Vector2(154,590),16,GOLD)
	if game.bounty.active_kind >= 0:
		var br := Rect2(18, 96, 246, 30)
		var bcol := Color("1f6f52e0") if game.bounty.completed else (Color("5a2626d8") if game.bounty.failed else Color("28192be0"))
		rounded(br, 10, bcol, 2, MINT if game.bounty.completed else (RED if game.bounty.failed else GOLD))
		word("悬赏 · %s" % game.bounty.status_text(), br.get_center(), 13, PAPER, 2)
	if game.events.active != &"":
		_event_panel()
	elif fx_enabled and game.hype.hot_topic_time > 0.0 and not game.hype.hot_topic.is_empty():
		var topic_rect := Rect2(945,76,315,26)
		rounded(topic_rect,13,INK,2,GOLD)
		word(game.hype.hot_topic,topic_rect.get_center(),14,GOLD,3)
	if game.combo>=5:
		var label := "热身练习"
		if game.combo>=100: label="两年半封神"
		elif game.combo>=50: label="全网真香"
		elif game.combo>=25: label="唱跳全开"
		elif game.combo>=10: label="铁山初成"
		word("%d 连击"%game.combo,Vector2(362,33),23,GOLD,5)
		word(label,Vector2(362,59),16,PAPER,4)
	if game.chilled: word("减速",game.player - cam_pos + Vector2(0,61),17,Color("9defff"),5)
	if game.special.available: _offscreen_arrow(game.special.point,game.special.ACTS[game.hero_id],MINT)
	if game.special.message_left>0.0: word(game.special.message,Vector2(640,555),19,MINT,5)
	if game.hype.has_spot: _offscreen_arrow(game.hype.spot_pos, "聚光灯", GOLD)
	if game.boss and not game.boss_defeated and game.boss.life > 0:
		_offscreen_arrow(game.boss.pos, game.StageCfg.boss_short_name(game.stage), RED)
	if notice_time>0:
		word(notice,Vector2(640,610),23,GOLD,6)

func card(i:int) -> Rect2:
	var lift:float=sin(clock*2.5+i*1.4)*2
	return Rect2(145+340*i,199+lift,310,334)

func _talent() -> void:
	draw_rect(Rect2(0,0,1280,720),Color("21112bd9"))
	_headline("属性提升",Vector2(640,93),49,GOLD)
	word("等级 %d    ·    选择一项本局加成"%game.level,Vector2(640,153),20,MILK)
	for i in game.options.size():
		var id := game.options[i]
		var spec: Array = game.STATS[id]
		var tint: Color = [Color("ff9971"),Color("5debce"),GOLD][i]
		var rect := card(i)
		var active := hover=="pick"+str(i)
		if active: rect.position.y-=7
		var p := rect.get_center()
		rounded(Rect2(rect.position+Vector2(0,9),rect.size),26,PLUM)
		rounded(rect,26,MILK,5,tint if active else INK)
		rounded(Rect2(rect.position+Vector2(10,10),Vector2(290,56)),17,tint)
		word(spec[0],p-Vector2(0,130),25)
		draw_circle(p-Vector2(0,33),58,PLUM)
		draw_circle(p-Vector2(0,33),54,tint.lightened(0.44))
		item(spec[3],p-Vector2(0,33),78)
		for side in [-1,1]: glint(p+Vector2(61*side,-34+25*side),10,INK,clock)
		word("+%d%s"%[spec[1],spec[2]],p+Vector2(0,63),42,PLUM,0,true)
		var total := game.growth[id] + int(spec[1])
		var summary := "升级后累计  +%d%s"%[total,spec[2]]
		if id == game.Stat.DODGE:
			summary = "实际 %d%% → %d%%   上限 %d%%" % [game.dodge_pct(),mini(GEAR.DODGE_LIMIT,game.dodge_pct()+int(spec[1])),GEAR.DODGE_LIMIT]
		word(summary,p+Vector2(0,110),17,CARAMEL)
		rounded(Rect2(p+Vector2(-23,137),Vector2(46,42)),12,INK,3,tint)
		word(str(i+1),p+Vector2(0,158),22,MILK,0,true)

func _relic_screen() -> void:
	draw_rect(Rect2(0,0,1280,720),Color("26142acc"))
	word("Boss 顶流圣物  ·  三选一",Vector2(640,98),48,GOLD,10)
	word("第 %d 关战利品" % (game.stage + 1),Vector2(640,152),21,PAPER,5)
	for i in game.relic_options.size():
		var rid := game.relic_options[i]
		var spec: Array = game.Relics.RELICS[rid]
		var rect := card(i)
		var active := hover == "relic" + str(i)
		var p := rect.get_center()
		if active: rounded(rect.grow(6),30,GOLD)
		_plate(rect,PAPER)
		rounded(Rect2(rect.position+Vector2(6,6),Vector2(298,67)),18,Color("ffcf37"))
		word("顶流圣物",p+Vector2(0,-128),23,INK)
		var center := p+Vector2(0,-38)
		draw_circle(center,71,INK,true,-1,true)
		draw_circle(center,66,Color("fff2b8"),true,-1,true)
		item(int(spec[2]),center,96)
		word(String(spec[0]),p+Vector2(0,54),27,INK,1)
		var lines: PackedStringArray = String(spec[1]).split("\n")
		for j in lines.size(): word(lines[j],p+Vector2(0,98+24*j-12*(lines.size()-1)),18,CARAMEL)
		word("已持圣物 %d 件" % game.relics.size(),p+Vector2(0,140),15,Color("835029"))

func stall(id:int) -> Rect2:
	var index:int=GEAR.PAGES[page].find(id)
	if index<0: return Rect2(-500,-500,0,0)
	return Rect2(96+276*(index%4),228+174*(index/4),260,158)

func sale(id:int) -> Rect2:
	return Rect2(stall(id).position+Vector2(172,5),Vector2(78,33))

const MORE_STATS := Rect2(1119,378,116,29)
const GOOD := Color("096842")
const BAD := Color("ab2c26")
var more_stats := false
var notice_bad := false
const STAT_ROWS := [
	["生命", "max_hp", ""], ["伤害倍率", "power", "%"],
	["攻速倍率", "haste", "%"], ["暴击率", "crit_rate", "%"],
	["暴击倍率", "crit_mult", "%"], ["全局射程", "range", "%"],
	["远程射程", "ranged_range", "%"], ["范围倍率", "area", "%"],
	["移速", "speed", ""], ["冲刺冷却", "cooldown", "s"],
	["拾取半径", "pickup", ""], ["防御力", "defense", ""],
	["玉米加成", "income", "%"], ["商店物价", "price_up", "%"],
	["闪避率", "dodge", "%"]
]

func _stat_text(values: Dictionary, key: String, unit: String) -> String:
	if key == "cooldown": return "%.2fs" % values[key]
	if key == "max_hp": return "%d/%d" % [mini(game.hp,values[key]),values[key]]
	if key == "defense": return "%d (%d%%)" % [values[key], values.get("dr_pct", 0)]
	return str(values[key])+unit

func talent_rect(i:int) -> Rect2:
	return Rect2(824,156+71*i,422,66)

func _talent_shelf() -> void:
	rounded(Rect2(824,116,422,36),12,PLUM,2,INK)
	word("天赋商店",Vector2(892,134),18,GOLD)
	for i in 3:
		var rect := talent_rect(i)
		var p := rect.position
		if i>=game.shop.talents.size():
			rounded(rect,14,PLUM)
			word("暂无可选天赋",rect.get_center(),16,MILK)
			continue
		var id: int = game.shop.talents[i]
		var info: Array = game.TRAITS[id]
		var tint: Color = CARD_COLORS[info[3]]
		var cost := game.shop.talent_price(game,id)
		var sold := id in game.shop.purchased
		var hot := hover=="talent"+str(i) and not sold
		rounded(rect,14,Color("e5d4bf") if sold else (Color("fff4bc") if hot else MILK),3,GOLD if hot else INK)
		item(GEAR.trait_icon(id),p+Vector2(34,33),42)
		word(info[0],p+Vector2(121,19),17)
		rounded(Rect2(p+Vector2(183,8),Vector2(116,22)),9,tint)
		word("%s  %d/%d"%[game.RARITY[info[3]],game.ranks[id],info[2]],p+Vector2(241,19),13)
		var lines := _wrap(game.trait_description(id).replace("\n"," "),249,13)
		for j in mini(2,lines.size()):
			word(lines[j],p+Vector2(188,45+j*15-(7 if lines.size()>1 else 0)),13,CARAMEL)
		var button := Rect2(p+Vector2(323,13),Vector2(86,40))
		rounded(button,12,MINT if sold else (GOLD if game.money>=cost else Color("ead7c6")),2)
		if sold: word("已学习",button.get_center(),15)
		else:
			item(8,button.get_center()-Vector2(18,0),23)
			word(str(cost),button.get_center()+Vector2(12,0),18,INK,0,true)

func _shop_stats(projected) -> void:
	rounded(Rect2(824,371,422,216),17,MILK,3)
	var current := game.panel_stats()
	var future: Dictionary = projected.panel_stats() if projected else current
	var rows := []
	for entry in STAT_ROWS:
		if current[entry[1]] != future[entry[1]]: rows.append(entry)
	for entry in STAT_ROWS.slice(8 if more_stats else 0,STAT_ROWS.size() if more_stats else 8):
		if entry not in rows and rows.size()<8: rows.append(entry)
	rounded(MORE_STATS,10,GOLD if hover=="more_stats" else Color("f4d8aa"),2)
	word("基础属性" if more_stats else "更多属性",MORE_STATS.get_center(),14)
	word("购买后预览" if projected else "Lv.%d  %s"%[game.level,game.Heroes.NAMES[game.hero_id]],Vector2(918,392),16)
	_hp_bar(Rect2(1004,381,94,22))
	for i in mini(rows.size(),8):
		var entry: Array = rows[i]
		var key: String = entry[1]
		var x := 835+i%2*202
		var y := 428+(i/2)*34
		var value := _stat_text(current,key,entry[2])
		var changed: bool = current[key]!=future[key]
		var better: bool = (future[key]>current[key]) != (key in ["cooldown","price_up"])
		if changed:
			rounded(Rect2(x,y-15,196,30),8,Color("d9f2d4") if better else Color("ffdfd1"))
			value += " → "+_stat_text(future,key,entry[2])
			if font.get_string_size(value,HORIZONTAL_ALIGNMENT_LEFT,-1,14).x>116: value = "→ "+_stat_text(future,key,entry[2])
		elif i/2%2==0: rounded(Rect2(x,y-15,196,30),8,Color("f8e9cc"))
		word(entry[0],Vector2(x+40,y),15,CARAMEL)
		word(value,Vector2(x+135,y),14 if changed else 15,(GOOD if better else BAD) if changed else INK)
	if notice_time>0:
		word(notice, Vector2(1035,566),15,BAD if notice_bad else GOOD)

func _offer_card(i: int, slot: Dictionary):
	var r := offer_rect(i)
	var id: int = slot.id
	var weapon := id in GEAR.WEAPON_IDS
	var sold: bool = slot.sold
	var active := not sold and hover in ["offer"+str(i),"lock"+str(i)]
	var blocked := game.shop.offer_unavailable(game,i)
	var projected = game.projected_purchase(id, slot.tier,slot.get("carried_lock",false)) if not sold and (weapon or active) else null
	var tier_color: Color = TIER_COLORS[slot.tier] if weapon else PAPER
	_plate(r,Color("dfcdb2") if sold else (Color("fff2b1") if active else tier_color.lightened(0.55)),14,3)
	if active: rounded(r.grow(2),16,Color.TRANSPARENT,3,GOLD)
	var p := r.position
	item(id,p+Vector2(26,28),36,-0.36 if id==1 else 0.0)
	if sold:
		word(game.NAMES[id],p+Vector2(92,52),15,CARAMEL)
		word("已售出",p+Vector2(92,84),14,CARAMEL)
		return null
	var lr := lock_rect(i)
	rounded(lr,8,GOLD if slot.locked else (IVORY if hover=="lock"+str(i) else Color("efdbbb")),2)
	word("已锁" if slot.locked else "锁货",lr.get_center(),12)
	var badge: String = slot.badge
	if weapon:
		badge = ROMAN[slot.tier]+" 级"
		if game.gear[id]>0:
			var result: String = "Ⅱ+Ⅰ" if projected.spare.has(id) else ROMAN[projected.gear[id]]
			badge = ROMAN[slot.tier]+" → "+result
	var name_s: String = str(game.NAMES[id])
	var nsize := mini(14, int(80.0/name_s.length()))
	word(name_s,p+Vector2(86,20),nsize)
	if badge:
		var bc := Color("a94919") if not weapon else INK
		rounded(Rect2(p+Vector2(47,32),Vector2(65,18)),7,bc)
		word(badge,p+Vector2(79,41),12,tier_color)
		var primary: String = "闪避" if GEAR.dodge_bonus(id,1)>0 else GEAR.labels(id)[0]
		word(primary,p+Vector2(143,41),12,Color("705078"))
	var info: String = game.ITEM_INFO[id]
	if weapon:
		var label := "范围" if GEAR.has_tag(id, GEAR.Tag.AREA) else "射程"
		info = "%d伤 · %.2fs · %s%d"%[projected.hit_damage(id,false),projected.interval(id),label,roundi(projected.reach(id))]
		if GEAR.DODGE_WEAPONS.has(id):
			info += "\n闪避率 +%d%%"%GEAR.dodge_bonus(id,projected.gear[id])
	var lines := _wrap(info,168,12)
	var trade := info.split("｜")
	if trade.size()==2:
		var plus := trade[0].replace("　"," ").replace(" +","+")
		if GearCard.width(self,plus,10)>168:
			plus = trade[0].split("　")[0]+" · "+("闪避 +%d%%"%GEAR.dodge_bonus(id,1) if GEAR.DODGE_ACCESSORIES.has(id) else trade[0].split("　")[1])
		lines = PackedStringArray([plus,trade[1]])
	elif lines.size()>2:
		lines = _wrap(info.replace("　"," ").replace(" +","+"),168,11)
	var show_n := mini(2, lines.size())
	if not weapon and not badge:
		var chips := GEAR.labels(id)
		var short_tags := " · ".join(chips.slice(0,2))
		if "闪避" in chips: short_tags = chips[0]+" · 闪避"
		word(short_tags,p+Vector2(95,41),12,Color("705078"))
	for j in show_n:
		var txt_size := 12
		while txt_size>9 and GearCard.width(self,lines[j],txt_size)>168: txt_size -= 1
		word(lines[j],p+Vector2(92,72+16*j-8*(show_n-1)),txt_size,BAD if j==1 and trade.size()==2 else CARAMEL)
	var bar := Rect2(p+Vector2(8,97),Vector2(168,28))
	var act := "购买"
	if weapon and game.gear[id]>0:
		act = "存副本" if projected.spare.has(id) else "合成"
	rounded(bar,9,GOLD if not blocked else Color("e4d2b7"),2 if not blocked else 0)
	word("%s · %d"%[blocked if blocked else act,slot.price],bar.get_center(),14,INK if not blocked else CARAMEL)
	return projected if active and not blocked else null

func _shop() -> void:
	draw_rect(Rect2(0,0,1280,720),Color("37182c88"))
	_plate(Rect2(18,34,1244,660),PLANK,28,6)
	# Top bar (y = 44..108, keeps x=1085..1260 clear for global SETTINGS/AUDIO/FULLSCREEN buttons)
	rounded(Rect2(34,44,1046,64),18,Color("5c2a1b"),3)
	pose("keeper",clock,Vector2(76,74),76)
	word("顶流带货 · 品级提升" if game.shop.trending and game.stage>=5 else "练习生应援小卖部",Vector2(198,66),21,GOLD,5)
	word("第 %d/25 关"%[game.stage+1],Vector2(198,92),14,PAPER)
	# Next stage preview capsule
	var nxt: int = mini(game.stage + 1, game.StageCfg.last_stage())
	var is_boss_next: bool = game.StageCfg.is_boss_stage(nxt)
	var preview_rect := Rect2(306,52,294,46)
	rounded(preview_rect,16,Color("8f2020") if is_boss_next else INK,2,GOLD if is_boss_next else PAPER)
	if is_boss_next:
		word("⚠ 下关 Boss：%s"%game.StageCfg.boss_name(nxt),preview_rect.get_center(),14,GOLD,2)
	else:
		word("下关：%s (%ds)"%[game.StageCfg.stage_name(nxt),roundi(game.StageCfg.stage_duration(nxt))],preview_rect.get_center(),14,PAPER,2)
	# Corn balance
	var bal_rect := Rect2(614,52,136,46)
	rounded(bal_rect,16,PAPER,3)
	item(8,bal_rect.position+Vector2(24,23),28,-0.3)
	word(str(game.money),bal_rect.position+Vector2(82,23),21,INK,0,true)
	# Reroll button
	var r_cost: int = game.shop.reroll_cost_for(game)
	var can_reroll: bool = game.money >= r_cost
	var is_free: bool = game.shop.free_refreshes > 0 or game.shop.free_refresh
	rounded(SHOP_REROLL,16,GOLD if (hover=="reroll" and can_reroll) else (MINT if is_free else (IVORY if can_reroll else Color("ead6b9"))),3)
	var r_label := ("免费刷新 (%d次)" % maxi(1, game.shop.free_refreshes)) if is_free else ("刷新 · %d玉米" % r_cost)
	word(r_label,SHOP_REROLL.get_center(),15,INK if can_reroll else CARAMEL)

	var mouse := get_local_mouse_position()
	var projected = null
	var selected := -1
	for i in game.shop.offers.size():
		var slot: Dictionary = game.shop.offers[i]
		if slot.is_empty(): continue
		var preview = _offer_card(i,slot)
		if preview != null: projected = preview
		if not slot.sold and hover=="offer"+str(i): selected = i

	# Compact Owned Weapons bar (y = 398..476)
	rounded(Rect2(34,398,772,78),14,Color("5c2a1b"),2)
	word("我的武器  %d/%d" % [game.owned_slots(game.WEAPON_IDS),game.weapon_slots],Vector2(115,412),15,IVORY)
	var syn_now := game.synergy_counts()
	var syn_next: PackedInt32Array = projected.synergy_counts() if projected else syn_now
	var tip_syn := 0
	for idx in 5:
		var s := idx + 1
		var c := syn_now[s]
		var nc := syn_next[s]
		var tier := 6 if c >= 6 else (4 if c >= 4 else (2 if c >= 2 else 0))
		var gaining := projected != null and nc > c
		var pr := Rect2(190 + idx * 96, 401, 90, 20)
		var bg := Color("d5a1ff") if tier >= 6 else (GOLD if tier >= 4 else (Color("487c54") if tier >= 2 else Color("744028")))
		var border := MINT if gaining else (PAPER if tier >= 2 else Color("8b5a3c"))
		rounded(pr, 8, bg, 2 if (gaining or tier >= 2) else 1, border)
		var goal := 6 if c >= 4 else (4 if c >= 2 else 2)
		var lbl := "%s %d→%d" % [GEAR.SYNERGY_SHORT[s], c, nc] if gaining else "%s %d/%d" % [GEAR.SYNERGY_SHORT[s], c, goal]
		word(lbl, pr.get_center(), 12, INK if tier >= 4 else (MINT if gaining else (PAPER if tier >= 2 else IVORY)))
		if pr.has_point(mouse):
			tip_syn = s
	var tip_id := -1
	var anchor := Rect2()
	var w_slot := 0
	for id in game.WEAPON_IDS:
		if game.gear[id] <= 0: continue
		if w_slot >= game.weapon_slots: break
		var wr := owned_weapon_rect(w_slot)
		var can_evo: bool = game.can_evolve(id)
		var is_confirm: bool = (sell_pending == id) and not can_evo
		var w_bg: Color = Color("fff0b8") if can_evo else (Color("ffe2a8") if is_confirm else _tier_color(id).lightened(0.30))
		var w_bd: Color = GOLD if can_evo else (RED if is_confirm else INK)
		rounded(wr, 10, w_bg, 3 if (is_confirm or can_evo) else 2, w_bd)
		if game.evolved.has(id): evolved_icon(id, wr.position+Vector2(20,22), 30)
		else: item(id, wr.position+Vector2(20,22), 30)
		var star: String = "★" if game.evolved.has(id) else ROMAN[mini(3, game.gear[id])]
		if game.spare.has(id): star += "+Ⅰ"
		var tx := wr.position.x + wr.size.x * 0.62
		word(game.display_name(id) + " " + star, Vector2(tx, wr.position.y + 13), 12 if game.weapon_slots > 4 or game.spare.has(id) else 13, INK)
		if can_evo:
			word("★ 点击进化", Vector2(tx, wr.position.y + 31), 12, Color("b86b00"))
		elif is_confirm:
			word("再点售 +%d"%game.refund(id), Vector2(tx, wr.position.y + 31), 12, RED)
		elif game.can_sell(id):
			word("售 +%d"%game.refund(id), Vector2(tx, wr.position.y + 31), 12, CARAMEL)
		else:
			word("初始 · 不可售" if id==game.Heroes.STARTERS[game.hero_id] else "不可售", Vector2(tx, wr.position.y + 31), 11, Color("8a7662"))
		if wr.has_point(mouse):
			tip_id = id
			anchor = wr
		w_slot += 1
	while w_slot < game.weapon_slots:
		var wr := owned_weapon_rect(w_slot)
		rounded(wr, 10, Color("61341fc0"), 2, IVORY)
		word("空武器槽", wr.get_center(), 13, IVORY)
		w_slot += 1

	# Enlarged Owned Accessories bar (y = 484..682)
	rounded(Rect2(34,484,772,198),14,Color("5c2a1b"),2)
	word("我的饰品  %d 件"%game.total_accessories(),Vector2(115,499),15,IVORY)
	var acc_ids: Array[int] = []
	for id in game.ACCESSORY_IDS:
		if game.gear[id] > 0: acc_ids.append(id)
	var acc_pages := maxi(1, ceili(float(acc_ids.size()) / 45.0))
	shop_acc_page = clampi(shop_acc_page, 0, acc_pages - 1)
	if acc_pages > 1:
		_secondary(ACC_PREV, "acc_prev", "‹", 16)
		word("%d/%d"%[shop_acc_page+1, acc_pages], Vector2(744, 501), 12, PAPER)
		_secondary(ACC_NEXT, "acc_next", "›", 16)
	var start_idx := shop_acc_page * 45
	var end_idx := mini(start_idx + 45, acc_ids.size())
	for k in range(start_idx, end_idx):
		var id := acc_ids[k]
		var ar := owned_acc_rect(k - start_idx)
		var is_confirm: bool = (sell_pending == id)
		var is_unique: bool = id in GEAR.UNIQUE_ACCESSORIES
		var center := ar.get_center()
		if is_confirm or ar.has_point(mouse):
			draw_line(ar.position+Vector2(6,43),ar.end-Vector2(6,1),RED if is_confirm else GOLD,3,true)
		_panel_icon(id,center,37.4)
		if is_unique: glint(ar.position+Vector2(4,5),4,Color("7ddaff"))
		if game.gear[id] > 1:
			_stack_badge(ar.end-Vector2(2,2), ar.size.x-4, game.gear[id])
		if ar.has_point(mouse):
			tip_id = id
			anchor = ar
	if acc_ids.is_empty():
		word("暂无饰品", Vector2(420,586), 17, IVORY)

	_talent_shelf()
	_shop_stats(projected)
	primary_button(NEXT, "下一关", hover=="next")
	if tip_id >= 0:
		var sale := ""
		if game.can_sell(tip_id):
			sale = ("确认出售" if sell_pending == tip_id else "出售")+" · 返 %d 玉米"%game.refund(tip_id)
		GearCard.draw(self,anchor,game,tip_id,sale)
	elif tip_syn > 0:
		_draw_tooltip(mouse,game.synergy_tooltip(tip_syn))
	elif selected>=0:
		var offer: Dictionary = game.shop.offers[selected]
		var block: String = game.shop.offer_unavailable(game,selected)
		var view = projected
		if view == null:
			view = game if block in ["已满级","已装备"] else game.projected_purchase(offer.id,offer.tier,offer.get("carried_lock",false))
		var caption := "购买后预览" if block.is_empty() else (block if view==game else block+"  ·  模拟装备")
		GearCard.draw(self,offer_rect(selected),view,offer.id,caption+"   ·   %d 玉米"%offer.price,true)

const TRAIT_BACK := Rect2(988,158,43,33)
const TRAIT_NEXT := Rect2(1121,158,43,33)
const PER_PAGE := 5
const WEAPON_ORIGIN := Vector2(261,277)
const ACC_ORIGIN := Vector2(253,341)
const ACC_STEP := Vector2(32,31)
var trait_page := 0
var result_details := false

func preference_rect(i:int) -> Rect2:
	return Rect2(176+235*i,540,223,41)

func _trait_ids() -> Array[int]:
	var ids: Array[int] = []
	for i in game.ranks.size():
		if game.ranks[i] > 0: ids.append(i)
	return ids

func _trait_pages() -> int:
	return maxi(1,ceili(float(_trait_ids().size()) / PER_PAGE))

func _secondary(r: Rect2, action: String, label: String, size := 18) -> void:
	rounded(r,14, GOLD if hover==action else IVORY,2)
	word(label,r.get_center(),size)

# Follow the transparent outline so dark details remain legible without a tile.
func _panel_icon(id:int, center:Vector2, size:float) -> void:
	var clip := "golden_ball" if id==0 and game.golden_ball else ("ball" if id==0 else "item"+str(id))
	var rim := Color(9,8,7,0.66)
	for shift in [Vector2.LEFT,Vector2.RIGHT,Vector2.UP,Vector2.DOWN]:
		pose(clip,0,center+shift*1.15,size,false,0,rim)
	item(id,center,size)

func _talent_list() -> void:
	var ids := _trait_ids()
	var pages := _trait_pages()
	trait_page = clampi(trait_page,0,pages-1)
	rounded(Rect2(635,145,554,361),23,Color("301d3b"),3,Color("be7758"))
	_emblem(1,Vector2(676,174),0.74)
	word("本局天赋",Vector2(766,174),22,MILK)
	word("%d 项"%ids.size(),Vector2(863,174),16,GOLD)
	if pages>1:
		_secondary(TRAIT_BACK,"trait_back","‹",23)
		_secondary(TRAIT_NEXT,"trait_next","›",23)
		word("%d / %d"%[trait_page+1,pages],Vector2(1076,174),16,MILK)
	else: word("每层效果",Vector2(1112,174),15,Color("efd0be"))
	if ids.is_empty():
		for i in 3:
			var c := Vector2(912+(i-1)*85,298+abs(i-1)*10)
			draw_circle(c,36,CARD_COLORS[i])
			_emblem(i,c,1.0)
		word("尚未学习天赋",Vector2(912,383),23,MILK)
	var first := trait_page*PER_PAGE
	for i in range(first,mini(first+PER_PAGE,ids.size())):
		var id := ids[i]
		var y := 229+(i-first)*59
		var tint: Color = CARD_COLORS[game.TRAITS[id][3]]
		rounded(Rect2(650,y-26,524,53),13,Color("493052"))
		_panel_icon(GEAR.trait_icon(id),Vector2(680,y),39)
		word(game.TRAITS[id][0],Vector2(765,y),17,MILK)
		rounded(Rect2(827,y-13,44,26),9,tint)
		word("×%d"%game.ranks[id],Vector2(849,y),15,INK)
		var lines := _wrap(game.trait_description(id).replace("\n"," "),280,15)
		for j in mini(2,lines.size()):
			word(lines[j],Vector2(1020,y+j*19-(9 if lines.size()>1 else 0)),15,Color("ffe3bd"))

func _loadout_details() -> int:
	rounded(Rect2(91,145,525,361),23,MILK,4,Color("9f523d"))
	rounded(Rect2(103,156,501,76),16,PLUM)
	draw_circle(Vector2(150,194),33,HONEY)
	player_pose("idle",clock,Vector2(150,193),66)
	word(game.Heroes.NAMES[game.hero_id],Vector2(257,180),19,MILK)
	word("Lv.%d    生命 %d / %d"%[game.level,game.hp,game.max_hp()],Vector2(266,209),15,Color("ffdab1"))
	item(8,Vector2(423,193),34)
	word(str(game.money),Vector2(507,192),30,GOLD,0,true)
	word("武器",Vector2(161,266),18,PLUM)
	word("%d / %d"%[game.owned_slots(game.WEAPON_IDS),game.weapon_slots],Vector2(161,289),14,CARAMEL)
	_slots(WEAPON_ORIGIN,false,false,6,Vector2.ZERO,56,5)
	word("饰品",Vector2(161,335),18,PLUM)
	word("%d 件"%game.total_accessories(),Vector2(161,357),14,CARAMEL)
	_slots(ACC_ORIGIN,true,false,11,ACC_STEP,29,22)
	if not game.total_accessories():
		for i in 6:
			var at := ACC_ORIGIN+Vector2(32*i,0)
			rounded(Rect2(at-Vector2(14,14),Vector2(28,28)),8,Color("f2dbb5"))
			draw_circle(at,3,Color("bc8761"))
		word("暂无饰品",Vector2(509,342),15,CARAMEL)
	var values := game.panel_stats()
	var entries := [["伤害","power","%"],["攻速","haste","%"],["射程","range","%"],
		["移速","speed",""],["暴击","crit_rate","%"],["暴伤","crit_mult","%"],
		["防御","defense",""],["冲刺","cooldown","s"],["拾取","pickup",""]]
	for i in entries.size():
		var row: Array = entries[i]
		var at := Vector2(190+i%3*163,402+i/3*32)
		rounded(Rect2(at-Vector2(78,15),Vector2(156,30)),9,Color("f3dfbc"))
		word(row[0],at-Vector2(48,0),15,CARAMEL)
		word(_stat_text(values,row[1],row[2]),at+Vector2(26,0),16,PLUM)
	word("闪避率 %d%%    ·    本局闪避 %d 次" % [game.dodge_pct(),game.dodge_count],Vector2(350,492),14,PLUM)
	var mouse := get_local_mouse_position()
	for acc in [false,true]:
		var index := 0
		for id in (game.ACCESSORY_IDS if acc else game.WEAPON_IDS):
			if not game.gear[id]: continue
			if not acc and (index>=5 or (index==4 and game.owned_slots(game.WEAPON_IDS)>5)): break
			if acc and (index>=22 or (index==21 and game.owned_slots(game.ACCESSORY_IDS)>22)): break
			var at := _slot_pos(ACC_ORIGIN if acc else WEAPON_ORIGIN,index,acc,11,ACC_STEP)
			var side := 29 if acc else 56
			if Rect2(at-Vector2.ONE*side/2,Vector2.ONE*side).has_point(mouse): return id
			index += 1
	return -1

func _result_overview(won:bool) -> void:
	_stage_backdrop(376,439)
	var win_kill := won and game.stage_outcome==&"kill"
	var title := ("完美谢幕" if win_kill else "守擂成功") if won else "挑战结束"
	_headline(title,Vector2(640,86),59,MINT if won else GOLD)
	var seconds := floori(game.events.combat_time+0.0001)
	var status := "第 %02d 关   ·   %s   ·   %02d:%02d"%[game.stage+1,game.StageCfg.stage_name(game.stage),seconds/60,seconds%60]
	if won: status += ("   ·   真结局  +%d 玉米"%game.boss_reward if win_kill else "   ·   普通结局")
	word(status,Vector2(640,154),20,MILK,4)
	var p := Vector2(376,323)
	shadow(p+Vector2(0,115),100,16)
	if won:
		player_pose("signature",clock,p-Vector2(68,0),223)
		BossArt.king_farewell(self,p+Vector2(13,0),clock,win_kill)
	else:
		player_pose("hurt",0.12+sin(clock*3)*0.032,p+Vector2(0,3*sin(clock*2.6)),254)
		for j in 4:
			var a := clock*2.2+TAU*j/4
			glint(p+Vector2(cos(a)*98,-107+sin(a)*17),10+3*sin(a),GOLD,a)
	word(game.Heroes.NAMES[game.hero_id]+"   Lv.%d"%game.level,Vector2(376,528),24,MILK,5)
	word("武器 %d 把    ·    饰品 %d 件"%[game.owned_slots(game.WEAPON_IDS),game.total_accessories()],Vector2(376,563),17,HONEY,4)
	var card := Rect2(615,192,449,392)
	rounded(Rect2(card.position+Vector2(0,8),card.size),26,VELVET)
	rounded(card,26,MILK,5)
	rounded(Rect2(630,207,419,89),16,PLUM)
	_emblem(1,Vector2(680,252),1.24)
	word("本局击退",Vector2(781,251),24,MILK)
	word(str(game.score),Vector2(952,249),45,GOLD,0,true)
	var rows := [["最佳击退",str(best)],["精英击退",str(game.elite_kills)],["最高连击",str(game.peak_combo)],["玉米收入",str(game.earned)]]
	for i in rows.size():
		var y := 324+39*i
		if i%2==0: rounded(Rect2(637,y-18,405,36),9,Color("f8e2bf"))
		word(rows[i][0],Vector2(724,y),18,CARAMEL)
		word(rows[i][1],Vector2(955,y),22,INK,0,true)
	for i in 26: draw_line(Vector2(638+i*16,464),Vector2(646+i*16,464),Color("cd976a"),2)
	_emblem(2,Vector2(664,495),0.77)
	word("金羽毛  +%d"%profile.last_feathers,Vector2(757,495),20)
	word("共 %d 枚"%profile.feathers,Vector2(965,495),18,CARAMEL)
	_ticket(DETAILS,"details","查看装备与天赋",5,Color("a8ede1"),19)

func _summary() -> void:
	var paused := mode==Mode.PAUSE or inspect_shop
	var won := mode==Mode.WON
	if not paused and not result_details:
		_result_overview(won)
		_result_actions()
		return
	_stage_backdrop(-1,535)
	var title := "我的属性" if inspect_shop else ("暂停比赛" if paused else "本局战报")
	_headline(title,Vector2(640,53),43,GOLD)
	var seconds := floori(game.events.combat_time+0.0001)
	var status := "第 %02d 关   ·   %s     /     %02d:%02d     /     击退 %d     /     最高连击 %d"%[game.stage+1,game.StageCfg.stage_name(game.stage),seconds/60,seconds%60,game.score,game.peak_combo]
	rounded(Rect2(292,92,696,38),19,Color("30172c"),2,HONEY)
	word(status,Vector2(640,110),17,MILK)
	var tip_id := _loadout_details()
	_talent_list()
	if mode==Mode.PAUSE:
		var values := [shake_enabled,numbers_enabled,fx_enabled]
		for i in 3:
			var r := preference_rect(i)
			rounded(r,14,GOLD if hover=="pref"+str(i) else (MINT if values[i] else IVORY),2)
			word("%s · %s"%[["屏幕震动","伤害数字","战斗特效"][i],"开" if values[i] else "关"],r.get_center(),18)
		var style := preference_rect(3)
		rounded(style,14,GOLD if hover=="style_toggle" else (MINT if profile.pixel_mode else IVORY),2)
		word("画风 · %s   F6"%("像素" if profile.pixel_mode else "原版"),style.get_center(),18)
	elif not inspect_shop:
		_ticket(DETAILS,"details","返回战绩",5,Color("a8ede1"),19)
		word("暴击 %d / %d 次   ·   精英击退 %d   ·   历史最高 %d"%[game.crit_count,game.hit_count,game.elite_kills,best],Vector2(365,547),17,MILK,4)
	if paused:
		primary_button(RETURN,"返回商店" if inspect_shop else "继续比赛",hover=="action")
		if not inspect_shop: _ticket(HOME,"back","回主界面",3,MILK,18)
	else:
		_result_actions()
	if tip_id >= 0: GearCard.draw(self,Rect2(get_local_mouse_position(),Vector2.ZERO),game,tip_id)

func _result_actions() -> void:
	_ticket(HOME,"back","回主界面",3,MILK,19)
	_ticket(Locker.CHANGE,"change","换角色",4,Color("ffcdad"),20)
	primary_button(RETURN,"再来一局",hover=="action")

func _codex_unlock_entries() -> Array[Dictionary]:
	var entries: Array[Dictionary] = []
	for hid in [3, 4, 5]:
		entries.append({"action": "unlock_hero_" + str(hid), "title": "I 坤角色 · " + Locker.Heroes.NAMES[hid], "cost": int(Profile.HERO_COSTS[hid]), "done": profile.is_hero_unlocked(hid), "icon": Locker.Heroes.STARTERS[hid]})
	for wid in [GEAR.Item.ROPE, GEAR.Item.DUNK_HOOP, GEAR.Item.REPORT, GEAR.Item.STATEMENT]:
		entries.append({"action": "unlock_weapon_" + str(wid), "title": "扩展武器 · " + GEAR.NAMES[wid], "cost": int(Profile.WEAPON_COSTS[wid]), "done": profile.is_weapon_unlocked(wid), "icon": wid})
	entries.append({"action": "unlock_skin_1", "title": "顶流金冠皮肤", "cost": int(Profile.SKIN_COSTS[1]), "done": profile.is_skin_unlocked(1), "icon": 6})
	entries.append({"action": "unlock_danger", "title": "解锁出道考核 %d 级" % mini(Profile.DANGER_MAX, profile.max_danger_unlocked + 1), "cost": Profile.DANGER_UNLOCK_COST, "done": profile.max_danger_unlocked >= Profile.DANGER_MAX, "icon": 10})
	return entries

func _pages() -> int:
	if codex_tab==1: return ceili(Profile.ACHIEVEMENTS.size()/10.0)
	if codex_tab==2: return 1
	return ceili((GEAR.WEAPON_IDS.size()+GEAR.ACCESSORY_IDS.size())/12.0)

func _book_tile(r:Rect2,fill:Color,edge:Color,hot:bool) -> void:
	rounded(Rect2(r.position+Vector2(0,3),r.size),14,Color("bf805d"))
	rounded(r,14,fill,3 if hot else 2,HONEY if hot else edge)

func _gear_page() -> void:
	var ids := GEAR.WEAPON_IDS + GEAR.ACCESSORY_IDS
	var mouse := get_local_mouse_position()
	var focus := -1
	for idx in range(codex_page*12,mini(codex_page*12+12,ids.size())):
		var id: int = ids[idx]
		var i := idx%12
		var r := Rect2(166+(i%3)*320,193+(i/3)*101,306,92)
		var locked := not profile.is_weapon_unlocked(id)
		var tone := Color("e1d1c4") if locked else (Color("ffddb3") if id in GEAR.WEAPON_IDS else Color("c5ece5"))
		var hot := r.has_point(mouse)
		if hot: focus = id
		_book_tile(r,Color("f3e2cf") if locked else PAPER,Color("d8a373"),hot)
		var p := r.position+Vector2(42,46)
		draw_circle(p,32,tone)
		draw_arc(p,30,0,TAU,44,Color("fffcdd"),2,true)
		item(id,p,52)
		if locked: _emblem(6,p+Vector2(20,18),0.62)
		var x := r.position.x+186
		word(GEAR.NAMES[id],Vector2(x,r.position.y+20),17)
		var tag: String = ("未解锁" if locked else GEAR.SYNERGY_SHORT[GEAR.synergy_of(id)])+"  /  "+" · ".join(GEAR.labels(id))
		word(tag,Vector2(x,r.position.y+41),13,Color("9a4261") if locked else Color("8a502d"))
		var lines := _wrap(GEAR.ITEM_INFO[id],212,13)
		for j in mini(2,lines.size()):
			var line := lines[j]
			if j==1 and lines.size()>2: line = line.left(13)+"…"
			word(line,Vector2(x,r.position.y+(65 if lines.size()==1 else 60+17*j)),13,Color("6d4441"))
	if focus>=0:
		var info: String = GEAR.ITEM_INFO[focus]
		if GEAR.DODGE_WEAPONS.has(focus):
			info += "\nⅠ / Ⅱ / Ⅲ 级闪避率  +%d%% / +%d%% / +%d%%" % GEAR.DODGE_WEAPONS[focus]
		var detail := _wrap(GEAR.SYNERGY_NAMES[GEAR.synergy_of(focus)]+"  ·  "+" / ".join(GEAR.labels(focus))+"\n"+info,440,16)
		var h := 62+detail.size()*23
		var p := Vector2(clampf(mouse.x,270,1010),mouse.y+32 if mouse.y<380 else mouse.y-32-h)
		rounded(Rect2(p-Vector2(246,0),Vector2(492,h)),16,VELVET,3,HONEY)
		word(GEAR.NAMES[focus],p+Vector2(0,26),20,GOLD)
		for i in detail.size(): word(detail[i],p+Vector2(0,56+i*23),16,MILK)

func _medals() -> void:
	for i in range(codex_page*10,mini(codex_page*10+10,Profile.ACHIEVEMENTS.size())):
		var a: Array = Profile.ACHIEVEMENTS[i]
		var ok := bool(profile.achievements.get(a[0],false))
		var r := achievement_rect(i)
		_book_tile(r,Color("fff6cc") if ok else PAPER,Color("ebad42") if ok else Color("ddb78e"),false)
		var p := r.position+Vector2(42,35)
		for side in [-1,1]:
			flat_line(p+Vector2(0,10),p+Vector2(side*10,23),10,RED if ok else Color("ad94a3"))
		p.y -= 4
		draw_circle(p,22,Color("b56830") if ok else Color("796578"))
		draw_circle(p,19,GOLD if ok else Color("d5c8cb"))
		draw_arc(p,16,0,TAU,28,PAPER,2,true)
		if ok: glint(p,13,Color("b96b28"))
		else: word("%02d"%(i+1),p,15,Color("715368"),0,true)
		word(a[1],p+Vector2(173,-7),18)
		word(a[2],p+Vector2(173,19),14,CARAMEL)
		rounded(Rect2(r.position+Vector2(365,20),Vector2(84,31)),15,Color("ade8c4") if ok else Color("efe0d8"))
		word("已达成" if ok else "未达成",p+Vector2(365,4),14,Color("186245") if ok else Color("876569"))

func _unlock_page() -> void:
	var entries := _codex_unlock_entries()
	for i in entries.size():
		var e: Dictionary = entries[i]
		var r := codex_unlock_rect(i)
		var done: bool = e.done
		var can: bool = not done and profile.feathers>=int(e.cost)
		_book_tile(r,Color("edfae5") if done else PAPER,Color("cca477"),hover==e.action)
		var p := r.position+Vector2(42,35)
		draw_circle(p,28,Color("ffdfb0") if i<3 else Color("d6e8fc"))
		if i==7:
			draw_set_transform(p-Vector2(70,17),0,Vector2(0.55,0.55))
			draw_crown(PAPER)
			reset_xform()
		else: item(int(e.icon),p,49)
		word(e.title,p+Vector2(161,0),17)
		rounded(Rect2(r.position+Vector2(325,14),Vector2(125,43)),14,MINT if done else (GOLD if can else Color("ead9c6")),2,INK if can else Color("ceab7d"))
		if not done: _emblem(2,p+Vector2(319,0),0.62)
		word("已解锁" if done else str(e.cost),p+Vector2(345 if done else 362,0),17 if done else 21,INK if can or done else CARAMEL)
	word("金羽毛可通过结算和完成成就获得",Vector2(879,552),17,CARAMEL)

func _codex() -> void:
	draw_rect(Rect2(0,0,1280,720),Color("190f28dd"))
	rounded(Rect2(130,68,1020,617),34,VELVET)
	rounded(Rect2(130,58,1020,615),34,Color("af433e"),5,INK)
	rounded(Rect2(143,100,994,563),23,Color("f8d79b"),4,INK)
	rounded(Rect2(150,109,980,546),19,Color("ffeabe"))
	rounded(Rect2(138,64,1004,47),22,PLUM)
	word("舞台收藏册",Vector2(267,87),25,MILK)
	_emblem(2,Vector2(847,87),0.72)
	word("金羽毛   %d"%profile.feathers,Vector2(938,87),19,GOLD)
	for j in 8: draw_circle(Vector2(409+j*50,87),4,HONEY)
	_ticket(CODEX_CLOSE,"codex_close","关闭",-1,Color("ffad95"),18)
	var tabs := ["装备图鉴  %d"%(GEAR.WEAPON_IDS.size()+GEAR.ACCESSORY_IDS.size()),"成就  %d / %d"%[profile.achievement_count(),Profile.ACHIEVEMENTS.size()],"金羽毛解锁"]
	for i in 3:
		_ticket(codex_tab_rect(i),"codex_tab"+str(i),tabs[i],i,Color("fff6da"),18,codex_tab==i)
	var pages := _pages()
	codex_page = clampi(codex_page,0,pages-1)
	if pages>1:
		_ticket(CODEX_PREV,"codex_prev","上一页",-1,MILK,16)
		word("%02d  /  %02d"%[codex_page+1,pages],Vector2(640,630),18,INK,0,true)
		_ticket(CODEX_NEXT,"codex_next","下一页",-1,MILK,16)
	match codex_tab:
		0: _gear_page()
		1: _medals()
		2: _unlock_page()
	if notice_time>0: word(notice,Vector2(640,628),18,BAD if notice_bad else GOOD)

func _settings() -> void:
	draw_rect(Rect2(0,0,1280,720),Color("26142bd0"))
	_plate(Rect2(200,72,880,576),PAPER,32,6)
	word("设置",Vector2(290,113),36,GOLD,6)
	_secondary(SETTINGS_CLOSE,"settings_close","关闭",18)
	var tabs := ["基础设置", "游戏操作"]
	for i in 2:
		var r := settings_tab_rect(i)
		rounded(r,12,GOLD if settings_tab==i else (IVORY if hover=="settings_tab"+str(i) else Color("ead6b9")),2)
		word(tabs[i],r.get_center(),18,INK)
	if settings_tab == 0:
		var audio_rows := [
			["背景音乐", not sound.bgm_muted, sound.bgm_volume],
			["游戏音效", not sound.sfx_muted, sound.sfx_volume],
		]
		for row in 2:
			var y := 253 + row * 72
			var on: bool = audio_rows[row][1]
			var vol: float = audio_rows[row][2]
			rounded(Rect2(242, y - 30, 796, 60), 16, Color("faebcd"), 2)
			word(String(audio_rows[row][0]), Vector2(310, y), 20, INK)
			var tr := settings_audio_toggle_rect(row)
			rounded(tr, 12, GOLD if hover=="settings_toggle"+str(row) else (MINT if on else IVORY), 2)
			word("开" if on else "关", tr.get_center(), 18, INK)
			var mr := settings_audio_minus_rect(row)
			rounded(mr, 12, GOLD if hover=="settings_minus"+str(row) else IVORY, 2)
			word("−", mr.get_center(), 24, INK)
			var bar := Rect2(552, y - 14, 384, 28)
			rounded(bar, 10, INK)
			rounded(Rect2(bar.position + Vector2(3, 3), Vector2(maxf(0.0, (bar.size.x - 6.0) * vol), bar.size.y - 6.0)), 7, Color("17a585") if on else Color("8a7662"))
			word("%d%%" % roundi(vol * 100.0), bar.get_center(), 15, PAPER, 3, true)
			var pr := settings_audio_plus_rect(row)
			rounded(pr, 12, GOLD if hover=="settings_plus"+str(row) else IVORY, 2)
			word("+", pr.get_center(), 24, INK)
		word("画面与反馈", Vector2(302, 386), 20, CARAMEL)
		var is_full := get_window().mode != Window.MODE_WINDOWED
		var disp_labels := ["全屏显示", "屏幕震动", "伤害数字", "战斗特效"]
		var disp_values := [is_full, shake_enabled, numbers_enabled, fx_enabled]
		for i in 4:
			var r := settings_display_rect(i)
			rounded(r, 14, GOLD if hover=="settings_disp"+str(i) else (MINT if disp_values[i] else IVORY), 2)
			word("%s · %s" % [disp_labels[i], "开" if disp_values[i] else "关"], r.get_center(), 19, INK)
		_style_settings()
	else:
		var controls := [
			["移动", "WASD / 方向键 — 全向自由走位"],
			["冲刺", "空格 (Space) — 短距位移与无敌帧"],
			["摆 Pose", "E / 鼠标右键 — 霸体清弹反杀，聚光灯内必暴击"],
			["自动攻击", "所有武器自动索敌并按冷却攻击"],
			["属性与圣物", "点击卡片，或按数字键 1、2、3 选择"],
			["更衣室选角", "点选、WASD / 方向键或数字 0–9 选人，回车确认"],
			["商店操作", "装备和天赋同步刷新，同名同级武器自动两件合成"],
			["暂停与返回", "Esc 或 P 暂停比赛与关闭面板"],
			["静音与全屏", "M 键静音，F11 切换全屏"],
			["快捷反馈", "F1 震动、F2 伤害数字、F3 战斗特效、F6 切换画风"],
		]
		for i in controls.size():
			var col := i / 5
			var row := i % 5
			var r := Rect2(242 + col * 408, 212 + row * 80, 388, 66)
			rounded(r, 14, Color("faebcd"), 2)
			rounded(Rect2(r.position + Vector2(10, 14), Vector2(102, 38)), 10, Color("f2dab0"))
			word(controls[i][0], r.position + Vector2(61, 33), 15, CARAMEL)
			var lines := _wrap(controls[i][1], 254, 14)
			var base_y := r.position.y + (33.0 if lines.size() == 1 else 23.0)
			for j in mini(2, lines.size()):
				var ly := base_y + j * 20.0
				draw_string(font, Vector2(r.position.x + 124, ly + 5), lines[j], HORIZONTAL_ALIGNMENT_LEFT, 256, 14, INK)
