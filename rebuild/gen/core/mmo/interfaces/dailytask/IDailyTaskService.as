// LATER: decompiled from the live library_interfaces.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.interfaces.dailytask
{
   import flash.display.MovieClip;
   import mmo.interfaces.IInitService;
   
   public interface IDailyTaskService extends IInitService
   {
      
      function showDailyTaskPanel(param1:int = -1) : void;
      
      function showDailyTaskPanelSplit(param1:int) : void;
      
      function finishDiamondTask(param1:int) : void;
      
      function getFinishedTasksNum() : int;
      
      function initIcon(param1:MovieClip) : void;
      
      function updateIcon() : void;
   }
}

