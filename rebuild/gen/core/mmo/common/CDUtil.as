// LATER: decompiled from the live library_util.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.common
{
   public class CDUtil
   {
      
      public function CDUtil()
      {
         super();
      }
      
      public static function cdToSecTime(param1:Number) : int
      {
         var _loc2_:Number = DateUtil.getServerTimeInMS();
         var _loc3_:int = 0;
         if(param1 > _loc2_)
         {
            _loc3_ = (param1 - _loc2_) / 1000;
         }
         return _loc3_;
      }
      
      public static function isInCd(param1:Number) : Boolean
      {
         var _loc2_:Number = DateUtil.getServerTimeInMS();
         if(param1 > _loc2_)
         {
            return true;
         }
         return false;
      }
   }
}

