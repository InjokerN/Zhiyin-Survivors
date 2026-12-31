extends RefCounted

enum Item {
	BASKETBALL = 0, PADDLE = 1, SHUTTLECOCK = 2, HOOP = 3,
	SUNGLASSES = 4, SNEAKERS = 5, NECKLACE = 6, EGG = 7,
	BOWL = 10,
	SOCCER = 11,
	MIC = 12,
	GUITAR = 13,
	GLOW = 14,
	FLASH = 15,
	BUCKET = 16,
	COLA = 17,
	SAUCE = 18,
	CHUCK = 19,
	DRONE = 20,
	ABACUS = 21,
	FANG = 22,
	BAND = 23,
	AMP = 24,
	CLOVER = 25,
	REVIVE = 26,
	FIRE = 27,
	ICE = 28,
	SPRING = 29,
	BATTERY = 30,
	MINI = 31,
	CONTRACT = 32,
	GLASS = 33,
	WALLET = 34,
	BOMB = 35,
	CHILI = 36,
	GLOVE = 37,
	MAGNET = 38,
	TELESCOPE = 39,
	SELFIE_POLE = 40,
	ROPE = 41,
	DUNK_HOOP = 42,
	REPORT = 43,
	STATEMENT = 44,
	HOURGLASS = 45,
	HYPE_BODY = 46,
	BADGE = 47,
	LIGHTBOARD = 48,
	BOOMERANG = 49,
	LASER_PEN = 50,
	DRUM = 51,
	VIP_CARD = 52,
	ICE_SKATE = 53,
	FAN_TURRET = 54,
	CRIT_RING = 55,
	FROST_CORE = 56,
	BURN_OIL = 57,
	DASH_SPARK = 58,
	TURRET_CHIP = 59,
	BLOOD_MIC = 60,
	GOLD_MAGNET = 61,
	POSE_MIRROR = 62,
	CHAIN_WHIP = 63,
	CORN_CANNON = 64,
	ORBIT_MIC = 65,
	METEOR_BALL = 66,
	MIRROR_SHARD = 67,
	VAMP_CHORD = 68,
	ECHO_STONE = 69,
	GOLDEN_WHISTLE = 70,
	RAGE_GLOVE = 71,
	HYPE_BATTERY = 72,
	FAN_BANNER = 73,
	GLASS_PRISM = 74,
	LUCKY_CORN = 75,
	POSE_CAPE = 76,
	STAR_DISC = 77,
	SYNTH_DECK = 78,
	AXE_GUITAR = 79,
	CORN_SMG = 80,
	FROST_BEAM = 81,
	DRONE_SWARM = 82,
	FLAME_STEP = 83,
	LAW_CANNON = 84,
	KNEE_PAD = 85,
	CHEER_BATON = 86,
	SEAL_STAMP = 87,
	HEDGE_FUND = 88,
	METRONOME = 89,
	KEVLAR_VEST = 90,
	POPCORN_BUCKET = 91,
	SPEED_SKATES = 92,
	ICE_FIRE_CUP = 93,
	MAGNET_FAN = 94,
	FIREWORK_TUBE = 95,
	EXEC_LENS = 96,
	SHIN_GUARD = 97,
	BRIEFCASE = 98,
	THICK_MASK = 99,
	PADDED_OVERALLS = 100,
	FAN_WALL_BADGE = 101,
	TEMPERED_GLASS = 102,
	GOLDEN_BELL = 103,
	PR_ROD = 104,
	VIP_PASS = 105,
	COUPON_BOOK = 106,
	BARGAIN_MIC = 107,
	CASHBACK_BAG = 108,
	STAGE_SCOUT = 109,
	LOCK_SAFE = 110,
	BASKET_SNIPER = 111,
	MIC_FLAIL = 112,
	FAN_GLIDER = 113,
	HOT_WOK = 114,
	GAVEL_SLAM = 115,
	DISCO_ORB = 116,
	CORN_MORTAR = 117,
	FROST_DISC = 118,
	SPOTLIGHT_BEAM = 119,
	CHEER_HORN = 120,
	BARRAGE_KEYBOARD = 121,
	FIRE_HOOP = 122,
	GOLD_ABACUS = 123,
	TWIN_FANS = 124,
	TAPE_WHIP = 125,
	PEPPER_SPRAY = 126,
	MINI_STAGE = 127,
	IRON_SHOULDER = 128,
	VIRAL_ROCKET = 129,
	TRUTH_SCROLL = 130,
	HEAVY_IRON_BALL = 131,
	STAGE_EARPIECE = 132,
	GLASS_CANNON_MIC = 133,
	SNIPER_MONO = 134,
	FRAGILE_FINGERS = 135,
	FAN_CONTRACT = 136,
	REMOTE_CONCERT = 137,
	SPICY_HOTPOT = 138,
	IRON_WILL = 139,
	HEAVY_ARMOR_VEST = 140,
	TURTLE_SHELL = 141,
	CRYOGENIC_GEL = 142,
	GOLDEN_PIGGY = 143,
	GREED_LEDGER = 144,
	TAX_AUDITOR = 145,
	SPOTLIGHT_EGO = 146,
	UNDERGROUND_PASS = 147,
	MEGAPHONE_OVERLOAD = 148,
	BLAZE_SHOES = 149,
	CAFFEINE_SHOT = 150,
	VELVET_ROPE = 151,
	LAW_BOOKS = 152,
	SECOND_HAND_BAG = 153,
	BLOOD_OVERTIME = 154,
	WRIST_WEIGHT = 155,
	BOXING_WRAP = 156,
	LASER_SIGHT = 157,
	STAGE_DIRECTOR = 158,
	DEMOLITION_BELT = 159,
	RHYTHM_DRUMSTICK = 160,
	BOUNTY_MEDAL = 161,
	SHIELD_GENERATOR = 162,
	CRIT_VAMP = 163,
	THORNS_BADGE = 164,
	BATON = 165,
	CUE = 166,
	SNOWGLOBE = 167,
	FIRECRACKER = 168,
	CONDUCTOR = 169,
	VACUUM = 170,
	STAMP = 171,
	KITE = 172,
	RAIL = 173,
	CYMBAL = 174,
	LANTERN = 175,
	POLE = 176,
	PRISM_LIGHT = 177,
	TICKER = 178,
	ANCHOR = 179,
	FAN_MAIL = 180,
	RIBBON = 181,
	LIGHTNING = 182,
	PALM = 183,
	ZOOM = 184,
	SODA = 185,
	WICK = 186,
	SHEET = 187,
	BROOM = 188,
	STUB = 189,
	SPOOL = 190,
	SKI = 191,
	MUFF = 192,
	OIL = 193,
	SPRINT = 194,
	FILTER = 195,
	BELL = 196,
	CHAIN_LOCK = 197,
	SEAL = 198,
	SILK = 199,
	ROD = 200,
	CUSHION = 201,
	TIMER = 202,
	COMPASS = 203,
	RUSH_PASS = 204,
	WRAP = 205,
	SPIKE = 206,
	LIGHTBOX = 207,
	AMMO = 208,
	WHISTLE = 209,
	RESERVE = 210,
	TRAINER = 211,
	FAN_BOOK = 212,
	CROWN = 213,
	ROSE_SHEARS = 214,
	LACE_CUFF = 215,
	HOTPOT_LADLE = 216,
	DJ_TURNTABLE = 217,
	PATROL_BEACON = 218,
	BAMBOO_CLAPPER = 219,
	DUMBBELL_TOSS = 220,
	STAMP_ROLLER = 221,
	COIN_FOUNTAIN = 222,
	CHEER_POM = 223,
	FROST_FAN = 224,
	FLAME_YO_YO = 225,
	BASS_CANNON = 226,
	DRONE_CAMERA = 227,
	TALLOW_BRICK = 228,
	GOLD_STYLUS = 229,
	HOLO_BADGE = 230,
	RED_TASSEL = 231,
	CHALK_BAG = 232,
	INK_PAD = 233,
	GOLDEN_TOKEN = 234,
	GLITTER_TAPE = 235,
	JADE_PENDANT = 236,
	BEARING_OIL = 237,
	SUBWOOFER_COIL = 238,
	GIMBAL_GYRO = 239,
	LASER_HARP = 240,
	SPICY_SKEWER = 241,
	SHIELD_BOOMERANG = 242,
	BUBBLE_TEA_GUN = 243,
	GONG_HAMMER = 244,
	NEON_SIGN = 245,
	PAPER_CRANE = 246,
	GAVEL_DRONE = 247,
	SPARKLER_WAND = 248,
	TRAFFIC_CONE_LAUNCHER = 249,
	FEATHER_DUSTER = 250,
	HYPE_MEGAPHONE = 251,
	CRYSTAL_PICK = 252,
	CUMIN_JAR = 253,
	TITAN_RIVET = 254,
	TAPIOCA_SCOOP = 255,
	BRASS_RESONATOR = 256,
	TRANSFORMER_BOX = 257,
	ORIGAMI_FOIL = 258,
	CASE_FOLDER = 259,
	MAGNESIUM_WIRE = 260,
	REFLECTIVE_TAPE = 261,
	CHILI_ESSENCE = 262,
	FROST_PRISM = 263,
	BRAWLER_BELT = 264,
	HAWKEYE_VISOR = 265,
	DRONE_DOCK = 266,
	FEATHER_CLOAK = 267,
	SPIKED_PAULDRON = 268,
	HYPE_CONTRACT = 269,
	ENCORE_TICKET = 270,
	MAGNETIC_BADGE = 271,
	GOLD_ABACUS_RING = 272,
	COUPON_CLIPPER = 273,
	SPOTLIGHT_PRISM = 274,
	RHYTHM_GLOVE = 275,
	EXEC_GAVEL_PIN = 276,
	AEGIS_BUCKLE = 277,
	ICE_FIRE_FLASK = 278,
	FAN_MEGAPHONE = 279,
	SPRINT_ANKLET = 280,
}
enum Talent {
	POWER = 0, HASTE = 1, SPEED = 2, HEART = 3, PICKUP = 4, DASH = 5,
	CRIT = 6, BOUNCE = 7, REGEN = 8, SCALE = 9, EXTRA_SHOT = 10, LAST_STAND = 11, LONG_ARMS = 12,
	CRIT_DMG = 13, AREA_UP = 14, MELEE_UP = 15, RANGED_UP = 16, FIRE_UP = 17, SUMMON_UP = 18,
	KNOCK_UP = 19, CORN_UP = 20, HEAT_GAIN = 21, HEAT_HOLD = 22, SPOT_WIDE = 23, POSE_CD = 24,
	ELITE_SLAY = 25, CONVERT_UP = 26, CONVERT_BOOM = 27, SPOT_FAST = 28, POSE_CRIT = 29,
	DASH_DIST = 30, SHOP_DISC = 31, XP_UP = 32, GREED_DMG = 33, POSE_NOVA = 34, FAN_SHIELD = 35,
	ECHO_MASTER = 36, STUN_EXEC = 37, SHIELD_WALL = 38, TURRET_LIFE = 39,
	BURN_SPREAD = 40, BOSS_HUNTER = 41, DASH_HEAL = 42, CAPITAL_CRIT = 43,
	BEAT_MASTER = 44, EXEC_INSTINCT = 45, ICE_FIRE_SYN = 46, SONIC_SPEED = 47,
	SUMMON_CAP = 48, CORN_COMPOUND = 49, SHIELD_RECHARGE = 50, BOUNTY_BOOST = 51,
	GIANT_CRIT = 52, PIERCE_UP = 53, CRIT_STUN = 54, STAR_AURA = 55,
	IRON_SKIN = 56,
	FORTRESS_SKIN = 57, STEEL_OVERALLS = 58, VIP_SHOPPER = 59, BARGAIN_PRO = 60, CASHBACK_PRO = 61,
	LOCK_EXPERT = 62, LIGHT_FEET = 63, BERSERK_HEART = 64, MOUNTAIN_STANCE = 65, SNIPER_SPEC = 66,
	BRAWLER_SPEC = 67, SUMMON_LEGION = 68, PYRO_MANIAC = 69, FROST_LORD = 70, PIERCE_MASTER = 71,
	VAMP_RHYTHM = 72, THORNS_ARMOR = 73, CRIT_FRENZY = 74, GOLD_RUSH = 75, QUICK_DRAW = 76,
	SPOT_MONARCH = 77, POSE_SUPREME = 78, ELITE_BREAKER = 79, CONVERT_PRO = 80, RELIC_AFFINITY = 81,
	SHIELD_MASTER = 82, TITAN_BLOW = 83, BLOOD_FURY = 84, SCOUT_EYE = 85,
	SCORCH_PRO = 86, SHATTER_ICE = 87, BERSERK_SWING = 88, EAGLE_EYE = 89, SWARM_NODE = 90,
	AEGIS_THORN = 91, SPOT_BOOST = 92, POSE_FLUX = 93, PHANTOM_STEP = 94, CORN_SAVVY = 95,
	FLAME_CORE = 96, FROST_SHARD = 97, TITAN_GRIP = 98, SNIPER_DRILL = 99, DRONE_TUNE = 100,
	BULWARK_PIN = 101, HYPE_SURGE = 102, ENCORE_BEAT = 103, AGILE_STRIDE = 104, COUPON_MIND = 105,
	EXEC_EDGE = 106, FAN_CHORUS = 107, DUAL_FLASK = 108, IRON_DODGE = 109, LUCKY_DEAL = 110,
	GRAND_FINALE = 111,
}

const WEAPON_IDS := [Item.BASKETBALL, Item.PADDLE, Item.SHUTTLECOCK, Item.HOOP,
	Item.BOWL, Item.SOCCER, Item.MIC, Item.GUITAR, Item.GLOW, Item.FLASH, Item.BUCKET, Item.COLA, Item.SAUCE, Item.CHUCK, Item.DRONE, Item.ABACUS,
	Item.ROPE, Item.DUNK_HOOP, Item.REPORT, Item.STATEMENT,
	Item.BOOMERANG, Item.LASER_PEN, Item.DRUM, Item.VIP_CARD, Item.ICE_SKATE, Item.FAN_TURRET,
	Item.CHAIN_WHIP, Item.CORN_CANNON, Item.ORBIT_MIC, Item.METEOR_BALL, Item.MIRROR_SHARD, Item.VAMP_CHORD,
	Item.STAR_DISC, Item.SYNTH_DECK, Item.AXE_GUITAR, Item.CORN_SMG, Item.FROST_BEAM, Item.DRONE_SWARM, Item.FLAME_STEP, Item.LAW_CANNON,
	Item.BASKET_SNIPER, Item.MIC_FLAIL, Item.FAN_GLIDER, Item.HOT_WOK, Item.GAVEL_SLAM, Item.DISCO_ORB, Item.CORN_MORTAR, Item.FROST_DISC, Item.SPOTLIGHT_BEAM, Item.CHEER_HORN,
	Item.BARRAGE_KEYBOARD, Item.FIRE_HOOP, Item.GOLD_ABACUS, Item.TWIN_FANS, Item.TAPE_WHIP, Item.PEPPER_SPRAY, Item.MINI_STAGE, Item.IRON_SHOULDER, Item.VIRAL_ROCKET, Item.TRUTH_SCROLL,
	Item.BATON, Item.CUE, Item.SNOWGLOBE, Item.FIRECRACKER, Item.CONDUCTOR, Item.VACUUM, Item.STAMP, Item.KITE, Item.RAIL, Item.CYMBAL, Item.LANTERN, Item.POLE, Item.PRISM_LIGHT, Item.TICKER, Item.ANCHOR, Item.FAN_MAIL, Item.RIBBON, Item.LIGHTNING, Item.ROSE_SHEARS,
	Item.HOTPOT_LADLE, Item.DJ_TURNTABLE, Item.PATROL_BEACON, Item.BAMBOO_CLAPPER, Item.DUMBBELL_TOSS, Item.STAMP_ROLLER, Item.COIN_FOUNTAIN, Item.CHEER_POM, Item.FROST_FAN, Item.FLAME_YO_YO, Item.BASS_CANNON, Item.DRONE_CAMERA,
	Item.LASER_HARP, Item.SPICY_SKEWER, Item.SHIELD_BOOMERANG, Item.BUBBLE_TEA_GUN, Item.GONG_HAMMER, Item.NEON_SIGN, Item.PAPER_CRANE, Item.GAVEL_DRONE, Item.SPARKLER_WAND, Item.TRAFFIC_CONE_LAUNCHER, Item.FEATHER_DUSTER, Item.HYPE_MEGAPHONE]
