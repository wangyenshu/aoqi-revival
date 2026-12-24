// LATER: decompiled from the live aoqiguide/aoqiguideservice.swf (the 2014 copy is lost), written by tools/gen_module.py.
package mmo.aoqiguide.fivekingguide.task.axiu
{
   import flash.display.MovieClip;
   import flash.display.Sprite;
   import flash.system.ApplicationDomain;
   import mmo.aoqiguide.AoqiGuideData;
   import mmo.aoqiguide.fivekingguide.config.FKGConfig;
   import mmo.aoqiguide.fivekingguide.task.axiu.config.AXiuTaskConfig;
   import mmo.aoqiguide.fivekingguide.task.axiu.panel.TaskNotOpenPanel;
   import mmo.aoqiguide.ui.component.PowerBonus;
   import mmo.common.dialog.NewDialog;
   import mmo.common.dialog.NewDialogWithCallback;
   import mmo.common.utils.panel.modaldialog.ModalDialogManager;
   import mmo.interfaces.IExecutable;
   import mmo.interfaces.IShowPanel;
   import mmo.interfaces.ServiceContainer;
   import mmo.interfaces.interacthelper.IInteractHelper;
   import mmo.interfaces.task.ITaskService;
   import mmo.interfaces.task.TaskEvent;
   import mmo.interfaces.task.TaskEventDispatcher;
   import mmo.interfaces.task.data.UserTask;
   import mmo.loader.CustomLoader;
   import mmo.loader.CustomLoaderEvent;
   import mmo.loader.LoadingSpriteType;
   import mmo.loader.domain.ApplicationDomainGetter;
   import mmo.loader.scheduler.ResPriority;
   import mmo.loader.scheduler.ResScheduler;
   import mmo.play.dialog.InteractDialogBase;
   
   public class AXiuManager
   {
      
      private static var _instance:AXiuManager;
      
      private static const FileUrl:String = "aoqiguide/fivekingguide/axiu/";
      
      private static const ClsStr:String = "mmo.fivekingguide.axiu.";
      
      private static const AXiuGuide_PlayMovie:String = "axiuguide_playmovie0";
      
      private var _taskService:ITaskService = ServiceContainer.getService(ITaskService);
      
      private var _interactHelper:IInteractHelper = ServiceContainer.getService(IInteractHelper) as IInteractHelper;
      
      private var _taskId:int;
      
      public function AXiuManager()
      {
         super();
         this._taskId = FKGConfig.TaskIds[1];
      }
      
      public static function get instance() : AXiuManager
      {
         if(_instance == null)
         {
            _instance = new AXiuManager();
         }
         return _instance;
      }
      
      public function showPanel() : void
      {
         if(this._taskService.isUserTaskFinish(this._taskId))
         {
            this.showShenNuoYaTask();
            return;
         }
         var _loc1_:int = int(this._taskService.getTaskDoingStep(this._taskId));
         switch(_loc1_)
         {
            case 1:
               if(!this._interactHelper.doSthTheFirstTime(AXiuGuide_PlayMovie,this.playStartmovie))
               {
                  this.showAXiuGet();
               }
               break;
            case 2:
               if(this.checkZhanDouLi(AXiuTaskConfig.ZDLConfig[0]))
               {
                  this._taskService.finishTask(this._taskId + "_2");
                  this._interactHelper.loadPlayMovie(FileUrl + "xiuer_movie",ClsStr + "XiuErMovie",this.showNuoYaTask);
               }
               else
               {
                  new TaskNotOpenPanel(0).show();
               }
               break;
            case 3:
               this.showNuoYaTask();
               break;
            case 4:
               this.showNuoYaTest();
               break;
            case 5:
               this.showShenNuoYaTask();
         }
      }
      
      private function playStartmovie() : void
      {
         this._interactHelper.loadPlayMovie(FileUrl + "axiu_movie",ClsStr + "AXiuMovie",this.showAXiuGet);
      }
      
      public function showAXiuGet() : void
      {
         var tmpDomain:ApplicationDomain = null;
         tmpDomain = ApplicationDomainGetter.getTempDomain();
         var cl:CustomLoader = new CustomLoader(ResPriority.HIGH,true,tmpDomain);
         var onGameLoaded:Function = function(param1:CustomLoaderEvent):*
         {
            var _loc2_:Class = tmpDomain.getDefinition("mmo.interact.ext.axiuget.AxiuGet") as Class;
            var _loc3_:IShowPanel = new _loc2_() as IShowPanel;
            IExecutable(_loc3_).exec(["setGetPetCallBack",onGetXiaoNuo]);
            IExecutable(_loc3_).exec(["setInitCallBack",onXiaoNuoGetPanelInit]);
            IShowPanel(_loc3_).showPanel();
         };
         cl.addEventListener(CustomLoaderEvent.onLoadCompleted,onGameLoaded);
         cl.load(["interactext/axiuget/axiuget"],LoadingSpriteType.DIALOG_WITHOUT_CANCLE,true,"正在加载...");
      }
      
      private function onGetXiaoNuo() : void
      {
         TaskEventDispatcher.instance.addEventListener(TaskEvent.ON_USER_TASK_UPDATE,this.afterGetXiaoNuo);
         this._taskService.finishTask(this._taskId + "_1");
      }
      
      private function onXiaoNuoGetPanelInit(param1:MovieClip) : void
      {
         this.regPowerBonus(param1["bonus"]);
      }
      
      public function regPowerBonus(param1:Sprite) : void
      {
         new PowerBonus(param1);
      }
      
      private function afterGetXiaoNuo(param1:TaskEvent) : void
      {
         var evt:TaskEvent = param1;
         var userTask:UserTask = evt.params.t;
         if(userTask.taskId == this._taskId)
         {
            TaskEventDispatcher.instance.removeEventListener(TaskEvent.ON_USER_TASK_UPDATE,this.afterGetXiaoNuo);
            if(this.checkZhanDouLi(AXiuTaskConfig.ZDLConfig[0]))
            {
               this._interactHelper.loadPlayMovie(FileUrl + "xiuer_movie",ClsStr + "XiuErMovie",function():*
               {
                  _taskService.finishTask(_taskId + "_2");
                  showNuoYaTask();
               });
            }
            else
            {
               ResScheduler.getResource(FileUrl + "axiu_res",function(param1:Sprite):*
               {
                  MovieClip(param1["msg"]).gotoAndStop(1);
                  NewDialogWithCallback.showCustomDialog(param1,showPanel);
               },ClsStr + "NextTask");
            }
         }
      }
      
      private function checkZhanDouLi(param1:int) : Boolean
      {
         return AoqiGuideData.instance.maxPower >= param1;
      }
      
      private function showNuoYaTask() : void
      {
         var tmpDomain:ApplicationDomain = null;
         tmpDomain = ApplicationDomainGetter.getTempDomain();
         var cl:CustomLoader = new CustomLoader(ResPriority.HIGH,true,tmpDomain);
         var onGameLoaded:Function = function(param1:CustomLoaderEvent):*
         {
            var _loc2_:Class = tmpDomain.getDefinition("mmo.aoqiguide.nuoya.AoqiGuide_NuoYa") as Class;
            var _loc3_:IExecutable = new _loc2_() as IExecutable;
            IExecutable(_loc3_).exec(["ShowMainPanel",onNuoYaTaskFinish,_taskId + "_3",1]);
         };
         cl.addEventListener(CustomLoaderEvent.onLoadCompleted,onGameLoaded);
         cl.load(["aoqiguide/nuoya/aoqiguide_nuoya"],LoadingSpriteType.DIALOG_WITHOUT_CANCLE,true,"正在加载...");
      }
      
      private function onNuoYaTaskFinish() : void
      {
         this.showPanel();
      }
      
      public function showAXiuStory() : void
      {
         ResScheduler.getResource("aoqiguide/fivekingguide/axiu/axiu_comic",function(param1:MovieClip):*
         {
            new InteractDialogBase().showHelper(param1);
         },"mmo.fivekingguide.axiu.AXiuComic");
      }
      
      private function showNuoYaTest() : void
      {
         var tmpDomain:ApplicationDomain = null;
         tmpDomain = ApplicationDomainGetter.getTempDomain();
         var cl:CustomLoader = new CustomLoader(ResPriority.HIGH,true,tmpDomain);
         var onGameLoaded:Function = function(param1:CustomLoaderEvent):*
         {
            var _loc2_:Class = tmpDomain.getDefinition("mmo.interact.ext.xiuertest.XiuErTest") as Class;
            var _loc3_:IShowPanel = new _loc2_() as IShowPanel;
            IExecutable(_loc3_).exec(["setFinishCallBack",onGetNuoYa]);
            IShowPanel(_loc3_).showPanel();
         };
         cl.addEventListener(CustomLoaderEvent.onLoadCompleted,onGameLoaded);
         cl.load(["interactext/xiuertest/xiuertest"],LoadingSpriteType.DIALOG_WITHOUT_CANCLE,true,"正在加载...");
      }
      
      private function onGetNuoYa() : void
      {
         ModalDialogManager.getInstance().clearAll();
         NewDialog.showFailMessage("恭喜你！你已经通过了所有考验！快去奥奇世界其他地方进行冒险吧！");
         this._taskService.finishTask(this._taskId + "_5");
      }
      
      private function afterGetNuoYa(param1:TaskEvent) : void
      {
         var _loc2_:UserTask = param1.params.t;
         if(_loc2_.taskId == this._taskId)
         {
            NewDialog.showFailMessage("恭喜你！你已经通过了所有考验！快去奥奇世界其他地方进行冒险吧！");
         }
      }
      
      private function showShenNuoYaTask() : void
      {
      }
   }
}

