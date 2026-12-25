// LATER: decompiled from the live interact/interacthelper (the 2014 copy is lost), written by tools/gen_module.py.
package mmo.interacthelper.hud
{
   import flash.display.InteractiveObject;
   import flash.events.MouseEvent;
   import mmo.interfaces.ServiceContainer;
   import mmo.interfaces.icon.IIconService;
   import mmo.interfaces.survey.ISurvey;
   import mmo.interfaces.task.ITaskService;
   import mmo.interfaces.task.TaskEvent;
   import mmo.interfaces.task.TaskEventDispatcher;
   import mmo.interfaces.task.data.UserTask;
   import mmo.interfaces.task.data.UserTaskState;
   
   public class InteractHudHelper
   {
      
      public function InteractHudHelper()
      {
         super();
      }
      
      public static function addHud(param1:String, param2:String, param3:InteractiveObject, param4:int, param5:String, param6:int = 0, param7:Function = null, param8:int = -1) : *
      {
         var onClickHud:Function = null;
         var callback:Function = null;
         var onFinish:Function = null;
         var iconSvcName:String = param1;
         var iconKey:String = param2;
         var icon:InteractiveObject = param3;
         var priority:int = param4;
         var tips:String = param5;
         var row:int = param6;
         var onClickFunc:Function = param7;
         var surveyId:int = param8;
         onClickHud = function():*
         {
            var _loc1_:ISurvey = ServiceContainer.getService(ISurvey) as ISurvey;
            _loc1_.sendStatisticsInTwoMin(surveyId);
            if(onClickFunc != null)
            {
               onClickFunc.apply();
            }
         };
         var taskService:ITaskService = ServiceContainer.getService(ITaskService) as ITaskService;
         callback = function():*
         {
            var _loc1_:IIconService = ServiceContainer.getService(iconSvcName) as IIconService;
            icon.addEventListener(MouseEvent.CLICK,onClickHud);
            if(_loc1_.getIconByKey(iconKey) == null)
            {
               _loc1_.insert(iconKey,icon,priority,tips,row);
            }
         };
         if(taskService.isUserTaskFinish(1))
         {
            callback.apply();
         }
         else
         {
            onFinish = function(param1:TaskEvent):void
            {
               var _loc2_:UserTask = param1.params.t;
               if(_loc2_.taskId == 1 && _loc2_.state == UserTaskState.FINISH)
               {
                  TaskEventDispatcher.instance.removeEventListener(TaskEvent.ON_USER_TASK_FINISH,onFinish);
                  callback.apply();
               }
            };
            TaskEventDispatcher.instance.addEventListener(TaskEvent.ON_USER_TASK_FINISH,onFinish);
         }
      }
   }
}

