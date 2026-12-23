// LATER: decompiled from the live library_common.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.common.aoqi.reward.helper
{
   import mmo.interfaces.material.MaterialCommonData;
   import mmo.interfaces.material.MaterialTypes;
   import mmo.loader.common.datastructures.HashMap;
   
   public class ActRewardMaterialHelper
   {
      
      private static const LEVEL_REQUIRE_TYPES:Array = [MaterialTypes.TYPE_STARGOD,MaterialTypes.EQUIPMENT4PET_ITEM,MaterialTypes.LEGEND_STONE];
      
      private static const MULTIPLICATION_SIGN:String = "*";
      
      public function ActRewardMaterialHelper()
      {
         super();
      }
      
      private static function getLevelDesc(param1:int) : String
      {
         return param1 == MaterialTypes.EQUIPMENT4PET_ITEM ? "星" : "级";
      }
      
      public static function getPrefix(param1:String) : String
      {
         var _loc3_:int = 0;
         var _loc2_:MaterialCommonData = new MaterialCommonData(param1);
         if(LEVEL_REQUIRE_TYPES.indexOf(_loc2_.type) != -1)
         {
            _loc3_ = int(_loc2_.num);
            if(_loc3_ == 1)
            {
               if(_loc2_.type == MaterialTypes.TYPE_STARGOD || _loc2_.type == MaterialTypes.EQUIPMENT4PET_ITEM)
               {
                  return "";
               }
            }
            return _loc2_.num + getLevelDesc(_loc2_.type);
         }
         return "";
      }
      
      public static function getPostfix(param1:String, param2:Boolean = true) : String
      {
         var _loc4_:Array = null;
         var _loc3_:MaterialCommonData = new MaterialCommonData(param1);
         if(LEVEL_REQUIRE_TYPES.indexOf(_loc3_.type) != -1)
         {
            _loc4_ = param1.split(":");
            if(_loc4_.length >= 4)
            {
               return parseInt(_loc4_[3]).toString();
            }
            return (param2 ? MULTIPLICATION_SIGN : "") + "1";
         }
         return (param2 ? MULTIPLICATION_SIGN : "") + _loc3_.num.toString();
      }
      
      public static function getFullDesc(param1:String, param2:Boolean = true) : String
      {
         var _loc3_:String = getPrefix(param1);
         var _loc4_:MaterialCommonData = MaterialCommonData.create(param1);
         param2 &&= _loc4_.type != MaterialTypes.CLOTHES;
         var _loc5_:String = param2 ? getPostfix(param1) : "";
         return _loc3_ + _loc4_.getMaterial().name + _loc5_;
      }
      
      public static function combiningTerms(param1:Array) : Array
      {
         var counter:HashMap = null;
         var materials:Array = null;
         var materialNames:Array = param1;
         counter = new HashMap();
         materialNames.forEach(function(param1:String, ... rest):void
         {
            var _loc3_:String = param1.split(MULTIPLICATION_SIGN)[0];
            var _loc4_:int = Math.max(1,parseInt(param1.split(MULTIPLICATION_SIGN)[1]));
            counter.add(_loc3_,(counter.containsKey(_loc3_) ? counter.getValue(_loc3_) : 0) + _loc4_);
         });
         materials = [];
         counter.each2(function(param1:String, param2:int):void
         {
            materials.push(param1 + MULTIPLICATION_SIGN + param2);
         });
         return materials;
      }
   }
}

