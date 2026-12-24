// LATER: decompiled from the live aoqiguide/aoqiguideservice.swf (the 2014 copy is lost), written by tools/gen_module.py.
package mmo.aoqiguide.guide
{
   import flash.display.MovieClip;
   import flash.display.Sprite;
   import flash.system.ApplicationDomain;
   import flash.utils.getDefinitionByName;
   import mmo.aoqiguide.AoqiGuideManager;
   import mmo.aoqiguide.helper.ShowPanelHelper;
   import mmo.common.ProgressFullSprite;
   import mmo.common.dialog.NewDialogWithCallback;
   import mmo.interfaces.ServiceContainer;
   import mmo.interfaces.antiaddiction.IAntiAddiction;
   import mmo.interfaces.catalog.CatalogNames;
   import mmo.interfaces.catalog.IBookService;
   import mmo.interfaces.formation.IFormationService;
   import mmo.interfaces.kingroad.IKingRoadService;
   import mmo.interfaces.petpackage.IPetPackage;
   import mmo.interfaces.task.ITaskHelper;
   import mmo.interfaces.task.ITaskPanelService;
   import mmo.interfaces.task.ITaskService;
   import mmo.interfaces.task.TaskEvent;
   import mmo.interfaces.task.TaskEventDispatcher;
   import mmo.interfaces.task.data.UserTask;
   import mmo.loader.scheduler.ResScheduler;
   import mmo.play.scene.SceneManager;
   import mmo.play.scene.SceneManagerEvent;
   
   public class AoqiGuide_Normal implements IGuide
   {
      
      private var _movieRes:String;
      
      private var _movieName:String;
      
      private var _panelRes:String;
      
      private var _panelName:String;
      
      private var _taskId:int;
      
      private var _bonusPanel:String;
      
      private var _panelType:int;
      
      private var _goScene:String;
      
      private var taskHelper:ITaskHelper = ServiceContainer.getService(ITaskHelper) as ITaskHelper;
      
      private var taskService:ITaskService = ServiceContainer.getService(ITaskService) as ITaskService;
      
      private var antiAddiction:IAntiAddiction = ServiceContainer.getService(IAntiAddiction) as IAntiAddiction;
      
      public function AoqiGuide_Normal(param1:String, param2:String, param3:String, param4:String, param5:int, param6:String, param7:int, param8:String)
      {
         super();
         this._movieRes = param1;
         this._movieName = param2;
         this._panelRes = param3;
         this._panelName = param4;
         this._taskId = param5;
         this._bonusPanel = param6;
         this._panelType = param7;
         this._goScene = param8;
      }
      
      public function guide() : void
      {
         if(this._movieName != "")
         {
            if(ApplicationDomain.currentDomain.hasDefinition(this._movieName))
            {
               this.playMovie();
            }
            else
            {
               ResScheduler.getResource(this._movieRes,function(param1:Sprite):void
               {
                  playMovie();
               });
            }
         }
         else
         {
            this.showPanel();
         }
      }
      
      private function playMovie() : void
      {
         var _loc1_:Class = getDefinitionByName(this._movieName) as Class;
         var _loc2_:MovieClip = new _loc1_();
         this.taskHelper.playMovie(_loc2_,this.showPanel,0,0);
      }
      
      private function showPanel() : void
      {
         if(this._panelName != "")
         {
            if(ApplicationDomain.currentDomain.hasDefinition(this._panelName))
            {
               this.startShowPanel();
            }
            else
            {
               ResScheduler.getResource(this._panelRes,function():void
               {
                  startShowPanel();
               });
            }
         }
         else
         {
            this.checkShowBonus();
         }
      }
      
      private function startShowPanel() : void
      {
         var _loc1_:Class = getDefinitionByName(this._panelName) as Class;
         var _loc2_:Sprite = new _loc1_();
         ShowPanelHelper.instance.showPanel(_loc2_,this.checkShowBonus,this.checkShowBonus);
      }
      
      private function checkShowBonus() : void
      {
         if(this._taskId != -1)
         {
            if(this.taskService.isUserTaskFinish(this._taskId))
            {
               this.showPanelByTypeAndGoScene();
            }
            else if(this.antiAddiction.getAvailableTime() <= 0)
            {
               NewDialogWithCallback.showFailMessage("你已经很疲劳啦，明天再来领奖励吧！",this.showPanelByTypeAndGoScene);
            }
            else
            {
               this.showBonusPanel();
            }
         }
         else
         {
            this.showPanelByTypeAndGoScene();
         }
      }
      
      private function showBonusPanel() : void
      {
         var _loc1_:Class = getDefinitionByName(this._bonusPanel) as Class;
         var _loc2_:Sprite = new _loc1_();
         NewDialogWithCallback.showCustomDialog(_loc2_,this.getBonus,this.getBonus);
      }
      
      private function getBonus() : void
      {
         ProgressFullSprite.show();
         TaskEventDispatcher.instance.addEventListener(TaskEvent.ON_USER_TASK_FINISH,this.onTaskFinish);
         this.taskService.finishTask(this._taskId + "_1");
      }
      
      private function onTaskFinish(param1:TaskEvent) : void
      {
         var _loc2_:UserTask = param1.params.t;
         if(_loc2_.taskId == this._taskId)
         {
            ProgressFullSprite.close();
            TaskEventDispatcher.instance.removeEventListener(TaskEvent.ON_USER_TASK_FINISH,this.onTaskFinish);
            this.taskHelper.showBonusByTaskKey(this._taskId + "_1",this.showPanelByTypeAndGoScene);
         }
      }
      
      private function showPanelByTypeAndGoScene() : void
      {
         if(this._goScene != "")
         {
            AoqiGuideManager.instance.dismissMainPanel();
            if(SceneManager.getInstance().loadedSceneInfo.sceneName != this._goScene)
            {
               SceneManager.getInstance().addEventListener(SceneManagerEvent.SCENE_INITED,this.onSceneInit);
               SceneManager.getInstance().loadScene(this._goScene);
            }
         }
         else
         {
            this.showOtherPanel();
         }
      }
      
      private function onSceneInit(param1:SceneManagerEvent) : void
      {
         SceneManager.getInstance().removeEventListener(SceneManagerEvent.SCENE_INITED,this.onSceneInit);
         this.showOtherPanel();
      }
      
      private function showOtherPanel() : void
      {
         if(this._panelType != -1)
         {
            switch(this._panelType)
            {
               case AoqiGuideNormalPanelType.PETPACKAGE:
                  this.showPetPackage();
                  break;
               case AoqiGuideNormalPanelType.FORMATION:
                  this.showFormationPanel();
                  break;
               case AoqiGuideNormalPanelType.TASKPANEL:
                  this.showTaskPanel();
                  break;
               case AoqiGuideNormalPanelType.KINGROADPANEL:
                  this.showKingRoadPanel();
                  break;
               case AoqiGuideNormalPanelType.STARGODPANEL:
                  this.showStargodPanel();
            }
         }
      }
      
      private function showPetPackage() : void
      {
         ServiceContainer.instance.tryGetService(IPetPackage,function onGetService(param1:IPetPackage, param2:Object):void
         {
            param1.show();
         });
      }
      
      private function showFormationPanel() : void
      {
         var _loc1_:IFormationService = ServiceContainer.getService(IFormationService) as IFormationService;
         _loc1_.showMainPanel(true);
      }
      
      private function showTaskPanel() : void
      {
         ProgressFullSprite.show(false);
         ServiceContainer.tryGetService(ITaskPanelService,function(param1:ITaskPanelService, param2:Object):void
         {
            ProgressFullSprite.close();
            param1.showPanel();
         });
      }
      
      private function showKingRoadPanel() : void
      {
         ProgressFullSprite.show();
         ServiceContainer.instance.tryGetService(IKingRoadService,function(param1:IKingRoadService, param2:Object):*
         {
            ProgressFullSprite.close();
            param1.showKingRoadMap();
         });
      }
      
      private function showStargodPanel() : void
      {
         ProgressFullSprite.show(false);
         ServiceContainer.tryGetService(IBookService,function(param1:IBookService, param2:Object):void
         {
            ProgressFullSprite.close();
            param1.showCatalog(CatalogNames.STARGOD_CATALOG);
         });
      }
   }
}