const ACCESSORY_IDS := [Item.SUNGLASSES, Item.SNEAKERS, Item.NECKLACE,
	Item.FANG, Item.BAND, Item.AMP, Item.CLOVER, Item.REVIVE, Item.FIRE, Item.ICE, Item.SPRING, Item.BATTERY, Item.MINI, Item.CONTRACT, Item.GLASS, Item.WALLET, Item.BOMB, Item.CHILI, Item.GLOVE, Item.MAGNET, Item.TELESCOPE, Item.SELFIE_POLE,
	Item.HOURGLASS, Item.HYPE_BODY, Item.BADGE, Item.LIGHTBOARD,
	Item.CRIT_RING, Item.FROST_CORE, Item.BURN_OIL, Item.DASH_SPARK, Item.TURRET_CHIP, Item.BLOOD_MIC, Item.GOLD_MAGNET, Item.POSE_MIRROR,
	Item.ECHO_STONE, Item.GOLDEN_WHISTLE, Item.RAGE_GLOVE, Item.HYPE_BATTERY, Item.FAN_BANNER, Item.GLASS_PRISM, Item.LUCKY_CORN, Item.POSE_CAPE,
	Item.KNEE_PAD, Item.CHEER_BATON, Item.SEAL_STAMP, Item.HEDGE_FUND, Item.METRONOME, Item.KEVLAR_VEST, Item.POPCORN_BUCKET, Item.SPEED_SKATES, Item.ICE_FIRE_CUP, Item.MAGNET_FAN, Item.FIREWORK_TUBE, Item.EXEC_LENS,
	Item.SHIN_GUARD, Item.BRIEFCASE, Item.THICK_MASK, Item.PADDED_OVERALLS, Item.FAN_WALL_BADGE, Item.TEMPERED_GLASS, Item.GOLDEN_BELL, Item.PR_ROD,
	Item.VIP_PASS, Item.COUPON_BOOK, Item.BARGAIN_MIC, Item.CASHBACK_BAG, Item.STAGE_SCOUT, Item.LOCK_SAFE,
	Item.HEAVY_IRON_BALL, Item.STAGE_EARPIECE, Item.GLASS_CANNON_MIC, Item.SNIPER_MONO, Item.FRAGILE_FINGERS, Item.FAN_CONTRACT, Item.REMOTE_CONCERT, Item.SPICY_HOTPOT, Item.IRON_WILL, Item.HEAVY_ARMOR_VEST,
	Item.TURTLE_SHELL, Item.CRYOGENIC_GEL, Item.GOLDEN_PIGGY, Item.GREED_LEDGER, Item.TAX_AUDITOR, Item.SPOTLIGHT_EGO, Item.UNDERGROUND_PASS, Item.MEGAPHONE_OVERLOAD, Item.BLAZE_SHOES, Item.CAFFEINE_SHOT,
	Item.VELVET_ROPE, Item.LAW_BOOKS, Item.SECOND_HAND_BAG, Item.BLOOD_OVERTIME, Item.WRIST_WEIGHT, Item.BOXING_WRAP, Item.LASER_SIGHT, Item.STAGE_DIRECTOR, Item.DEMOLITION_BELT, Item.RHYTHM_DRUMSTICK,
	Item.BOUNTY_MEDAL, Item.SHIELD_GENERATOR, Item.CRIT_VAMP, Item.THORNS_BADGE,
	Item.PALM, Item.ZOOM, Item.SODA, Item.WICK, Item.SHEET, Item.BROOM, Item.STUB, Item.SPOOL, Item.SKI, Item.MUFF, Item.OIL, Item.SPRINT, Item.FILTER, Item.BELL, Item.CHAIN_LOCK, Item.SEAL, Item.SILK, Item.ROD, Item.CUSHION, Item.TIMER, Item.COMPASS, Item.RUSH_PASS, Item.WRAP, Item.SPIKE, Item.LIGHTBOX, Item.AMMO, Item.WHISTLE, Item.RESERVE, Item.TRAINER, Item.FAN_BOOK, Item.CROWN, Item.LACE_CUFF,
	Item.TALLOW_BRICK, Item.GOLD_STYLUS, Item.HOLO_BADGE, Item.RED_TASSEL, Item.CHALK_BAG, Item.INK_PAD, Item.GOLDEN_TOKEN, Item.GLITTER_TAPE, Item.JADE_PENDANT, Item.BEARING_OIL, Item.SUBWOOFER_COIL, Item.GIMBAL_GYRO,
	Item.CRYSTAL_PICK, Item.CUMIN_JAR, Item.TITAN_RIVET, Item.TAPIOCA_SCOOP, Item.BRASS_RESONATOR, Item.TRANSFORMER_BOX, Item.ORIGAMI_FOIL, Item.CASE_FOLDER, Item.MAGNESIUM_WIRE, Item.REFLECTIVE_TAPE,
	Item.CHILI_ESSENCE, Item.FROST_PRISM, Item.BRAWLER_BELT, Item.HAWKEYE_VISOR, Item.DRONE_DOCK, Item.FEATHER_CLOAK, Item.SPIKED_PAULDRON, Item.HYPE_CONTRACT, Item.ENCORE_TICKET, Item.MAGNETIC_BADGE,
	Item.GOLD_ABACUS_RING, Item.COUPON_CLIPPER, Item.SPOTLIGHT_PRISM, Item.RHYTHM_GLOVE, Item.EXEC_GAVEL_PIN, Item.AEGIS_BUCKLE, Item.ICE_FIRE_FLASK, Item.FAN_MEGAPHONE, Item.SPRINT_ANKLET]
