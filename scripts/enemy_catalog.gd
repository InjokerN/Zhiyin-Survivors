extends RefCounted

# Offspring and the guard are excluded from scheduled waves.
enum Kind { PURPLE, RED, POT, PEA, SHIELD, BOMB, MEDIC, SPLITTER, NINJA, MAGNET, SHOOTER, CAPTAIN, CHICK, GUARD, TROLL, LEECH, SPAMMER, HECKLER, MIMIC, VAMPIRE, SNIPER, TANK, PHANTOM, BOMBER, BUFFER, FROSTER, SUMMONER, JUGGERNAUT, CLICKBAIT, COPYRIGHT, TOXIC_CLOUD, DOXXER, CLONE_BOT, ARMOR_BEAR, DRONE_HATER, RUMOR_MONGER, CANCEL_MOB, PAYWALL_SHARK, LASER_TROLL, ICE_BREAKER, MEGA_HATER, WEAVER,PINWHEEL,PATCHER,SKIPPER,SCISSORS,FERRY,MINE,MAGNETAR,SPLITSHOT,MARSHAL,FROST_RAIL,GONG }
const NAMES := ["跟风路人黑","红温破防黑","杠精铁头黑","键盘侠黑","水军控评盾","钓鱼引战黑","抱团洗地黑","营销号母鸡","偷拍狗仔","白嫖搬运黑","山寨假粉黑","带节奏黑头子","迷你水军","场馆防伪保安","反串弹幕黑","吸血蹭流黑","水军刷屏机","拉踩喇叭黑","盗版山寨黑","营销吸血黑","长焦狙击黑","水军重甲车","水军幽灵黑","键盘轰炸黑","控评鼓手黑","冷暴力冰黑","营销号母舰","资本巨无霸","标题党钓手","版权投诉黑","毒舌烟雾黑","开盒人肉黑","批量水军机","铁甲公关熊","黑粉无人机","造谣传话筒","网暴冲锋队","流量吸血鲨","杠精激光眼","冰冷拉黑怪","终极黑粉巨像","滑步串场黑","风车刷屏黑","补丁维修黑","弹簧跳脚黑","剪刀手黑","摆渡带队黑","定点爆料黑","吸场音箱黑","三连快门黑","护送保镖黑","冰轨封路黑","震场锣王"]
const HP := [
	[20,12,54,24,22,16,20,28,16,20,22,24,6,0,26,24,34,28,26,30,22,50,22,26,30,26,44,66,22,26,28,24,20,62,24,28,26,32,26,42,76,18,23,26,22,25,37,26,37,29,46,32,61],
	[30,18,76,36,32,22,32,42,22,28,30,36,9,0,38,34,48,40,38,44,32,72,32,38,44,38,64,94,32,38,40,34,28,88,34,40,38,46,38,60,110,26,34,37,32,36,54,38,53,42,67,47,89],
	[52,31,126,64,52,36,48,65,38,46,52,62,14,1550,64,56,80,68,62,72,54,116,54,64,72,62,108,156,54,64,68,58,48,144,58,68,64,76,64,102,180,40,53,57,50,56,84,59,82,65,104,73,138]]
