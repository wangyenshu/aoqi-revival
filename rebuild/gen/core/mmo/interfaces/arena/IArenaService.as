// LATER: decompiled from the live library_interfaces.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.interfaces.arena
{
   import mmo.interfaces.IInitService;
   
   public interface IArenaService extends IInitService
   {
      
      function showArenaTab(param1:String = "") : void;
      
      function showArenaPanel(param1:Function = null) : void;
      
      function joinArena() : void;
      
      function showArenaHonourExchange() : void;
      
      function showArenaBook() : void;
      
      function showArenaKingPanel() : void;
      
      function getArenaName(param1:int) : String;
      
      function getGroupObjByZoneIdAndRank(param1:int, param2:int) : Object;
   }
}