const TRADEOFF_ACCESSORIES := [
	Item.CONTRACT, Item.GLASS, Item.WALLET, Item.PADDED_OVERALLS, Item.GOLDEN_BELL,
	Item.HEAVY_IRON_BALL, Item.STAGE_EARPIECE, Item.GLASS_CANNON_MIC, Item.SNIPER_MONO, Item.FRAGILE_FINGERS,
	Item.FAN_CONTRACT, Item.REMOTE_CONCERT, Item.SPICY_HOTPOT, Item.IRON_WILL, Item.HEAVY_ARMOR_VEST,
	Item.TURTLE_SHELL, Item.CRYOGENIC_GEL, Item.GOLDEN_PIGGY, Item.GREED_LEDGER, Item.TAX_AUDITOR,
	Item.SPOTLIGHT_EGO, Item.UNDERGROUND_PASS, Item.MEGAPHONE_OVERLOAD, Item.BLAZE_SHOES, Item.CAFFEINE_SHOT,
	Item.VELVET_ROPE, Item.LAW_BOOKS, Item.SECOND_HAND_BAG, Item.BLOOD_OVERTIME, Item.WRIST_WEIGHT,
	Item.BOXING_WRAP, Item.LASER_SIGHT, Item.STAGE_DIRECTOR, Item.DEMOLITION_BELT,
	Item.CHILI_ESSENCE, Item.FROST_PRISM, Item.BRAWLER_BELT, Item.HAWKEYE_VISOR, Item.DRONE_DOCK, Item.FEATHER_CLOAK, Item.HYPE_CONTRACT,
]
const PAGES := [
	[0,1,2,3,4,5,6],
	[10,11,12,13,14,15,16,17],
	[18,19,20,21,22,23,24,25],
	[26,27,28,29,30,31,32,33],
	[34,35,36,37,38,39,40],
	[41,42,43,44,45,46,47,48],
	[49,50,51,52,53,54,55,56],
	[57,58,59,60,61,62],
	[63,64,65,66,67,68,69,70],
	[71,72,73,74,75,76],
	[77,78,79,80,81,82,83,84],
	[85,86,87,88,89,90,91,92],
	[93,94,95,96],
	[97,98,99,100],
	[101,102,103,104],
	[105,106,107,108,109,110],
	[111,112,113,114,115,116,117,118],
	[119,120,121,122,123,124,125,126],
	[127,128,129,130,131,132,133,134],
	[135,136,137,138,139,140,141,142],
	[143,144,145,146,147,148,149,150],
	[151,152,153,154,155,156,157,158],
	[159,160,161,162,163,164],
	[165,166,167,168,169,170,171],
	[172,173,174,175,176,177,178],
	[179,180,181,182,183,184,185],
	[186,187,188,189,190,191,192],
	[193,194,195,196,197,198,199],
	[200,201,202,203,204,205,206],
	[207,208,209,210,211,212,213],
	[Item.ROSE_SHEARS,Item.LACE_CUFF],
	[216,217,218,219,220,221,222,223],
	[224,225,226,227,228,229,230,231],
	[232,233,234,235,236,237,238,239],
	[240,241,242,243,244,245,246,247],
	[248,249,250,251,252,253,254],
	[255,256,257,258,259,260,261],
	[262,263,264,265,266,267,268,269],
	[270,271,272,273,274,275,276,277,278,279,280],
]
const SHOP_IDS := WEAPON_IDS + ACCESSORY_IDS
const WEAPON_SLOTS := 4
const ACCESSORY_SLOTS := -1
const UNIQUE_ACCESSORIES := [Item.REVIVE, Item.SPRING, Item.BOMB, Item.POSE_CAPE, Item.METRONOME, Item.TEMPERED_GLASS, Item.SHIELD_GENERATOR]
# Weapon ID -> [bound accessory, evolved name, combat description].
const RECIPES := {
	0: [6, "黄金铁山球", "首击后 1.5 秒不限弹射次数，每跳增伤 15%，最高 90%"],
	2: [5, "雷霆律师函", "每次穿透触发连锁闪电，最多传导至 3 名邻敌"],
	3: [27, "中分风火轮", "双环旋转，额外留下一条火焰轨迹"],
	1: [4, "全网控评盾", "反弹近身黑弹，挥拍时释放环形冲击波"],
	12: [24, "全网洗脑神曲", "每次声波覆盖整个练习场"],
	16: [36, "地狱肯德只因", "爆炸后分裂成 4 枚小只因"],
	20: [30, "I坤应援编队", "3 架应援机协同打榜射击"],
	10: [37, "满级铁山核靠", "虚影撞击小黑子时引发震荡伤害"],
	11: [29, "鬼畜倒放盘", "每次触壁产生一枚额外的倒放黑胶"],
	13: [160, "两年半Solo", "音浪从 3 道增加到 5 道并穿透敌人"],
	17: [28, "全网冷处理", "冰水泡沫可冻结命中区域的小黑子"],
	21: [34, "黑红变现王", "流量盘穿透，每 6 次命中额外结算玉米收益"],
	49: [45, "时光中分斩", "去回双倍威力，折返点引爆环形风刃"],
	50: [48, "星光矩阵炮", "三叉穿透星光束，命中显著提升黑转粉概率"],
	51: [47, "两年半电音轰炸", "三连鼓圈附带强击退与火焰灼烧"],
	52: [46, "无限黑金风暴", "齐射 3 张穿透金卡，暴击必掉玉米并回 3 热度"],
	53: [56, "绝对零度花滑", "大范围极寒冻结，对冰控敌增伤再 +60%"],
	54: [62, "顶流激光信号塔", "打榜塔齐射穿透光束并周期释放聚光灯冲击波"],
	63: [58, "雷霆背带鞭", "双倍鞭宽，每次命中触发 3 目标连锁闪电"],
	64: [61, "黄金爆米花加农", "落点爆裂 6 颗黄金玉米弹并概率直接掉玉米"],
	65: [59, "全息声场四麦阵", "4 支声场麦高速环绕拦弹并连发应援音符"],
	66: [57, "灭世火焰灌篮", "一次连砸 2 颗烈焰陨石球并铺出大片火海"],
	77: [74, "超新星光盘", "弹跳增至 7 次且每跳折射一枚追光弹"],
	78: [69, "全网电音风暴", "双倍范围高频爆波，结束震晕并回 6 热度"],
	79: [71, "破音战斧Solo", "360 度旋风重劈，每次命中叠 2 层狂怒攻速"],
	80: [75, "资本加特林", "5 连发穿透金弹，击杀高概率爆出额外玉米"],
	81: [70, "极寒审判光柱", "大范围极寒冻结并每跳附带当前血量真伤"],
	82: [73, "黄金I坤蜂群", "5 架自爆应援机齐发，爆炸高概率黑转粉"],
	83: [76, "炽炎铁山舞步", "八向烈焰爆发，命中缩短冲刺冷却 0.25 秒"],
	84: [72, "全网终极封杀令", "超巨封印爆破清空红弹，强晕精英并 +6 热度"],
	19: [156, "九节铁山神棍", "近身高速三连旋棍抽击，第三击触发 125px 强击退震波并眩晕小怪 0.6s"],
	43: [87, "全网封禁判决书", "齐射 2 封锁定精英/高血目标的高速判决书，眩晕 1.2s 并附加 3 秒 +25% 易伤"],
	67: [157, "万花破黑棱镜", "齐射 3 枚穿透棱镜碎片，命中后分裂 2 枚追踪碎镜"],
	111: [134, "超远绝杀炮", "全图穿透三分炮，必暴增伤并在命中点引爆冲击波"],
	112: [132, "全网回旋麦霸", "双圈超大音浪连砸四周并强力震晕黑子"],
	113: [136, "I坤航空编队", "5 架追踪纸机齐飞，每次命中回 2 热度"],
	114: [138, "中华爆炒铁锅", "360° 烈焰爆炒并必掉额外玉米"],
	115: [139, "终极海牙法槌", "超大法槌连震 2 次并强力破甲眩晕"],
	116: [133, "霓虹全屏舞厅", "8 道高能霓虹激光扫射并点燃目标"],
	117: [144, "黄金核爆迫击炮", "3 连发黄金炮弹轰炸并震落大量玉米"],
	118: [142, "零度回旋冰轮", "弹跳增至 6 次并在每跳落点扩散深度冻结"],
	119: [146, "天降顶流光柱", "超粗必暴追光柱，释放瞬涨 8 热度"],
	120: [148, "全网真香号角", "超大扇形音波横扫，极高概率触发黑转粉"],
	121: [135, "机械反黑暴雨", "8 连发穿透键帽暴雨，击杀缩短冷却"],
	122: [149, "炼狱三分大灌篮", "双倍烈焰篮筐轰炸并留下超大火海"],
	123: [145, "资本无情收割机", "3 发穿透金算珠齐射，每 4 次命中必掉玉米"],
	127: [137, "顶流巡演大舞台", "超大舞台高频音浪清场，每次脉动回 2 血"],
	128: [140, "不动如山铁壁靠", "保留防爆甲的 9 点防御，防御转伤翻倍，命中有概率叠盾"],
	130: [152, "全网终极真相卷", "超宽全屏清弹长卷轴，强晕沿途精英"],
	Item.BATON: [Item.PALM, "全垒接力棒", "变为全周挥击，追加完整一击"],
	Item.CUE: [Item.ZOOM, "全景导播台", "扩宽射线，易伤时间翻倍"],
	Item.SNOWGLOBE: [Item.SODA, "零下应援城", "扩大冻区并追加一轮冰震"],
	Item.FIRECRACKER: [Item.WICK, "烟花不散场", "向两翼追加两次小爆炸"],
	Item.CONDUCTOR: [Item.SHEET, "千人交响团", "接力七敌，每跳递增伤害"],
	Item.VACUUM: [Item.BROOM, "龙卷清场机", "牵引翻倍并追加近身震荡"],
	Item.STAMP: [Item.STUB, "黄金剪票口", "斩杀线升至七成，击杀掉玉米"],
	Item.KITE: [Item.SPOOL, "星河风筝阵", "四鸢俯冲，单目标可重复命中"],
	Item.RAIL: [Item.SKI, "冰封十字路", "追加纵线，交点受到两次打击"],
	Item.CYMBAL: [Item.MUFF, "破音大合钹", "清弹半径扩大，清弹后必暴"],
	Item.LANTERN: [Item.OIL, "不夜花灯阵", "灯火由两盏增至四盏并点燃"],
	Item.POLE: [Item.SPRINT, "金牌撑杆", "强推沿线敌人，末端必暴"],
	Item.PRISM_LIGHT: [Item.FILTER, "万花筒舞灯", "五束彩光，外侧两束冻结"],
	Item.TICKER: [Item.BELL, "涨停大荧幕", "每档增伤两成，同时攻击两敌"],
	Item.ANCHOR: [Item.CHAIN_LOCK, "闭幕重锤", "震区扩大并对精英和首领加倍"],
	Item.FAN_MAIL: [Item.SEAL, "满场情书", "四封信，转粉概率翻倍"],
	Item.RIBBON: [Item.SILK, "彩虹体操带", "追加两侧抽击，扩大扇面"],
	Item.LIGHTNING: [Item.ROD, "九霄雷暴", "雷击溅射，主目标必暴"],
	Item.ROSE_SHEARS: [Item.LACE_CUFF, "绯红花葬", "十字剪击变为八向，内圈必定暴击"],
	Item.HOTPOT_LADLE: [Item.TALLOW_BRICK, "九宫沸腾锅", "全周爆沸红油并扩大双倍火区"],
	Item.DJ_TURNTABLE: [Item.GOLD_STYLUS, "百大鬼畜台", "双碟交叉回旋并引爆全频易伤音浪"],
	Item.PATROL_BEACON: [Item.HOLO_BADGE, "天网反黑阵", "三目标激光封锁网并附带短暂眩晕"],
	Item.BAMBOO_CLAPPER: [Item.RED_TASSEL, "曲艺满堂彩", "四连发穿透快板声波，末击必暴"],
	Item.DUMBBELL_TOSS: [Item.CHALK_BAG, "千斤破地锤", "震区扩大并在落点追加余震眩晕"],
	Item.STAMP_ROLLER: [Item.INK_PAD, "万钧封号碾", "前后双向宽幅盖章，易伤时间翻倍"],
	Item.COIN_FOUNTAIN: [Item.GOLDEN_TOKEN, "百亿补贴雨", "齐射五束金豆，击杀有概率掉玉米"],
	Item.CHEER_POM: [Item.GLITTER_TAPE, "星海啦啦阵", "全周清弹花球风暴，转粉率翻倍"],
	Item.FROST_FAN: [Item.JADE_PENDANT, "千里冰封扇", "宽幅全扇面冻结并追加冰晶碎裂一击"],
	Item.FLAME_YO_YO: [Item.BEARING_OIL, "火轮天外天", "双火轮交叉往返并在折返点爆燃"],
	Item.BASS_CANNON: [Item.SUBWOOFER_COIL, "震天动地炮", "主爆后向外扩散二段重低音环"],
	Item.DRONE_CAMERA: [Item.GIMBAL_GYRO, "全域航拍群", "四机位集火齐射，对高血目标暴击率提升"],
	Item.LASER_HARP: [Item.CRYSTAL_PICK, "天籁极光琴", "七弦宽幅极光切割，暴击附加减速"],
	Item.SPICY_SKEWER: [Item.CUMIN_JAR, "十串连环火", "三签扇形穿透，延长灼烧"],
	Item.SHIELD_BOOMERANG: [Item.TITAN_RIVET, "不破神盾轮", "双飞盾大范围清弹并追加二段震击"],
	Item.BUBBLE_TEA_GUN: [Item.TAPIOCA_SCOOP, "满杯暴风雪", "爆开冰镇珍珠雨冻结中心普通敌人"],
	Item.GONG_HAMMER: [Item.BRASS_RESONATOR, "惊雷震山锣", "全周双段巨震，对精英与首领增伤"],
	Item.NEON_SIGN: [Item.TRANSFORMER_BOX, "不夜城天幕", "连环双招牌轰落，高热度下附加暴击"],
	Item.PAPER_CRANE: [Item.ORIGAMI_FOIL, "万鹤朝宗阵", "五鹤齐飞穿透并提高回血概率"],
	Item.GAVEL_DRONE: [Item.CASE_FOLDER, "最高裁决庭", "双法槌连环轰击并附加易伤"],
	Item.SPARKLER_WAND: [Item.MAGNESIUM_WIRE, "银河星火杖", "六道星火连射并在命中处爆出火花"],
	Item.TRAFFIC_CONE_LAUNCHER: [Item.REFLECTIVE_TAPE, "钢铁封锁线", "多点连线爆破封锁带并短暂眩晕小怪"],
}
const PROJECTILE_SPEED := {Item.BASKETBALL: 735.0, Item.SHUTTLECOCK: 920.0, 10:330.0, 11:590.0, 13:550.0, 20:810.0, 21:720.0, Item.REPORT: 880.0, Item.BOOMERANG: 640.0, Item.VIP_CARD: 820.0, Item.FAN_TURRET: 790.0, Item.MIRROR_SHARD: 860.0, Item.STAR_DISC: 840.0, Item.CORN_SMG: 890.0, Item.DRONE_SWARM: 760.0, Item.LAW_CANNON: 680.0, Item.BASKET_SNIPER: 1080.0, Item.FAN_GLIDER: 720.0, Item.CORN_MORTAR: 620.0, Item.FROST_DISC: 810.0, Item.BARRAGE_KEYBOARD: 940.0, Item.GOLD_ABACUS: 800.0, Item.VIRAL_ROCKET: 740.0, Item.TRUTH_SCROLL: 660.0}
const PROJECTILE_RADIUS := {Item.BASKETBALL: 16.0, Item.SHUTTLECOCK: 11.0, 10:25.0, 11:18.0, 13:17.0, 20:8.0, 21:10.0, Item.REPORT: 12.0, Item.BOOMERANG: 18.0, Item.VIP_CARD: 13.0, Item.FAN_TURRET: 9.0, Item.MIRROR_SHARD: 13.0, Item.STAR_DISC: 14.0, Item.CORN_SMG: 10.0, Item.DRONE_SWARM: 11.0, Item.LAW_CANNON: 19.0, Item.BASKET_SNIPER: 14.0, Item.FAN_GLIDER: 13.0, Item.CORN_MORTAR: 20.0, Item.FROST_DISC: 15.0, Item.BARRAGE_KEYBOARD: 10.0, Item.GOLD_ABACUS: 13.0, Item.VIRAL_ROCKET: 15.0, Item.TRUTH_SCROLL: 24.0}
const BOUNCE_REACH := 145.0
const EVOLUTION := {
	"weapon": Item.BASKETBALL, "accessory": Item.NECKLACE,
	"duration": 1.5, "bonus_per_jump": 0.15, "bonus_cap": 0.9, "reach_per_rank": 25.0,
}
const NAMES := [
	"中分铁篮球", # 0
	"控评大巴掌", # 1
	"反黑律师函", # 2
	"背带裤旋风", # 3
	"防黑墨镜", # 4
	"两年半练舞鞋", # 5
	"背带裤大金链", # 6
	"补给鸡蛋", # 7
	"", # 8
	"", # 9
	"铁山靠虚影", # 10
	"鬼畜黑胶盘", # 11
	"鸡嗓大麦", # 12
	"鬼畜电音琴", # 13
	"中分定型梳", # 14
	"狗仔反闪灯", # 15
	"只因外卖桶", # 16
	"澄清冰矿泉", # 17
	"热搜红毯区", # 18
	"胯下双节棍", # 19
	"打榜应援机", # 20
	"热搜流量盘", # 21
	"真香牙套", # 22
	"练习发带", # 23
	"澄清大喇叭", # 24
	"锦鲤转发符", # 25
	"只因复活蛋", # 26
	"热搜打火机", # 27
	"冷处理汽水", # 28
	"铁山弹簧鞋", # 29
	"熬夜充电宝", # 30
	"发际线隐身帽", # 31
	"阴阳练习合同", # 32
	"破防玻璃心", # 33
	"黑红营销号", # 34
	"定时大瓜包", # 35
	"魔鬼辣评粉", # 36
	"铁山靠护肩", # 37
	"自带热搜体质", # 38
	"狗仔长焦镜", # 39
	"舞台伸缩杆", # 40
	"两年半跳绳", # 41
	"灌篮框", # 42
	"举报回执", # 43
	"澄清声明", # 44
	"练习时长沙漏", # 45
	"黑红体质", # 46
	"两年半徽章", # 47
	"应援灯牌", # 48
	"回旋中分镖", # 49
	"激光应援笔", # 50
	"鬼畜架子鼓", # 51
	"黑金黑卡镖", # 52
	"冰场滑冰鞋", # 53
	"应援打榜塔", # 54
	"爆红应援戒", # 55
	"冷处理冰核", # 56
	"热搜浇油桶", # 57
	"滑步电火花", # 58
	"打榜超频芯片", # 59
	"破防嗜血麦", # 60
	"流量聚宝盆", # 61
	"中分反光镜", # 62
	"背带甩鞭", # 63
	"爆米花大炮", # 64
	"双麦环绕阵", # 65
	"天降陨石球", # 66
	"辟谣棱镜", # 67
	"吸血贝斯", # 68
	"鬼畜复读石", # 69
	"裁判金哨", # 70
	"红温拳套", # 71
	"流量蓄电池", # 72
	"应援大旗", # 73
	"折射三棱镜", # 74
	"金穗招财鸡", # 75
	"顶流披风", # 76
	"星光飞盘", # 77
	"电音混音台", # 78
	"重金属吉他斧", # 79
	"黑金印钞枪", # 80
	"冰晶追光灯", # 81
	"应援无人机群", # 82
	"火焰街舞鞋", # 83
	"律师函大炮", # 84
	"黄金护膝", # 85
	"顶流应援棒", # 86
	"律师函印章", # 87
	"流量对冲基金", # 88
	"练习室节拍器", # 89
	"防黑防弹衣", # 90
	"爆米花桶", # 91
	"极速滑轮", # 92
	"冰火双拼杯", # 93
	"真香磁铁", # 94
	"舞台烟花筒", # 95
	"破防放大镜", # 96
	"球场护腿板", # 97
	"律师函公文包", # 98
	"厚脸皮面具", # 99
	"加厚背带裤", # 100
	"铁粉人墙徽章", # 101
	"防黑钢化膜", # 102
	"铁山金钟罩", # 103
	"公关避雷针", # 104
	"应援会黑卡", # 105
	"团购刷新券", # 106
	"砍价大喇叭", # 107
	"返现应援袋", # 108
	"星探望远镜", # 109
	"专属留货柜", # 110
	"远投三分炮", # 111
	"旋转话筒链球", # 112
	"纸飞机应援队", # 113
	"爆炒铁锅铲", # 114
	"终审法槌", # 115
	"迪斯科镜球", # 116
	"玉米迫击炮", # 117
	"极寒应援飞盘", # 118
	"追光狙击炮", # 119
	"应援气喇叭", # 120
	"机械反黑键盘", # 121
	"烈焰灌篮圈", # 122
	"黄金算盘炮", # 123
	"双面应援扇", # 124
	"鬼畜磁带鞭", # 125
	"防黑辣椒喷雾", # 126
	"便携练舞塔", # 127
	"铁山冲锋盾", # 128
	"热搜窜天猴", # 129
	"澄清长卷轴", # 130
	"实心铁篮球", # 131
	"重低音耳返", # 132
	"高敏电容麦", # 133
	"单筒狙击镜", # 134
	"爆裂手速套", # 135
	"全托应援协议", # 136
	"云端巡演执照", # 137
	"九宫格牛油锅", # 138
	"钢筋护心镜", # 139
	"重装防爆甲", # 140
	"反黑大龟壳", # 141
	"液氮冷敷贴", # 142
	"存钱金猪罐", # 143
	"黑红对赌账本", # 144
	"金牌查账镜", # 145
	"C位偶像包袱", # 146
	"后台通行证", # 147
	"超载大功放", # 148
	"风火轮战靴", # 149
	"通宵特浓美式", # 150
	"红毯隔离带", # 151
	"精装民法典", # 152
	"二手编织袋", # 153
	"透支排班表", # 154
	"负重练习护腕", # 155
	"铁拳缠手绷带", # 156
	"红点瞄准器", # 157
	"场控对讲机", # 158
	"爆破工具腰带", # 159
	"黄金节拍鼓槌", # 160
	"顶流悬赏勋章", # 161
	"应援力场发生器", # 162
	"暴击回血耳机", # 163
	"反伤刺猬徽章", # 164,
	"接力短棒", # 165
	"导播指针", # 166
	"雪景水晶球", # 167
	"开场礼炮", # 168
	"指挥棒", # 169
	"舞台吸尘器", # 170
	"查票钳", # 171
	"纸鸢小队", # 172
	"冰场界线", # 173
	"铜钹对拍", # 174
	"走马灯", # 175
	"撑杆跳杆", # 176
	"三棱舞灯", # 177
	"行情滚屏", # 178
	"落幕铁锚", # 179
	"应援信封", # 180
	"彩带长绸", # 181
	"引雷天线", # 182
	"防滑掌粉", # 183
	"取景框", # 184
	"冰镇汽水", # 185
	"焰火引线", # 186
	"手写总谱", # 187
	"清场刷", # 188
	"连号票根", # 189
	"风筝线轴", # 190
	"雪地钉鞋", # 191
	"消音耳罩", # 192
	"灯芯油", # 193
	"助跑鞋", # 194
	"镜头滤片", # 195
	"开市铃", # 196
	"舞台锚链", # 197
	"蜡封爱心", # 198
	"流苏发带", # 199
	"避雷夹", # 200
	"落地软垫", # 201
	"候场秒表", # 202
	"巡演罗盘", # 203
	"速通腕带", # 204
	"轻羽披肩", # 205
	"铆钉护肘", # 206
	"灯箱广告", # 207
	"备用弹匣", # 208
	"节拍口哨", # 209
	"备用金袋", # 210
	"私教臂章", # 211
	"签售手册", # 212
	"返场花冠", # 213
	"蔷薇银剪", # 214
	"蕾丝腕带", # 215
	"老灶红油勺", # 216
	"霓虹搓碟盘", # 217
	"巡场警戒哨", # 218
	"快板连珠", # 219
	"铁山飞哑铃", # 220
	"控评滚轮章", # 221
	"撒币喷泉机", # 222
	"闪耀花球", # 223
	"折扇寒风", # 224
	"烈焰溜溜球", # 225
	"低音重炮", # 226
	"跟拍云台机", # 227
	"秘制牛油块", # 228
	"金镀唱针", # 229
	"防伪全息章", # 230
	"红绸快板穗", # 231
	"举重镁粉袋", # 232
	"朱砂印泥盒", # 233
	"涨停纪念币", # 234
	"镭射彩带卷", # 235
	"寒玉扇坠", # 236
	"高速轴承油", # 237
	"超重低音圈", # 238
	"三轴稳定器", # 239
	"激光竖琴", # 240
	"爆辣烤串签", # 241
	"反黑圆盾镖", # 242
	"波霸奶茶炮", # 243
	"开道铜锣槌", # 244
	"悬灯招牌砸", # 245
	"祈愿千纸鹤", # 246
	"巡回法槌机", # 247
	"仙女烟花棒", # 248
	"路锥封锁炮", # 249
	"鸡毛掸子", # 250
	"热搜扩音筒", # 251
	"水晶拨片", # 252
	"孜然撒料罐", # 253
	"钛金铆钉", # 254
	"黑糖珍珠勺", # 255
	"黄铜共鸣腔", # 256
	"高压镇流器", # 257
	"流金折纸", # 258
	"铁证卷宗夹", # 259
	"高纯镁光丝", # 260
	"荧光反光条", # 261
	"浓缩辣椒精", # 262
	"极寒折光棱", # 263
	"金腰带护腹", # 264
	"鹰眼导播镜", # 265
	"便携机库箱", # 266
	"幻影羽披风", # 267
	"反黑刺甲肩", # 268
	"热搜对赌书", # 269
	"返场纪念票", # 270
	"强磁应援章", # 271
	"金算盘指环", # 272
	"拼团省钱夹", # 273
	"追光聚能镜", # 274
	"八拍白手套", # 275
	"裁决胸针", # 276
	"场务防撞扣", # 277
	"冰火摇摇杯", # 278
	"应援扩音器", # 279
	"冲刺脚环", # 280
]
const ITEM_INFO := [
	"铁篮球弹向附近小黑子，每名只命中一次", # 0
	"扇形大巴掌击退，满级拍飞黑弹", # 1
	"锁定高血黑头子，直线发函穿透", # 2
	"背带裤旋风环绕，击退贴脸黑子", # 3
	"暴击率 +15%　暴击倍率 +50%", # 4
	"移速和冲距 +15%　冲刺冷却 −20%　闪避 +3%", # 5
	"掉落 +30%　每 10 玉米伤害 +4%（最高 +24%）", # 6
	"恢复 35 生命，每间小卖部限购两次", # 7
	"", # 8
	"", # 9
	"慢速铁山碾压，沿途击飞", # 10
	"鬼畜触壁反弹，穿过黑群", # 11
	"鸡嗓向四周释放洗脑声波", # 12
	"向黑群飙出三道鬼畜音浪", # 13
	"中分旋转扫击，30% 眩晕", # 14
	"反闪灯致盲范围小黑子", # 15
	"投出只因桶，落地爆汁", # 16
	"冰矿泉喷射，减速 50%", # 17
	"红毯脚下留火，持续灼烧", # 18
	"胯下近身连击两次", # 19
	"自动锁定黑子打榜追射", # 20
	"每 10 玉米增伤 6%，上限 60%", # 21
	"击退有 3% 恢复 8 生命，冷却 3 秒", # 22
	"近战武器伤害 +30%", # 23
	"范围攻击半径 +25%", # 24
	"稀有天赋权重 28 → 48", # 25
	"致命伤时复活一次，恢复半血", # 26
	"20% 命中附加灼烧", # 27
	"12% 命中冻结 0.55 秒", # 28
	"冲刺结束震退周围黑子", # 29
	"应援机与远程武器冷却 −20%", # 30
	"体型与受击半径 −20%　闪避 +6%", # 31
	"伤害 +60%｜生命上限 −35", # 32
	"暴击倍率 +150%｜防御 −6　受伤 +50%", # 33
	"掉落 +80%｜后续购物贵 30%", # 34
	"每 8 秒爆大瓜，需离开红圈", # 35
	"爆炸与火焰伤害 +35%", # 36
	"击退力 +50%", # 37
	"玉米拾取半径 +100", # 38
	"远程与应援射程 +40%", # 39
	"全武器射程 +25%　攻速 +8%", # 40
	"贴身高速甩绳环扫，移动时增伤 25%", # 41
	"空投篮筐拉拽禁锢小黑子并重扣爆伤", # 42
	"锁精英与蓄力黑子，命中打断并眩晕", # 43
	"展开澄清环清除近身黑弹并震退敌群", # 44
	"摆 Pose 冷却 −18%　全武器攻速 +6%", # 45
	"热度获取 +25%　受伤少扣 5 热度", # 46
	"伤害 +10%　攻速 +8%　移速 +5%", # 47
	"黑转粉 +8%　聚光灯与应援持续 +10%", # 48
	"飞出折返双程穿透小黑子", # 49
	"发射瞬间穿透直线应援光束", # 50
	"连续敲出 3 连扩散重低音鼓圈", # 51
	"每 25 玉米穿透 +1，暴击额外爆玉米", # 52
	"旋转冰刃减速，对冰控敌增伤 45%", # 53
	"部署自动连射应援打榜塔，持续 9 秒", # 54
	"暴击率 +10%　每次暴击额外回 2 热度", # 55
	"对减速或冻结小黑子伤害 +35%", # 56
	"灼烧与跳伤 +50%　灼烧敌死亡引爆火星", # 57
	"冲刺放 3 道连锁电弧　冲刺冷却 −10%", # 58
	"召唤攻速 +25%　应援机与打榜塔上限 +1", # 59
	"每损 20 生命伤害 +18%　攻速 +12%", # 60
	"掉落 +20%　每拾 10 玉米下次攻击 +60%", # 61
	"摆 Pose 清 320 像素弹幕并 +15 热度，必暴 +1 秒", # 62
	"长条背带鞭击穿透，尾端高暴抽晕", # 63
	"重炮轰击并溅射 3 颗爆米花二次爆伤", # 64
	"双麦高速贴身环绕绞杀并拦截近身敌弹", # 65
	"空降烈焰巨篮球砸爆并留持续火海", # 66
	"高速棱镜弹命中后折射分裂 2 道追光", # 67
	"低频贝斯冲击波，每命中 15 次恢复 6 生命", # 68
	"范围与声波攻击 22% 触发二次回声（上限 75%）", # 69
	"眩晕敌时附加其 8% 当前血量真实伤害", # 70
	"近战命中叠 2% 攻速，最高 +30%", # 71
	"顶流觉醒 +3 秒　结束后保留 75 热度", # 72
	"黑转粉爆径 +30%　自爆刷新召唤物冷却", # 73
	"远程弹体穿透 +1　弹射折射伤害 +15%", # 74
	"过关玉米奖 +35%　商店首刷半价", # 75
	"摆 Pose 后移速 +30% 并获 1 层免伤盾", # 76
	"超远高速飞盘，在敌群间自动弹跳 3 次", # 77
	"放置电音震荡区，持续 3 秒高频爆波", # 78
	"大扇形重劈，对高血目标增伤 50%", # 79
	"高速连射 3 枚玉米金弹，持币越多射越快", # 80
	"在目标处降下寒冰光柱，持续冰冻减速", # 81
	"齐发 3 架自爆小应援机追踪撞爆敌群", # 82
	"十字烈焰街舞踢击，附带灼烧火线", # 83
	"发射巨型封印函，大爆破并清空红弹", # 84
	"每移动 160 像素充能，下次近战伤害 +45%", # 85
	"召唤物暴击率 +20%　召唤暴伤 +40%", # 86
	"命中精英或 Boss 使其脆弱 3 秒，承伤 +20%", # 87
	"每持 30 玉米攻速 +6%（最高 +36%）", # 88
	"每第 4 次武器攻击伤害翻倍", # 89
	"生命上限 +30　防御 +4　每关首面护盾上限 +1", # 90
	"爆炸范围 +25%　爆炸命中 15% 掉 1 玉米", # 91
	"移速 +12%　超 260 移速转暴击　闪避 +4%", # 92
	"同时灼烧与冰控的目标承伤 +55%", # 93
	"拾取半径 +80　每次拾取玉米回 0.5 热度", # 94
	"每击杀 10 名黑子向四周发射 6 枚礼花弹", # 95
	"对半血以下小黑子与 Boss 伤害 +28%", # 96
	"防御 +3　最大生命 +15", # 97
	"防御 +4　对精英与 Boss 伤害 +12%", # 98
	"防御 +5　受伤时热度损失减少 40%", # 99
	"防御 +4　最大生命 +25｜移速 −4%", # 100
	"防御 +3　每件 I 坤装备额外防御 +1（上限 +6）", # 101
	"防御 +6　护盾上限 +1", # 102
	"防御 +8　最大生命 +35｜冲刺冷却 +8%", # 103
	"防御 +5　暴击率 +6%　受击掉落 2 玉米", # 104
	"每次进商店免费刷新 +1 次", # 105
	"商店刷新费用 −25%（上限 −75%）", # 106
	"商店购买物品折扣 −12%（上限 −45%）", # 107
	"商店消费返现 15% 玉米（上限 50%）", # 108
	"商店刷出 Ⅱ 级武器概率 +15%（上限 55%）", # 109
	"带入下关的锁定商品额外 −20% 折扣", # 110
	"超远高速三分炮，距离越远伤害越高", # 111
	"360° 甩出重型话筒链球，大范围震退黑子", # 112
	"放飞 2 架自动追踪纸飞机，命中回复热度", # 113
	"扇形爆炒拍飞黑子并强力灼烧，击杀概率爆玉米", # 114
	"重砸目标落点震晕黑子，对精英伤害额外 +35%", # 115
	"在敌群处射出 4 道交叉霓虹光束高频打击", # 116
	"发射重型黄金玉米弹，大范围轰炸并震落玉米", # 117
	"自动弹射 3 次的冰冻飞盘，冻结并扩散寒波", # 118
	"瞬发穿透追光束，站聚光灯内伤害 +40%", # 119
	"扇形高频应援声浪，强推并高概率黑转粉", # 120
	"高速连发 4 枚反黑键帽扫射前方敌群", # 121
	"空投烈焰灌篮圈轰炸并留下持续火海", # 122
	"发射穿透金算珠，每 15 玉米伤害 +8%（上限 +80%）", # 123
	"左右扇出双道应援风刃并顺带吹散贴脸敌弹", # 124
	"长距离抽打鬼畜磁带波，减速并高概率回响", # 125
	"喷射扇形辣雾叠灼烧并附带 3 秒脆弱易伤", # 126
	"部署发光小舞台，周期释放环形应援冲击波", # 127
	"向前猛顶铁山重击，伤害额外附加防御 ×3", # 128
	"追踪火药窜天猴，热度越高伤害与范围越大", # 129
	"铺开巨型穿透澄清长卷，碾压并清除沿途敌弹", # 130
	"近战伤害 +45%　击退 +35%｜远程射程 −25%", # 131
	"范围半径 +35%　回声率 +15%｜暴击率 −10%", # 132
	"暴击率 +20%　暴伤 +65%｜防御 −5", # 133
	"远程伤害 +42%　远程射程 +35%｜近战伤害 −30%", # 134
	"全武器攻速 +32%｜最大生命 −20　防御 −2", # 135
	"召唤伤害 +55%　召唤攻速 +25%｜暴击率 −15%", # 136
	"召唤上限 +1　召唤续航 +40%｜移速 −10%", # 137
	"爆炸与火焰伤 +50%　灼烧 +45%｜移速 −8%", # 138
	"防御 +7　对精英与 Boss 伤 +20%｜移速 −10%", # 139
	"防御 +9　最大生命 +45｜移速 −12%　暴击率 −10%", # 140
	"防御 +6　受伤无敌 +0.4 秒｜全武器攻速 −12%", # 141
	"对冰控敌增伤 +45%　防御 +3｜全武器攻速 −10%", # 142
	"过关玉米奖 +45%　掉落 +25%｜最大生命 −20", # 143
	"玉米掉落 +65%　暴伤 +50%｜防御 −5", # 144
	"商店买价 −18%　消费返现 +12%｜全局伤害 −10%", # 145
	"热度获取 +45%　Pose 必暴 +2 秒｜防御 −3　受伤多扣 8 热度", # 146
	"免费刷新 +1　刷新费 −20%｜玉米掉落 −15%", # 147
	"范围半径 +38%　黑转粉爆径 +35%｜商店物价 +15%", # 148
	"移速 +22%　冲刺冷却 −20%　火焰伤 +25%　闪避 +5%｜防御 −4", # 149
	"移速 +18%　攻速 +22%　冲距 +20%｜最大生命 −25", # 150
	"击退 +55%　拾取半径 +90｜移速 −6%", # 151
	"防御 +5　护盾上限 +1｜冲刺冷却 +12%", # 152
	"商店买价 −15%　留货额外 −15%｜攻速 −8%", # 153
	"全局伤害 +38%　经验 +30%｜最大生命 −30", # 154
	"近战伤害 +35%　防御 +3｜移速 −8%", # 155
	"攻速 +18%　近战伤害 +25%｜远程伤害 −25%", # 156
	"暴击率 +18%　远程穿透 +1｜范围半径 −18%", # 157
	"黑转粉率 +18%　召唤伤害 +35%｜近战伤害 −25%", # 158
	"爆炸范围 +35%　爆炸伤害 +40%｜拾取半径 −30", # 159
	"每第 4 击额外增伤 +35%　攻速 +10%", # 160
	"悬赏奖励 +60%　玉米掉落 +20%", # 161
	"防御 +4　每关开场 +1 层免伤护盾", # 162
	"暴击率 +10%　暴击 12% 概率回 3 生命", # 163
	"防御 +5　受击向周围反弹 40 + 4×防御 伤害", # 164,
	"扇形挥击，贴身追加半伤", # 165
	"直线穿透并使目标易伤", # 166
	"冻结目标周围一小片敌人", # 167
	"引爆目标，点燃周围敌人", # 168
	"音符接力传递，最多击中四敌", # 169
	"吸拢周围敌人，近身重创", # 170
	"夹击单体，半血以下伤害翻倍", # 171
	"纸鸢从两翼俯冲不同敌人", # 172
	"横向冰线扫过目标并减速", # 173
	"对拍清弹，每颗敌弹增伤两成", # 174
	"灯火优先飞向高血量目标", # 175
	"长杆贯穿，末端伤害更高", # 176
	"三束彩光分射，交叠处可多次命中", # 177
	"每持有二十玉米增伤一成，上限五成", # 178
	"砸向血量最高者，震晕一片", # 179
	"两封信分别命中，残血敌人有机会转粉", # 180
	"前后双扇面抽击，命中附易伤", # 181
	"优先雷击精英和首领，额外增伤六成", # 182
	"近战伤害 +18%　暴击率 +5%", # 183
	"射程 +14%　远程伤害 +12%", # 184
	"对冰冻或减速敌人增伤 +25%　移速 +6%", # 185
	"爆炸半径 +18%　灼烧伤害 +28%", # 186
	"第四击增伤 +28%　攻速 +7%", # 187
	"拾取半径 +55　范围 +12%", # 188
	"过关奖励 +22%　经验 +12%", # 189
	"召唤伤害 +25%　射程 +10%", # 190
	"对冰冻或减速敌人增伤 +22%　防御 +3", # 191
	"防御 +3　范围 +13%", # 192
	"灼烧伤害 +32%　召唤伤害 +18%", # 193
	"冲刺冷却 −12%　移速 +8%", # 194
	"暴击率 +8%　暴伤 +32%", # 195
	"玉米收入 +18%　攻速 +8%", # 196
	"精英及首领增伤 +14%　击退 +28%", # 197
	"转粉率 +9%　热度获取 +18%", # 198
	"摆拍冷却 −14%　移速 +9%", # 199
	"精英及首领增伤 +16%　暴击率 +6%", # 200
	"最大生命 +22　冲刺冷却 −9%", # 201
	"冲刺冷却 −10%　攻速 +10%", # 202
	"拾取半径 +70　经验 +10%", # 203
	"移速 +7%　闪避率 +3%", # 204
	"最大生命 +16　闪避率 +4%", # 205
	"反伤 +32　防御 +3", # 206
	"热度获取 +30%　过关奖励 +18%", # 207
	"远程伤害 +22%　攻速 +6%", # 208
	"范围回声率 +13%　第四击增伤 +22%", # 209
	"玉米收入 +16%　悬赏奖励 +35%", # 210
	"近战伤害 +22%　击退 +30%", # 211
	"转粉率 +8%　召唤伤害 +24%", # 212
	"伤害 +12%　热度获取 +16%", # 213
	"瞄准最近敌人十字剪击，内圈伤害 +50%", # 214
	"近战伤害 +15%　暴击率 +6%", # 215
	"泼洒红油扇面点燃敌人并留下火区", # 216
	"发射回旋电音碟波切穿目标并减速", # 217
	"发射全息警戒射线并连锁折跃", # 218
	"快速连敲两记声波并小幅击退", # 219
	"重砸目标引发震地冲击波击飞小怪", # 220
	"向前方宽幅碾压盖章并易伤 2 秒", # 221
	"散射金豆，每 25 玉米额外增伤 10%", # 222
	"清扫敌弹并有概率让残血怪转粉", # 223
	"吹出扇形寒霜减速，近身冻结 0.6 秒", # 224
	"甩出火轮往返切割并施加灼烧", # 225
	"轰击目标炸开重低音环震退敌群", # 226
	"从两侧机位交替点射高血量敌人", # 227
	"火焰与爆炸伤害 +20%　灼烧伤害 +24%", # 228
	"第四击增伤 +26%　范围 +12%", # 229
	"召唤伤害 +22%　精英及首领增伤 +15%", # 230
	"远程伤害 +18%　攻速 +7%", # 231
	"近战伤害 +20%　击退 +28%", # 232
	"范围 +14%　精英及首领增伤 +14%", # 233
	"玉米收入 +18%　过关奖励 +20%", # 234
	"转粉率 +8%　移速 +7%", # 235
	"对冰冻或减速敌人增伤 +24%　防御 +3", # 236
	"近战伤害 +16%　攻速 +8%", # 237
	"爆炸半径 +18%　范围回声率 +12%", # 238
	"召唤伤害 +22%　射程 +12%", # 239
	"张开多道激光琴弦切割范围内敌群", # 240
	"高速贯穿沿线敌人并施加灼烧", # 241
	"折返飞盾撞击敌人并清扫近身敌弹", # 242
	"轰出黑糖珍珠团减速并小范围爆裂", # 243
	"重锤铜锣震晕普通怪并强力击退", # 244
	"砸落霓虹招牌爆闪并增加微幅热度", # 245
	"放飞纸鹤群穿梭敌阵并偶发回血", # 246
	"飞扑高血/精英目标重锤眩晕", # 247
	"散射追踪火星灼烧周围敌人", # 248
	"轰出爆裂警戒区并减速敌人", # 249
	"快速连抽近身敌人并清扫小范围敌弹", # 250
	"随热度档位增幅扇形音爆并获热度", # 251
	"暴击率 +7%　范围 +12%", # 252
	"灼烧伤害 +26%　远程伤害 +14%", # 253
	"防御 +3　近战伤害 +16%", # 254
	"爆炸半径 +16%　对冰冻或减速敌人增伤 +20%", # 255
	"击退 +30%　近战伤害 +18%", # 256
	"热度获取 +24%　爆炸半径 +16%", # 257
	"召唤伤害 +22%　最大生命 +18", # 258
	"精英及首领增伤 +16%　召唤伤害 +18%", # 259
	"灼烧伤害 +24%　攻速 +8%", # 260
	"射程 +14%　防御 +3", # 261
	"灼烧伤害 +48%　火焰与爆炸伤害 +25%｜防御 −3", # 262
	"对冰冻或减速敌人增伤 +42%　远程穿透 +1｜攻速 −8%", # 263
	"近战伤害 +40%　最大生命 +25｜远程射程 −20%", # 264
	"远程伤害 +36%　暴击伤害 +40%｜近战伤害 −25%", # 265
	"召唤物上限 +1　召唤攻速 +28%｜移速 −8%", # 266
	"闪避率 +5%　移速 +10%｜防御 −3", # 267
	"反伤 +38　防御 +4", # 268
	"热度获取 +40%　伤害 +26%｜最大生命 −20", # 269
	"范围回声率 +14%　摆拍冷却 −12%", # 270
	"拾取半径 +75　玉米收入 +15%", # 271
	"商店购买折扣 −10%　消费返现 +10%", # 272
	"商店刷新费用 −20%　过关奖励 +18%", # 273
	"聚光灯半径 +15%　摆拍必暴时长 +1.2 秒", # 274
	"第四击增伤 +32%　暴击率 +6%", # 275
	"对半血以下敌人增伤 +24%　精英及首领增伤 +14%", # 276
	"护盾上限 +1　开场护盾 +1　防御 +3", # 277
	"冰火同体目标增伤 +45%　灼烧伤害 +20%", # 278
	"转粉率 +9%　黑转粉爆破范围 +28%", # 279
	"冲刺距离 +16%　冲刺冷却 −11%　闪避率 +3%", # 280
]
const BUCKET_FLIGHT := 0.30
const PRICES := [
	2, # 0 (free starter, formerly 1 at the shop for other heroes)
	24, # 1
	27, # 2
	29, # 3
	22, # 4
	20, # 5
	24, # 6
	8, # 7
	0, # 8
	0, # 9
	26, # 10
	27, # 11
	28, # 12
	30, # 13
	23, # 14
	24, # 15
	29, # 16
	22, # 17
	26, # 18
	24, # 19
	32, # 20
	28, # 21
	24, # 22
	20, # 23
	20, # 24
	22, # 25
	32, # 26
	22, # 27
	22, # 28
	20, # 29
	24, # 30
	21, # 31
	22, # 32
	21, # 33
	20, # 34
	17, # 35
	18, # 36
	18, # 37
	15, # 38
	20, # 39
	22, # 40
	27, # 41
	29, # 42
	26, # 43
	28, # 44
	22, # 45
	21, # 46
	23, # 47
	22, # 48
	27, # 49
	30, # 50
	28, # 51
	29, # 52
	26, # 53
	32, # 54
	23, # 55
	22, # 56
	23, # 57
	22, # 58
	24, # 59
	23, # 60
	24, # 61
	23, # 62
	27, # 63
	30, # 64
	29, # 65
	32, # 66
	28, # 67
	28, # 68
	24, # 69
	23, # 70
	22, # 71
	23, # 72
	23, # 73
	24, # 74
	22, # 75
	24, # 76
	28, # 77
	29, # 78
	29, # 79
	28, # 80
	27, # 81
	30, # 82
	27, # 83
	32, # 84
	22, # 85
	24, # 86
	23, # 87
	23, # 88
	26, # 89
	27, # 90
	23, # 91
	23, # 92
	24, # 93
	21, # 94
	24, # 95
	23, # 96
	17, # 97
	20, # 98
	22, # 99
	21, # 100
	22, # 101
	27, # 102
	29, # 103
	24, # 104
	22, # 105
	20, # 106
	24, # 107
	27, # 108
	23, # 109
	20, # 110
	29, # 111
	27, # 112
	28, # 113
	26, # 114
	30, # 115
	29, # 116
	32, # 117
	27, # 118
	30, # 119
	24, # 120
	28, # 121
	30, # 122
	32, # 123
	26, # 124
	27, # 125
	24, # 126
	32, # 127
	29, # 128
	30, # 129
	29, # 130
	24, # 131
	23, # 132
	27, # 133
	24, # 134
	26, # 135
	27, # 136
	28, # 137
	26, # 138
	27, # 139
	29, # 140
	26, # 141
	24, # 142
	22, # 143
	28, # 144
	24, # 145
	27, # 146
	23, # 147
	27, # 148
	26, # 149
	24, # 150
	23, # 151
	24, # 152
	21, # 153
	26, # 154
	22, # 155
	26, # 156
	23, # 157
	24, # 158
	27, # 159
	26, # 160
	23, # 161
	28, # 162
	27, # 163
	24, # 164,
	26, # 165
	27, # 166
	28, # 167
	29, # 168
	30, # 169
	32, # 170
	26, # 171
	27, # 172
	28, # 173
	29, # 174
	30, # 175
	32, # 176
	26, # 177
	27, # 178
	28, # 179
	29, # 180
	30, # 181
	32, # 182
	24, # 183
	26, # 184
	27, # 185
	20, # 186
	21, # 187
	22, # 188
	23, # 189
	24, # 190
	26, # 191
	27, # 192
	20, # 193
	21, # 194
	22, # 195
	23, # 196
	24, # 197
	26, # 198
	27, # 199
	20, # 200
	21, # 201
	22, # 202
	23, # 203
	24, # 204
	26, # 205
	27, # 206
	20, # 207
	21, # 208
	22, # 209
	23, # 210
	24, # 211
	26, # 212
	27, # 213
	27, # 214
	22, # 215
	22, # 216
	22, # 217
	23, # 218
	20, # 219
	24, # 220
	21, # 221
	23, # 222
	20, # 223
	22, # 224
	21, # 225
	25, # 226
	23, # 227
	19, # 228
	19, # 229
	20, # 230
	18, # 231
	19, # 232
	18, # 233
	20, # 234
	18, # 235
	19, # 236
	18, # 237
	20, # 238
	19, # 239
	22, # 240
	21, # 241
	22, # 242
	23, # 243
	24, # 244
	25, # 245
	21, # 246
	24, # 247
	21, # 248
	23, # 249
	19, # 250
	22, # 251
	19, # 252
	18, # 253
	19, # 254
	18, # 255
	20, # 256
	20, # 257
	19, # 258
	20, # 259
	18, # 260
	18, # 261
	21, # 262
	21, # 263
	22, # 264
	22, # 265
	23, # 266
	21, # 267
	21, # 268
	22, # 269
	19, # 270
	18, # 271
	21, # 272
	18, # 273
	20, # 274
	20, # 275
	20, # 276
	21, # 277
	21, # 278
	20, # 279
	19, # 280
]
const UPGRADE := [20,32]
const DAMAGE := [
	[12,16,22], # 0
	[16,22,30], # 1
	[18,24,33], # 2
	[10,15,20], # 3
	[], # 4
	[], # 5
	[], # 6
	[], # 7
	[], # 8
	[], # 9
	[25,33,44], # 10
	[16,21,27], # 11
	[15,22,31], # 12
	[12,17,23], # 13
	[9,13,18], # 14
	[14,20,27], # 15
	[29,39,53], # 16
	[8,11,16], # 17
	[7,10,14], # 18
	[8,12,16], # 19
	[13,19,26], # 20
	[13,18,25], # 21
	[], # 22
	[], # 23
	[], [], [], [], [], [], [], [], [], [], [], [], [], [], [], [], [], # 24..40
	[11,16,22], # 41
	[24,34,46], # 42
	[19,27,36], # 43
	[14,20,28], # 44
	[], [], [], [], # 45..48
	[15,22,31], # 49
	[16,23,32], # 50
	[12,17,24], # 51
	[14,20,28], # 52
	[13,18,25], # 53
	[13,19,27], # 54
	[], [], [], [], [], [], [], [], # 55..62
	[17,24,34], # 63
	[26,37,50], # 64
	[12,17,24], # 65
	[30,42,58], # 66
	[15,21,29], # 67
	[16,23,32], # 68
	[], [], [], [], [], [], [], [], # 69..76
	[14,20,28], # 77
	[13,19,27], # 78
	[19,27,37], # 79
	[6,9,13], # 80
	[12,17,24], # 81
	[11,16,22], # 82
	[16,22,31], # 83
	[28,39,54], # 84
	[], [], [], [], [], [], [], [], [], [], [], [], [], # 85..97
	[], [], [], [], [], [], [], [], [], [], [], [], [], # 98..110
	[24,34,47], # 111
	[17,24,33], # 112
	[11,16,22], # 113
	[15,21,29], # 114
	[22,31,43], # 115
	[13,18,26], # 116
	[27,38,52], # 117
	[13,19,26], # 118
	[18,26,36], # 119
	[12,17,24], # 120
	[7,10,14], # 121
	[18,25,34], # 122
	[16,23,32], # 123
	[14,20,28], # 124
	[15,21,30], # 125
	[10,14,20], # 126
	[14,20,28], # 127
	[14,20,29], # 128
	[24,34,46], # 129
	[19,27,38], # 130,
	[], [], [], [], [], [], [], [], [], [], [], [], [], [], [], [], [], [], [], [], [], [], [], [], [], [], [], [], [], [], [], [], [], [], # 131..164
	[17,24,33], # 165
	[19,27,37], # 166
	[16,23,32], # 167
	[24,34,47], # 168
	[16,23,32], # 169
	[15,21,30], # 170
	[26,37,51], # 171
	[12,17,24], # 172
	[16,23,32], # 173
	[17,24,33], # 174
	[13,18,26], # 175
	[21,30,41], # 176
	[12,17,24], # 177
	[18,26,35], # 178
	[24,34,47], # 179
	[15,21,30], # 180
	[16,23,32], # 181
	[24,34,47], # 182
	[], [], [], [], [], [], [], [], [], [], [], [], [], [], [], [], [], [], [], [], [], [], [], [], [], [], [], [], [], [], [], # 183..213
	[19,27,38], # 214
	[], # 215
	[18,26,36], # 216
	[17,24,33], # 217
	[16,23,32], # 218
	[13,18,25], # 219
	[25,35,48], # 220
	[18,25,35], # 221
	[15,21,30], # 222
	[16,23,32], # 223
	[17,24,34], # 224
	[19,27,37], # 225
	[23,33,45], # 226
	[14,20,28], # 227
	[], [], [], [], [], [], [], [], [], [], [], [], # 228..239
	[16,23,33], # 240
	[17,24,34], # 241
	[18,26,36], # 242
	[19,27,38], # 243
	[22,31,43], # 244
	[24,34,47], # 245
	[14,20,28], # 246
	[20,28,39], # 247
	[13,19,27], # 248
	[20,28,39], # 249
	[15,21,30], # 250
	[17,24,34], # 251
	[], [], [], [], [], [], [], [], [], [], # 252..261
	[], [], [], [], [], [], [], [], [], [], [], [], [], [], [], [], [], [], [], # 262..280
]
const GAP := [
	[0.70,0.64,0.58], # 0
	[1.72,1.54,1.34], # 1
	[1.80,1.60,1.40], # 2
	[1.10,0.92,0.76], # 3
	[], # 4
	[], # 5
	[], # 6
	[], # 7
	[], # 8
	[], # 9
	[2.60,2.32,2.04], # 10
	[2.20,1.95,1.70], # 11
	[2.30,2.05,1.80], # 12
	[2.40,2.12,1.86], # 13
	[0.86,0.76,0.66], # 14
	[2.80,2.50,2.20], # 15
	[3.10,2.78,2.50], # 16
	[1.12,0.96,0.80], # 17
	[2.30,2.00,1.72], # 18
	[1.04,0.92,0.78], # 19
	[1.00,0.88,0.76], # 20
	[0.98,0.86,0.74], # 21
	[], # 22
	[], # 23
	[], [], [], [], [], [], [], [], [], [], [], [], [], [], [], [], [], # 24..40
	[0.90,0.78,0.66], # 41
	[2.80,2.50,2.20], # 42
	[1.50,1.32,1.14], # 43
	[2.00,1.75,1.50], # 44
	[], [], [], [], # 45..48
	[1.55,1.38,1.20], # 49
	[1.75,1.56,1.36], # 50
	[2.20,1.96,1.72], # 51
	[1.25,1.10,0.96], # 52
	[1.30,1.14,0.98], # 53
	[3.20,2.85,2.50], # 54
	[], [], [], [], [], [], [], [], # 55..62
	[1.42,1.26,1.10], # 63
	[2.75,2.45,2.15], # 64
	[0.88,0.74,0.62], # 65
	[3.10,2.78,2.45], # 66
	[1.45,1.28,1.12], # 67
	[1.85,1.65,1.45], # 68
	[], [], [], [], [], [], [], [], # 69..76
	[1.28,1.12,0.96], # 77
	[2.80,2.48,2.18], # 78
	[1.72,1.52,1.34], # 79
	[1.45,1.28,1.12], # 80
	[2.60,2.30,2.00], # 81
	[2.55,2.25,1.98], # 82
	[1.48,1.32,1.15], # 83
	[2.65,2.35,2.05], # 84
	[], [], [], [], [], [], [], [], [], [], [], [], [], # 85..97
	[], [], [], [], [], [], [], [], [], [], [], [], [], # 98..110
	[1.70,1.50,1.30], # 111
	[1.55,1.38,1.20], # 112
	[1.80,1.60,1.40], # 113
	[1.45,1.28,1.10], # 114
	[2.05,1.82,1.60], # 115
	[1.90,1.68,1.46], # 116
	[2.70,2.40,2.10], # 117
	[1.45,1.28,1.12], # 118
	[1.85,1.64,1.42], # 119
	[1.65,1.46,1.28], # 120
	[1.35,1.18,1.02], # 121
	[2.60,2.30,2.00], # 122
	[1.55,1.38,1.22], # 123
	[1.25,1.10,0.96], # 124
	[1.48,1.32,1.15], # 125
	[1.35,1.18,1.02], # 126
	[3.10,2.75,2.40], # 127
	[1.60,1.42,1.24], # 128
	[2.15,1.90,1.66], # 129
	[2.20,1.95,1.70], # 130,
	[], [], [], [], [], [], [], [], [], [], [], [], [], [], [], [], [], [], [], [], [], [], [], [], [], [], [], [], [], [], [], [], [], [], # 131..164
	[0.95,0.85,0.73], # 165
	[1.15,1.02,0.89], # 166
	[1.55,1.38,1.19], # 167
	[1.92,1.71,1.48], # 168
	[1.32,1.17,1.02], # 169
	[1.38,1.23,1.06], # 170
	[1.12,1.00,0.86], # 171
	[1.15,1.02,0.89], # 172
	[1.28,1.14,0.99], # 173
	[1.45,1.29,1.12], # 174
	[1.42,1.26,1.09], # 175
	[1.12,1.00,0.86], # 176
	[1.18,1.05,0.91], # 177
	[1.08,0.96,0.83], # 178
	[2.12,1.89,1.63], # 179
	[1.15,1.02,0.89], # 180
	[1.06,0.94,0.82], # 181
	[1.48,1.32,1.14], # 182
	[], [], [], [], [], [], [], [], [], [], [], [], [], [], [], [], [], [], [], [], [], [], [], [], [], [], [], [], [], [], [], # 183..213
	[0.85,0.75,0.65], # 214
	[], # 215
	[0.86,0.76,0.66], # 216
	[0.82,0.73,0.64], # 217
	[0.88,0.78,0.68], # 218
	[0.72,0.64,0.56], # 219
	[1.05,0.94,0.84], # 220
	[0.85,0.76,0.67], # 221
	[0.88,0.79,0.70], # 222
	[0.80,0.72,0.63], # 223
	[0.88,0.78,0.69], # 224
	[0.82,0.74,0.65], # 225
	[1.02,0.92,0.82], # 226
	[0.76,0.68,0.59], # 227
	[], [], [], [], [], [], [], [], [], [], [], [], # 228..239
	[0.84,0.75,0.66], # 240
	[0.80,0.72,0.63], # 241
	[0.86,0.77,0.68], # 242
	[0.92,0.82,0.72], # 243
	[0.96,0.86,0.76], # 244
	[1.04,0.93,0.82], # 245
	[0.78,0.70,0.61], # 246
	[0.90,0.80,0.70], # 247
	[0.74,0.66,0.58], # 248
	[0.94,0.84,0.74], # 249
	[0.68,0.60,0.52], # 250
	[0.84,0.75,0.66], # 251
	[], [], [], [], [], [], [], [], [], [], # 252..261
	[], [], [], [], [], [], [], [], [], [], [], [], [], [], [], [], [], [], [], # 262..280
]
const REACH := [
	[188,190,196], # 0
	[125,140,160], # 1
	[184,193,205], # 2
	[95,108,121], # 3
	[], # 4
	[], # 5
	[], # 6
	[], # 7
	[], # 8
	[], # 9
	[200,215,230], # 10
	[205,215,230], # 11
	[162,186,212], # 12
	[170,185,200], # 13
	[115,130,145], # 14
	[145,165,185], # 15
	[165,180,198], # 16
	[115,130,148], # 17
	[67,76,85], # 18
	[98,111,125], # 19
	[195,210,225], # 20
	[173,188,205], # 21
	[], # 22
	[], # 23
	[], [], [], [], [], [], [], [], [], [], [], [], [], [], [], [], [], # 24..40
	[118,134,150], # 41
	[175,192,210], # 42
	[205,220,235], # 43
	[150,170,190], # 44
	[], [], [], [], # 45..48
	[215,232,250], # 49
	[240,265,290], # 50
	[130,148,168], # 51
	[195,212,230], # 52
	[120,136,154], # 53
	[235,255,275], # 54
	[], [], [], [], [], [], [], [], # 55..62
	[185,205,225], # 63
	[210,228,248], # 64
	[112,126,142], # 65
	[225,245,268], # 66
	[210,228,246], # 67
	[148,166,186], # 68
	[], [], [], [], [], [], [], [], # 69..76
	[240,260,280], # 77
	[195,215,235], # 78
	[138,155,174], # 79
	[205,222,240], # 80
	[225,245,265], # 81
	[245,265,285], # 82
	[132,148,166], # 83
	[235,255,275], # 84
	[], [], [], [], [], [], [], [], [], [], [], [], [], # 85..97
	[], [], [], [], [], [], [], [], [], [], [], [], [], # 98..110
	[290,315,340], # 111
	[145,162,180], # 112
	[240,260,280], # 113
	[130,146,162], # 114
	[175,194,214], # 115
	[205,224,244], # 116
	[245,265,285], # 117
	[225,245,265], # 118
	[260,285,310], # 119
	[170,190,210], # 120
	[215,235,255], # 121
	[215,235,255], # 122
	[225,245,265], # 123
	[135,152,170], # 124
	[185,205,225], # 125
	[145,162,180], # 126
	[225,245,265], # 127
	[145,162,180], # 128
	[245,265,285], # 129
	[240,262,285], # 130,
	[], [], [], [], [], [], [], [], [], [], [], [], [], [], [], [], [], [], [], [], [], [], [], [], [], [], [], [], [], [], [], [], [], [], # 131..164
	[152,172,192], # 165
	[420,440,460], # 166
	[320,340,360], # 167
	[330,350,370], # 168
	[335,355,375], # 169
	[196,216,236], # 170
	[164,184,204], # 171
	[350,370,390], # 172
	[360,380,400], # 173
	[176,196,216], # 174
	[330,350,370], # 175
	[220,240,260], # 176
	[365,385,405], # 177
	[340,360,380], # 178
	[365,385,405], # 179
	[360,380,400], # 180
	[185,205,225], # 181
	[470,490,510], # 182
	[], [], [], [], [], [], [], [], [], [], [], [], [], [], [], [], [], [], [], [], [], [], [], [], [], [], [], [], [], [], [], # 183..213
	[185,205,225], # 214
	[], # 215
	[190,210,230], # 216
	[225,245,270], # 217
	[245,270,300], # 218
	[235,255,280], # 219
	[200,220,245], # 220
	[195,215,235], # 221
	[230,250,275], # 222
	[190,210,230], # 223
	[215,235,260], # 224
	[210,230,255], # 225
	[240,265,290], # 226
	[250,275,305], # 227
	[], [], [], [], [], [], [], [], [], [], [], [], # 228..239
	[215,235,260], # 240
	[235,255,280], # 241
	[220,240,265], # 242
	[235,255,280], # 243
	[195,215,240], # 244
	[245,270,295], # 245
	[240,265,290], # 246
	[245,270,295], # 247
	[230,250,275], # 248
	[235,260,285], # 249
	[190,210,230], # 250
	[220,240,265], # 251
	[], [], [], [], [], [], [], [], [], [], # 252..261
	[], [], [], [], [], [], [], [], [], [], [], [], [], [], [], [], [], [], [], # 262..280
]
const XP := [0,12,36,75,129,198,285,393,525,684]
const TRAITS := [
	["两年半铁臂","全部武器伤害 +15%",4,0],
	["鬼畜手速","所有武器攻速 +15%",4,0],
	["凌波练舞步","移动速度 +12%",3,0],
	["铁打中分","最大生命 +25 并立刻回血",3,0],
	["真香吸粉","玉米拾取范围 +80%",2,0],
	["铁山滑步","冲刺冷却缩短 15%",3,0],
	["爆红暴击","暴击率 +15%",3,1],
	["精准弹射","中分铁篮球弹射次数 +1",2,1],
	["黑转粉回血","每 55 击退恢复 12 生命",1,1],
	["顶流体型","角色、武器、射程 +25%\n受击范围不变",2,1],
	["左右开弓","铁篮球和律师函有 30% 几率多发一枚",1,2],
	["绝境翻红","生命 ≤ 35% 时伤害 +50%、攻速 +30%",1,2],
	["手长两米八","全武器射程 +25%",3,0],
	["热搜爆伤","暴击倍率 +35%",3,0],
	["舞台扩音","范围攻击半径 +18%",3,0],
	["贴身铁山","近战武器伤害 +20%",3,0],
	["精准投篮","远程武器伤害 +20%",3,0],
	["热辣加料","爆炸与火焰伤害 +25%",3,0],
	["打榜提速","召唤与应援机攻速 +20%",3,0],
	["重力推土机","击退力 +30%",3,0],
	["玉米大丰收","玉米掉落收益 +15%",3,0],
	["热搜体质","热度获取 +25%",3,0],
	["长红霸榜","热度衰减 −20%",2,0],
	["大舞台 C 位","聚光灯半径 +15%",2,0],
	["快门定格","摆 Pose 冷却 −18%",3,0],
	["反黑重拳","对精英与 Boss 伤害 +18%",3,1],
	["真香安利","黑转粉概率 +10%",3,1],
	["应援大爆破","黑转粉自爆伤害与范围 +35%",2,1],
	["极速抢 C","抢占 C 位速度 +25%",2,1],
	["颜值暴击","灯内摆 Pose 必暴 +1.5 秒",2,1],
	["滑步惯性","冲刺距离 +20%",2,1],
	["熟客打折","商店物价 −10%",2,1],
	["魔鬼集训","击退经验获取 +25%",2,1],
	["顶流变现","每 20 玉米伤害 +3%\n上限 +36%",2,2],
	["定格震荡","摆 Pose 时震伤并眩晕\n220 像素内小黑子",1,2],
	["铁粉护体","受伤无敌 +0.6 秒\n受伤少扣 8 热度",1,2],
	["鬼畜回响","范围与爆炸武器\n+12% 触发二次回声",2,1],
	["控场处决","对减速或冻结敌\n伤害 +22%",3,0],
	["控评铁壁","每关开场自带\n1 层免伤护盾",1,2],
	["超长续航","召唤物与打榜塔\n持续时间 +30%",2,0],
	["热搜蔓延","灼烧伤害 +35%\n时长 +0.8 秒",3,0],
	["顶流屠榜","对 Boss 暴击 +20%\n对 Boss 伤害 +20%",2,1],
	["铁山回春","每 12 次冲刺恢复 12 生命",1,1],
	["黑红滚雪球","暴击 20% 概率\n直接爆出 1 玉米",2,2],
	["节拍大师","每第 4 次武器攻击\n伤害 +25%",2,1],
	["斩杀直觉","对半血以下敌人\n伤害 +18%",3,0],
	["冰火交响","灼烧与冰控同在时\n额外增伤 +30%",2,1],
	["暴走音速","移速 +10%\n冲刺冷却 −10%",3,0],
	["应援扩容","召唤物与打榜塔\n上限 +1",1,2],
	["玉米复利","每关过关玉米奖\n额外 +25%",3,0],
	["护盾充能","每击杀 60 名黑子\n获得 1 层免伤护盾",1,2],
	["悬赏猎人","舞台悬赏的玉米与\n热度奖励 +50%",2,1],
	["巨无霸克星","对精英与 Boss\n暴击伤害 +45%",2,1],
	["穿透强化","所有远程弹体\n额外穿透 +1",1,2],
	["破防重击","暴击命中附加\n0.35 秒眩晕",1,2],
	["顶流气场","热度获取 +20%\n聚光灯必暴 +1 秒",2,1],
	["铁壁中分","防御 +3\n最大生命 +15",4,1],
	["铜墙铁壁","防御 +4",4,0],
	["钢铁背带","最大生命 +30\n防御 +2",3,0],
	["商铺常客","每次进商店\n免费刷新 +1 次",1,2],
	["砍价达人","商店买价 −8%\n刷新费用 −15%",2,1],
	["返现大师","商店消费返现 +10%",2,1],
	["留货专家","跨关锁定商品\n额外折扣 −15%",2,0],
	["轻装上阵","移速 +15%\n冲刺冷却 −12%",3,0],
	["狂战之心","全局伤害 +28%\n防御 −2",2,1],
	["不动如山","防御 +6　生命 +20\n移速 −5%",2,1],
	["远程专精","远程伤害 +25%\n远程射程 +15%",3,0],
	["近战狂潮","近战伤害 +28%\n击退力 +20%",3,0],
	["召唤军团","召唤伤害 +25%\n召唤攻速 +15%",3,0],
	["烈焰焚天","火焰与爆炸伤 +25%\n爆炸范围 +15%",3,0],
	["极寒支配","对冰控敌伤 +30%\n暴击率 +8%",3,1],
	["穿透大师","远程穿透 +1\n弹射折射伤 +15%",2,2],
	["吸血律动","每 45 击杀恢复\n12 点生命",2,1],
	["反伤护甲","防御 +3　受击向\n四周反弹 30 伤害",3,1],
	["暴击狂潮","暴击率 +12%\n暴击倍率 +25%",3,1],
	["财富自由","玉米掉落 +22%\n过关玉米奖 +15%",3,0],
	["极速换弹","全武器攻速 +12%\n全武器射程 +12%",3,0],
	["聚光之王","热度获取 +30%\n聚光灯半径 +12%",2,1],
	["定格神威","摆 Pose 冷却 −20%\n必暴延长 +1 秒",2,1],
	["精英克星","对精英与 Boss 伤 +22%\n防御 +2",3,1],
	["转换大师","黑转粉率 +12%\n转化爆径 +25%",2,1],
	["圣物亲和","每持 1 件圣物\n伤害 +8%　防御 +1",2,2],
	["护盾大师","防御 +2\n护盾上限 +1",2,2],
	["巨力重击","暴击倍率 +45%\n击退力 +25%",3,1],
	["血怒觉醒","每损失 20 生命\n伤害 +8%",2,2],
	["满级备战","Ⅱ 级武器概率 +12%\n商店买价 −6%",2,1],
	["红油专精","灼烧伤害 +25%",3,0],
	["极寒碎冰","对冰冻/减速敌人增伤 +22%",3,1],
	["狂战挥击","近战伤害 +22%\n击退力 +12%",3,1],
	["鹰眼连射","远程伤害 +20%\n射程 +10%",3,1],
	["蜂群节点","召唤物上限 +1\n召唤伤害 +15%",2,2],
	["反伤荆棘","反伤 +24\n防御 +2",3,0],
	["聚光扩张","聚光灯半径 +14%\n抢占速度 +12%",2,1],
	["摆拍律动","摆拍冷却 −12%\n必暴时长 +0.8s",2,1],
	["幻影轻功","闪避率 +3%\n移速 +6%",3,1],
	["玉米理财","玉米收入 +16%\n过关奖励 +10%",3,0],
	["炎核共振","火焰与爆炸伤害 +18%",3,1],
	["寒晶锋刃","远程穿透 +1\n冰控增伤 +12%",2,2],
	["重握铁山","近战伤害 +18%\n最大生命 +15",3,0],
	["精准校准","暴击率 +5%\n暴击伤害 +20%",3,1],
	["机库调校","召唤攻速 +20%",3,0],
	["防撞强化","护盾上限 +1\n防御 +2",2,2],
	["热搜爆点","热度获取 +18%\n热度衰减 −10%",2,1],
	["返场拍点","范围回声率 +8%\n第四击增伤 +18%",2,1],
	["疾步冲锋","冲刺距离 +14%\n冲刺冷却 −8%",3,0],
	["省钱达人","商店刷新费用 −12%\n购买折扣 −5%",2,1],
	["裁决锋芒","对半血以下增伤 +16%\n精英增伤 +10%",3,1],
	["应援合唱","转粉率 +6%\n爆破范围 +18%",2,1],
	["冰火双摇","冰火同体增伤 +25%",2,2],
	["铁壁闪避","闪避率 +4%\n防御 +2",2,2],
	["特惠买手","消费返现 +8%\n锁定折扣 +10%",2,1],
	["压轴绝唱","全局伤害 +12%\n攻击速度 +10%",2,2]]
