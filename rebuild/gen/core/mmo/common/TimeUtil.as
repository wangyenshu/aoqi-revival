// LATER: decompiled from the live library_util.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.common
{
   public class TimeUtil
   {
      
      public static const SECOND_OF_MINUTE:int = 60;
      
      public static const SECOND_OF_HOUR:int = SECOND_OF_MINUTE * 60;
      
      public static const SECOND_OF_DAY:int = SECOND_OF_HOUR * 24;
      
      public function TimeUtil()
      {
         super();
      }
      
      public static function second2DHMS(param1:Number) : Object
      {
         var _loc2_:int = param1 / SECOND_OF_DAY;
         var _loc3_:Number = param1 % SECOND_OF_DAY;
         var _loc4_:int = _loc3_ / SECOND_OF_HOUR;
         _loc3_ = param1 % SECOND_OF_HOUR;
         var _loc5_:int = _loc3_ / SECOND_OF_MINUTE;
         var _loc6_:int = param1 % SECOND_OF_MINUTE;
         return {
            "day":_loc2_,
            "hour":_loc4_,
            "min":_loc5_,
            "second":_loc6_
         };
      }
      
      public static function millisecond2DHMS(param1:Number) : Object
      {
         return second2DHMS(param1 / 1000);
      }
      
      public static function minute2DHMS(param1:Number) : Object
      {
         return second2DHMS(param1 * SECOND_OF_MINUTE);
      }
   }
}

