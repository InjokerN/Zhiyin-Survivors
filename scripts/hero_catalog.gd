extends RefCounted

const Style = preload("res://scripts/hero_style.gd")
const Gear = preload("res://scripts/gear_catalog.gd")
const Id = Style.Hero
const NAMES = Style.NAMES
const STARTERS := [
	Gear.Item.BASKETBALL, Gear.Item.CHUCK, Gear.Item.GUITAR,
	Gear.Item.DRONE, Gear.Item.ABACUS, Gear.Item.PADDLE,
	Gear.Item.SPOTLIGHT_BEAM, Gear.Item.IRON_SHOULDER, Gear.Item.FAN_GLIDER, Gear.Item.ROSE_SHEARS,
	Gear.Item.HOTPOT_LADLE, Gear.Item.DJ_TURNTABLE, Gear.Item.PATROL_BEACON,
]
const TITLES := ["球场主角","铁山开路","八拍音浪","全场应援","通宵打榜","爱心安利","长焦特写","安全封场","顺风编队","EX 花舞","红油主厨","百大搓碟","铁面巡场"]
const BENEFIT := [
	"篮球多弹射 1 次，黄金球改为延长弹射距离",
	"近战伤害 +35%，冲刺沿途撞开敌人",
	"每攻击 8 次，向四周释放一次音浪",
	"每 15 秒展开灯牌墙，挡住敌弹 4 秒",
	"每次连击增加 3% 攻速，最多 +45%",
	"生命上限 +40，受击时向四周撒出传单",
	"远程射程 +20%，距离 ≥180 时远程伤害 +40%",
	"开场护盾和上限 +1，挡伤时推开周围小怪",
	"冲刺时，召唤武器和打榜塔剩余冷却减半",
	"冲刺时令附近敌人易伤 2 秒，近战武器立即就绪",
	"灼烧与火爆伤害 +35%，对灼烧敌人暴击率 +12%",
	"节拍增伤改为每 3 次攻击触发且倍率 +35%，摆拍重置范围武器冷却",
	"对精英与首领伤害 +25%，每攻击 14 次补充 1 层护盾",
]
const TRADE := [
	"站在 C 位聚光灯内，热度获取 +20%",
	"远程武器射程缩短 15%",
	"初始生命和上限减少 20 点",
	"基础移速降低 8%　·　自带 1 层应援",
	"每 20 秒打瞌睡，沿当前方向自动冲刺",
	"体型与受击范围增大 15%",
	"初始生命和上限减少 15 点",
	"基础移速降低 10%",
	"受伤额外损失 10 热度",
	"初始生命和上限减少 15 点",
	"远程武器射程缩短 12%",
	"初始生命减少 10 点，受伤额外损失 8 热度",
	"基础移速降低 5%，近战武器伤害 −15%",
]
const BASE_HP := [100, 115, 80, 100, 95, 140, 85, 115, 90, 85, 105, 90, 110]
const HEARTS := BASE_HP
const BASE_DEF := [1, 2, 0, 1, 0, 2, 0, 4, 0, 0, 1, 0, 3]
const SPEED := [1.0,1.0,1.0,0.92,1.0,1.0,1.0,0.90,1.06,1.08,1.0,1.05,0.95]
const SIZE := [1.0,1.0,1.0,1.0,1.0,1.15,1.0,1.0,1.0,1.0,1.0,1.0,1.0]
const HERO_SHOP_AFFINITY := {
	Id.FIGHTER: {"boost": Gear.Tag.MELEE, "boost_w": 0.50, "pen": Gear.Tag.RANGED, "pen_w": 0.15},
	Id.PHOTOGRAPHER: {"boost": Gear.Tag.RANGED, "boost_w": 0.50, "pen": Gear.Tag.MELEE, "pen_w": 0.15},
	Id.LEADER: {"boost": Gear.Tag.SUMMON, "boost_w": 0.45, "pen": 0, "pen_w": 0.0},
	Id.ROSE: {"boost": Gear.Tag.MELEE, "boost_w": 0.50, "pen": 0, "pen_w": 0.0},
	Id.PILOT: {"boost": Gear.Tag.SUMMON, "boost_w": 0.45, "pen": 0, "pen_w": 0.0},
	Id.ALCHEMIST: {"boost": Gear.Tag.FIRE | Gear.Tag.EXPLOSIVE, "boost_w": 0.45, "pen": 0, "pen_w": 0.0},
	Id.DJ: {"boost": Gear.Tag.AREA, "boost_w": 0.45, "pen": 0, "pen_w": 0.0},
	Id.MARSHAL: {"boost": Gear.Tag.SUMMON | Gear.Tag.RANGED, "boost_w": 0.45, "pen": 0, "pen_w": 0.0},
}

static func equip(loadout, id: int) -> void:
	assert(id>=0 and id<NAMES.size())
	loadout.hero_id = id
	loadout.gear.fill(0)
	loadout.gear[STARTERS[id]] = 1
	loadout.configure_slots(Gear.WEAPON_SLOTS,Gear.ACCESSORY_SLOTS)
	loadout.hp = loadout.max_hp()