const TRAIT_ICONS := [
	1, 0, 5, 7, 8, 5, 4, 0, 7, 3, 2, 6, 39,
	4, 24, 23, 0, 36, 20, 37, 6, 27, 38, 15, 40,
	2, 22, 16, 5, 14, 29, 34, 25, 21, 12, 26,
	69, 56, 76, 54, 57, 66, 58, 52,
	89, 96, 93, 92, 86, 75, 90, 88, 87, 74, 70, 72,
	103,
	97, 100, 105, 107, 108, 110, 149, 133, 140, 134,
	131, 136, 138, 142, 157, 163, 164, 55, 143, 135,
	146, 62, 139, 158, 161, 162, 151, 154, 109,
	262, 263, 264, 265, 266, 268, 274, 270, 267, 271,
	262, 263, 264, 265, 266, 277, 269, 275, 280, 273,
	276, 279, 278, 267, 272, 269,
]

static func trait_icon(id: int) -> int:
	if id < 0:
		return int(FALLBACK_TRAITS[id][3])
	return int(TRAIT_ICONS[clampi(id, 0, TRAIT_ICONS.size() - 1)])
const RARITY := ["普通","稀有","史诗"]
const WEIGHTS := [65,28,7]

enum Tag { MELEE = 1 << 0, RANGED = 1 << 1, AREA = 1 << 2, EXPLOSIVE = 1 << 3, FIRE = 1 << 4, SUMMON = 1 << 5 }
const ITEM_TAGS := {
	Item.BASKETBALL: Tag.RANGED,
	Item.PADDLE: Tag.MELEE | Tag.AREA,
	Item.SHUTTLECOCK: Tag.RANGED,
	Item.HOOP: Tag.MELEE | Tag.AREA,
	Item.BOWL: Tag.RANGED,
	Item.SOCCER: Tag.RANGED,
	Item.MIC: Tag.AREA,
	Item.GUITAR: Tag.RANGED,
	Item.GLOW: Tag.MELEE | Tag.AREA,
	Item.FLASH: Tag.AREA,
	Item.BUCKET: Tag.RANGED | Tag.EXPLOSIVE,
	Item.COLA: Tag.RANGED | Tag.AREA,
	Item.SAUCE: Tag.AREA | Tag.FIRE,
	Item.CHUCK: Tag.MELEE | Tag.AREA,
	Item.DRONE: Tag.SUMMON,
	Item.ABACUS: Tag.RANGED,
	Item.ROPE: Tag.MELEE | Tag.AREA,
	Item.DUNK_HOOP: Tag.AREA | Tag.EXPLOSIVE,
	Item.REPORT: Tag.RANGED,
	Item.STATEMENT: Tag.AREA,
	Item.BOOMERANG: Tag.RANGED,
	Item.LASER_PEN: Tag.RANGED | Tag.AREA,
	Item.DRUM: Tag.MELEE | Tag.AREA,
	Item.VIP_CARD: Tag.RANGED,
	Item.ICE_SKATE: Tag.MELEE | Tag.AREA,
	Item.FAN_TURRET: Tag.SUMMON | Tag.RANGED,
	Item.CHAIN_WHIP: Tag.MELEE | Tag.AREA,
	Item.CORN_CANNON: Tag.RANGED | Tag.EXPLOSIVE,
	Item.ORBIT_MIC: Tag.MELEE | Tag.AREA,
	Item.METEOR_BALL: Tag.RANGED | Tag.EXPLOSIVE | Tag.FIRE,
	Item.MIRROR_SHARD: Tag.RANGED,
	Item.VAMP_CHORD: Tag.MELEE | Tag.AREA,
	Item.STAR_DISC: Tag.RANGED,
	Item.SYNTH_DECK: Tag.AREA | Tag.EXPLOSIVE,
	Item.AXE_GUITAR: Tag.MELEE | Tag.AREA,
	Item.CORN_SMG: Tag.RANGED,
	Item.FROST_BEAM: Tag.AREA,
	Item.DRONE_SWARM: Tag.SUMMON | Tag.RANGED,
	Item.FLAME_STEP: Tag.MELEE | Tag.FIRE | Tag.AREA,
	Item.LAW_CANNON: Tag.RANGED | Tag.EXPLOSIVE,
	Item.BASKET_SNIPER: Tag.RANGED,
	Item.MIC_FLAIL: Tag.MELEE | Tag.AREA,
	Item.FAN_GLIDER: Tag.SUMMON | Tag.RANGED,
	Item.HOT_WOK: Tag.MELEE | Tag.FIRE | Tag.AREA,
	Item.GAVEL_SLAM: Tag.MELEE | Tag.AREA,
	Item.DISCO_ORB: Tag.AREA,
	Item.CORN_MORTAR: Tag.RANGED | Tag.EXPLOSIVE,
	Item.FROST_DISC: Tag.RANGED,
	Item.SPOTLIGHT_BEAM: Tag.RANGED | Tag.AREA,
	Item.CHEER_HORN: Tag.AREA,
	Item.BARRAGE_KEYBOARD: Tag.RANGED,
	Item.FIRE_HOOP: Tag.AREA | Tag.FIRE | Tag.EXPLOSIVE,
	Item.GOLD_ABACUS: Tag.RANGED,
	Item.TWIN_FANS: Tag.MELEE | Tag.AREA,
	Item.TAPE_WHIP: Tag.MELEE | Tag.AREA,
	Item.PEPPER_SPRAY: Tag.AREA | Tag.FIRE,
	Item.MINI_STAGE: Tag.SUMMON | Tag.AREA,
	Item.IRON_SHOULDER: Tag.MELEE | Tag.AREA,
	Item.VIRAL_ROCKET: Tag.RANGED | Tag.EXPLOSIVE | Tag.FIRE,
	Item.TRUTH_SCROLL: Tag.RANGED | Tag.AREA,
	Item.BATON: Tag.MELEE | Tag.AREA,
	Item.CUE: Tag.RANGED,
	Item.SNOWGLOBE: Tag.RANGED | Tag.AREA,
	Item.FIRECRACKER: Tag.AREA | Tag.FIRE | Tag.EXPLOSIVE,
	Item.CONDUCTOR: Tag.RANGED,
	Item.VACUUM: Tag.MELEE | Tag.AREA,
	Item.STAMP: Tag.MELEE,
	Item.KITE: Tag.SUMMON,
	Item.RAIL: Tag.RANGED | Tag.AREA,
	Item.CYMBAL: Tag.MELEE | Tag.AREA,
	Item.LANTERN: Tag.SUMMON | Tag.FIRE,
	Item.POLE: Tag.MELEE | Tag.AREA,
	Item.PRISM_LIGHT: Tag.RANGED,
	Item.TICKER: Tag.RANGED,
	Item.ANCHOR: Tag.AREA | Tag.EXPLOSIVE,
	Item.FAN_MAIL: Tag.SUMMON,
	Item.RIBBON: Tag.MELEE | Tag.AREA,
	Item.LIGHTNING: Tag.RANGED,
	Item.ROSE_SHEARS: Tag.MELEE | Tag.AREA,
	Item.HOTPOT_LADLE: Tag.MELEE | Tag.FIRE | Tag.AREA,
	Item.DJ_TURNTABLE: Tag.RANGED | Tag.AREA,
	Item.PATROL_BEACON: Tag.SUMMON | Tag.RANGED,
	Item.BAMBOO_CLAPPER: Tag.RANGED,
	Item.DUMBBELL_TOSS: Tag.MELEE | Tag.EXPLOSIVE,
	Item.STAMP_ROLLER: Tag.MELEE | Tag.AREA,
	Item.COIN_FOUNTAIN: Tag.RANGED | Tag.AREA,
	Item.CHEER_POM: Tag.MELEE | Tag.AREA,
	Item.FROST_FAN: Tag.AREA | Tag.RANGED,
	Item.FLAME_YO_YO: Tag.MELEE | Tag.FIRE,
	Item.BASS_CANNON: Tag.RANGED | Tag.EXPLOSIVE,
	Item.DRONE_CAMERA: Tag.SUMMON | Tag.RANGED,
	Item.LASER_HARP: Tag.AREA | Tag.RANGED,
	Item.SPICY_SKEWER: Tag.RANGED | Tag.FIRE,
	Item.SHIELD_BOOMERANG: Tag.MELEE | Tag.RANGED,
	Item.BUBBLE_TEA_GUN: Tag.RANGED | Tag.EXPLOSIVE,
	Item.GONG_HAMMER: Tag.MELEE | Tag.AREA,
	Item.NEON_SIGN: Tag.EXPLOSIVE | Tag.AREA,
	Item.PAPER_CRANE: Tag.SUMMON | Tag.AREA,
	Item.GAVEL_DRONE: Tag.SUMMON | Tag.MELEE,
	Item.SPARKLER_WAND: Tag.FIRE | Tag.RANGED,
	Item.TRAFFIC_CONE_LAUNCHER: Tag.RANGED | Tag.EXPLOSIVE,
	Item.FEATHER_DUSTER: Tag.MELEE | Tag.AREA,
	Item.HYPE_MEGAPHONE: Tag.AREA | Tag.RANGED,
}

