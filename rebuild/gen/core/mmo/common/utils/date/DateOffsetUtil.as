// LATER: decompiled from the live library_common.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.common.utils.date
{
   import mmo.common.DateUtil;
   import mmo.region.RegionInfo;
   
   public class DateOffsetUtil
   {
      
      public function DateOffsetUtil()
      {
         super();
      }
      
      public static function parse(param1:String, param2:* = null) : Date
      {
         var _loc9_:String = null;
         var _loc10_:Array = null;
         var _loc11_:int = 0;
         var _loc12_:int = 0;
         var _loc13_:int = 0;
         if(param1 == null || param1 == "")
         {
            return null;
         }
         var _loc3_:Array = param1.split(" ");
         var _loc4_:String = _loc3_[0];
         var _loc5_:Array = _loc4_.split("-");
         var _loc6_:int = int(_loc5_[0]);
         var _loc7_:int = int(_loc5_[1]);
         var _loc8_:int = parseInt(_loc5_[2]) + getOffsetDay(param2);
         if(_loc3_.length > 1)
         {
            _loc9_ = _loc3_[1];
            _loc10_ = _loc9_.split(":");
            _loc11_ = int(_loc10_[0]);
            _loc12_ = int(_loc10_[1]);
            _loc13_ = int(_loc10_[2]);
            return new Date(_loc6_,_loc7_ - 1,_loc8_,_loc11_,_loc12_,_loc13_);
         }
         return new Date(_loc6_,_loc7_ - 1,_loc8_,0,0,0);
      }
      
      public static function parseDate(param1:String, param2:* = null) : Date
      {
         var _loc8_:Array = null;
         var _loc9_:int = 0;
         var _loc10_:int = 0;
         var _loc11_:int = 0;
         var _loc3_:Array = param1.split(" ");
         var _loc4_:String = _loc3_[0];
         var _loc5_:int = int(_loc4_.substr(0,4));
         var _loc6_:int = int(_loc4_.substr(4,2));
         var _loc7_:int = int(_loc4_.substr(6,2)) + getOffsetDay(param2);
         if(_loc3_.length > 1)
         {
            _loc4_ = _loc3_[1];
            _loc8_ = _loc4_.split(":");
            _loc9_ = int(_loc8_[0]);
            _loc10_ = int(_loc8_[1]);
            _loc11_ = int(_loc8_[2]);
            return new Date(_loc5_,_loc6_ - 1,_loc7_,_loc9_,_loc10_,_loc11_);
         }
         return new Date(_loc5_,_loc6_ - 1,_loc7_);
      }
      
      public static function isInTimePeriod(param1:*, param2:*, param3:* = null) : Boolean
      {
         var _loc4_:Number = Number(DateUtil.getServerTimeInMS());
         var _loc5_:Number = getOffsetDay(param3) * 86400000;
         var _loc6_:Number = getTimestamp(param1) + _loc5_;
         var _loc7_:Number = getTimestamp(param2) + _loc5_;
         return _loc4_ >= _loc6_ && _loc4_ < _loc7_;
      }
      
      private static function getOffsetDay(param1:* = null) : int
      {
         if(param1 == null)
         {
            return RegionInfo.offsetDay;
         }
         if(param1 is String)
         {
            return RegionInfo.getVersionOffsetDay(param1);
         }
         if(param1 is int)
         {
            return param1;
         }
         return 0;
      }
      
      private static function getTimestamp(param1:*) : Number
      {
         var parseNormalDate:Function;
         var time:* = param1;
         if(time is Number)
         {
            return time;
         }
         if(time is String)
         {
            parseNormalDate = function(param1:String):Date
            {
               var _loc7_:Array = null;
               var _loc8_:int = 0;
               var _loc9_:int = 0;
               var _loc10_:int = 0;
               var _loc2_:Array = param1.split(" ");
               var _loc3_:String = _loc2_[0];
               var _loc4_:int = int(_loc3_.substr(0,4));
               var _loc5_:int = int(_loc3_.substr(4,2));
               var _loc6_:int = int(_loc3_.substr(6,2));
               if(_loc2_.length > 1)
               {
                  _loc3_ = _loc2_[1];
                  _loc7_ = _loc3_.split(":");
                  _loc8_ = int(_loc7_[0]);
                  _loc9_ = int(_loc7_[1]);
                  _loc10_ = int(_loc7_[2]);
                  return new Date(_loc4_,_loc5_ - 1,_loc6_,_loc8_,_loc9_,_loc10_);
               }
               return new Date(_loc4_,_loc5_ - 1,_loc6_);
            };
            return parseNormalDate(time).time;
         }
         if(time is Date)
         {
            return (time as Date).time;
         }
         return 0;
      }
   }
}

