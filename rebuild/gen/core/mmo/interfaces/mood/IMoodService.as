// LATER: decompiled from the live library_interfaces.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.interfaces.mood
{
   import flash.display.Sprite;
   import mmo.interfaces.IInitService;
   
   public interface IMoodService extends IInitService
   {
      
      function getMoodView(param1:int, param2:Function) : void;
      
      function getMoodIcon(param1:int, param2:Number = 50, param3:Number = 50) : Sprite;
      
      function showSelectMoodPanel() : void;
      
      function getMyActiveMoodId(param1:Function = null) : int;
   }
}

