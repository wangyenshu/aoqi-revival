// LATER: decompiled from the live library_interfaces.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.interfaces.arena
{
   import mmo.region.Translator;
   
   public class ArenaRank
   {
      
      private static const JING_YING_ZHAN_CHANG:int = 1;
      
      private static const YING_XIONG_ZHAN_CHANG:int = 2;
      
      private static const CHAO_SHEN_ZHAN_CHANG:int = 3;
      
      private static const JING_YING_RANK_TYPES:Array = Translator.translateArray(["明日之星","精兵堂","护卫堂","新兵堂","小兵堂"]);
      
      private static const YING_XIONG_RANK_TYPES:Array = Translator.translateArray(["战区第一","黄金殿","白银殿","黑铁殿","青铜殿","白板殿"]);
      
      private static const CHAO_SHEN_RANK_TYPES:Array = Translator.translateArray(["战区第一","王者殿堂","钻石殿堂","红宝石殿堂","绿宝石殿堂","蓝宝石殿堂","水晶殿堂"]);
      
      public static var rankType:Array = Translator.translateArray(CHAO_SHEN_RANK_TYPES.concat(YING_XIONG_RANK_TYPES.concat()).concat(JING_YING_RANK_TYPES.concat()));
      
      private static const _odrderRankTypeArr:Array = [JING_YING_RANK_TYPES,YING_XIONG_RANK_TYPES,CHAO_SHEN_RANK_TYPES];
      
      public static const zoneId2GruopIdxsConfig:Object = {
         1:getRankTypeIndexInAllRankTypes(JING_YING_ZHAN_CHANG),
         2:getRankTypeIndexInAllRankTypes(YING_XIONG_ZHAN_CHANG),
         3:getRankTypeIndexInAllRankTypes(CHAO_SHEN_ZHAN_CHANG)
      };
      
      public static const zoneId2DisplayIdConfig:Object = {
         1:fillArray(JING_YING_RANK_TYPES.length),
         2:fillArray(YING_XIONG_RANK_TYPES.length),
         3:fillArray(CHAO_SHEN_RANK_TYPES.length)
      };
      
      private static const JING_YING_SUB_ZONEIDS:Array = [1];
      
      private static const YING_XIONG_SUB_ZONEIDS:Array = [11,12,13,14];
      
      private static const JING_DIAN_ZONEIDS:Array = [41,44,45,46,47];
      
      private static const CHAO_SHA_ZONEIDS:Array = [43,48,49,50,51];
      
      public static const JING_DIAN_ZONES_TYPE:int = 0;
      
      public static const CHAO_SHA_ZONES_TYPE:int = 1;
      
      public static const CHAO_SHEN_SUB_ZONEIDS:Array = [JING_DIAN_ZONEIDS,CHAO_SHA_ZONEIDS];
      
      public static const zoneId2BigZoneIdConfig:Object = {
         1:JING_YING_SUB_ZONEIDS,
         2:YING_XIONG_SUB_ZONEIDS,
         3:mergeChaoshaSubZoneIds()
      };
      
      private static const lastVersionZoneId2BigZonedIdConfig:Object = {
         1:JING_YING_SUB_ZONEIDS,
         2:YING_XIONG_SUB_ZONEIDS,
         3:[21,22,23,24,25,26,27,28,29,30,31,40,41,42,43]
      };
      
      public static const ZONE_NAME:Object = {
         "1":"精英战场",
         "2":"英雄战场",
         "3":"超神战场",
         "11":"流星战区",
         "12":"雷霆战区",
         "13":"冰雪战区",
         "14":"末日战区",
         "21":"审判战区",
         "22":"暗黑战区",
         "23":"森罗战区",
         "24":"苍穹战区",
         "25":"焚天战区",
         "26":"灵王战区",
         "27":"天神战区",
         "28":"魔神战区",
         "29":"战神战区",
         "30":"圣王战区",
         "31":"命运战区",
         "40":"界龙竞技场",
         "41":"时间战区",
         "44":"生命战区",
         "45":"力量战区",
         "46":"是非战区",
         "47":"智慧战区",
         "42":"激斗竞技场",
         "43":"红莲战区",
         "48":"八荒战区",
         "49":"寒魄战区",
         "50":"龙魂战区",
         "51":"极夜战区"
      };
      
      public function ArenaRank()
      {
         super();
      }
      
      private static function getRankTypeIndexInAllRankTypes(param1:int) : Array
      {
         var _loc5_:int = 0;
         var _loc2_:Array = _odrderRankTypeArr[param1 - 1];
         var _loc3_:Array = [];
         var _loc4_:int = 0;
         while(_loc4_ < rankType.length)
         {
            _loc5_ = 0;
            while(_loc5_ < _loc2_.length)
            {
               if(rankType[_loc4_ + _loc5_] != _loc2_[_loc5_])
               {
                  _loc3_ = [];
                  break;
               }
               _loc3_.push(_loc4_ + _loc5_);
               _loc5_++;
            }
            if(_loc3_.length > 0)
            {
               return _loc3_;
            }
            _loc4_++;
         }
         return [];
      }
      
      private static function fillArray(param1:int, param2:int = 1) : Array
      {
         var _loc3_:Array = [];
         var _loc4_:int = 0;
         while(_loc4_ < param1)
         {
            _loc3_.push(param2 + _loc4_);
            _loc4_++;
         }
         return _loc3_;
      }
      
      private static function mergeChaoshaSubZoneIds() : Array
      {
         var _loc3_:Array = null;
         var _loc4_:int = 0;
         var _loc1_:Array = [];
         var _loc2_:int = 0;
         while(_loc2_ < CHAO_SHEN_SUB_ZONEIDS.length)
         {
            _loc3_ = CHAO_SHEN_SUB_ZONEIDS[_loc2_];
            _loc4_ = 0;
            while(_loc4_ < _loc3_.length)
            {
               _loc1_.push(_loc3_[_loc4_]);
               _loc4_++;
            }
            _loc2_++;
         }
         return _loc1_;
      }
      
      public static function getSubZoneTypeInChaoshenZhanchang(param1:int) : int
      {
         var _loc3_:Array = null;
         var _loc2_:int = 0;
         while(_loc2_ < CHAO_SHEN_SUB_ZONEIDS.length)
         {
            _loc3_ = CHAO_SHEN_SUB_ZONEIDS[_loc2_];
            if(_loc3_.indexOf(param1) != -1)
            {
               return _loc2_;
            }
            _loc2_++;
         }
         return -1;
      }
      
      public static function getAllOnlineZoneIds() : Array
      {
         var _loc2_:* = undefined;
         var _loc1_:Array = [];
         for(_loc2_ in zoneId2BigZoneIdConfig)
         {
            _loc1_ = _loc1_.concat(zoneId2BigZoneIdConfig[_loc2_].concat());
         }
         return _loc1_;
      }
      
      public static function getbigZoneAndZoneName(param1:int) : String
      {
         var _loc2_:int = getbigZoneIdByZoneId(param1);
         if(_loc2_ == 1)
         {
            return ZONE_NAME[_loc2_];
         }
         return ZONE_NAME[_loc2_] + "-" + ZONE_NAME[param1];
      }
      
      public static function getbigZoneIdByZoneId(param1:int) : int
      {
         var _loc2_:String = null;
         var _loc3_:String = null;
         var _loc4_:Array = null;
         var _loc5_:Array = null;
         for(_loc2_ in zoneId2BigZoneIdConfig)
         {
            _loc4_ = zoneId2BigZoneIdConfig[_loc2_];
            if(_loc4_.indexOf(param1) != -1)
            {
               return int(_loc2_);
            }
         }
         for(_loc3_ in lastVersionZoneId2BigZonedIdConfig)
         {
            _loc5_ = lastVersionZoneId2BigZonedIdConfig[_loc3_];
            if(_loc5_.indexOf(param1) != -1)
            {
               return int(_loc3_);
            }
         }
         return 1;
      }
      
      public static function getMyRankInfo(param1:int, param2:int, param3:int) : ArenaRankInfo
      {
         var _loc4_:int = 0;
         var _loc5_:int = getbigZoneIdByZoneId(param1);
         var _loc6_:Array = zoneId2DisplayIdConfig[_loc5_.toString()];
         if(_loc6_.indexOf(param3) == -1)
         {
            param2 = 0;
         }
         _loc4_ = zoneId2GruopIdxsConfig[_loc5_.toString()][0] + param3;
         return new ArenaRankInfo(param2,_loc4_ - 1);
      }
   }
}

