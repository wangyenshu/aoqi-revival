// LATER: decompiled from the live play.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.play.scene
{
   import flash.display.DisplayObject;
   
   public class GameInfo
   {
      
      private var _game:DisplayObject;
      
      private var _joinRoom:Boolean;
      
      public function GameInfo()
      {
         super();
      }
      
      public function set game(param1:DisplayObject) : void
      {
         this._game = param1;
      }
      
      public function get game() : DisplayObject
      {
         return this._game;
      }
      
      public function set joinRoom(param1:Boolean) : void
      {
         this._joinRoom = param1;
      }
      
      public function get joinRoom() : Boolean
      {
         return this._joinRoom;
      }
   }
}

