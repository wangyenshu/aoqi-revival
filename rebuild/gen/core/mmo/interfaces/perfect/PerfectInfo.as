// LATER: decompiled from the live library_interfaces.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.interfaces.perfect
{
   public class PerfectInfo
   {
      
      private var _raceId:int;
      
      private var _perfectPrizeInfo:PerfectPrizeInfo;
      
      private var _perfectOtherInfo:PerfectOtherInfo;
      
      private var _groupId:int;
      
      public function PerfectInfo()
      {
         super();
      }
      
      public static function parseInfo(param1:XML) : PerfectInfo
      {
         var _loc2_:PerfectInfo = new PerfectInfo();
         _loc2_._raceId = int(param1.@RaceId);
         _loc2_._groupId = int(param1.@Group);
         var _loc3_:int = int(param1.@Level);
         var _loc4_:int = int(param1.@Genius);
         var _loc5_:int = int(param1.@StarGod);
         var _loc6_:int = int(param1.@LearnAbility);
         var _loc7_:int = int(param1.@Final);
         _loc2_._perfectPrizeInfo = new PerfectPrizeInfo(_loc3_,_loc4_,_loc5_,_loc6_,_loc7_);
         var _loc8_:Array = [int(param1.@RSGId1),int(param1.@RSGId2),int(param1.@RSGId3)];
         var _loc9_:Array = [int(param1.@RLAId1),int(param1.@RLAId2)];
         _loc2_._perfectOtherInfo = new PerfectOtherInfo(_loc8_,_loc9_);
         return _loc2_;
      }
      
      public function get raceId() : int
      {
         return this._raceId;
      }
      
      public function get perfectPrizeInfo() : PerfectPrizeInfo
      {
         return this._perfectPrizeInfo;
      }
      
      public function get perfectOtherInfo() : PerfectOtherInfo
      {
         return this._perfectOtherInfo;
      }
      
      public function get groupId() : int
      {
         return this._groupId;
      }
   }
}

