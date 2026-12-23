// LATER: decompiled from the live play.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.play.player
{
   import flash.events.Event;
   import mmo.play.player.sceneplayer.PlayerBase;
   
   public final class PlayerManagerEvent extends Event
   {
      
      public static const ENTER_ROOM:String = "onPlayerEnterRoom";
      
      public static const LEAVE_ROOM:String = "onPlayerLeaveRoom";
      
      public static const SHOW_TEAMMATE:String = "onShowTeammate";
      
      public static const HIDE_TEAMMATE:String = "onHideTeammate";
      
      private var _userName:String;
      
      private var _player:PlayerBase;
      
      private var _params:Object;
      
      public function PlayerManagerEvent(param1:String, param2:String, param3:PlayerBase = null, param4:Object = null)
      {
         super(param1);
         this._userName = param2;
         this._player = param3;
         this._params = param4;
      }
      
      public function get userName() : String
      {
         return this._userName;
      }
      
      public function get player() : PlayerBase
      {
         return this._player;
      }
      
      public function get params() : Object
      {
         return this._params;
      }
   }
}

