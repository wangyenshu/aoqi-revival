// LATER: decompiled from the live play.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.play.action
{
   import mmo.play.player.sceneplayer.PlayerBase;
   
   public class ActionParams
   {
      
      private var _action:String;
      
      private var _player:PlayerBase;
      
      private var _priority:int;
      
      private var _duration:int;
      
      private var _sendAction:Boolean;
      
      public function ActionParams(param1:String, param2:PlayerBase, param3:int, param4:int, param5:Boolean = true)
      {
         super();
         this._action = param1;
         this._player = param2;
         this._priority = param3;
         this._duration = param4;
         this._sendAction = param5;
      }
      
      public function get action() : String
      {
         return this._action;
      }
      
      public function get player() : PlayerBase
      {
         return this._player;
      }
      
      public function get priority() : int
      {
         return this._priority;
      }
      
      public function get duration() : int
      {
         return this._duration;
      }
      
      public function get sendAction() : Boolean
      {
         return this._sendAction;
      }
   }
}

