extends SceneTree
const C = preload("res://scripts/gear_catalog.gd")

func _initialize() -> void:
	var file := FileAccess.open("res://docs/v1.8.3-gear.md",FileAccess.WRITE)
	if not file:
		quit(1)
		return
	file.store_line("# 只因幸存者 v1.8.3 装备分类表\n")
	file.store_line("按羁绊排列。机制标签用于识别装备效果，只有羁绊计入套装件数。闪避率为装备提供的百分点，武器按 Ⅰ / Ⅱ / Ⅲ 级列出，饰品按单件列出。全局上限为 %d%%。\n" % C.DODGE_LIMIT)
	var n := 0
	for weapon in [true,false]:
		var ids: Array = C.WEAPON_IDS if weapon else C.ACCESSORY_IDS
		file.store_line("## %s（%d）\n" % ["武器" if weapon else "饰品",ids.size()])
		file.store_line("| 名称 | 羁绊 | 机制标签 | 闪避率 | 效果 |")
		file.store_line("|---|---|---|---|---|")
		for s in range(1,C.SYNERGY_NAMES.size()):
			for id in ids:
				if C.synergy_of(id)!=s: continue
				var bonus := "—"
				if C.DODGE_WEAPONS.has(id): bonus = "%d%% / %d%% / %d%%" % C.DODGE_WEAPONS[id]
				if C.DODGE_ACCESSORIES.has(id): bonus = "%d%%" % C.dodge_bonus(id,1)
				file.store_line("| %s | %s | %s | %s | %s |" % [C.NAMES[id],C.SYNERGY_NAMES[s],"、".join(C.labels(id)),bonus,C.ITEM_INFO[id]])
				n += 1
		file.store_line("")
	file.close()
	print("Exported ",n," gear rows")
	quit(0 if n==C.SHOP_IDS.size() else 1)
