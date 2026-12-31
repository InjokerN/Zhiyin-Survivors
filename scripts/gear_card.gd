extends RefCounted
# Draw in the same logical viewport as Panels, with no input capture.
const C = preload("res://scripts/gear_catalog.gd")
const W := 398
const DIM := Color("dbc9e2")
const RULE := Color("79496e")
const TINT := Color("41223e")
const NEG := Color("ff9d90")
const TAG_COLORS := [Color("91efc7"), Color("90ddff"), Color("ffd19a"), Color("e1c1ff")]

static func width(c, s: String, size: int) -> float:
	return c.font.get_string_size(s,HORIZONTAL_ALIGNMENT_LEFT,-1,size).x

static func label(c, s: String, at: Vector2, size: int, color: Color, right := false, limit := 360.0) -> void:
	var w := width(c,s,size)
	while size>10 and w>limit:
		size -= 1
		w = width(c,s,size)
	c.word(s,at+Vector2(-w/2 if right else w/2,0),size,color)

static func badges(c, tags: PackedStringArray, at: Vector2) -> void:
	var size := 13
	var room := W-102
	while size>10 and width(c,"".join(tags),size)+tags.size()*17>room:
		size -= 1
	var pad := minf(12.0, (room-width(c,"".join(tags),size))/tags.size()-5)
	for i in tags.size():
		var text := tags[i]
		var w := ceilf(width(c,text,size)+pad)
		var r := Rect2(at,Vector2(w,22))
		var tag_r := 3 if c.profile.pixel_mode else 7
		c.rounded(r,tag_r,Color("8cf8e9") if text=="闪避" else TAG_COLORS[mini(i,3)])
		c.word(text,r.get_center(),size,c.INK)
		at.x += w+5

static func attributes(c, loadout, id: int, at: Vector2) -> void:
	var reach_name := "范围" if C.has_tag(id,C.Tag.AREA) else "射程"
	var pairs := [
		["单次伤害",str(loadout.hit_damage(id,false)),1], ["暴击伤害",str(loadout.hit_damage(id,true)),33],
		["攻击间隔","%.2f 秒"%loadout.interval(id),45], ["暴击率","%d%%"%roundi(loadout.crit_rate()*100),4],
		[reach_name,str(roundi(loadout.reach(id))),39], ["累计伤害",str(roundi(c.game.damage_done[id])),89]]
	c.flat_line(at+Vector2(W/2,3),at+Vector2(W/2,89),1,RULE)
	for i in pairs.size():
		var p := at + Vector2(17+(i%2)*191,15+(i/2)*31)
		var entry: Array = pairs[i]
		c.item(entry[2],p+Vector2(10,0),20)
		label(c,entry[0],p+Vector2(26,0),15,DIM)
		label(c,entry[1],p+Vector2(172,0),17,c.PAPER,true,84)

static func add_lines(c, rows: Array, text: String, tint: Color) -> void:
	for line in c._wrap(text,W-62,15):
		rows.append([line,tint])

static func recipe_for(loadout, mat: int) -> int:
	var candidate := -1
	for wid in C.RECIPES:
		if C.RECIPES[wid][0]!=mat or loadout.evolved.has(wid): continue
		if candidate<0 or loadout.gear[wid]>loadout.gear[candidate]: candidate = wid
	return candidate

static func bounds(anchor: Rect2, height: int) -> Rect2:
	var x := anchor.end.x+12
	if anchor.position.x >= W+24: x = anchor.position.x-W-12
	var y := clampf(anchor.get_center().y-height*0.5,12,702-height)
	return Rect2(x,y,W,height)

