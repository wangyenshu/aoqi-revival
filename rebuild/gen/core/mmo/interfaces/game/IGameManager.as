// LATER: decompiled from the live library_interfaces.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.interfaces.game
{
   import mmo.interfaces.IInitService;
   
   public interface IGameManager extends IInitService
   {
      
      function getGameEntrancePanel(param1:int) : void;
      
      function showGame(param1:int) : void;
      
      function loadGame(param1:int) : void;
      
      function unloadGame() : void;
      
      function score2money(param1:int, param2:int, param3:int = 1, param4:Boolean = true) : void;
   }
}

