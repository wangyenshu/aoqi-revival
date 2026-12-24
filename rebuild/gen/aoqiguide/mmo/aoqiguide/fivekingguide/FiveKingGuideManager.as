// LATER: decompiled from the live aoqiguide/aoqiguideservice.swf (the 2014 copy is lost), written by tools/gen_module.py.
package mmo.aoqiguide.fivekingguide
{
   import mmo.aoqiguide.fivekingguide.config.FKGConfig;
   import mmo.aoqiguide.fivekingguide.panel.FiveKingDownPanel;
   import mmo.aoqiguide.fivekingguide.task.axiu.AXiuManager;
   import mmo.aoqiguide.fivekingguide.task.xiaonuo.XiaoNuoManager;
   import mmo.interfaces.ServiceContainer;
   import mmo.interfaces.interacthelper.IInteractHelper;
   import mmo.interfaces.task.ITaskService;
   import mmo.interfaces.task.TaskEvent;
   import mmo.interfaces.task.TaskEventDispatcher;
   import mmo.interfaces.task.data.UserTask;
   
   public class FiveKingGuideManager
   {
      
      private static var _instance:FiveKingGuideManager;
      
      private static const FiveKingGuide_PlayMovie:String = "fivekingguide_playmovie";
      
      private var _taskService:ITaskService = ServiceContainer.getService(ITaskService);
      
      private var _interactHelper:IInteractHelper = ServiceContainer.getService(IInteractHelper) as IInteractHelper;
      
      private var _curTask:int;
      
      public function FiveKingGuideManager()
      {
         super();
      }
      
      public static function get instance() : FiveKingGuideManager
      {
         if(_instance == null)
         {
            _instance = new FiveKingGuideManager();
         }
         return _instance;
      }
      
      public function showPanel() : void
      {
         this.showChoosePanel();
      }
      
      private function checkHasDoingTask() : Boolean
      {
         var _loc2_:int = 0;
         var _loc1_:Boolean = false;
         this._curTask = 0;
         for each(_loc2_ in FKGConfig.TaskIds)
         {
            if(this._taskService.isUserTaskDoing(_loc2_))
            {
               this._curTask = _loc2_;
               _loc1_ = true;
               break;
            }
         }
         return _loc1_;
      }
      
      private function checkAllTaskFinish() : Boolean
      {
         var _loc2_:int = 0;
         var _loc1_:Boolean = true;
         for each(_loc2_ in FKGConfig.TaskIds)
         {
            if(!this._taskService.isUserTaskFinish(_loc2_))
            {
               _loc1_ = false;
            }
         }
         if(_loc1_)
         {
            this._curTask = _loc2_;
         }
         return _loc1_;
      }
      
      private function showChoosePanel() : void
      {
         if(!this._interactHelper.doSthTheFirstTime(FiveKingGuide_PlayMovie,this.playMovie))
         {
            this.onShowChoosePanel();
         }
      }
      
      private function playMovie() : void
      {
         this._interactHelper.loadPlayMovie("aoqiguide/fivekingguide/fivekingguide_movie","mmo.aoqiguide.fivekingguide_StartMovie",this.onShowChoosePanel);
      }
      
      private function onShowChoosePanel() : void
      {
         new FiveKingDownPanel().show();
      }
      
      public function startTask(param1:int) : void
      {
         this._curTask = FKGConfig.TaskIds[param1];
         if(this._taskService.isTaskCanStart(this._curTask))
         {
            TaskEventDispatcher.instance.addEventListener(TaskEvent.ON_USER_TASK_ADD,this.onStartTask);
            this._taskService.startTask(this._curTask);
         }
         else
         {
            this.showTaskPanel(param1);
         }
      }
      
      private function onStartTask(param1:TaskEvent) : void
      {
         var _loc2_:UserTask = param1.params.t;
         if(_loc2_.taskId != this._curTask)
         {
            return;
         }
         TaskEventDispatcher.instance.removeEventListener(TaskEvent.ON_USER_TASK_ADD,this.onStartTask);
         this.showTaskPanel(FKGConfig.TaskIds.indexOf(this._curTask));
      }
      
      private function showTaskPanel(param1:int) : void
      {
         switch(param1)
         {
            case 0:
               XiaoNuoManager.instance.showPanel();
               break;
            case 1:
               AXiuManager.instance.showPanel();
         }
      }
   }
}

