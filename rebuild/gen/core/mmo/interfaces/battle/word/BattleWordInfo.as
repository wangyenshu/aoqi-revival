// LATER: decompiled from the live library_interfaces.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.interfaces.battle.word
{
   public class BattleWordInfo
   {
      
      private var _words:String;
      
      private var _team0CurHp:int;
      
      private var _team0MaxHp:int;
      
      private var _team1CurHp:int;
      
      private var _team1MaxHp:int;
      
      public function BattleWordInfo(param1:String, param2:int, param3:int, param4:int, param5:int)
      {
         super();
         this._words = param1;
         this._team0CurHp = param2;
         this._team0MaxHp = param3;
         this._team1CurHp = param4;
         this._team1MaxHp = param5;
      }
      
      public function get words() : String
      {
         return this._words;
      }
      
      public function get team0CurHp() : int
      {
         return this._team0CurHp;
      }
      
      public function get team0MaxHp() : int
      {
         return this._team0MaxHp;
      }
      
      public function get team1CurHp() : int
      {
         return this._team1CurHp;
      }
      
      public function get team1MaxHp() : int
      {
         return this._team1MaxHp;
      }
   }
}

