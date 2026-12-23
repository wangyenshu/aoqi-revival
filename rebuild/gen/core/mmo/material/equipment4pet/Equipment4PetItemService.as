// LATER: decompiled from the live material_materialservice.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.material.equipment4pet
{
   import flash.display.DisplayObject;
   import flash.display.Sprite;
   import flash.system.ApplicationDomain;
   import mmo.common.DisplayUtil;
   import mmo.common.helper.ActUtil;
   import mmo.interfaces.ServiceContainer;
   import mmo.interfaces.material.AbstractMaterialService;
   import mmo.interfaces.material.IGetMaterialDataService;
   import mmo.interfaces.material.Material;
   import mmo.interfaces.material.MaterialTypes;
   import mmo.interfaces.material.MaterialViewContainer;
   import mmo.interfaces.material.UserMaterial;
   import mmo.interfaces.material.equipment4pet.Equipment4PetItem;
   import mmo.interfaces.material.equipment4pet.IEquipment4PetItemService;
   
   public class Equipment4PetItemService extends AbstractMaterialService implements IEquipment4PetItemService
   {
      
      private static const PREFIX_CLS:String = "mmo.equipment4petitem.Equipment4petItem";
      
      private static const LEVEL_ARR:Array = ["normal","normal","normal","purple","purple","golden"];
      
      private static const TYPE_ARR:Array = ["circle","square","big"];
      
      private static const data:Object = {
         "1":new Equipment4PetItem(1,24,"杀破狼",0,0,false,999999,false,999999,"攻击力极强，下手快很准，不要惹怒它，它的狼爪会让你尝尝痛苦的滋味。",""),
         "2":new Equipment4PetItem(2,24,"灵狐仙",0,0,false,999999,false,999999,"小小魔法棒有着强大的魔法能力，不要小看它，看似温顺的它往往给你致命一击。",""),
         "3":new Equipment4PetItem(3,24,"奇甲龟",0,0,false,999999,false,999999,"立志不做缩头乌龟，因为你无法打破它坚固的甲壳，那是荣耀的盔甲。",""),
         "4":new Equipment4PetItem(4,24,"人鱼姬",0,0,false,999999,false,999999,"不是所有的水泡一戳就破，小人鱼的水泡可以抵御魔法攻击哦！",""),
         "5":new Equipment4PetItem(5,24,"命元树",0,0,false,999999,false,999999,"一颗树，一颗有强大生命力的树，一颗可以生存很久的树。",""),
         "6":new Equipment4PetItem(6,24,"疾风鸟",0,0,false,999999,false,999999,"速度快到让你看不见，看不见，不见，见……",""),
         "7":new Equipment4PetItem(7,24,"小源兽宝宝",0,0,false,999999,false,999999,"可以增加源兽经验",""),
         "8":new Equipment4PetItem(8,24,"中级源兽宝宝",0,0,false,999999,false,999999,"可以增加源兽经验",""),
         "9":new Equipment4PetItem(9,24,"高级源兽宝宝",0,0,false,999999,false,999999,"可以增加大量源兽经验",""),
         "10":new Equipment4PetItem(10,24,"神器源兽宝宝",0,0,false,999999,false,999999,"可以增加源兽经验",""),
         "11":new Equipment4PetItem(11,24,"升级源兽宝宝",0,0,false,999999,false,999999,"可以增加源兽经验",""),
         "12":new Equipment4PetItem(12,24,"小诺源兽",0,0,false,999999,false,999999,"拥有强大的魔法能力，神职以上诺亚、王者诺亚、亚当、神幻诺亚、天启以上洛世琦身装备有额外加成效果。","B"),
         "13":new Equipment4PetItem(13,24,"小天源兽",0,0,false,999999,false,999999,"拥有极快的速度，帝释天、水天炎、王者帝释天、蜜西西、维多利亚装备有额外加成效果。","B"),
         "14":new Equipment4PetItem(14,24,"小炎源兽",0,0,false,999999,false,999999,"拥有强大的生命力，神职以上龙炎、王者龙炎、流离业火·天炎、流离业火·狂天炎、茜茜装备有额外加成效果。","B"),
         "15":new Equipment4PetItem(15,24,"悟空源兽",0,0,false,999999,false,999999,"拥有极快的速度，神职齐天大圣、神暗御龙悟空和神灵御龙悟空装备有额外加成效果。","B"),
         "16":new Equipment4PetItem(16,24,"阿修源兽",0,0,false,999999,false,999999,"拥有极快的速度，神职以上修尔和王者修尔、传说伊丽莎白、传说是非圣魂和传说修诺装备有额外加成效果。","B"),
         "17":new Equipment4PetItem(17,24,"王者圣龙源兽",0,0,false,999999,false,999999,"拥有强大的魔法能力，王者圣龙、龙皇梵天装备有额外加成效果。","B"),
         "18":new Equipment4PetItem(18,24,"阿瑞源兽",0,0,false,999999,false,999999,"拥有强大生命力，神灵阿瑞斯、神职阿瑞斯、王者阿瑞斯，传说阿瑞斯和传说梵瑞装备有额外加成效果。","B"),
         "19":new Equipment4PetItem(19,24,"小末源兽",0,0,false,999999,false,999999,"拥有极快的速度，神职以上形态末炎装备有额外加成效果。","B"),
         "20":new Equipment4PetItem(20,24,"小灵王源兽",0,0,false,999999,false,999999,"拥有强大的生命力，神职冰灵王，传说冰灵王和钻石冰灵王装备有额外加成效果。","B"),
         "21":new Equipment4PetItem(21,24,"小梦源兽",0,0,false,999999,false,999999,"拥有极快的速度，传说以上梦之队身装备有额外加成效果。","B"),
         "22":new Equipment4PetItem(22,24,"小明王源兽",0,0,false,999999,false,999999,"拥有强大的生命力,神职以上光明王装备有额外加成效果","B"),
         "23":new Equipment4PetItem(23,24,"无烬圣龙源兽",0,0,false,999999,false,999999,"拥有强大的魔法能力，神职以上无烬圣龙装备有额外加成效果","B"),
         "24":new Equipment4PetItem(24,24,"小月王源兽",0,0,false,999999,false,999999,"拥有强大的生命力，神职月影王和传说月影王装备有额外加成效果。","B"),
         "25":new Equipment4PetItem(25,24,"次元圣龙源兽",0,0,false,999999,false,999999,"用于强大的魔法能力，神职次元圣龙，传说次元圣龙和神火次元圣龙装备有额外加成效果","B"),
         "26":new Equipment4PetItem(26,24,"通灵师源兽",0,0,false,999999,false,999999,"用于强大的生命力，大多数通灵师装备有额外加成效果","B"),
         "27":new Equipment4PetItem(27,24,"帝一鸣源兽",0,0,false,999999,false,999999,"拥有极快的速度，神职、传说和天启帝一鸣装备有额外加成效果。","B"),
         "28":new Equipment4PetItem(28,24,"超神圣龙源兽",0,0,false,999999,false,999999,"拥有强大的物理攻击能力，超神圣龙和传说超神圣龙装备有额外加成效果","B"),
         "29":new Equipment4PetItem(29,24,"秩序圣龙源兽",0,0,false,999999,false,999999,"拥有极快的速度，传说秩序圣龙装备有额外加成效果。","B"),
         "30":new Equipment4PetItem(30,24,"极源兽",0,0,false,999999,false,999999,"拥有强大的生命力，极装备有额外加成效果。","B"),
         "31":new Equipment4PetItem(31,24,"小蛮王源兽",0,0,false,999999,false,999999,"拥有强大的生命力，神职以上天蛮王和神职以上马超装备有额外加成效果。","B"),
         "32":new Equipment4PetItem(32,24,"诺雅源兽",0,0,false,999999,false,999999,"拥有命元树的效果，诺雅装备可以触发额外加成效果。","B"),
         "33":new Equipment4PetItem(33,24,"时空圣龙源兽",0,0,false,999999,false,999999,"拥有于强大的物理攻击能力，传说暗龙，传说光龙，传说时空龙，天启王者时空龙装备有额外加成效果","B"),
         "34":new Equipment4PetItem(34,24,"神·小梦源兽",0,0,false,999999,false,999999,"拥有极快的速度，传说以上梦之队身装备有额外加成效果。","A"),
         "35":new Equipment4PetItem(35,24,"神·小诺源兽",0,0,false,999999,false,999999,"拥有极快的速度，神职以上诺亚、王者诺亚、亚当、神幻诺亚、天启以上洛世琦装备有额外加成效果。","A"),
         "36":new Equipment4PetItem(36,24,"神·启源兽",0,0,false,999999,false,999999,"拥有极快的速度，启和艾希装备可以触发额外加成效果。","A"),
         "37":new Equipment4PetItem(37,24,"神·无烬圣龙源兽",0,0,false,999999,false,999999,"拥有强大的魔法能力，神职以上无烬圣龙装备有额外加成效果。","A"),
         "38":new Equipment4PetItem(38,24,"神·时空圣龙源兽",0,0,false,999999,false,999999,"拥有强大的物理攻击能力，传说暗龙，传说光龙，传说时空龙，天启王者时空龙装备有额外加成效果","A"),
         "39":new Equipment4PetItem(39,24,"神·阿修源兽",0,0,false,999999,false,999999,"拥有极快的速度，神职以上修尔和王者修尔、传说伊丽莎白、传说是非圣魂和传说修诺装备有额外加成效果。","A"),
         "40":new Equipment4PetItem(40,24,"神·小末源兽",0,0,false,999999,false,999999,"拥有极快的速度，神职以上形态末炎装备有额外加成效果。","A"),
         "41":new Equipment4PetItem(41,24,"神·超神圣龙源兽",0,0,false,999999,false,999999,"拥有强大的物理攻击能力，神职以上超神圣龙装备有额外加成效果","A"),
         "42":new Equipment4PetItem(42,24,"神·通灵师源兽",0,0,false,999999,false,999999,"拥有强大的生命力，伏妖、无敌、女帝、吞天、昆仑、哈雷、毁灭神、不灭、无限未来、昆吾装备有额外加成效果","A"),
         "43":new Equipment4PetItem(43,24,"神·小天源兽",0,0,false,999999,false,999999,"拥有极快的速度，帝释天、水天炎、王者帝释天、蜜西西、维多利亚装备有额外加成效果。","A"),
         "44":new Equipment4PetItem(44,24,"神·造物者源兽",0,0,false,999999,false,999999,"拥有极快的速度，以撒装备有额外加成效果","A"),
         "45":new Equipment4PetItem(45,24,"神·帝一鸣源兽",0,0,false,999999,false,999999,"拥有极快的速度，神职、传说和天启帝一鸣装备有额外加成效果。","A"),
         "46":new Equipment4PetItem(46,24,"神·小炎源兽",0,0,false,999999,false,999999,"拥有强大的生命力，神职以上龙炎、王者龙炎、流离业火·天炎、流离业火·狂天炎、茜茜装备有额外加成效果。","A"),
         "47":new Equipment4PetItem(47,24,"神·次元圣龙源兽",0,0,false,999999,false,999999,"拥有强大的魔法能力，神职次元圣龙，传说次元圣龙和神火次元圣龙装备有额外加成效果","A"),
         "48":new Equipment4PetItem(48,24,"小诺源兽宝宝",0,0,false,999999,false,999999,"小诺生日会专属源兽宝宝，可以增加大量源兽经验","A"),
         "49":new Equipment4PetItem(49,24,"神·小灵王源兽",0,0,false,999999,false,999999,"拥有强大的生命力，神职及神职以上冰灵王装备有额外加成效果。","A"),
         "50":new Equipment4PetItem(50,24,"BOSS克星源兽",0,0,false,999999,false,999999,"拥有强大的生命力，BOSS克星装备有额外加成效果。","A"),
         "51":new Equipment4PetItem(51,24,"神·秩序圣龙源兽",0,0,false,999999,false,999999,"拥有极快的速度，秩序圣龙和无序之神装备有额外加成效果。","A"),
         "52":new Equipment4PetItem(52,24,"神·黄金圣龙源兽",0,0,false,999999,false,999999,"拥有强大的生命力，神职及神职以上黄金圣龙装备有额外加成效果。","A"),
         "53":new Equipment4PetItem(53,24,"神·阿瑞源兽",0,0,false,999999,false,999999,"拥有强大的生命力，神灵阿瑞斯、神职阿瑞斯、王者阿瑞斯，传说阿瑞斯和传说梵瑞装备有额外加成效果。","A"),
         "54":new Equipment4PetItem(54,24,"神·双生圣龙源兽",0,0,false,999999,false,999999,"拥有极快的速度，双生圣龙、拉斐尔、尤列尔、爱灵装备有额外加成效果。","A"),
         "55":new Equipment4PetItem(55,24,"神·小月王源兽",0,0,false,999999,false,999999,"拥有强大的生命力，神职以上月影王装备有额外加成效果。","A"),
         "56":new Equipment4PetItem(56,24,"神·龙尊圣主源兽",0,0,false,999999,false,999999,"拥有命元树的效果，神职以上龙尊圣主装备可以触发额外加成效果。","A"),
         "57":new Equipment4PetItem(57,24,"神·轮回之神源兽",0,0,false,999999,false,999999,"拥有极快的速度，正理、正义装备有额外加成效果","A"),
         "58":new Equipment4PetItem(58,24,"神·小蛮王源兽",0,0,false,999999,false,999999,"拥有极快的速度，神职以上天蛮王和神职以上马超装备有额外加成效果。","A"),
         "59":new Equipment4PetItem(59,24,"神·记忆之神源兽",0,0,false,999999,false,999999,"拥有极快的速度，记忆之神装备有额外加成效果。","A"),
         "60":new Equipment4PetItem(60,24,"神·悟空源兽",0,0,false,999999,false,999999,"拥有极快的速度，神火、神暗、神灵大圣装备有额外加成效果。","A"),
         "61":new Equipment4PetItem(61,24,"神·三国源兽",0,0,false,999999,false,999999,"拥有强大物理攻击能力，神职以上诸葛亮、司马懿和大小乔装备有额外加成效果。","A"),
         "62":new Equipment4PetItem(62,24,"神·诺雅源兽",0,0,false,999999,false,999999,"拥有强大的生命力，传说以上诺雅装备可以触发额外加成效果。","A"),
         "63":new Equipment4PetItem(63,24,"神·圣光飞龙源兽",0,0,false,999999,false,999999,"拥有极快的速度，传说以上圣光飞龙装备可以触发额外加成效果。","A"),
         "64":new Equipment4PetItem(64,24,"神·极源兽",0,0,false,999999,false,999999,"拥有强大的生命力，极装备有额外加成效果。","A"),
         "65":new Equipment4PetItem(65,24,"神·小明王源兽",0,0,false,999999,false,999999,"拥有强大的生命力,神职以上光明王装备有额外加成效果。","A"),
         "66":new Equipment4PetItem(66,24,"神·多洛莉丝源兽",0,0,false,999999,false,999999,"拥有强大的生命力,多洛莉丝装备有额外加成效果。","A"),
         "67":new Equipment4PetItem(67,24,"神·王者圣龙源兽",0,0,false,999999,false,999999,"拥有强大的魔法能力，王者圣龙、龙皇梵天装备有额外加成效果。","A"),
         "68":new Equipment4PetItem(68,24,"神·五神兽源兽",0,0,false,999999,false,999999,"拥有强大的生命力，启元五神兽装备有额外加成效果。","A"),
         "69":new Equipment4PetItem(69,24,"神·双元源兽",0,0,false,999999,false,999999,"拥有极快的速度，元一和元伊装备有额外加成效果。","A"),
         "70":new Equipment4PetItem(70,24,"天使源兽",0,0,false,999999,false,999999,"拥有强大的生命力，传说以上大天使装备有额外加成效果。","A"),
         "71":new Equipment4PetItem(71,24,"神·希望之神源兽",0,0,false,999999,false,999999,"拥有极快的速度，希望之神、神幻希望装备有额外加成效果。","A"),
         "72":new Equipment4PetItem(72,24,"神·小梵源兽",0,0,false,999999,false,999999,"拥有极快的速度，天启以上梵天还可以触发额外加成效果。","A"),
         "73":new Equipment4PetItem(73,24,"神·阿洛伊斯源兽",0,0,false,999999,false,999999,"拥有强大的生命力，阿洛伊斯装备有额外加成效果。","A"),
         "74":new Equipment4PetItem(74,24,"神·造化之神源兽",0,0,false,999999,false,999999,"拥有强大的生命力，弥娅装备有额外加成效果。","A"),
         "75":new Equipment4PetItem(75,24,"神·食梦者源兽",0,0,false,999999,false,999999,"拥有极快的速度，伊桑、梅尔、梅丽装备有触发额外加成效果。","A"),
         "76":new Equipment4PetItem(76,24,"神·不灭者源兽",0,0,false,999999,false,999999,"拥有强大的生命力，巴兰装备有触发额外加成效果。","A"),
         "77":new Equipment4PetItem(77,24,"神·璨境之神源兽",0,0,false,999999,false,999999,"拥有极快的速度，星绛装备有触发额外加成效果。","A"),
         "78":new Equipment4PetItem(78,24,"神·筑梦源兽",0,0,false,999999,false,999999,"拥有极快的速度，筑梦师诺亚装备有触发额外加成效果。","A"),
         "79":new Equipment4PetItem(79,24,"神·终湮神源兽",0,0,false,999999,false,999999,"拥有极快的速度，路因加德及其携从装备有触发额外加成效果。","A"),
         "80":new Equipment4PetItem(80,24,"神·迷魇之主源兽",0,0,false,999999,false,999999,"拥有极快的速度，维蕾塔、塞茜儿装备有触发额外加成效果。","A"),
         "81":new Equipment4PetItem(81,24,"神·奇迹之主源兽",0,0,false,999999,false,999999,"拥有极快的速度，蜜蕊可装备有触发额外加成效果。","A"),
         "82":new Equipment4PetItem(82,24,"十周年源兽宝宝",0,0,false,999999,false,999999,"十周年源兽宝宝，可以增加200点源兽经验","A"),
         "83":new Equipment4PetItem(83,24,"神·雷女源兽",0,0,false,999999,false,999999,"拥有极快的速度，雷女装备有触发额外加成效果。","A"),
         "84":new Equipment4PetItem(84,24,"神·菲娜娜源兽",0,0,false,999999,false,999999,"拥有强大的魔法能力，菲娜娜、伊西多装备有触发额外加成效果。","A"),
         "85":new Equipment4PetItem(85,24,"神·安源兽",0,0,false,999999,false,999999,"拥有强大物理攻击能力，安装备有额外加成效果。","A"),
         "86":new Equipment4PetItem(86,24,"神·异形族源兽",0,0,false,999999,false,999999,"拥有极快的速度，异形族装备有触发额外加成效果。","A"),
         "87":new Equipment4PetItem(87,24,"神·归墟噬神源兽",0,0,false,999999,false,999999,"拥有极快的速度，薄伽丘、阿特拉斯装备有触发额外加成效果。","A"),
         "88":new Equipment4PetItem(88,24,"神·卡雅公主源兽",0,0,false,999999,false,999999,"拥有极快的速度，卡雅装备有触发额外加成效果。","A"),
         "89":new Equipment4PetItem(89,24,"神·盖西瑞源兽",0,0,false,999999,false,999999,"拥有强大的生命力，盖西瑞装备有触发额外加成效果。","A"),
         "90":new Equipment4PetItem(90,24,"神·黛安娜源兽",0,0,false,999999,false,999999,"拥有极快的速度，黛安娜装备有触发额外加成效果。","A"),
         "91":new Equipment4PetItem(91,24,"神·璨金之王源兽",0,0,false,999999,false,999999,"拥有极快的速度，璨金之王装备有触发额外加成效果。","A"),
         "92":new Equipment4PetItem(92,24,"神·但丁源兽",0,0,false,999999,false,999999,"拥有强大的生命力，但丁装备有触发额外加成效果。","A"),
         "93":new Equipment4PetItem(93,24,"神·天使源兽",0,0,false,999999,false,999999,"拥有强大的生命力，大天使装备有触发额外加成效果。","A"),
         "94":new Equipment4PetItem(94,24,"神·运势源兽",0,0,false,999999,false,999999,"仅用于神运及以上的指定精灵的源兽神觉升阶","A"),
         "95":new Equipment4PetItem(95,24,"神·星座源兽",0,0,false,999999,false,999999,"仅用于神运及以上的指定精灵的源兽神觉升阶","A"),
         "96":new Equipment4PetItem(96,24,"神·命运神源兽",0,0,false,999999,false,999999,"仅用于神运及以上的指定精灵的源兽神觉升阶","A"),
         "97":new Equipment4PetItem(97,24,"神·乐律之神源兽",0,0,false,999999,false,999999,"仅用于神运及以上的指定精灵的源兽神觉升阶","A"),
         "98":new Equipment4PetItem(98,24,"神·尼莫妮源兽",0,0,false,999999,false,999999,"仅用于神运及以上的指定精灵的源兽神觉升阶","A"),
         "99":new Equipment4PetItem(99,24,"神·希罗德源兽",0,0,false,999999,false,999999,"仅用于神运及以上的指定精灵的源兽神觉升阶","A"),
         "100":new Equipment4PetItem(100,24,"神·亚咪源兽",0,0,false,999999,false,999999,"仅用于神运及以上的指定精灵的源兽神觉升阶","A"),
         "101":new Equipment4PetItem(101,24,"神·虚构之神源兽",0,0,false,999999,false,999999,"仅用于神运及以上的指定精灵的源兽神觉升阶","A"),
         "102":new Equipment4PetItem(102,24,"神·勇者小队源兽",0,0,false,999999,false,999999,"仅用于神运及以上的指定精灵的源兽神觉升阶","A"),
         "103":new Equipment4PetItem(103,24,"神·不灭末日源兽",0,0,false,999999,false,999999,"仅用于神运及以上的指定精灵的源兽神觉升阶","A"),
         "104":new Equipment4PetItem(104,24,"神·光耀源兽",0,0,false,999999,false,999999,"仅用于神运及以上的指定精灵的源兽神觉升阶","A"),
         "105":new Equipment4PetItem(105,24,"神·死令源兽",0,0,false,999999,false,999999,"仅用于神运及以上的指定精灵的源兽神觉升阶","A"),
         "106":new Equipment4PetItem(106,24,"神·瑟柏娜源兽",0,0,false,999999,false,999999,"仅用于神运及以上的指定精灵的源兽神觉升阶","A"),
         "107":new Equipment4PetItem(107,24,"神·战神源兽",0,0,false,999999,false,999999,"仅用于神运及以上的指定精灵的源兽神觉升阶","A"),
         "108":new Equipment4PetItem(108,24,"神·戒神小队源兽",0,0,false,999999,false,999999,"仅用于神运及以上的指定精灵的源兽神觉升阶","A"),
         "109":new Equipment4PetItem(109,24,"神·铠甲勇士源兽",0,0,false,999999,false,999999,"仅用于神运及以上的指定精灵的源兽神觉升阶","A"),
         "110":new Equipment4PetItem(110,24,"神·乐蒂源兽",0,0,false,999999,false,999999,"仅用于神运及以上的指定精灵的源兽神觉升阶","A"),
         "111":new Equipment4PetItem(111,24,"神·七虹御龙源兽",0,0,false,999999,false,999999,"仅用于神运及以上的指定精灵的源兽神觉升阶","A"),
         "112":new Equipment4PetItem(112,24,"神·斐希司源兽",0,0,false,999999,false,999999,"仅用于神运及以上的指定精灵的源兽神觉升阶","A"),
         "113":new Equipment4PetItem(113,24,"神·解神源兽",0,0,false,999999,false,999999,"仅用于神运及以上的指定精灵的源兽神觉升阶","A"),
         "114":new Equipment4PetItem(114,24,"神·薇斯佩拉源兽",0,0,false,999999,false,999999,"仅用于神运及以上的指定精灵的源兽神觉升阶","A"),
         "115":new Equipment4PetItem(115,24,"神·果宝特攻源兽",0,0,false,999999,false,999999,"仅用于神运及以上的指定精灵的源兽神觉升阶","A"),
         "116":new Equipment4PetItem(116,24,"神·敖九源兽",0,0,false,999999,false,999999,"仅用于神运及以上的指定精灵的源兽神觉升阶","A"),
         "117":new Equipment4PetItem(117,24,"神·修伯里斯源兽",0,0,false,999999,false,999999,"仅用于神运及以上的指定精灵的源兽神觉升阶","A")
      };
      
      public function Equipment4PetItemService()
      {
         super();
      }
      
      public function getEquipment4PetItemById(param1:int) : Equipment4PetItem
      {
         return this.getMaterialById(param1) as Equipment4PetItem;
      }
      
      override public function init() : void
      {
         this.initItems();
         this.initMyItems();
      }
      
      private function initItems() : void
      {
         this.materialsMap = data;
      }
      
      private function initMyItems() : void
      {
         var _loc3_:Object = null;
         var _loc4_:int = 0;
         var _loc5_:int = 0;
         var _loc6_:int = 0;
         var _loc7_:Material = null;
         var _loc8_:UserMaterial = null;
         var _loc1_:IGetMaterialDataService = ServiceContainer.getService(IGetMaterialDataService) as IGetMaterialDataService;
         var _loc2_:Array = _loc1_.getMaterialData(MaterialTypes.EQUIPMENT4PET_ITEM) as Array;
         for each(_loc3_ in _loc2_)
         {
            _loc4_ = int(_loc3_.i);
            _loc5_ = int(_loc3_.n);
            _loc6_ = int(_loc3_.uq);
            _loc7_ = this.getMaterialById(_loc4_);
            if(_loc7_ == null)
            {
               throw new Error("没有 " + _loc4_);
            }
            _loc8_ = new UserMaterial(_loc7_,this.materialType,_loc5_,_loc6_);
            this.addMyMaterial(_loc8_);
         }
         this.onInited();
      }
      
      override public function get materialType() : int
      {
         return MaterialTypes.EQUIPMENT4PET_ITEM;
      }
      
      override public function getNewUserMaterial(param1:int, param2:int, param3:int) : UserMaterial
      {
         var _loc4_:Material = this.getMaterialById(param1);
         if(_loc4_ == null)
         {
            throw new Error("invalidate material id:" + param1);
         }
         return new UserMaterial(_loc4_,this.materialType,param2,param3);
      }
      
      override public function getView(param1:int, param2:int = 0, param3:int = 0, param4:Boolean = true, param5:ApplicationDomain = null) : MaterialViewContainer
      {
         return this.getIconByIdAndType(param1,param2,param3,param4,param5);
      }
      
      public function getIconByIdAndType(param1:int, param2:int = 0, param3:int = 0, param4:Boolean = true, param5:ApplicationDomain = null, param6:int = 0, param7:int = 1) : MaterialViewContainer
      {
         var onGetView:Function;
         var viewCreator:Equipment4petItemViewCreator;
         var typeStr:String;
         var levelStr:String;
         var materialId:int = param1;
         var width:int = param2;
         var height:int = param3;
         var autoLoad:Boolean = param4;
         var domain:ApplicationDomain = param5;
         var type:int = param6;
         var level:int = param7;
         if(materialId <= 0 && Boolean(ActUtil.isDebug()))
         {
            throw new Error("[getIconByIdAndType] equipment4pet id outside! --->id:" + materialId);
         }
         onGetView = function(param1:MaterialViewContainer):*
         {
            DisplayUtil.scaleDisplay(param1,width,height,true);
            this.onGetView(materialId,param1);
         };
         viewCreator = new Equipment4petItemViewCreator();
         viewCreator.viewPrefix = PREFIX_CLS;
         typeStr = TYPE_ARR[type];
         levelStr = LEVEL_ARR[level - 1];
         viewCreator.viewPrefix = PREFIX_CLS + "_" + levelStr + "_" + typeStr;
         viewCreator.viewUrl = "equipment4petresver2/equipment4pet";
         return viewCreator.getView(materialId,onGetView,this,0,0,autoLoad,domain);
      }
      
      override public function getView2D(param1:int, param2:Function, param3:*, param4:ApplicationDomain) : DisplayObject
      {
         if(param1 <= 0 && Boolean(ActUtil.isDebug()))
         {
            throw new Error("[getView2D] equipment4pet id outside! --->id:" + param1);
         }
         var _loc5_:Equipment4petItemViewCreator = new Equipment4petItemViewCreator();
         var _loc6_:String = TYPE_ARR[2];
         var _loc7_:String = LEVEL_ARR[0];
         _loc5_.viewPrefix = PREFIX_CLS + "_" + _loc7_ + "_" + _loc6_;
         _loc5_.viewUrl = "equipment4petresver2/equipment4pet";
         return _loc5_.getView2D(param1,param2,param3,param4);
      }
      
      override public function setView(param1:Sprite, param2:int, param3:ApplicationDomain = null, param4:Object = null) : void
      {
         var viewCreator:Equipment4petItemViewCreator;
         var typeStr:String = null;
         var levelStr:String = null;
         var container:Sprite = param1;
         var materialId:int = param2;
         var domain:ApplicationDomain = param3;
         var extraParams:Object = param4;
         if(materialId <= 0 && Boolean(ActUtil.isDebug()))
         {
            throw new Error("[setView] equipment4pet id outside! --->id:" + materialId);
         }
         viewCreator = new Equipment4petItemViewCreator();
         viewCreator.viewPrefix = PREFIX_CLS;
         if(Boolean(extraParams))
         {
            if(extraParams is Array)
            {
               typeStr = extraParams[0] && TYPE_ARR[extraParams[0]];
               levelStr = extraParams[1] && LEVEL_ARR[extraParams[1] - 1];
            }
            else
            {
               typeStr = extraParams["type"] && TYPE_ARR[extraParams["type"]];
               levelStr = extraParams["level"] && LEVEL_ARR[extraParams["level"] - 1];
            }
         }
         typeStr = typeStr == null ? TYPE_ARR[0] : typeStr;
         levelStr = levelStr == null ? LEVEL_ARR[0] : levelStr;
         viewCreator.viewPrefix = PREFIX_CLS + "_" + levelStr + "_" + typeStr;
         viewCreator.viewUrl = "equipment4petresver2/equipment4pet";
         viewCreator.setView(container,materialId,function(param1:MaterialViewContainer):void
         {
            switch(typeStr)
            {
               case "circle":
                  param1.scaleX = param1.scaleY = ICON_STANDARD_SIZE / 64;
                  param1.x = ICON_STANDARD_SIZE / 2;
                  param1.y = ICON_STANDARD_SIZE / 2;
                  break;
               case "square":
                  param1.scaleX = param1.scaleY = ICON_STANDARD_SIZE / 100;
                  param1.x = ICON_STANDARD_SIZE / 2;
                  param1.y = ICON_STANDARD_SIZE / 2;
                  break;
               case "big":
                  param1.scaleX = param1.scaleY = Math.min(ICON_STANDARD_SIZE / 123.4,ICON_STANDARD_SIZE / 100);
                  param1.y = ICON_STANDARD_SIZE;
                  param1.x = ICON_STANDARD_SIZE / 2;
            }
         },this,domain);
      }
   }
}

