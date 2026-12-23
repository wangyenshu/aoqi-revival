// LATER: decompiled from the live library_interfaces.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.interfaces.battle.data
{
   import mmo.common.user.UserInfo;
   import mmo.loader.common.datastructures.HashMap;
   
   public class BattleInfo
   {
      
      private var _sSceneName:String;
      
      private var _bExchangedTeamId:Boolean;
      
      private var _mapId2Team:HashMap;
      
      public function BattleInfo(param1:String, param2:Boolean)
      {
         super();
         this._sSceneName = param1;
         this._bExchangedTeamId = param2;
         this._mapId2Team = new HashMap();
      }
      
      public static function parseServerResponce(param1:Object, param2:Boolean, param3:String = null) : BattleInfo
      {
         var _loc8_:Object = null;
         var _loc9_:TeamInfo = null;
         var _loc4_:String = param1.sn;
         var _loc5_:String = param3 == null ? UserInfo.nickName : param3;
         var _loc6_:Boolean = param2 && param1.team[1].players[0].name === _loc5_;
         var _loc7_:BattleInfo = new BattleInfo(_loc4_,_loc6_);
         for each(_loc8_ in param1.team)
         {
            _loc9_ = TeamInfo.parseServerResponce(_loc8_,_loc6_);
            _loc7_.registerTeam(_loc9_);
         }
         return _loc7_;
      }
      
      public function get sceneName() : String
      {
         return this._sSceneName;
      }
      
      public function set sceneName(param1:String) : void
      {
         this._sSceneName = param1;
      }
      
      public function get exchangedTeamId() : Boolean
      {
         return this._bExchangedTeamId;
      }
      
      public function registerTeam(param1:TeamInfo) : void
      {
         this._mapId2Team.add(param1.teamId,param1);
      }
      
      public function getTeamInfoById(param1:int) : TeamInfo
      {
         return this._mapId2Team.getValue(param1);
      }
      
      public function get teamInfos() : Array
      {
         return this._mapId2Team.getValues();
      }
      
      public function get hasPetDragonInBattle() : Boolean
      {
         var _loc1_:TeamInfo = null;
         for each(_loc1_ in this.teamInfos)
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

