// LATER: decompiled from the live library_interfaces.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.interfaces.pet.data
{
   import com.adobe.utils.StringUtil;
   import mmo.interfaces.pet.battle.BattlePropertySource;
   import mmo.interfaces.pet.battle.IBattlePropertySource;
   import mmo.interfaces.pet.battle.PetBattlePropertyType;
   
   public class PetGift
   {
      
      private static const DESC:Array = ["一无是处","十分常见","百里挑一","千载难逢","万众瞩目","王者无敌","超凡入圣"];
      
      private static const PROPS:Array = ["生命","物攻","物防","魔攻","魔防","超攻","超防","速度","超物攻","超物防","超魔攻","超魔防"];
      
      private static const POST_FIX:String = "个体";
      
      private static const ATTACKS:Array = ["物攻","魔攻","超物攻","超魔攻"];
      
      private static const BEFORE_GODJOB:Array = ["生命","物攻","物防","魔攻","魔防","超攻","超防","速度"];
      
      private static const AFTER_GODJOB:Array = ["生命","速度","超物攻","超物防","超魔攻","超魔防"];
      
      private static const ERA_USING:Array = [BEFORE_GODJOB,AFTER_GODJOB];
      
      private static const VALUE2STAR:Array = [0,11,21,31,51,63];
      
      public static const STARS_COEFFICIENT:Array = [1,1,1.25,1.5];
      
      private static const STARS_DESC:Array = ["","无星能:增加0%天赋值","单星能:增加25%天赋值","双星能:增加50%天赋值"];
      
      private static const RAW_LANE_MAX_VALUE:int = 80;
      
      private var _rawValues:Array;
      
      private var _stars:Array;
      
      private var _level:int = 0;
      
      public function PetGift()
      {
         super();
         this._rawValues = PROPS.map(function(... rest):int
         {
            return 0;
         });
         this._stars = PROPS.map(function(... rest):int
         {
            return 0;
         });
      }
      
      public static function getGiftEnergyStarDescByLevel(param1:int) : String
      {
         return STARS_DESC[param1];
      }
      
      public static function getStarCountsByValue(param1:int) : int
      {
         var _loc2_:int = PetGift.VALUE2STAR.length - 1;
         while(_loc2_ >= 0)
         {
            if(param1 >= PetGift.VALUE2STAR[_loc2_])
            {
               return _loc2_ + 1;
            }
            _loc2_--;
         }
         return 0;
      }
      
      public function setRaw(param1:String) : PetGift
      {
         var valueStr:String = param1;
         this._rawValues = valueStr.split("#").map(function(param1:String, ... rest):int
         {
            return parseInt(param1);
         });
         return this;
      }
      
      public function setStars(param1:String) : PetGift
      {
         var starsStr:String = param1;
         if(!StringUtil.isNullOrEmpty(starsStr))
         {
            this._stars = starsStr.split("#").map(function(param1:String, ... rest):int
            {
               return parseInt(param1);
            });
         }
         else
         {
            this._stars = PROPS.map(function(... rest):int
            {
               return 1;
            });
         }
         return this;
      }
      
      public function setByFinal(param1:String) : PetGift
      {
         var valueStr:String = param1;
         this._rawValues = valueStr.split("#").map(function(param1:String, param2:int, ... rest):int
         {
            var _loc4_:* = STARS_COEFFICIENT[_stars[param2]];
            return Math.ceil(parseInt(param1) / _loc4_);
         });
         return this;
      }
      
      public function setLevel(param1:int) : PetGift
      {
         this._level = param1;
         return this;
      }
      
      public function getRawValue(param1:int) : int
      {
         return this._rawValues[param1];
      }
      
      public function getStars(param1:int) : int
      {
         return this._stars[param1];
      }
      
      public function getFinalValue(param1:int) : int
      {
         return this.getRawValue(param1) * STARS_COEFFICIENT[this.getStars(param1)];
      }
      
      public function get desc() : String
      {
         return DESC[this._level];
      }
      
      public function getAllValues() : Array
      {
         return PROPS.map(function(param1:String, param2:int, ... rest):int
         {
            return getFinalValue(param2);
         });
      }
      
      public function isLevelMax() : Boolean
      {
         return this._level >= DESC.length - 1;
      }
      
      public function isAllValueMax(param1:PetAttackType) : Boolean
      {
         var attackType:PetAttackType = param1;
         return ERA_USING[attackType.era].every(function(param1:String, ... rest):Boolean
         {
            return _rawValues[PROPS.indexOf(param1)] >= RAW_LANE_MAX_VALUE;
         });
      }
      
      public function isAllValueMatch(param1:PetAttackType) : Boolean
      {
         var attackType:PetAttackType = param1;
         return ERA_USING[attackType.era].every(function(param1:String, ... rest):Boolean
         {
            if(ATTACKS.indexOf(param1) == -1 || param1 == attackType.name)
            {
               return _rawValues[PROPS.indexOf(param1)] >= RAW_LANE_MAX_VALUE;
            }
            return true;
         });
      }
      
      public function getCountingValues(param1:PetAttackType) : int
      {
         var values:int = 0;
         var attackType:PetAttackType = param1;
         var usingLanes:Array = ERA_USING[attackType.era];
         values = 0;
         usingLanes.forEach(function(param1:String, ... rest):void
         {
            if(ATTACKS.indexOf(param1) == -1 || param1 == attackType.name)
            {
               values += Math.floor(getFinalValue(PROPS.indexOf(param1)));
            }
         });
         return values;
      }
      
      public function get battleProperty() : IBattlePropertySource
      {
         var battleProp:BattlePropertySource = null;
         battleProp = new BattlePropertySource();
         PROPS.forEach(function(param1:String, param2:int, ... rest):void
         {
            battleProp.addInto(PetBattlePropertyType.getByName(param1 + POST_FIX),getFinalValue(param2));
         });
         return battleProp;
      }
   }
}

