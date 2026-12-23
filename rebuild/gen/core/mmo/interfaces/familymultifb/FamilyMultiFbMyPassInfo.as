// LATER: decompiled from the live library_interfaces.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.interfaces.familymultifb
{
   public class FamilyMultiFbMyPassInfo
   {
      
      private var _periodIndex2LeftTimeList:Array;
      
      public function FamilyMultiFbMyPassInfo()
      {
         super();
      }
      
      public static function parseInfo(param1:Object) : FamilyMultiFbMyPassInfo
      {
         var _loc3_:String = null;
         var _loc4_:int = 0;
         var _loc5_:Object = null;
         var _loc6_:Array = null;
         var _loc7_:String = null;
         var _loc8_:int = 0;
         var _loc9_:int = 0;
         var _loc2_:FamilyMultiFbMyPassInfo = new FamilyMultiFbMyPassInfo();
         _loc2_._periodIndex2LeftTimeList = [];
         _loc2_._periodIndex2LeftTimeList.push(0);
         for(_loc3_ in param1)
         {
            _loc4_ = int(_loc3_);
            _loc5_ = param1[_loc3_];
            _loc6_ = [];
            for(_loc7_ in _loc5_)
            {
               _loc8_ = int(_loc7_);
               _loc9_ = int(_loc5_[_loc7_]);
               _loc6_[_loc8_] = _loc9_;
            }
            _loc2_._periodIndex2LeftTimeList[_loc4_] = _loc6_;
         }
         return _loc2_;
      }
      
      public function getFbLeftTime(param1:int, param2:int) : int
      {
         var _loc3_:Array = this._periodIndex2LeftTimeList[param1];
         return int(_loc3_[param2]);
      }
      
      public function isAllFbClear(param1:int) : Boolean
      {
         var _loc2_:int = 0;
         var _loc3_:Array = this._periodIndex2LeftTimeList[param1];
         var _loc4_:int = 0;
         while(_loc4_ < _loc3_.length)
         {
            _loc2_ += int(_loc3_[_loc4_]);
            _loc4_++;
         }
         return _loc2_ == 0;
      }
      
      public function decLeftTime(param1:int, param2:int) : void
      {
         var _loc3_:Array = this._periodIndex2LeftTimeList[param1];
         var _loc4_:int = int(_loc3_[param2]);
         _loc3_[param2] = _loc4_ - 1;
      }
   }
}

