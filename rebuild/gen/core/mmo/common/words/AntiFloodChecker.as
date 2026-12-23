// LATER: decompiled from the live library_common.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.common.words
{
   import flash.utils.getTimer;
   
   public class AntiFloodChecker implements IChecker
   {
      
      private static const TOTAL_MSG_NUM:int = 6;
      
      private static const MIN_SECONDS:Number = 20;
      
      private static const MAX_SAME_MSG_NUM:int = 4;
      
      private static const FLOOD_PUNNISH_SECONDS:int = 10;
      
      private static const msgs:Array = new Array();
      
      private static var lastFloodTime:int = -10000;
      
      public function AntiFloodChecker()
      {
         super();
      }
      
      public function check(param1:String) : Boolean
      {
         var _loc7_:String = null;
         var _loc8_:Object = null;
         var _loc9_:int = 0;
         var _loc10_:Number = NaN;
         var _loc2_:int = getTimer();
         var _loc3_:* = {
            "content":param1,
            "time":_loc2_
         };
         var _loc4_:Number = Number(_loc2_ - lastFloodTime) / 1000;
         if(_loc4_ < FLOOD_PUNNISH_SECONDS)
         {
            return false;
         }
         if(msgs.length < MAX_SAME_MSG_NUM)
         {
            msgs.push(_loc3_);
            return true;
         }
         var _loc5_:Boolean = true;
         var _loc6_:int = msgs.length - 1;
         while(_loc6_ >= msgs.length - MAX_SAME_MSG_NUM)
         {
            _loc7_ = msgs[_loc6_].content;
            if(_loc7_ != param1)
            {
               _loc5_ = false;
               break;
            }
            _loc6_--;
         }
         if(_loc5_)
         {
            lastFloodTime = _loc2_;
            return false;
         }
         if(msgs.length < TOTAL_MSG_NUM)
         {
            msgs.push(_loc3_);
            return true;
         }
         _loc8_ = msgs[0];
         _loc9_ = int(_loc8_.time);
         _loc10_ = Number(_loc2_ - _loc9_) / 1000;
         if(_loc10_ < MIN_SECONDS)
         {
            lastFloodTime = _loc2_;
            return false;
         }
         msgs.shift();
         msgs.push(_loc3_);
         return true;
      }
      
      public function getFailResult() : int
      {
         return InputChecker.RESULT_FLOOD;
      }
   }
}

