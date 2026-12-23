// LATER: decompiled from the live library_interfaces.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.interfaces.gameking
{
   public class GameKingInfo
   {
      
      private var _gameKingId:int = 0;
      
      private var _gameId:int = 0;
      
      private var _roomId:int = 0;
      
      private var _type:String;
      
      private var _name:String;
      
      private var _desc:String;
      
      private var _etSceneName:String;
      
      private var _myHighestScore:int = 0;
      
      private var _exItemCls:String;
      
      public function GameKingInfo(param1:int, param2:int, param3:int, param4:String, param5:String, param6:String, param7:String, param8:String)
      {
         super();
         this._gameKingId = param1;
         this._gameId = param2;
         this._roomId = param3;
         this._type = param4;
         this._name = param5;
         this._desc = param6;
         this._etSceneName = param7;
         this._exItemCls = param8;
      }
      
      public function get gameKingId() : int
      {
         return this._gameKingId;
      }
      
      public function get roomId() : int
      {
         return this._roomId;
      }
      
      public function get type() : String
      {
         return this._type;
      }
      
      public function get name() : String
      {
         return this._name;
      }
      
      public function get desc() : String
      {
         return this._desc;
      }
      
      public function get etSceneName() : String
      {
         return this._etSceneName;
      }
      
      public function get myHighestScore() : int
      {
         return this._myHighestScore;
      }
      
      public function set myHighestScore(param1:int) : void
      {
         this._myHighestScore = param1;
      }
      
      public function get gameId() : int
      {
         return this._gameId;
      }
      
      public function get exItemCls() : String
      {
         return this._exItemCls;
      }
   }
}

