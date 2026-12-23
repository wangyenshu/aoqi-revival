// LATER: decompiled from the live library_interfaces.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.interfaces.task
{
   import mmo.interfaces.task.data.TaskDefine;
   import mmo.interfaces.task.data.TaskLine;
   import mmo.interfaces.task.data.TaskStarterState;
   import mmo.interfaces.task.data.TaskStarterType;
   import mmo.interfaces.task.data.TaskStepType;
   import mmo.interfaces.task.data.UserTask;
   import mmo.interfaces.task.data.UserTaskState;
   
   public class TaskCompiler
   {
      
      public function TaskCompiler()
      {
         super();
      }
      
      private function compileMe() : void
      {
         var _loc1_:TaskEvent = null;
         var _loc2_:TaskEventDispatcher = null;
         var _loc3_:TaskDefine = null;
         var _loc4_:TaskStepType = null;
         var _loc5_:UserTask = null;
         var _loc6_:UserTaskState = null;
         var _loc7_:TaskLine = null;
         var _loc8_:TaskStarterState = null;
         var _loc9_:TaskStarterType = null;
      }
   }
}

