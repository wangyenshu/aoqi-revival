// LATER: decompiled from the live library_interfaces.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.interfaces.wargodtest
{
   public class WarGodInfo
   {
      
      private var _nEverBeatTimes:int;
      
      private var _nTodayBeatTimes:int;
      
      private var _nCurSpiritIndex:int;
      
      private var _arrBeatSpiritIds:Array;
      
      public function WarGodInfo()
      {
         super();
      }
      
      public static function parseServerResponce(param1:Object) : WarGodInfo
      {
         var _loc2_:WarGodInfo = new WarGodInfo();
         _loc2_._nEverBeatTimes = int(param1.bat);
         _loc2_._nTodayBeatTimes = int(param1.tbt);
         _loc2_._nCurSpiritIndex = int(param1.czh);
         var _loc3_:Array = String(param1.b).split(",");
         _loc2_._arrBeatSpiritIds = [];
         var _loc4_:int = 0;
         while(_loc4_ < _loc3_.length)
         {
            _loc2_._arrBeatSpiritIds.push(int(_loc3_[_loc4_]));
            _loc4_++;
         }
         return _loc2_;
      }
      
      public function get everBeatTimes() : int
      {
         return this._nEverBeatTimes;
      }
      
      public function get todayBeatTimes() : int
      {
         return this._nTodayBeatTimes;
      }
      
      public function get curSpiritIndex() : int
      {
         return this._nCurSpiritIndex;
      }
      
      public function get beatSpiritIndexs() : Array
      {
         return this._arrBeatSpiritIds;
      }
   }
}

