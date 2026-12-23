// LATER: decompiled from the live library_interfaces.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.interfaces.task.data
{
   public class UserTaskStarter
   {
      
      public var userTask:UserTask;
      
      public var taskStarter:TaskStarter;
      
      public function UserTaskStarter(param1:UserTask, param2:TaskStarter)
      {
         super();
         this.userTask = param1;
         this.taskStarter = param2;
      }
      
      public function getUserTaskState() : int
      {
         if(this.taskStarter.state > 0)
         {
            if(this.userTask == null || this.userTask.state == UserTaskState.DELETED)
            {
               return 1;
            }
            if(this.userTask.state == UserTaskState.DOING)
            {
               return 0;
            }
            if(this.userTask.state == UserTaskState.FINISH)
            {
               return 2;
            }
            return 3;
         }
         return 3;
      }
   }
}

