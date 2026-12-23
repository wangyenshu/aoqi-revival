// LATER: decompiled from the live library_interfaces.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.interfaces.task
{
   import mmo.interfaces.IInitService;
   import mmo.interfaces.task.data.TaskDefine;
   import mmo.interfaces.task.data.TaskStarter;
   import mmo.interfaces.task.data.UserTask;
   
   public interface ITaskService extends IInitService
   {
      
      function getUserTask(param1:int) : UserTask;
      
      function isUserTaskDoing(param1:int) : Boolean;
      
      function isUserTaskFinish(param1:int) : Boolean;
      
      function getTaskDefine(param1:String) : TaskDefine;
      
      function getTaskDefinesByType(param1:int) : Array;
      
      function getTaskStarter(param1:int) : TaskStarter;
      
      function getTaskStartersByType(param1:int) : Array;
      
      function getTaskStarters() : Object;
      
      function isPreTaskFinish(param1:int) : Boolean;
      
      function addTaskTips(param1:String, param2:String, param3:String) : void;
      
      function getTaskDoingStep(param1:int) : int;
      
      function isTaskCanStart(param1:int) : Boolean;
      
      function getDoingTaskIds() : Array;
      
      function dropTask(param1:int) : void;
      
      function isTaskNotStart(param1:int) : Boolean;
      
      function clientSetData(param1:String, param2:String) : Boolean;
      
      function isUserTaskDoingKey(param1:String) : Boolean;
      
      function isUserTaskFinishKey(param1:String) : Boolean;
      
      function finishTask(param1:String, param2:Array = null) : void;
      
      function startTask(param1:int) : void;
      
      function showTaskTips(param1:String) : void;
      
      function canTaskInit(param1:int) : Boolean;
      
      function getRandomTask() : Array;
      
      function runTaskStepByAssistantMaterial(param1:String, param2:Array) : void;
      
      function get showNpcStarterTasks() : Array;
      
      function set showNpcStarterTasks(param1:Array) : void;
   }
}

