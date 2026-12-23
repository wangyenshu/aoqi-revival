// LATER: decompiled from the live library_interfaces.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.interfaces.npcbuddy
{
   import flash.display.Sprite;
   import mmo.interfaces.IInitService;
   
   public interface INpcBuddy extends IInitService
   {
      
      function getNpcBuddySprite() : Sprite;
      
      function getNpcBuddyDataById(param1:int) : NpcBufferData;
      
      function showNpcBuddyPanel(param1:int, param2:int = 0) : void;
      
      function getStarNpc() : Array;
      
      function enterStarNpcHouse(param1:int) : void;
      
      function getNpcData(param1:int) : NpcData;
      
      function isInNpcHouse() : int;
      
      function getNpcWordData() : Object;
      
      function getNpcBuddyFav(param1:int) : int;
   }
}