const ACCESSORY_AFFINITY := {
	23: Tag.MELEE, 71: Tag.MELEE, 85: Tag.MELEE, 131: Tag.MELEE, 155: Tag.MELEE, 156: Tag.MELEE,
	30: Tag.RANGED | Tag.SUMMON, 39: Tag.RANGED | Tag.SUMMON,
	74: Tag.RANGED, 134: Tag.RANGED, 157: Tag.RANGED,
	48: Tag.SUMMON, 59: Tag.SUMMON, 73: Tag.SUMMON, 86: Tag.SUMMON, 136: Tag.SUMMON, 137: Tag.SUMMON, 158: Tag.SUMMON,
	24: Tag.AREA, 69: Tag.AREA, 132: Tag.AREA, 148: Tag.AREA,
	36: Tag.EXPLOSIVE | Tag.FIRE, 57: Tag.EXPLOSIVE | Tag.FIRE, 91: Tag.EXPLOSIVE | Tag.FIRE,
	138: Tag.EXPLOSIVE | Tag.FIRE, 149: Tag.EXPLOSIVE | Tag.FIRE, 159: Tag.EXPLOSIVE | Tag.FIRE,
	Item.PALM: Tag.MELEE,
	Item.ZOOM: Tag.RANGED,
	Item.WICK: Tag.EXPLOSIVE,
	Item.BROOM: Tag.AREA,
	Item.SPOOL: Tag.SUMMON,
	Item.MUFF: Tag.AREA,
	Item.OIL: Tag.SUMMON,
	Item.AMMO: Tag.RANGED,
	Item.WHISTLE: Tag.AREA,
	Item.TRAINER: Tag.MELEE,
	Item.LACE_CUFF: Tag.MELEE,
	Item.FAN_BOOK: Tag.SUMMON,
}
const ACCESSORY_BURN_IDS := [57, 93, Item.WICK, Item.OIL]
const ACCESSORY_ICE_IDS := [56, 70, 93, 142, Item.SODA, Item.SKI]
const ACCESSORY_ANTI_TAG := {
	131: Tag.RANGED, 156: Tag.RANGED, 134: Tag.MELEE, 158: Tag.MELEE, 157: Tag.AREA,
}

