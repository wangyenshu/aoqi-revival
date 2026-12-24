// LATER: decompiled from the live aoqiguide/aoqiguideservice.swf (the 2014 copy is lost), written by tools/gen_module.py.
package mmo.aoqiguide.guide
{
   import flash.events.Event;
   import mmo.aoqiguide.AoqiGuideManager;
   import mmo.common.dialog.NewDialog;
   import mmo.common.eventdispatcher.CommonEventDispatcher;
   import mmo.interfaces.ServiceContainer;
   import mmo.interfaces.scene.SceneNames;
   import mmo.interfaces.task.ITaskService;
   import mmo.interfaces.task.data.UserTask;
   import mmo.play.scene.SceneManager;
   import mmo.play.scene.SceneManagerEvent;
   
   public class AoqiGuide_Phase2 implements IGuide
   {
      
      private var taskService:ITaskService = ServiceContainer.getService(ITaskService) as ITaskService;
      
      public function AoqiGuide_Phase2()
      {
         super();
      }
      
      public function guide() : void
      {
         var _loc1_:UserTask = null;
         var _loc2_:Array = null;
         if(this.taskService.isUserTaskFinish(148))
         {
            NewDialog.showSucceedMessage("你已经完成了初级精灵师的试炼了！");
         }
         else if(!this.taskService.isUserTaskDoing(148))
         {
            if(SceneManager.getInstance().loadedSceneInfo.sceneName == SceneNames.TRAINING_CAMP)
            {
               AoqiGuideManager.instance.dismissMainPanel();
               this.dispatchEventOpenTask();
            }
            else
            {
               SceneManager.getInstance().addEventListener(SceneManagerEvent.SCENE_INITED,this.onSceneInit);
               SceneManager.getInstance().loadScene(SceneNames.TRAINING_CAMP);
            }
         }
         else
         {
            _loc1_ = this.taskService.getUserTask(148);
            _loc2_ = ["trainingcamp","practiceroom","practiceroom","practiceroom","practiceroom","practiceroom","trainingcamp"];
            AoqiGuideManager.instance.dismissMainPanel();
            SceneManager.getInstance().loadScene(_loc2_[_loc1_.curStepId - 1]);
         }
      }
      
      private function onSceneInit(param1:SceneManagerEvent) : void
      {
         SceneManager.getInstance().removeEventListener(SceneManagerEvent.SCENE_INITED,this.onSceneInit);
         this.dispatchEventOpenTask();
      }
      
      private function dispatchEventOpenTask() : void
      {
         CommonEventDispatcher.instance.dispatchEvent(new Event("autostarttask148"));
      }
   }
}

