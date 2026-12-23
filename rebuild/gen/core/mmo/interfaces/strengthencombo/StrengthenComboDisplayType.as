// LATER: decompiled from the live library_interfaces.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.interfaces.strengthencombo
{
   public class StrengthenComboDisplayType
   {
      
      public static var _allValues:Array = [];
      
      public static const SPARE_NULL:StrengthenComboDisplayType = create(0,"养成");
      
      public static const TESTING_HIDDEN:StrengthenComboDisplayType = create(999,"测试用养成");
      
      public static const EQUIPMENT_ONE_EXCLUSIVE:StrengthenComboDisplayType = create(2001,"专属源兽");
      
      public static const EQUIPMENT_ALL_COMMON:StrengthenComboDisplayType = create(-2101,"满普通源兽");
      
      public static const EQUIPMENT_ALL_PERFECT:StrengthenComboDisplayType = create(-2102,"满完美源兽");
      
      public static const EQUIPMENT_ONE_COMMON:StrengthenComboDisplayType = create(-2103,"普通源兽");
      
      public static const STARGOD_ONE_RED:StrengthenComboDisplayType = create(3001,"专属红星");
      
      public static const STARGOD_RED_CHANGEABLE:StrengthenComboDisplayType = create(3002,"万变红星");
      
      public static const STARGOD_COMBO_RED_WITHC:StrengthenComboDisplayType = create(3003,"红星+万变红星");
      
      public static const STARGOD_ALL_GOLD_WITHC:StrengthenComboDisplayType = create(-3101,"满金色星神+万变金星");
      
      public static const STARGOD_ALL_RED_WITHC:StrengthenComboDisplayType = create(-3102,"满红色星神+万变红星");
      
      public static const BADGE_ONE_MAX:StrengthenComboDisplayType = create(4001,"元魂升级");
      
      public static const BADGE_ONE_ACTIVATE:StrengthenComboDisplayType = create(4002,"元魂觉醒");
      
      public static const BADGE_COMBO:StrengthenComboDisplayType = create(4003,"元魂升级+觉醒");
      
      public static const BADGE_ALL_MAX:StrengthenComboDisplayType = create(-4101,"满级元魂");
      
      public static const BADGE_ALL_ACTIVATE:StrengthenComboDisplayType = create(-4102,"元魂觉醒");
      
      public static const STONE_ALL_MAX:StrengthenComboDisplayType = create(5001,"满传说石");
      
      public static const STONE_ONE_FIVE:StrengthenComboDisplayType = create(5002,"装备一个5级传说石");
      
      public static const STONE_COMBO:StrengthenComboDisplayType = create(5003,"传说石养成");
      
      public static const GIFTED_PERFECT:StrengthenComboDisplayType = create(6001,"完美天赋");
      
      public static const GIFTED_CHAOFANRUSHENG:StrengthenComboDisplayType = create(6002,"超凡入圣天赋");
      
      public static const PACK_GOLDDIAMOND:StrengthenComboDisplayType = create(7001,"金钻养成");
      
      public static const PACK_PERFECT:StrengthenComboDisplayType = create(7002,"完美极品");
      
      public static const PACK_COMBO:StrengthenComboDisplayType = create(7003,"极品养成套餐");
      
      public static const PACK_ZHIZUN:StrengthenComboDisplayType = create(7004,"至尊极品");
      
      public static const PACK_BEYOND:StrengthenComboDisplayType = create(7005,"超完美极品");
      
      public static const CROSSOVER_GIFTED_STONE:StrengthenComboDisplayType = create(7006,"天赋+传说石");
      
      public static const PACK_SHENYUN:StrengthenComboDisplayType = create(7007,"神运极品");
      
      public static const ASTROLABE_TRACE_JUNIOR:StrengthenComboDisplayType = create(8001,"激活一个内圈星迹");
      
      public static const ASTROLABE_TRACE_SENIOR:StrengthenComboDisplayType = create(8002,"激活一个外圈星迹");
      
      public static const ASTROLABE_TRACE_EXCLUSIVE:StrengthenComboDisplayType = create(8003,"激活一个专属星迹");
      
      public static const ASTROLABE_CHAIN:StrengthenComboDisplayType = create(8004,"激活一条星迹线");
      
      public static const ASTROLABE_ALL_WITHOUT_EXCLUSIVE:StrengthenComboDisplayType = create(8005,"满普通星迹");
      
      public static const ASTROLABE_COMBO:StrengthenComboDisplayType = create(8006,"天迹星轮");
      
      public static const ASTROLABE_BREAK:StrengthenComboDisplayType = create(8007,"星迹突破");
      
      public static const SACREDEQUIP_STAR_MAX:StrengthenComboDisplayType = create(9001,"源兽神觉满星");
      
      public static const SACREDEQUIP_STAGE_MORE:StrengthenComboDisplayType = create(9002,"源兽神觉升阶");
      
      public static const SACREDEQUIP_STAGE_MAX:StrengthenComboDisplayType = create(9003,"源兽神觉满阶");
      
      public static const SACREDEQUIP_COMBO:StrengthenComboDisplayType = create(9004,"源兽神觉");
      
      public static const SACREDEQUIP_STAGE_ONE_INEXPENSIVE:StrengthenComboDisplayType = create(9005,"源兽神觉升阶");
      
      private var _index:int;
      
      private var _desc:String;
      
      public function StrengthenComboDisplayType()
      {
         super();
      }
      
      private static function create(param1:int, param2:String) : StrengthenComboDisplayType
      {
         var _loc3_:StrengthenComboDisplayType = new StrengthenComboDisplayType();
         _loc3_._index = param1;
         _loc3_._desc = param2;
         _allValues.push(_loc3_);
         return _loc3_;
      }
      
      public static function getTypeById(param1:int) : StrengthenComboDisplayType
      {
         var _loc2_:StrengthenComboDisplayType = null;
         for each(_loc2_ in _allValues)
         {
            if(_loc2_._index == param1)
            {
               return _loc2_;
            }
         }
         throw new Error("invalid displayTypeId: " + param1);
      }
      
      public function get typeId() : int
      {
         if(this._index < 0)
         {
            return Math.floor(-this._index / 1000);
         }
         return Math.floor(this._index / 1000);
      }
      
      public function get id() : int
      {
         return this._index % 1000;
      }
      
      public function get desc() : String
      {
         return this._desc;
      }
      
      public function get isEmpty() : Boolean
      {
         return this == SPARE_NULL;
      }
   }
}