static func item_tags(id: int) -> int:
	return int(ITEM_TAGS.get(id, 0))

static func has_tag(id: int, flag: int) -> bool:
	return (item_tags(id) & flag) == flag

static func has_any_tag(id: int, mask: int) -> bool:
	return (item_tags(id) & mask) != 0

enum Synergy { NONE = 0, IDOL = 1, SPORT = 2, ANTI_BLACK = 3, HYPE_CAP = 4, IKUN = 5 }
const SYNERGY_NAMES := ["无", "唱跳练习生", "球场体能", "反黑维权", "黑红资本", "I 坤应援"]
const SYNERGY_SHORT := ["", "唱跳", "体能", "反黑", "资本", "应援"]
const SYNERGY_INFO := {
	Synergy.IDOL: ["2 件：范围攻击半径 +18%", "4 件：每 7 秒或摆 Pose 触发半径 780 的音浪（基础随关卡 +6%/关）", "6 件：音浪缩至 4.5 秒、威力 ×1.8 并眩晕 +10 热度"],
	Synergy.SPORT: ["2 件：移速 +10%，冲刺冷却 −15%", "4 件：每次冲刺立即刷新一把随机武器", "6 件：冲刺刷新全部武器并附 1.5 秒 +25% 暴击"],
	Synergy.ANTI_BLACK: ["2 件：对精英与 Boss 伤害 +15%，击退 +25%", "4 件：每 12 击杀或对精英/Boss 每 15 命中发追踪律师函", "6 件：每 8 击杀或每 10 命中齐射 3 封追踪律师函"],
	Synergy.HYPE_CAP: ["2 件：玉米收益 +20%，热度衰减 −30%", "4 件：每 15 玉米暴击 +3%、伤害 +4%（上限 10 层）", "6 件：叠层上限升至 15 层，暴击 15% 掉玉米"],
	Synergy.IKUN: ["2 件：召唤/弹射持续 +15%，聚光灯半径 +20%", "4 件：召唤 I 坤应援团捡玉米、抛灯牌晕怪、每关挡 1 次致命弹", "6 件：召唤及应援武器攻速 +30%，应援团挡 2 次致命弹且晕怪冷却减半"],
}
const ITEM_SYNERGY := {
	0: Synergy.SPORT, 1: Synergy.ANTI_BLACK, 2: Synergy.ANTI_BLACK, 3: Synergy.IDOL,
	10: Synergy.SPORT, 11: Synergy.IDOL, 12: Synergy.IDOL, 13: Synergy.IDOL,
	14: Synergy.IDOL, 15: Synergy.ANTI_BLACK, 16: Synergy.HYPE_CAP, 17: Synergy.ANTI_BLACK,
	18: Synergy.HYPE_CAP, 19: Synergy.SPORT, 20: Synergy.IKUN, 21: Synergy.HYPE_CAP,
	4: Synergy.ANTI_BLACK, 5: Synergy.SPORT, 6: Synergy.HYPE_CAP, 22: Synergy.IKUN,
	23: Synergy.SPORT, 24: Synergy.ANTI_BLACK, 25: Synergy.IKUN, 26: Synergy.IKUN,
	27: Synergy.HYPE_CAP, 28: Synergy.ANTI_BLACK, 29: Synergy.SPORT, 30: Synergy.IKUN,
	31: Synergy.IDOL, 32: Synergy.HYPE_CAP, 33: Synergy.HYPE_CAP, 34: Synergy.HYPE_CAP,
	35: Synergy.HYPE_CAP, 36: Synergy.IDOL, 37: Synergy.SPORT, 38: Synergy.IKUN,
	39: Synergy.ANTI_BLACK, 40: Synergy.IDOL,
	41: Synergy.SPORT, 42: Synergy.SPORT, 43: Synergy.ANTI_BLACK, 44: Synergy.ANTI_BLACK,
	45: Synergy.IDOL, 46: Synergy.HYPE_CAP, 47: Synergy.SPORT, 48: Synergy.IKUN,
	49: Synergy.IDOL, 50: Synergy.IKUN, 51: Synergy.IDOL, 52: Synergy.HYPE_CAP,
	53: Synergy.SPORT, 54: Synergy.IKUN,
	55: Synergy.HYPE_CAP, 56: Synergy.ANTI_BLACK, 57: Synergy.HYPE_CAP, 58: Synergy.SPORT,
	59: Synergy.IKUN, 60: Synergy.IDOL, 61: Synergy.HYPE_CAP, 62: Synergy.IDOL,
	63: Synergy.IDOL, 64: Synergy.HYPE_CAP, 65: Synergy.IKUN, 66: Synergy.SPORT,
	67: Synergy.ANTI_BLACK, 68: Synergy.IDOL,
	69: Synergy.IDOL, 70: Synergy.ANTI_BLACK, 71: Synergy.SPORT, 72: Synergy.HYPE_CAP,
	73: Synergy.IKUN, 74: Synergy.ANTI_BLACK, 75: Synergy.HYPE_CAP, 76: Synergy.IDOL,
	77: Synergy.SPORT, 78: Synergy.IDOL, 79: Synergy.IDOL, 80: Synergy.HYPE_CAP,
	81: Synergy.IKUN, 82: Synergy.IKUN, 83: Synergy.SPORT, 84: Synergy.ANTI_BLACK,
	85: Synergy.SPORT, 86: Synergy.IKUN, 87: Synergy.ANTI_BLACK, 88: Synergy.HYPE_CAP,
	89: Synergy.IDOL, 90: Synergy.ANTI_BLACK, 91: Synergy.HYPE_CAP, 92: Synergy.SPORT,
	93: Synergy.IDOL, 94: Synergy.IKUN, 95: Synergy.IDOL, 96: Synergy.ANTI_BLACK,
	97: Synergy.SPORT, 98: Synergy.ANTI_BLACK, 99: Synergy.HYPE_CAP, 100: Synergy.IDOL,
	101: Synergy.IKUN, 102: Synergy.ANTI_BLACK, 103: Synergy.SPORT, 104: Synergy.HYPE_CAP,
	105: Synergy.HYPE_CAP, 106: Synergy.IKUN, 107: Synergy.ANTI_BLACK, 108: Synergy.HYPE_CAP,
	109: Synergy.IDOL, 110: Synergy.SPORT,
	111: Synergy.SPORT, 112: Synergy.IDOL, 113: Synergy.IKUN, 114: Synergy.HYPE_CAP,
	115: Synergy.ANTI_BLACK, 116: Synergy.IDOL, 117: Synergy.HYPE_CAP, 118: Synergy.SPORT,
	119: Synergy.IDOL, 120: Synergy.IKUN, 121: Synergy.ANTI_BLACK, 122: Synergy.SPORT,
	123: Synergy.HYPE_CAP, 124: Synergy.IKUN, 125: Synergy.IDOL, 126: Synergy.ANTI_BLACK,
	127: Synergy.IKUN, 128: Synergy.SPORT, 129: Synergy.HYPE_CAP, 130: Synergy.ANTI_BLACK,
	131: Synergy.SPORT, 132: Synergy.IDOL, 133: Synergy.IDOL, 134: Synergy.ANTI_BLACK,
	135: Synergy.ANTI_BLACK, 136: Synergy.IKUN, 137: Synergy.IKUN, 138: Synergy.HYPE_CAP,
	139: Synergy.ANTI_BLACK, 140: Synergy.SPORT, 141: Synergy.IKUN, 142: Synergy.ANTI_BLACK,
	143: Synergy.HYPE_CAP, 144: Synergy.HYPE_CAP, 145: Synergy.HYPE_CAP, 146: Synergy.IDOL,
	147: Synergy.IDOL, 148: Synergy.IKUN, 149: Synergy.SPORT, 150: Synergy.SPORT,
	151: Synergy.IDOL, 152: Synergy.ANTI_BLACK, 153: Synergy.HYPE_CAP, 154: Synergy.SPORT,
	155: Synergy.SPORT, 156: Synergy.SPORT, 157: Synergy.ANTI_BLACK, 158: Synergy.IKUN,
	159: Synergy.HYPE_CAP, 160: Synergy.IDOL, 161: Synergy.HYPE_CAP, 162: Synergy.IKUN,
	163: Synergy.IDOL, 164: Synergy.ANTI_BLACK,
	Item.BATON: Synergy.SPORT,
	Item.CUE: Synergy.ANTI_BLACK,
	Item.SNOWGLOBE: Synergy.IKUN,
	Item.FIRECRACKER: Synergy.HYPE_CAP,
	Item.CONDUCTOR: Synergy.IDOL,
	Item.VACUUM: Synergy.SPORT,
	Item.STAMP: Synergy.HYPE_CAP,
	Item.KITE: Synergy.IKUN,
	Item.RAIL: Synergy.ANTI_BLACK,
	Item.CYMBAL: Synergy.IDOL,
	Item.LANTERN: Synergy.IKUN,
	Item.POLE: Synergy.SPORT,
	Item.PRISM_LIGHT: Synergy.IDOL,
	Item.TICKER: Synergy.HYPE_CAP,
	Item.ANCHOR: Synergy.ANTI_BLACK,
	Item.FAN_MAIL: Synergy.IKUN,
	Item.RIBBON: Synergy.IDOL,
	Item.LIGHTNING: Synergy.ANTI_BLACK,
	Item.PALM: Synergy.SPORT,
	Item.ZOOM: Synergy.ANTI_BLACK,
	Item.SODA: Synergy.IKUN,
	Item.WICK: Synergy.HYPE_CAP,
	Item.SHEET: Synergy.IDOL,
	Item.BROOM: Synergy.SPORT,
	Item.STUB: Synergy.HYPE_CAP,
	Item.SPOOL: Synergy.IKUN,
	Item.SKI: Synergy.ANTI_BLACK,
	Item.MUFF: Synergy.IDOL,
	Item.OIL: Synergy.IKUN,
	Item.SPRINT: Synergy.SPORT,
	Item.FILTER: Synergy.IDOL,
	Item.BELL: Synergy.HYPE_CAP,
	Item.CHAIN_LOCK: Synergy.ANTI_BLACK,
	Item.SEAL: Synergy.IKUN,
	Item.SILK: Synergy.IDOL,
	Item.ROD: Synergy.ANTI_BLACK,
	Item.CUSHION: Synergy.SPORT,
	Item.TIMER: Synergy.IDOL,
	Item.COMPASS: Synergy.IKUN,
	Item.RUSH_PASS: Synergy.SPORT,
	Item.WRAP: Synergy.IKUN,
	Item.SPIKE: Synergy.ANTI_BLACK,
	Item.LIGHTBOX: Synergy.HYPE_CAP,
	Item.AMMO: Synergy.ANTI_BLACK,
	Item.WHISTLE: Synergy.IDOL,
	Item.RESERVE: Synergy.HYPE_CAP,
	Item.TRAINER: Synergy.SPORT,
	Item.FAN_BOOK: Synergy.IKUN,
	Item.CROWN: Synergy.IDOL,
	Item.ROSE_SHEARS: Synergy.IDOL,
	Item.LACE_CUFF: Synergy.SPORT,
	Item.HOTPOT_LADLE: Synergy.HYPE_CAP,
	Item.DJ_TURNTABLE: Synergy.IDOL,
	Item.PATROL_BEACON: Synergy.ANTI_BLACK,
	Item.BAMBOO_CLAPPER: Synergy.IDOL,
	Item.DUMBBELL_TOSS: Synergy.SPORT,
	Item.STAMP_ROLLER: Synergy.ANTI_BLACK,
	Item.COIN_FOUNTAIN: Synergy.HYPE_CAP,
	Item.CHEER_POM: Synergy.IKUN,
	Item.FROST_FAN: Synergy.ANTI_BLACK,
	Item.FLAME_YO_YO: Synergy.SPORT,
	Item.BASS_CANNON: Synergy.IDOL,
	Item.DRONE_CAMERA: Synergy.IKUN,
	Item.TALLOW_BRICK: Synergy.HYPE_CAP,
	Item.GOLD_STYLUS: Synergy.IDOL,
	Item.HOLO_BADGE: Synergy.ANTI_BLACK,
	Item.RED_TASSEL: Synergy.IDOL,
	Item.CHALK_BAG: Synergy.SPORT,
	Item.INK_PAD: Synergy.ANTI_BLACK,
	Item.GOLDEN_TOKEN: Synergy.HYPE_CAP,
	Item.GLITTER_TAPE: Synergy.IKUN,
	Item.JADE_PENDANT: Synergy.ANTI_BLACK,
	Item.BEARING_OIL: Synergy.SPORT,
	Item.SUBWOOFER_COIL: Synergy.IDOL,
	Item.GIMBAL_GYRO: Synergy.IKUN,
	Item.LASER_HARP: Synergy.IDOL,
	Item.SPICY_SKEWER: Synergy.HYPE_CAP,
	Item.SHIELD_BOOMERANG: Synergy.SPORT,
	Item.BUBBLE_TEA_GUN: Synergy.IKUN,
	Item.GONG_HAMMER: Synergy.SPORT,
	Item.NEON_SIGN: Synergy.HYPE_CAP,
	Item.PAPER_CRANE: Synergy.IKUN,
	Item.GAVEL_DRONE: Synergy.ANTI_BLACK,
	Item.SPARKLER_WAND: Synergy.IDOL,
	Item.TRAFFIC_CONE_LAUNCHER: Synergy.ANTI_BLACK,
	Item.FEATHER_DUSTER: Synergy.SPORT,
	Item.HYPE_MEGAPHONE: Synergy.HYPE_CAP,
	Item.CRYSTAL_PICK: Synergy.IDOL,
	Item.CUMIN_JAR: Synergy.HYPE_CAP,
	Item.TITAN_RIVET: Synergy.SPORT,
	Item.TAPIOCA_SCOOP: Synergy.IKUN,
	Item.BRASS_RESONATOR: Synergy.SPORT,
	Item.TRANSFORMER_BOX: Synergy.HYPE_CAP,
	Item.ORIGAMI_FOIL: Synergy.IKUN,
	Item.CASE_FOLDER: Synergy.ANTI_BLACK,
	Item.MAGNESIUM_WIRE: Synergy.IDOL,
	Item.REFLECTIVE_TAPE: Synergy.ANTI_BLACK,
	Item.CHILI_ESSENCE: Synergy.HYPE_CAP,
	Item.FROST_PRISM: Synergy.ANTI_BLACK,
	Item.BRAWLER_BELT: Synergy.SPORT,
	Item.HAWKEYE_VISOR: Synergy.ANTI_BLACK,
	Item.DRONE_DOCK: Synergy.IKUN,
	Item.FEATHER_CLOAK: Synergy.IDOL,
	Item.SPIKED_PAULDRON: Synergy.SPORT,
	Item.HYPE_CONTRACT: Synergy.HYPE_CAP,
	Item.ENCORE_TICKET: Synergy.IDOL,
	Item.MAGNETIC_BADGE: Synergy.IKUN,
	Item.GOLD_ABACUS_RING: Synergy.HYPE_CAP,
	Item.COUPON_CLIPPER: Synergy.HYPE_CAP,
	Item.SPOTLIGHT_PRISM: Synergy.IKUN,
	Item.RHYTHM_GLOVE: Synergy.IDOL,
	Item.EXEC_GAVEL_PIN: Synergy.ANTI_BLACK,
	Item.AEGIS_BUCKLE: Synergy.SPORT,
	Item.ICE_FIRE_FLASK: Synergy.IDOL,
	Item.FAN_MEGAPHONE: Synergy.IKUN,
	Item.SPRINT_ANKLET: Synergy.SPORT,
}

