// LATER: decompiled from the live material_materialservice.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.material.stargod
{
   import flash.display.DisplayObject;
   import flash.display.Sprite;
   import flash.system.ApplicationDomain;
   import flash.utils.Dictionary;
   import mmo.interfaces.ServiceContainer;
   import mmo.interfaces.material.AbstractMaterialService;
   import mmo.interfaces.material.IGetMaterialDataService;
   import mmo.interfaces.material.Material;
   import mmo.interfaces.material.MaterialTypes;
   import mmo.interfaces.material.MaterialViewContainer;
   import mmo.interfaces.material.UserMaterial;
   import mmo.interfaces.material.stargod.IStarGodItemService;
   import mmo.interfaces.material.stargod.StarGodItem;
   import mmo.interfaces.material.stargod.StarGodType;
   import mmo.interfaces.material.stargod.UserStarGodItem;
   import mmo.interfaces.pet.data.PetAttackType;
   import mmo.interfaces.pet.data.PetJob;
   
   public class StarGodItemService extends AbstractMaterialService implements IStarGodItemService
   {
      
      private static const data:Object = {
         "1":new StarGodItem(1,138,"小碎片",0,0,false,999999,false,999999,"卖出可获得100金币",99,0,false,"D"),
         "2":new StarGodItem(2,138,"中碎片",0,0,false,999999,false,999999,"卖出可获得120金币",99,0,false,"D"),
         "3":new StarGodItem(3,138,"大碎片",0,0,false,999999,false,999999,"卖出可获得200金币",99,0,false,"D"),
         "4":new StarGodItem(4,138,"战星",0,0,false,999999,false,999999,"战星，增加物攻值",1,2,false,"D"),
         "5":new StarGodItem(5,138,"魔星",0,0,false,999999,false,999999,"魔星，增加魔攻值",2,2,false,"D"),
         "6":new StarGodItem(6,138,"星星之火",0,0,false,999999,false,999999,"星星之火，增加超攻值",3,2,false,"D"),
         "7":new StarGodItem(7,138,"勇气",0,0,false,999999,false,999999,"           ",4,3,false,"C"),
         "8":new StarGodItem(8,138,"我闪",0,0,false,999999,false,999999,"我闪，增加闪避率",8,3,false,"C"),
         "9":new StarGodItem(9,138,"瞄准",0,0,false,999999,false,999999,"瞄准，增加命中率",6,3,false,"C"),
         "10":new StarGodItem(10,138,"护体",0,0,false,999999,false,999999,"护体，增加格挡率",9,3,false,"C"),
         "11":new StarGodItem(11,138,"开奖冠军",0,0,false,999999,false,999999,"开奖冠军，增加暴击率",7,3,false,"C"),
         "12":new StarGodItem(12,138,"战将",0,0,false,999999,false,999999,"战将，增加物攻值",1,3,false,"C"),
         "13":new StarGodItem(13,138,"魔将",0,0,false,999999,false,999999,"魔将，增加魔攻值",2,3,false,"C"),
         "14":new StarGodItem(14,138,"星罗棋布",0,0,false,999999,false,999999,"星罗棋布，增加超攻值",3,3,false,"C"),
         "15":new StarGodItem(15,138,"神盾",0,0,false,999999,false,999999,"神盾，增加物防值",10,3,false,"C"),
         "16":new StarGodItem(16,138,"结界",0,0,false,999999,false,999999,"结界，增加魔防值",11,3,false,"C"),
         "17":new StarGodItem(17,138,"绝对防御",0,0,false,999999,false,999999,"绝对防御，增加超防值",12,3,false,"C"),
         "18":new StarGodItem(18,138,"长生诀",0,0,false,999999,false,999999,"长生诀，增加生命值",5,4,false,"B"),
         "19":new StarGodItem(19,138,"荧光闪烁",0,0,false,999999,false,999999,"荧光闪烁，增加闪避率",8,4,false,"B"),
         "20":new StarGodItem(20,138,"百发百中",0,0,false,999999,false,999999,"百发百中，增加命中率",6,4,false,"B"),
         "21":new StarGodItem(21,138,"霸体",0,0,false,999999,false,999999,"霸体，增加格挡率",9,4,false,"B"),
         "22":new StarGodItem(22,138,"幸运到爆",0,0,false,999999,false,999999,"幸运到爆，增加暴击率",7,4,false,"B"),
         "23":new StarGodItem(23,138,"战圣",0,0,false,999999,false,999999,"战圣，增加物攻值",1,4,false,"B"),
         "24":new StarGodItem(24,138,"魔皇",0,0,false,999999,false,999999,"魔皇，增加魔攻值",2,4,false,"B"),
         "25":new StarGodItem(25,138,"星月辉煌",0,0,false,999999,false,999999,"星月辉煌，增加超攻值",3,4,false,"B"),
         "26":new StarGodItem(26,138,"霸气",0,0,false,999999,false,999999,"霸气，增加起始气势值",4,4,false,"B"),
         "27":new StarGodItem(27,138,"破尽天下",0,0,false,999999,false,999999,"破尽天下，减少对手格挡率",13,4,false,"B"),
         "29":new StarGodItem(29,138,"永恒传说",0,0,false,999999,false,999999,"永恒传说，增加生命值",5,5,false,"A"),
         "30":new StarGodItem(30,138,"战神",0,0,false,999999,false,999999,"战神，增加物攻值",1,5,false,"A"),
         "31":new StarGodItem(31,138,"魔神",0,0,false,999999,false,999999,"魔神，增加魔攻值",2,5,false,"A"),
         "32":new StarGodItem(32,138,"无双",0,0,false,999999,false,999999,"无双，增加超攻值",3,5,false,"A"),
         "33":new StarGodItem(33,138,"命中注定",0,0,false,999999,false,999999,"命中注定，增加命中率和[抵抗之力]",6,5,false,"A"),
         "34":new StarGodItem(34,138,"天神霸体",0,0,false,999999,false,999999,"天神霸体，增加格挡率",9,5,false,"A"),
         "35":new StarGodItem(35,138,"神隐",0,0,false,999999,false,999999,"神隐，增加闪避率和[强化之力]",8,5,false,"A"),
         "37":new StarGodItem(37,138,"不朽神盾",0,0,false,999999,false,999999,"不朽神盾，增加物防值",10,4,false,"B"),
         "38":new StarGodItem(38,138,"禁忌领域",0,0,false,999999,false,999999,"禁忌领域，增加魔防值",11,4,false,"B"),
         "39":new StarGodItem(39,138,"无敌防御",0,0,false,999999,false,999999,"无敌防御，增加超防值",12,4,false,"B"),
         "40":new StarGodItem(40,138,"刚武不屈",0,0,false,999999,false,999999,"刚武不屈，增加防暴率",14,4,false,"B"),
         "41":new StarGodItem(41,138,"迷你星元",0,0,false,999999,false,999999,"迷你星元，可分解成20微灵星元",98,1,false,"D"),
         "42":new StarGodItem(42,138,"小星元",0,0,false,999999,false,999999,"小星元，可分解成100微灵星元",98,1,false,"D"),
         "43":new StarGodItem(43,138,"大星元",0,0,false,999999,false,999999,"大星元，可分解成500微灵星元",98,1,false,"D"),
         "44":new StarGodItem(44,138,"无敌星元",0,0,false,999999,false,999999,"无敌星元，可分解成3840微灵星元",98,1,false,"D"),
         "45":new StarGodItem(45,138,"人品大帝",0,0,false,999999,false,999999,"人品大帝，增加暴击率",7,5,false,"A"),
         "46":new StarGodItem(46,138,"天金神盾",0,0,false,999999,false,999999,"天金神盾，增加物防值",10,5,false,"A"),
         "47":new StarGodItem(47,138,"封印空间",0,0,false,999999,false,999999,"封印空间，增加魔防值",11,5,false,"A"),
         "48":new StarGodItem(48,138,"神兵护体",0,0,false,999999,false,999999,"神兵护体，增加超防值",12,5,false,"A"),
         "49":new StarGodItem(49,138,"泰坦之躯",0,0,false,999999,false,999999,"泰坦之躯，增加防暴率",14,5,false,"A"),
         "50":new StarGodItem(50,138,"周年满级星元",0,0,false,999999,false,999999,"周年满级星元",98,1,false,"D"),
         "51":new StarGodItem(51,138,"气吞山河",0,0,false,999999,false,999999,"气吞山河，增加起始气势值",4,5,false,"A"),
         "52":new StarGodItem(52,138,"斗破苍穹",0,0,false,999999,false,999999,"斗破苍穹，增加破击率",13,5,false,"A"),
         "53":new StarGodItem(53,138,"魔魂",0,0,false,999999,false,999999,"魔魂，增加魔攻值",2,5,false,"A"),
         "54":new StarGodItem(54,138,"命魂",0,0,false,999999,false,999999,"命魂，增加生命值",5,5,false,"A"),
         "55":new StarGodItem(55,138,"魔印",0,0,false,999999,false,999999,"魔印，增加魔防值",11,5,false,"A"),
         "56":new StarGodItem(56,138,"战魂",0,0,false,999999,false,999999,"战魂，增加物攻值",1,5,false,"A"),
         "57":new StarGodItem(57,138,"战印",0,0,false,999999,false,999999,"战印，增加物防值",10,5,false,"A"),
         "58":new StarGodItem(58,138,"超级星元",0,0,false,999999,false,999999,"超级星元，可分解成11520微灵星元",98,1,false,"D"),
         "59":new StarGodItem(59,138,"圣魂",0,0,false,999999,false,999999,"圣魂，增加超攻值",3,5,false,"A"),
         "60":new StarGodItem(60,138,"圣印",0,0,false,999999,false,999999,"圣印，增加超防值",12,5,false,"A"),
         "61":new StarGodItem(61,138,"圣战魂",0,0,false,999999,false,999999,"圣战魂，增加超物攻值和物攻值",16,5,false,"A"),
         "62":new StarGodItem(62,138,"圣魔魂",0,0,false,999999,false,999999,"圣魔魂，增加超魔攻值和魔攻值",17,5,false,"A"),
         "63":new StarGodItem(63,138,"圣战印",0,0,false,999999,false,999999,"圣战印，增加超物防值和物防值",18,5,false,"A"),
         "64":new StarGodItem(64,138,"圣魔印",0,0,false,999999,false,999999,"圣魔印，增加超魔防值和魔防值",19,5,false,"A"),
         "65":new StarGodItem(65,138,"神圣魔魂",0,0,false,999999,false,999999,"神圣魔魂，增加超魔攻值和魔攻值",17,6,false,"S"),
         "66":new StarGodItem(66,138,"气贯星河",0,0,false,999999,false,999999,"气贯星河，增加起始气势值",4,6,false,"S"),
         "67":new StarGodItem(67,138,"有如神助",0,0,false,999999,false,999999,"有如神助，增加暴击率",7,6,false,"S"),
         "68":new StarGodItem(68,138,"顺应天命",0,0,false,999999,false,999999,"顺应天命，增加命中率和[抵抗之力]",6,6,false,"S"),
         "69":new StarGodItem(69,138,"天煞孤星",0,0,false,999999,false,999999,"天煞孤星，降低目标对手气势",20,6,false,"S"),
         "70":new StarGodItem(70,138,"神圣命魂",0,0,false,999999,false,999999,"神圣命魂，增加生命值",5,6,false,"S"),
         "71":new StarGodItem(71,138,"神圣战魂",0,0,false,999999,false,999999,"神圣战魂，增加超物攻值和物攻值",16,6,false,"S"),
         "72":new StarGodItem(72,138,"凌波微步",0,0,false,999999,false,999999,"凌波微步，增加闪避率和[强化之力]",8,6,false,"S"),
         "73":new StarGodItem(73,138,"神圣守护",0,0,false,999999,false,999999,"神圣守护，降低受到的任何伤害",21,6,false,"S"),
         "74":new StarGodItem(74,138,"神罡霸体",0,0,false,999999,false,999999,"神罡霸体，增加格挡率",9,6,false,"S"),
         "75":new StarGodItem(75,138,"诛天破日",0,0,false,999999,false,999999,"诛天破日，增加破击率",13,6,false,"S"),
         "76":new StarGodItem(76,138,"戍御圣躯",0,0,false,999999,false,999999,"戍御圣躯，增加防暴率",14,6,false,"S"),
         "77":new StarGodItem(77,138,"弑戮无赦",0,0,false,999999,false,999999,"弑戮无赦，增加攻击伤害",22,6,false,"S"),
         "78":new StarGodItem(78,138,"千杀破云",0,0,false,999999,false,999999,"千杀破云，增加全属性与生命值",23,6,false,"S"),
         "79":new StarGodItem(79,138,"万变金星",0,0,false,999999,false,999999,"万变金星，变成任意金色星神，只能装备在万变格",24,5,false,"A"),
         "80":new StarGodItem(80,138,"万变红星",0,0,false,999999,false,999999,"万变红星，变成任意红色星神，只能装备在万变格",25,6,false,"S"),
         "81":new StarGodItem(81,138,"乘胜追击",0,0,false,999999,false,999999,"乘胜追击，触发条件后，增加大量暴击率",26,6,true,"S"),
         "83":new StarGodItem(83,138,"勇者星元",0,0,false,999999,false,999999,"勇者星元，可分解成5000微灵星元",98,1,false,"D"),
         "84":new StarGodItem(84,138,"福虎佑灵",0,0,false,999999,false,999999,"福虎佑灵，首次受到攻击时提升大量超物防超魔防",27,6,true,"S"),
         "85":new StarGodItem(85,138,"圣战魔印",0,0,false,999999,false,999999,"圣战魔印，增加超物防值和超魔防值",27,5,false,"A"),
         "86":new StarGodItem(86,138,"守御圣印",0,0,false,999999,false,999999,"守御圣印，增加超物防值和超魔防值",27,6,true,"S"),
         "87":new StarGodItem(87,138,"诛敌不息",0,0,false,999999,false,999999,"诛敌不息，增加攻击伤害",22,5,false,"A"),
         "88":new StarGodItem(88,138,"连打逐风",0,0,false,999999,false,999999,"连打逐风，增加全属性与生命值",23,5,false,"A"),
         "89":new StarGodItem(89,138,"反守为攻",0,0,false,999999,false,999999,"反守为攻，降低双防，少量提升暴击命中破击[抵抗之力]，并随等级提升双攻",28,6,false,"S"),
         "90":new StarGodItem(90,138,"微灵星元",0,0,false,999999,false,999999,"微灵星元，用于给星神槽升级",97,1,false,"D10000C50000B200000A"),
         "91":new StarGodItem(91,138,"皇威破军",0,0,false,999999,false,999999,"皇威破军，增加暴击伤害倍率",15,5,false,"A"),
         "92":new StarGodItem(92,138,"神怒裂穹",0,0,false,999999,false,999999,"神怒裂穹，增加暴击伤害倍率",15,6,true,"S")
      };
      
      private static const type:Object = {
         "1":new StarGodType(1,"物攻与超物攻",1,jobIds(PetAttackType.MAGIC,PetAttackType.SUPER_MAGIC)),
         "2":new StarGodType(2,"魔攻与超魔攻",2,jobIds(PetAttackType.PHYSICS,PetAttackType.SUPER_PHYSICS)),
         "3":new StarGodType(3,"超杀攻击",99,jobIds(PetAttackType.SUPER_PHYSICS,PetAttackType.SUPER_MAGIC)),
         "4":new StarGodType(4,"起始气势",99,[]),
         "5":new StarGodType(5,"生命",99,[]),
         "6":new StarGodType(6,"命中",99,[]),
         "7":new StarGodType(7,"暴击",99,[]),
         "8":new StarGodType(8,"闪避",99,[]),
         "9":new StarGodType(9,"格挡",99,[]),
         "10":new StarGodType(10,"物防与超物防",99,[]),
         "11":new StarGodType(11,"魔防与超魔防",99,[]),
         "12":new StarGodType(12,"超防",99,[]),
         "13":new StarGodType(13,"降低对手格挡",99,[]),
         "14":new StarGodType(14,"降低被暴击几率",99,[]),
         "15":new StarGodType(15,"暴击伤害",99,[]),
         "16":new StarGodType(16,"超物攻与物攻",3,jobIds(PetAttackType.MAGIC,PetAttackType.SUPER_MAGIC)),
         "17":new StarGodType(17,"超魔攻与魔攻",4,jobIds(PetAttackType.PHYSICS,PetAttackType.SUPER_PHYSICS)),
         "18":new StarGodType(18,"超物防与物防",99,[]),
         "19":new StarGodType(19,"超魔防与魔防",99,[]),
         "20":new StarGodType(20,"技能型",99,[]),
         "21":new StarGodType(21,"受伤降低",99,[]),
         "22":new StarGodType(22,"攻击伤害",99,[]),
         "23":new StarGodType(23,"全属性",99,[]),
         "24":new StarGodType(24,"万变金星",99,[]),
         "25":new StarGodType(25,"万变红星",99,[]),
         "26":new StarGodType(26,"乘胜追击",99,[]),
         "27":new StarGodType(27,"超物防超魔防",99,jobIds(PetAttackType.PHYSICS,PetAttackType.MAGIC)),
         "28":new StarGodType(28,"属性转换",99,[]),
         "99":new StarGodType(99,"碎片",99,[]),
         "98":new StarGodType(98,"星元",99,[]),
         "97":new StarGodType(97,"星神经验",99,[])
      };
      
      private static var _INIT_GOLD_STARGOD_ARR:Array = [];
      
      private static var _INIT_RED_STARGOD_ARR:Array = [];
      
      private static var _INIT_RED_STARGOD_ARR_LIMITED:Array = [];
      
      private static const BEFORE_GOD_JOB_PET_STARGOD_IDS_ARR:Array = [29,30,31,32,46,47,48,53,55,56,57,59,60];
      
      private static var _INIT_GOD_JOB_PET_STARGOD_ARR:Array = [];
      
      private var nameToItem:Dictionary;
      
      public function StarGodItemService()
      {
         super();
      }
      
      private static function jobIds(... rest) : Array
      {
         var _loc3_:PetAttackType = null;
         var _loc4_:PetJob = null;
         var _loc2_:Array = [];
         for each(_loc3_ in rest)
         {
            for each(_loc4_ in PetJob.valuesOfAttackType(_loc3_))
            {
               if(_loc4_ != PetJob.WORLD_BOSS && _loc4_ != PetJob.GOD_BOSS)
               {
                  _loc2_.push(_loc4_.id);
               }
            }
         }
         return _loc2_;
      }
      
      public function get GOLD_STARGOD_IDS() : Array
      {
         var _loc1_:StarGodItem = null;
         if(_INIT_GOLD_STARGOD_ARR.length == 0)
         {
            _INIT_GOLD_STARGOD_ARR = [];
            for each(_loc1_ in data)
            {
               if(_loc1_.quality == StarGodItem.QUALITY_STAR_GOD_GOLD)
               {
                  _INIT_GOLD_STARGOD_ARR.push(_loc1_.id);
               }
            }
            return _INIT_GOLD_STARGOD_ARR.concat();
         }
         return _INIT_GOLD_STARGOD_ARR.concat();
      }
      
      public function get RED_STARGOD_IDS() : Array
      {
         var _loc1_:StarGodItem = null;
         if(_INIT_RED_STARGOD_ARR.length == 0)
         {
            _INIT_RED_STARGOD_ARR = [];
            for each(_loc1_ in data)
            {
               if(_loc1_.quality == StarGodItem.QUALITY_STAR_GOD_RED)
               {
                  if(!_loc1_.limited)
                  {
                     _INIT_RED_STARGOD_ARR.push(_loc1_.id);
                  }
               }
            }
            return _INIT_RED_STARGOD_ARR.concat();
         }
         return _INIT_RED_STARGOD_ARR.concat();
      }
      
      public function get RED_STARGOD_LIMITED_IDS() : Array
      {
         var _loc1_:StarGodItem = null;
         if(_INIT_RED_STARGOD_ARR_LIMITED.length == 0)
         {
            _INIT_RED_STARGOD_ARR_LIMITED = [];
            for each(_loc1_ in data)
            {
               if(_loc1_.quality == StarGodItem.QUALITY_STAR_GOD_RED)
               {
                  if(_loc1_.limited)
                  {
                     _INIT_RED_STARGOD_ARR_LIMITED.push(_loc1_.id);
                  }
               }
            }
            return _INIT_RED_STARGOD_ARR_LIMITED.concat();
         }
         return _INIT_RED_STARGOD_ARR_LIMITED.concat();
      }
      
      public function get GOD_JOB_PET_STARGOD_IDS() : Array
      {
         var _loc1_:StarGodItem = null;
         if(_INIT_GOD_JOB_PET_STARGOD_ARR.length == 0)
         {
            _INIT_GOD_JOB_PET_STARGOD_ARR = [];
            for each(_loc1_ in data)
            {
               if(_loc1_.quality == StarGodItem.QUALITY_STAR_GOD_GOLD)
               {
                  if(BEFORE_GOD_JOB_PET_STARGOD_IDS_ARR.indexOf(_loc1_.id) == -1)
                  {
                     _INIT_GOD_JOB_PET_STARGOD_ARR.push(_loc1_.id);
                  }
               }
            }
            return _INIT_GOD_JOB_PET_STARGOD_ARR.concat();
         }
         return _INIT_GOD_JOB_PET_STARGOD_ARR.concat();
      }
      
      private function initNameToItem() : void
      {
         var _loc1_:StarGodItem = null;
         this.nameToItem = new Dictionary();
         for each(_loc1_ in data)
         {
            this.nameToItem[_loc1_.name] = _loc1_;
         }
      }
      
      public function getStarGodTypeData() : Object
      {
         return type;
      }
      
      public function getStarGodItemByName(param1:String) : StarGodItem
      {
         if(this.nameToItem == null)
         {
            this.initNameToItem();
         }
         return this.nameToItem[param1];
      }
      
      public function getStarGodItemById(param1:int) : StarGodItem
      {
         return this.getMaterialById(param1) as StarGodItem;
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
         var _loc6_:Material = null;
         var _loc7_:UserStarGodItem = null;
         var _loc1_:IGetMaterialDataService = ServiceContainer.getService(IGetMaterialDataService) as IGetMaterialDataService;
         var _loc2_:Array = _loc1_.getMaterialData(MaterialTypes.TYPE_STARGOD_NEW) as Array;
         for each(_loc3_ in _loc2_)
         {
            _loc4_ = int(_loc3_.i);
            _loc5_ = int(_loc3_.n);
            _loc6_ = this.getMaterialById(_loc4_);
            if(_loc6_ == null)
            {
               throw new Error("没有 " + _loc4_);
            }
            _loc7_ = new UserStarGodItem(_loc6_,_loc5_);
            this.addMyMaterial(_loc7_);
         }
         this.onInited();
      }
      
      override public function get materialType() : int
      {
         return MaterialTypes.TYPE_STARGOD_NEW;
      }
      
      override public function getNewUserMaterial(param1:int, param2:int, param3:int) : UserMaterial
      {
         var _loc4_:Material = this.getMaterialById(param1);
         if(_loc4_ == null)
         {
            throw new Error("invalidate material id:" + param1);
         }
         return new UserStarGodItem(_loc4_,param2);
      }
      
      public function getMyItemById(param1:int) : UserStarGodItem
      {
         return this.getMyMaterialById(param1) as UserStarGodItem;
      }
      
      public function getMyItemQuantityById(param1:int) : int
      {
         var _loc2_:UserStarGodItem = this.getMyItemById(param1);
         if(_loc2_ == null)
         {
            return 0;
         }
         return _loc2_.quantity;
      }
      
      override public function getView(param1:int, param2:int = 0, param3:int = 0, param4:Boolean = true, param5:ApplicationDomain = null) : MaterialViewContainer
      {
         var materialId:int = param1;
         var width:int = param2;
         var height:int = param3;
         var autoLoad:Boolean = param4;
         var domain:ApplicationDomain = param5;
         var onGetView:Function = function(param1:MaterialViewContainer):*
         {
            this.onGetView(materialId,param1);
         };
         var viewCreator:StarGodCreator = new StarGodCreator();
         return viewCreator.getView(materialId,onGetView,this,width,height,autoLoad,domain);
      }
      
      override public function getView2D(param1:int, param2:Function, param3:*, param4:ApplicationDomain) : DisplayObject
      {
         var _loc5_:StarGodCreator = new StarGodCreator();
         return _loc5_.getView2D(param1,param2,param3,param4);
      }
      
      override public function setView(param1:Sprite, param2:int, param3:ApplicationDomain = null, param4:Object = null) : void
      {
         var container:Sprite = param1;
         var materialId:int = param2;
         var domain:ApplicationDomain = param3;
         var extraParams:Object = param4;
         var viewCreator:StarGodCreator = new StarGodCreator();
         viewCreator.setView(container,materialId,function(param1:MaterialViewContainer):void
         {
            var _loc2_:Number = Math.max(param1.width,param1.height);
            param1.scaleX = param1.scaleY = ICON_STANDARD_SIZE / _loc2_;
            param1.x = ICON_STANDARD_SIZE / 2;
            param1.y = ICON_STANDARD_SIZE / 2;
         },this,domain);
      }
   }
}

