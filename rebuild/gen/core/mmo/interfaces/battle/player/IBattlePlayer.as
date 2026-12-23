// LATER: decompiled from the live library_interfaces.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.interfaces.battle.player
{
   import flash.display.Sprite;
   import mmo.interfaces.battle.data.PlayerInfo;
   import mmo.interfaces.battle.fighter.IBattleFighter;
   
   public interface IBattlePlayer
   {
      
      function get playerInfo() : PlayerInfo;
      
      function get fighterList() : Array;
      
      function registerFighter(param1:IBattleFighter) : void;
      
      function removeFighter(param1:IBattleFighter) : void;
      
      function getFighterById(param1:int) : IBattleFighter;
      
      function fadeOut() : void;
      
      function shiftTo(param1:int, param2:int, param3:Function) : void;
      
      function set scale(param1:Number) : void;
      
      function showPlayerName(param1:Sprite, param2:Sprite) : void;
   }
}