static func synergy_of(id: int) -> int:
	return int(ITEM_SYNERGY.get(id, Synergy.NONE))

# Dodge is in percentage points. Weapons grant the bonus of their active tier only.
const DODGE_LIMIT := 40
const DODGE_WEAPONS := {Item.ROPE: [2,4,6], Item.ICE_SKATE: [3,5,7], Item.FLAME_STEP: [1,2,4]}
const DODGE_ACCESSORIES := {Item.SNEAKERS: 3, Item.MINI: 6, Item.SPEED_SKATES: 4, Item.BLAZE_SHOES: 5, Item.RUSH_PASS: 3, Item.WRAP: 4, Item.FEATHER_CLOAK: 5, Item.SPRINT_ANKLET: 3}

static func dodge_bonus(id: int, count: int) -> int:
	if count <= 0: return 0
	if DODGE_WEAPONS.has(id): return DODGE_WEAPONS[id][mini(count,3)-1]
	return int(DODGE_ACCESSORIES.get(id,0)) * count

# The first badge is the set. Mechanic badges describe effects, not extra set pieces.
const TYPE_LABELS := {Tag.MELEE:"近战", Tag.SUMMON:"召唤", Tag.RANGED:"远程",
	Tag.FIRE:"火焰", Tag.EXPLOSIVE:"爆炸", Tag.AREA:"范围"}
