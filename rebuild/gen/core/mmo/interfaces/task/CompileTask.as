// LATER: decompiled from the live library_interfaces.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.interfaces.task
{
   import mmo.interfaces.task.data.TaskLine;
   import mmo.interfaces.task.data.UserTaskStarter;
   import mmo.interfaces.task.ext.IResourceInitialler;
   import mmo.interfaces.task.ext.ITaskExtManager;
   import mmo.interfaces.task.ext.ITaskExtService;
   import mmo.interfaces.task.ext.TaskExtManagerEvent;
   import mmo.interfaces.task.ext.TaskExtServiceBase;
   import mmo.interfaces.task.ext.TaskExtServiceEvent;
   
   public class CompileTask
   {
      
      public function CompileTask()
      {
         super();
      }
      
      public static function compileMe() : void
      {
         var _loc1_:ITaskExtService = null;
         var _loc2_:TaskExtServiceBase = null;
         var _loc3_:TaskExtServiceEvent = null;
         var _loc4_:ITaskExtManager = null;
         var _loc5_:TaskExtManagerEvent = null;
         var _loc6_:IResourceInitialler = null;
         var _loc7_:TaskLine = null;
         var _loc8_:UserTaskStarter = null;
         var _loc9_:ITaskPanelService = null;
         var _loc10_:TaskResult = null;
      }
   }
}

