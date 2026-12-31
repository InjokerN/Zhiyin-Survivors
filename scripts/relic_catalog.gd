extends RefCounted

enum Id {
	GOLDEN_OVERALLS = 0,
	HYPE_ENGINE = 1,
	VINYL_CLOCK = 2,
	IRON_SEAL = 3,
	BLACK_CARD = 4,
	FROST_STAGE = 5,
	FLAME_SPOT = 6,
	IKUN_COMMAND = 7,
	SPOT_CORE = 8,
	ANTI_HAMMER = 9,
	TRUE_FAN_AMP = 10,
	COMBO_TROPHY = 11,
	IRON_FORTRESS = 12,
	VIP_MALL = 13,
	CRIT_STORM = 14,
	TITAN_GLOVE = 15,
	CORN_EMPIRE = 16,
	SECOND_WIND = 17,
	RED_OIL_CAULDRON = 18,
	HOLO_AEGIS = 19,
	DJ_CORE = 20,
	STAR_CORNUCOPIA = 21,
	ZERO_PRISM = 22,
	ETERNAL_FANLIGHT = 23,
}

# [name, short_desc, icon_item_id]
const RELICS := [
	["黄金背带裤", "武器槽上限 +1（4→5 槽）\n立刻多装一把核心武器", 47],
	["黑红永动机", "热度永不低于 40\n常驻「冲上热搜」增幅", 46],
	["两年半黑胶", "每 8 秒全武器冷却\n立即缩减 40%", 11],
	["铁山震天印", "冲刺结束释放 180px\n铁山震波并眩晕 0.8s", 29],
	["顶流黑金卡", "进店按余额 20% 的 2/3\n发利息（上限 +30）", 52],
	["极寒练舞场", "每 6 秒冻结随机 4 名\n小黑子 1.2 秒", 56],
	["烈焰舞台灯", "所有暴击额外附加\n2 秒强力热搜灼烧", 57],
	["I坤应援总队", "每关开场自动建 1 座塔\n所有召唤伤害 +35%", 54],
	["聚光灯核心", "聚光灯半径 +35%\n抢占 C 位仅需 2.2 秒", 15],
	["反黑重锤", "对精英与 Boss 伤害 +35%\n击杀精英掉双倍经验", 43],
	["真香扩音器", "黑转粉门槛放宽至 65%\n且触发概率 +18%", 48],
	["狂暴连击杯", "连击持续翻倍（3 秒）\n每 10 连击伤害 +4%", 51],
	["不动铁山堡垒", "防御 +12、最大生命 +60\n受伤无敌延长 0.5 秒", 103],
	["全网特权黑卡", "每次进店免费刷新 +2 次\n商店全品永久折扣 −20%", 105],
	["顶流暴击风暴", "暴击率 +25%、暴伤 +80%\n暴击触发连锁追踪闪电", 133],
	["巨无霸铁山手套", "全局伤害 +35%\n所有武器射程与范围 +25%", 131],
	["黄金玉米帝国", "玉米掉落 +60%\n每 50 玉米 +1 防御与 +6% 伤", 143],
	["两年半不死鸟", "每关 1 次致命免死\n回半血并清空全屏敌弹", 26],
	["红油沸腾鼎", "灼烧伤害 +60%\n武器命中 25% 概率引燃", 57],
	["全息反黑盾", "护盾上限 +2　开场 +2\n防御力 +6", 103],
	["鬼畜节拍核", "第四击增伤 +65%\n攻击速度 +18%", 160],
	["星光聚宝盆", "过关玉米奖励 +50%\n进商店免费刷新 +1 次", 143],
	["极寒聚光棱", "对冰冻/减速增伤 +55%\n远程穿透 +2", 56],
	["真爱不灭灯", "黑转粉概率 +16%\n召唤上限 +1　召唤伤 +30%", 54],
]

static func count() -> int:
	return RELICS.size()

static func roll_choices(owned: Array[int], rng: RandomNumberGenerator, limit := 3) -> Array[int]:
	var pool: Array[int] = []
	for i in RELICS.size():
		if i not in owned:
			pool.append(i)
	var out: Array[int] = []
	while out.size() < limit and not pool.is_empty():
		out.append(pool.pop_at(rng.randi_range(0, pool.size() - 1)))
	return out