static func draw(c, anchor: Rect2, loadout, id: int, footer := "", preview := false) -> void:
	var weapon := id in C.WEAPON_IDS
	var count: int = loadout.gear[id]
	var evolved: bool = loadout.evolved.has(id)
	var tier: int = (4 if evolved else count) if weapon else 0
	var level: String = ("已进化" if evolved else c.ROMAN[count]+" 级") if weapon else ("唯一" if id in C.UNIQUE_ACCESSORIES else "饰品 ×%d"%count)
	var tags := C.labels(id)
	tags.insert(0,C.SYNERGY_NAMES[C.synergy_of(id)])
	var body := []
	var evo := []
	var target := id if weapon else recipe_for(loadout,id)
	if weapon:
		add_lines(c,body,C.ITEM_INFO[id],DIM)
		if C.DODGE_WEAPONS.has(id):
			add_lines(c,body,"装备闪避率 +%d%%   ·   总上限 %d%%" % [C.dodge_bonus(id,count),C.DODGE_LIMIT],c.MINT)
		if loadout.spare.has(id): add_lines(c,body,"备用副本  Ⅰ 级",c.PAPER)
		if evolved and loadout.weapon_synergies(id).size()>1:
			add_lines(c,body,"继承羁绊  "+C.SYNERGY_NAMES[loadout.weapon_synergies(id)[1]],c.MINT)
	else:
		var sections := String(C.ITEM_INFO[id]).split("｜")
		for i in sections.size():
			for effect in sections[i].split("　",false):
				add_lines(c,body,effect,NEG if i>0 else c.PAPER)
		if count>1:
			var total: String = loadout._accessory_total_text(id,count)
			if not total.contains("已叠加"): add_lines(c,body,total.replace("当前总生效: ","合计  "),c.MINT)
		if C.DODGE_ACCESSORIES.has(id):
			add_lines(c,body,"总闪避率  %d%%  /  %d%%" % [loadout.dodge_pct(),C.DODGE_LIMIT],c.MINT)
	var mat := -1
	var ready := false
	var title := ""
	if C.RECIPES.has(target):
		var recipe: Array = C.RECIPES[target]
		title = "进化特效" if evolved else "进化为  "+str(recipe[1])
		if not evolved:
			mat = recipe[0] if weapon else target
			ready = loadout.gear[mat] >= (1 if weapon else 3)
		if weapon: add_lines(c,evo,recipe[2],c.PAPER)
		if not evolved and loadout.gear[target]<3 and weapon:
			add_lines(c,evo,"武器升至 Ⅲ 级后可进化",DIM)
		elif not evolved and ready and not preview and loadout.can_evolve(target):
			add_lines(c,evo,"已集齐  ·  点击武器进化",c.MINT)
	var h := 98+(100 if weapon else 0)+body.size()*22
	var box_h := 0 if title.is_empty() else 46+(30 if mat>=0 else 0)+evo.size()*22
	if box_h>0: h += box_h+10
	if not footer.is_empty(): h += 33
	var r := bounds(anchor,h)
	var p := r.position
	var px: bool = c.profile.pixel_mode
	c._plate(r,Color("241727"),4 if px else 16,3)
	c.rounded(r.grow(-1),3 if px else 15,Color.TRANSPARENT,2,c.GOLD)
	var color: Color = c.TIER_COLORS[tier] if weapon else Color("a2f1de")
	var icon_rect := Rect2(p+Vector2(16,14),Vector2(56,56))
	c.rounded(icon_rect,4 if px else 12,color,3 if px else 2)
	if px: c.rounded(icon_rect.grow(-2),3,Color.TRANSPARENT,1,c.INK)
	if evolved: c.evolved_icon(id,p+Vector2(44,42),48)
	else: c.item(id,p+Vector2(44,42),48)
	label(c,loadout.display_name(id),p+Vector2(84,28),21,c.GOLD,false,207)
	var badge := Rect2(p+Vector2(W-98,16),Vector2(80,24))
	c.rounded(badge,3 if px else 8,color)
	c.word(level,badge.get_center(),14,c.INK)
	badges(c,tags,p+Vector2(84,47))
	c.flat_line(p+Vector2(16,81),p+Vector2(W-16,81),1.5,RULE)
	var y := 88
	if weapon:
		attributes(c,loadout,id,p+Vector2(0,y))
		y += 100
	for row in body:
		label(c,row[0],p+Vector2(21,y+11),15,row[1])
		y += 22
	if box_h>0:
		y += 8
		c.rounded(Rect2(p+Vector2(13,y),Vector2(W-26,box_h)),11,TINT,1,RULE)
		c.evolved_icon(target,p+Vector2(40,y+23),30)
		label(c,title,p+Vector2(64,y+23),17,c.GOLD)
		y += 38
		if mat>=0:
			c.item(mat,p+Vector2(40,y+13),22)
			label(c,C.NAMES[mat]+("" if weapon else "  Ⅲ"),p+Vector2(63,y+13),15,c.PAPER)
			var status := "已持有" if ready else ("未满级" if loadout.gear[mat]>0 else "未持有")
			if preview and not weapon and ready: status = "已满级"
			label(c,status,p+Vector2(W-28,y+13),15,c.MINT if ready else NEG,true)
			y += 30
		for row in evo:
			label(c,row[0],p+Vector2(27,y+11),15,row[1])
			y += 22
	if not footer.is_empty():
		c.word(footer,p+Vector2(W/2,h-21),15,c.GOLD)
