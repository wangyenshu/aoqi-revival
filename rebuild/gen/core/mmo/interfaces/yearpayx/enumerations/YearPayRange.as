// LATER: decompiled from the live library_interfaces.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.interfaces.yearpayx.enumerations
{
   import mmo.common.DateUtil;
   
   public class YearPayRange
   {
      
      private static const SPECIAL_CONSTRUCTORS:Object = {};
      
      private static var sLock:Boolean = true;
      
      private static var sValue:YearPayRange = null;
      
      private static var sValues:Vector.<YearPayRange> = new Vector.<YearPayRange>();
      
      public static const THE_2017:YearPayRange = enum__(2017,"1970/01/01");
      
      public static const THE_2018:YearPayRange = enum__(2018,"1970/01/01");
      
      public static const THE_2019:YearPayRange = enum__(2019,"2018/12/28");
      
      public static const THE_2020:YearPayRange = enum__(2020,"2019/12/27");
      
      public static const THE_2021:YearPayRange = enum__(2021,"2020/12/31");
      
      public static const THE_2022:YearPayRange = enum__(2022,"2021/12/24");
      
      public static const THE_2023:YearPayRange = enum__(2023,"2023/01/01");
      
      public static const THE_2024:YearPayRange = enum__(2024,"2024/01/01");
      
      public static const THE_2025:YearPayRange = enum__(2025,"2025/01/01");
      
      public static const THE_2026:YearPayRange = enum__(2026,"2026/01/01");
      
      public static const THE_2027:YearPayRange = enum__(2027,"2027/01/01");
      
      private var _index:int;
      
      private var _name:String;
      
      private var _year:int;
      
      private var _beginTime:Number;
      
      public function YearPayRange()
      {
         super();
      }
      
      public static function valueOfYear(param1:int) : YearPayRange
      {
         var _loc2_:int = sValues.length - 1;
         while(_loc2_ >= 0)
         {
            if(param1 == sValues[_loc2_]._year)
            {
               return sValues[_loc2_];
            }
            _loc2_--;
         }
         throw new Error("No year pay config for year: " + param1);
      }
      
      public static function valueNow() : YearPayRange
      {
         var _loc1_:Number = Number(DateUtil.getServerTimeInMS());
         var _loc2_:int = sValues.length - 1;
         while(_loc2_ >= 0)
         {
            if(_loc1_ >= sValues[_loc2_]._beginTime)
            {
               return sValues[_loc2_];
            }
            _loc2_--;
         }
         throw new Error("No year pay config for time: " + new Date(_loc1_));
      }
      
      private static function enum__(param1:int, param2:String) : YearPayRange
      {
         sLock = false;
         sValue = new YearPayRange();
         sValue._index = sValues.length;
         sValue._name = param1 + "年年费";
         sValue._year = param1;
         sValue._beginTime = new Date(param2 + DateUtil.getServerClosedTimeStr()).getTime();
         sLock = true;
         sValues.push(sValue);
         return sValue;
      }
      
      public function get index() : int
      {
         return this._index;
      }
      
      public function get name() : String
      {
         return this._name;
      }
      
      public function get year() : int
      {
         return this._year;
      }
      
      public function get beginTime() : Number
      {
         return this._beginTime;
      }
      
      public function toString() : String
      {
         return "[YearPayRange index: " + this._index + ", name: " + this._name + "]";
      }
   }
}