const BASE_HP := [30, 18, 81, 36, 33, 24, 30, 42, 24, 30, 33, 36, 9, 0, 39, 36, 51, 42, 39, 45, 33, 74, 32, 40, 46, 38, 68, 98, 34, 40, 42, 36, 30, 92, 36, 44, 40, 48, 40, 64, 118,26,34,37,32,36,54,38,53,42,67,47,89]
const BASE_ATK := [10, 12, 14, 11, 12, 22, 9, 12, 15, 10, 13, 12, 6, 22, 13, 12, 14, 16, 13, 14, 18, 19, 14, 17, 12, 13, 15, 24, 14, 13, 13, 18, 11, 20, 14, 12, 16, 15, 19, 15, 26,11,11,11,14,12,14,16,15,12,17,14,20]
const BASE_DEF := [0, 0, 5, 1, 5, 1, 1, 2, 1, 1, 2, 2, 0, 6, 2, 1, 3, 2, 2, 2, 1, 7, 1, 2, 3, 2, 4, 8, 1, 2, 2, 1, 1, 9, 2, 3, 2, 3, 2, 6, 10,1,1,2,2,2,4,2,4,2,6,3,7]
const SPEED := [101, 207, 62, 81, 76, 152, 90, 75, 124, 105, 85, 87, 143, 87, 86, 118, 72, 92, 116, 134, 78, 66, 128, 82, 84, 88, 68, 58, 138, 84, 80, 90, 108, 56, 122, 82, 130, 112, 76, 74, 52,152,92,92,108,95,85,86,80,90,93,92,70]
const SIZE := [22.0,18.0,29.0,22.0,24.0,20.0,21.0,28.0,19.0,22.0,22.0,22.0,12.0,48.0,22.0,21.0,25.0,23.0,21.0,22.0,21.0,30.0,20.0,23.0,24.0,22.0,27.0,33.0,21.0,22.0,23.0,21.0,22.0,31.0,20.0,23.0,21.0,24.0,22.0,26.0,35.0,19.0,22.0,23.0,20.0,21.0,27.0,23.0,26.0,23.0,29.0,23.0,32.0]
const ART_SIZE := [64,54,80,64,71,64,65,78,59,68,66,68,38,143,66,64,74,68,64,66,64,84,62,68,70,66,76,92,64,66,68,64,66,86,62,68,64,70,66,74,96,60,66,68,62,64,76,68,74,68,80,68,86]
enum Affix { NONE, RAGE, GIANT, BARRIER, FROST, REVENGE, SPLIT, GRAVITY, VAMPIRIC, TELEPORT, ARMORED, HASTE, MIRROR, MAGNETIC, BERSERK }
const AFFIX_NAMES := ["","红温加倍","顶流大V黑","免责声明盾","冷嘲热讽","临终拉踩","流量裂变","热搜引力","流量汲取","空降热搜","铁板一块","鬼畜加速","反黑镜盾","吸金黑洞","彻底红温"]
const COLORS := ["ffffff","ff645c","ffce45","5affe2","7bd5ff","f597ff","ff80c4","79b4ff","ff5ca8","74f6ff","a8b5c8","ffef6b","c8f5ff","ffd166","ff3b4e"]
const GIANT_SCALE := 1.44
const ICE_RADIUS := 45.0
const ICE_FACTOR := 0.68
const SHIELD_TURN := 1.55
const SHIELD_ARC := PI / 3.0
const FUSE := 1.05
const BLAST := 115.0
const HEAL_RANGE := 160.0
const HEAL_CD := 2.8
const CLOAK := 0.68
const TELL := 0.54
const STRIKE := 0.32
const STRIKE_SPEED := 710.0
const STEAL_RANGE := 142.0
const AURA := 165.0
const BOOST := 1.28
const LOB_TIME := 0.94
const LANDING := 72.0
const TROLL_WINDUP := 0.55
const TROLL_CD := 2.7
const LEECH_RANGE := 240.0
const LEECH_CD := 2.2
const SPAM_CD := 3.4
const HECKLE_RANGE := 310.0
const HECKLE_WINDUP := 0.65
const HECKLE_BLAST := 110.0
const HECKLE_CD := 3.8
const MIMIC_CD := 3.6
const VAMPIRE_CD := 3.5
const SNIPER_WINDUP := 0.85
const SNIPER_CD := 3.1
const TANK_WINDUP := 0.70
const TANK_RAM := 0.45
const TANK_SPEED := 460.0
const TANK_CD := 4.0
const PHANTOM_CD := 3.8
const BOMBER_CD := 3.4
const BUFFER_CD := 4.2
const BUFFER_RANGE := 180.0
const FROSTER_CD := 3.6
const SUMMONER_CD := 4.8
const JUGG_SLAM_WINDUP := 0.72
const JUGG_SLAM_R := 135.0
