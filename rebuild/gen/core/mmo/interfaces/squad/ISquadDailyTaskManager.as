// LATER: decompiled from the live library_interfaces.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.interfaces.squad
{
   import mmo.interfaces.IInitService;
   
   public interface ISquadDailyTaskManager extends IInitService
   {
      
      function finishDailyTask(param1:int, param2:int = -1) : void;
      
      function acceptTask() : void;
      
      function get extData() : int;
      
      function set extData(param1:int) : void;
   }
}