const WEAPON_FEATURES := {
	0:"弹射", 1:"击退", 2:"穿透", 3:"环绕", 10:"击退", 11:"反弹", 12:"声波", 13:"多发",
	14:"眩晕", 15:"致盲", 17:"减速", 18:"灼烧", 19:"连击", 20:"追踪", 21:"持币",
	42:"牵引", 43:"眩晕", 44:"清弹", 49:"穿透", 50:"穿透", 51:"声波", 52:"持币",
	53:"冰控", 54:"炮塔", 63:"暴击", 65:"清弹", 67:"分裂", 68:"回血",
	77:"弹射", 79:"重击", 80:"持币", 81:"冰控", 82:"爆炸", 84:"清弹",
	111:"远距增伤", 112:"击退", 113:"热度", 114:"掉落", 115:"眩晕", 116:"光束",
	117:"掉落", 118:"冰控", 119:"穿透", 120:"转粉", 121:"连射", 123:"持币",
	124:"清弹", 125:"减速", 126:"易伤", 127:"声波", 128:"防御", 129:"热度", 130:"清弹",
	Item.BATON: "连击",
	Item.CUE: "穿线",
	Item.SNOWGLOBE: "冰控",
	Item.FIRECRACKER: "点燃",
	Item.CONDUCTOR: "连锁",
	Item.VACUUM: "牵引",
	Item.STAMP: "斩杀",
	Item.KITE: "多目标",
	Item.RAIL: "减速",
	Item.CYMBAL: "清弹",
	Item.LANTERN: "灼烧",
	Item.POLE: "击退",
	Item.PRISM_LIGHT: "分光",
	Item.TICKER: "持币",
	Item.ANCHOR: "眩晕",
	Item.FAN_MAIL: "转粉",
	Item.RIBBON: "易伤",
	Item.LIGHTNING: "精英",
	Item.ROSE_SHEARS: "剪击",
	Item.HOTPOT_LADLE: "灼烧",
	Item.DJ_TURNTABLE: "减速",
	Item.PATROL_BEACON: "连锁",
	Item.BAMBOO_CLAPPER: "连射",
	Item.DUMBBELL_TOSS: "震飞",
	Item.STAMP_ROLLER: "易伤",
	Item.COIN_FOUNTAIN: "持币",
	Item.CHEER_POM: "清弹",
	Item.FROST_FAN: "冰控",
	Item.FLAME_YO_YO: "灼烧",
	Item.BASS_CANNON: "震退",
	Item.DRONE_CAMERA: "点射",
	Item.LASER_HARP: "多发",
	Item.SPICY_SKEWER: "灼烧",
	Item.SHIELD_BOOMERANG: "清弹",
	Item.BUBBLE_TEA_GUN: "冰控",
	Item.GONG_HAMMER: "眩晕",
	Item.NEON_SIGN: "热度",
	Item.PAPER_CRANE: "回血",
	Item.GAVEL_DRONE: "眩晕",
	Item.SPARKLER_WAND: "灼烧",
	Item.TRAFFIC_CONE_LAUNCHER: "冰控",
	Item.FEATHER_DUSTER: "清弹",
	Item.HYPE_MEGAPHONE: "热度",
}
const ACCESSORY_LABELS := {
	4:"暴击 暴伤", 5:"移速 冲刺", 6:"掉落 持币", 22:"击退 回血", 23:"近战 增伤",
	24:"范围", 25:"天赋", 26:"复活", 27:"火焰 灼烧", 28:"冰控", 29:"冲刺 击退",
	30:"远程 召唤 攻速", 31:"缩身", 32:"增伤 透支", 33:"暴伤 透支", 34:"掉落 物价",
	35:"爆炸", 36:"爆炸 火焰", 37:"击退", 38:"拾取", 39:"远程 召唤 射程", 40:"射程 攻速",
	45:"摆拍 攻速", 46:"热度", 47:"增伤 攻速 移速", 48:"转粉 应援", 55:"暴击 热度",
	56:"冰控 增伤", 57:"灼烧 爆炸", 58:"冲刺 连锁", 59:"召唤 攻速", 60:"残血 攻速",
	61:"掉落 增伤", 62:"摆拍 清弹", 69:"范围 回声", 70:"眩晕 真伤", 71:"近战 攻速",
	72:"觉醒 热度", 73:"转粉 召唤", 74:"穿透 弹射", 75:"结算 刷新", 76:"摆拍 护盾",
	85:"近战 移动", 86:"召唤 暴击", 87:"精英 易伤", 88:"持币 攻速", 89:"连击",
	90:"生命 防御 护盾", 91:"爆炸 掉落", 92:"移速 暴击", 93:"冰控 灼烧", 94:"拾取 热度",
	95:"击杀 多发", 96:"斩杀", 97:"防御 生命", 98:"防御 精英", 99:"防御 热度",
	100:"防御 生命", 101:"防御 应援", 102:"防御 护盾", 103:"防御 生命", 104:"防御 暴击",
	105:"商店 刷新", 106:"刷新 折扣", 107:"商店 折扣", 108:"商店 返现", 109:"商店 品级",
	110:"锁货 折扣", 131:"近战 击退", 132:"范围 回声", 133:"暴击 暴伤", 134:"远程 射程",
	135:"攻速 透支", 136:"召唤 攻速", 137:"召唤 续航", 138:"爆炸 火焰", 139:"防御 精英",
	140:"防御 生命", 141:"防御 无敌", 142:"冰控 防御", 143:"结算 掉落", 144:"掉落 暴伤",
	145:"折扣 返现", 146:"热度 摆拍", 147:"刷新 折扣", 148:"范围 转粉", 149:"移速 火焰",
	150:"移速 攻速 冲刺", 151:"击退 拾取", 152:"防御 护盾", 153:"折扣 锁货", 154:"增伤 经验",
	155:"近战 防御", 156:"近战 攻速", 157:"暴击 穿透", 158:"转粉 召唤", 159:"爆炸 范围",
	160:"连击 攻速", 161:"悬赏 掉落", 162:"防御 护盾", 163:"暴击 回血", 164:"防御 反伤",
	Item.PALM: "近战 暴击",
	Item.ZOOM: "射程 远程",
	Item.SODA: "冰控 移速",
	Item.WICK: "爆炸 灼烧",
	Item.SHEET: "连击 攻速",
	Item.BROOM: "拾取 范围",
	Item.STUB: "结算 经验",
	Item.SPOOL: "召唤 射程",
	Item.SKI: "冰控 防御",
	Item.MUFF: "防御 范围",
	Item.OIL: "灼烧 召唤",
	Item.SPRINT: "冲刺 移速",
	Item.FILTER: "暴击 暴伤",
	Item.BELL: "收入 攻速",
	Item.CHAIN_LOCK: "精英 击退",
	Item.SEAL: "转粉 热度",
	Item.SILK: "摆拍 移速",
	Item.ROD: "精英 暴击",
	Item.CUSHION: "生命 冲刺",
	Item.TIMER: "冲刺 攻速",
	Item.COMPASS: "拾取 经验",
	Item.RUSH_PASS: "移速",
	Item.WRAP: "生命",
	Item.SPIKE: "反伤 防御",
	Item.LIGHTBOX: "热度 结算",
	Item.AMMO: "远程 攻速",
	Item.WHISTLE: "回声 连击",
	Item.RESERVE: "收入 悬赏",
	Item.TRAINER: "近战 击退",
	Item.FAN_BOOK: "转粉 召唤",
	Item.CROWN: "增伤 热度",
	Item.LACE_CUFF: "近战 暴击",
	Item.TALLOW_BRICK: "火焰 灼烧",
	Item.GOLD_STYLUS: "节拍 范围",
	Item.HOLO_BADGE: "召唤 精英",
	Item.RED_TASSEL: "远程 攻速",
	Item.CHALK_BAG: "近战 击退",
	Item.INK_PAD: "范围 精英",
	Item.GOLDEN_TOKEN: "收入 结算",
	Item.GLITTER_TAPE: "转粉 移速",
	Item.JADE_PENDANT: "冰控 防御",
	Item.BEARING_OIL: "近战 攻速",
	Item.SUBWOOFER_COIL: "爆炸 回声",
	Item.GIMBAL_GYRO: "召唤 射程",
	Item.CRYSTAL_PICK: "暴击 范围",
	Item.CUMIN_JAR: "灼烧 远程",
	Item.TITAN_RIVET: "防御 近战",
	Item.TAPIOCA_SCOOP: "爆炸 冰控",
	Item.BRASS_RESONATOR: "击退 近战",
	Item.TRANSFORMER_BOX: "热度 爆炸",
	Item.ORIGAMI_FOIL: "召唤 生命",
	Item.CASE_FOLDER: "精英 召唤",
	Item.MAGNESIUM_WIRE: "灼烧 攻速",
	Item.REFLECTIVE_TAPE: "射程 防御",
	Item.CHILI_ESSENCE: "灼烧 火焰 透支",
	Item.FROST_PRISM: "冰控 穿透 透支",
	Item.BRAWLER_BELT: "近战 生命 透支",
	Item.HAWKEYE_VISOR: "远程 暴伤 透支",
	Item.DRONE_DOCK: "召唤 上限 透支",
	Item.FEATHER_CLOAK: "闪避 移速 透支",
	Item.SPIKED_PAULDRON: "反伤 防御",
	Item.HYPE_CONTRACT: "热度 增伤 透支",
	Item.ENCORE_TICKET: "回声 摆拍",
	Item.MAGNETIC_BADGE: "拾取 收入",
	Item.GOLD_ABACUS_RING: "折扣 返现",
	Item.COUPON_CLIPPER: "刷新 结算",
	Item.SPOTLIGHT_PRISM: "聚光 摆拍",
	Item.RHYTHM_GLOVE: "连击 暴击",
	Item.EXEC_GAVEL_PIN: "斩杀 精英",
	Item.AEGIS_BUCKLE: "护盾 防御",
	Item.ICE_FIRE_FLASK: "冰火 灼烧",
	Item.FAN_MEGAPHONE: "转粉 爆破",
	Item.SPRINT_ANKLET: "冲刺 闪避",
}

static func labels(id: int) -> PackedStringArray:
	var result := PackedStringArray()
	if id in WEAPON_IDS:
		for flag in TYPE_LABELS:
			if has_tag(id, flag): result.append(TYPE_LABELS[flag])
		if WEAPON_FEATURES.has(id): result.append(WEAPON_FEATURES[id])
	elif ACCESSORY_LABELS.has(id):
		result = String(ACCESSORY_LABELS[id]).split(" ")
	if dodge_bonus(id,1)>0: result.append("闪避")
	return result

static func xp_for_level(lv: int) -> int:
	if lv <= 1:
		return 0
	if lv <= XP.size():
		return XP[lv - 1]
	var n := lv - XP.size()
	return XP[XP.size() - 1] + 159 * n + 15 * n * (n + 1)

const FALLBACK_IDS := [-1, -2, -3]
# [名称, 描述, 稀有度索引, 图标 item id]
const FALLBACK_TRAITS := {
	-1: ["稳扎稳打", "全部武器伤害 +5%", 0, 1],
	-2: ["熟能生巧", "所有武器攻速 +5%", 0, 0],
	-3: ["玉米津贴", "立即获得 10 玉米", 0, 8],
}
