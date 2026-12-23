// LATER: decompiled from the live library_interfaces.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.interfaces.battle.data
{
   import mmo.loader.common.datastructures.HashMap;
   
   public class TeamInfo
   {
      
      private var _nTeamId:int;
      
      private var _mapName2Formation:HashMap;
      
      public function TeamInfo(param1:int)
      {
         super();
         this._nTeamId = param1;
         this._mapName2Formation = new HashMap();
      }
      
      public static function parseServerResponce(param1:Object, param2:Boolean) : TeamInfo
      {
         var _loc5_:Object = null;
         var _loc6_:PlayerInfo = null;
         var _loc3_:int = param1.id ^ (param2 ? 1 : 0);
         var _loc4_:TeamInfo = new TeamInfo(_loc3_);
         for each(_loc5_ in param1.players)
         {
            _loc6_ = PlayerInfo.parseServerResponce(_loc5_);
            _loc4_.registerPlayer(_loc6_);
         }
         return _loc4_;
      }
      
      public function get teamId() : int
      {
         return this._nTeamId;
      }
      
      public function registerPlayer(param1:PlayerInfo) : void
      {
         this._mapName2Formation.add(param1.playerName,param1);
      }
      
      public function get playerInfos() : Array
      {
         return this._mapName2Formation.getValues().concat();
      }
      
      public function getPlayerInfoByName(param1:String) : PlayerInfo
      {
         return this._mapName2Formation.getValue(param1);
      }
      
      public function get hasPetDragonInBattle() : Boolean
      {
         var _loc1_:PlayerInfo = null;
         for each(_loc1_ in this.playerInfos)
         {
            if(_loc1_.hasPetDragonInBattle)
            {
               return true;
            }
         }
         return false;
      }
   }
}

