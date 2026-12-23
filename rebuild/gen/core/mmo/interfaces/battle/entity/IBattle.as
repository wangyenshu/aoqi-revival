// LATER: decompiled from the live library_interfaces.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.interfaces.battle.entity
{
   import flash.display.Sprite;
   import flash.events.IEventDispatcher;
   import mmo.interfaces.battle.data.BattleResult;
   import mmo.interfaces.battle.player.IBattlePlayer;
   
   public interface IBattle extends IEventDispatcher
   {
      
      function play() : void;
      
      function playBattleFlow() : void;
      
      function getDisplaySprite() : Sprite;
      
      function getPlayerByName(param1:String) : IBattlePlayer;
      
      function getPlayerList() : Array;
      
      function dispose() : void;
      
      function get battleResult() : BattleResult;
      
      function set skipBattleFlowButtonVisible(param1:Boolean) : void;
      
      function get skipBattleFlowButtonVisible() : Boolean;
      
      function set switchSimpleBattleResVisible(param1:Boolean) : void;
      
      function get switchSimpleBattleResVisible() : Boolean;
      
      function set mcSwitchBattleFrameVisible(param1:Boolean) : void;
      
      function get mcSwitchBattleFrameVisible() : Boolean;
      
      function set mcSwitchPlayingFrameVisible(param1:Boolean) : void;
      
      function get mcSwitchPlayingFrameVisible() : Boolean;
      
      function get skipBattleFlowButtonWaitTime() : int;
      
      function set skipBattleFlowButtonWaitTime(param1:int) : void;
      
      function getSkipBattleFlowParams(param1:String) : *;
      
      function setSkipBattleFlowParams(param1:String, param2:*) : *;
   }
}

