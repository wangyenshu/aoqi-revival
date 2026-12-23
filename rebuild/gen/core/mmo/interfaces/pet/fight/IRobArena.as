// LATER: decompiled from the live library_interfaces.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.interfaces.pet.fight
{
   import flash.display.MovieClip;
   import mmo.interfaces.IService;
   
   public interface IRobArena extends IService
   {
      
      function showRobArenaPanel() : void;
      
      function getLeftTime() : int;
      
      function getNum(param1:String) : int;
      
      function getTokenIcon() : MovieClip;
      
      function get isInRobArena() : Boolean;
      
      function getTimeMc() : MovieClip;
      
      function getRateMc() : MovieClip;
   }
}

