// LATER: decompiled from the live loader (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.region
{
   public class RegionInfo
   {
      
      private static const CHINA_INLAND:String = "china_inland";
      
      private static const CHINA_TAIWAN:String = "china_taiwan";
      
      private static const ONE_DAY_MILLISECOND:int = 86400000;
      
      private static const REGION:String = getRegionOnce();
      
      public function RegionInfo()
      {
         super();
      }
      
      public static function get region() : String
      {
         return REGION;
      }
      
      public static function get isChinaInland() : Boolean
      {
         return REGION == CHINA_INLAND;
      }
      
      public static function get isChinaTaiwan() : Boolean
      {
         return REGION == CHINA_TAIWAN;
      }
      
      public static function get offsetDay() : int
      {
         if(isChinaInland)
         {
            return 0;
         }
         return VersionOffsetDay.NORMAL[REGION];
      }
      
      public static function get offsetTime() : Number
      {
         return offsetDay * ONE_DAY_MILLISECOND;
      }
      
      public static function getVersionOffsetDay(param1:String) : int
      {
         if(isChinaInland)
         {
            return 0;
         }
         var _loc2_:Object = VersionOffsetDay.SPECIAL[REGION];
         if(_loc2_.hasOwnProperty(param1))
         {
            return _loc2_[param1];
         }
         return VersionOffsetDay.NORMAL[REGION];
      }
      
      public static function getVersionOffsetTime(param1:String) : Number
      {
         return getVersionOffsetDay(param1) * ONE_DAY_MILLISECOND;
      }
      
      private static function getRegionOnce() : String
      {
         return CHINA_INLAND;
      }
   }
}

