// LATER: decompiled from the live library_interfaces.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.interfaces.battle.word
{
   public class BattleWordResult
   {
      
      private var _winnerTeamId:int;
      
      private var _wordInfos:Array;
      
      private var _player0Usernames:Array;
      
      private var _player1Usernames:Array;
      
      public function BattleWordResult(param1:int, param2:Array, param3:Array, param4:Array)
      {
         super();
         this._winnerTeamId = param1;
         this._wordInfos = param2;
         this._player0Usernames = param3;
         this._player1Usernames = param4;
      }
      
      public function get winnerTeamId() : int
      {
         return this._winnerTeamId;
      }
      
      public function get wordInfos() : Array
      {
         return this._wordInfos;
      }
      
      public function get player0Usernames() : Array
      {
         return this._player0Usernames;
      }
      
      public function get player1Usernames() : Array
      {
         return this._player1Usernames;
      }
   }
}

