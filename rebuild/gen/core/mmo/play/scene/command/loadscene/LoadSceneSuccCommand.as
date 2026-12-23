// LATER: decompiled from the live play.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.play.scene.command.loadscene
{
   import mmo.interfaces.ServiceContainer;
   import mmo.interfaces.interact.IInteractService;
   import mmo.interfaces.interact.InteractEvent;
   import mmo.interfaces.survey.ISurvey;
   import mmo.interfaces.task.ext.ITaskExtManager;
   import mmo.interfaces.task.ext.TaskExtManagerEvent;
   import mmo.play.scene.SceneInfo;
   import mmo.play.scene.SceneManager;
   import mmo.play.scene.SceneManagerEvent;
   import mmo.util.command.ISceneCommand;
   import mmo.util.command.SceneSimpleCommand;
   
   public class LoadSceneSuccCommand extends SceneSimpleCommand implements ISceneCommand
   {
      
      private var _params:Object;
      
      private var interactService:IInteractService = IInteractService(ServiceContainer.getService(IInteractService));
      
      private var taskExtManager:ITaskExtManager = ServiceContainer.getService(ITaskExtManager);
      
      private var _downloadCount:int = 0;
      
      public function LoadSceneSuccCommand()
      {
         super();
      }
      
      override public function execute(param1:Object) : void
      {
         var _loc2_:SceneInfo = param1["SceneInfo"] as SceneInfo;
         this._params = {"SceneInfo":_loc2_};
         _loc2_.scene.handleInited();
         this._downloadCount = 0;
         SceneManager.getInstance().dispatchEvent(new SceneManagerEvent(SceneManagerEvent.SCENE_REMOVE_LOADER,this._params));
         if(Boolean(this.interactService.hasLoadSceneExt()) && Boolean(this.taskExtManager.hasAllTaskDownload()))
         {
            this._downloadCount = 2;
            this.dispatchSceneInit();
         }
         else
         {
            this.addLoadAllFirstEnterExt();
            this.addLoadTaskExt();
         }
         succeed(param1);
         var _loc3_:ISurvey = ServiceContainer.getService(ISurvey) as ISurvey;
         _loc3_.sendStatisticsInTwoMin(30126);
      }
      
      private function addLoadAllFirstEnterExt() : void
      {
         if(!this.interactService.hasLoadSceneExt())
         {
            this.interactService.addEventListener(InteractEvent.ALL_INTERACT_INITED,this.onFirstEnterExtLoadDone);
         }
         else
         {
            ++this._downloadCount;
         }
      }
      
      private function addLoadTaskExt() : void
      {
         if(!this.taskExtManager.hasAllTaskDownload())
         {
            this.taskExtManager.addEventListener(TaskExtManagerEvent.onAllTaskInited,this.onTaskExtLoadDone);
         }
         else
         {
            ++this._downloadCount;
         }
      }
      
      private function onFirstEnterExtLoadDone(param1:InteractEvent) : void
      {
         this.interactService.removeEventListener(InteractEvent.ALL_INTERACT_INITED,this.onFirstEnterExtLoadDone);
         ++this._downloadCount;
         this.dispatchSceneInit();
      }
      
      private function onTaskExtLoadDone(param1:TaskExtManagerEvent) : void
      {
         this.taskExtManager.removeEventListener(TaskExtManagerEvent.onAllTaskInited,this.onTaskExtLoadDone);
         ++this._downloadCount;
         this.dispatchSceneInit();
      }
      
      private function dispatchSceneInit() : void
      {
         if(this._downloadCount == 2)
         {
            SceneManager.getInstance().dispatchEvent(new SceneManagerEvent(SceneManagerEvent.SCENE_INITED,this._params));
         }
      }
   }
}

