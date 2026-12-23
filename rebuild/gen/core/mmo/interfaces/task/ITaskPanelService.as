// LATER: decompiled from the live library_interfaces.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.interfaces.task
{
   import mmo.interfaces.IInitService;
   
   public interface ITaskPanelService extends IInitService
   {
      
      function showPanel(param1:int = 0, param2:String = "") : void;
      
      function showPanelWithTaskId(param1:int) : void;
   }
}

