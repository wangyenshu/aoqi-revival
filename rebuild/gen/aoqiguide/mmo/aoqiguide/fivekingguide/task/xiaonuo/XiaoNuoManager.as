// LATER: decompiled from the live aoqiguide/aoqiguideservice.swf (the 2014 copy is lost), written by tools/gen_module.py.
package mmo.aoqiguide.fivekingguide.task.xiaonuo
{
   import flash.display.MovieClip;
   import flash.display.Sprite;
   import flash.system.ApplicationDomain;
   import mmo.aoqiguide.AoqiGuideData;
   import mmo.aoqiguide.fivekingguide.task.xiaonuo.config.XiaoNuoTaskConfig;
   import mmo.aoqiguide.fivekingguide.task.xiaonuo.panel.TaskNotOpenPanel;
   import mmo.aoqiguide.ui.component.PowerBonus;
   import mmo.common.dialog.NewDialogWithCallback;
   import mmo.common.utils.panel.helper.ClickHelper;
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
   
   public class XiaoNuoManager
   {
      
      private static var _instance:XiaoNuoManager;
      
      private static const GetXiaoNuoTaskId:int = 502;
      
      private static const FileUrl:String = "aoqiguide/fivekingguide/xiaonuo/";
      
      private static const ClsStr:String = "mmo.fivekingguide.xiaonuo.";
      
      private static const XiaoNuoGuide_PlayMovie:String = "xiaonuoguide_playmovie";
      
      private var _taskService:ITaskService = ServiceContainer.getService(ITaskService);
      
      private var _interactHelper:IInteractHelper = ServiceContainer.getService(IInteractHelper) as IInteractHelper;
      
      public function XiaoNuoManager()
      {
         super();
      }
      
      public static function get instance() : XiaoNuoManager
      {
         if(_instance == null)
         {
            _instance = new XiaoNuoManager();
         }
         return _instance;
      }
      
      public function showPanel() : void
      {
         if(this._taskService.isUserTaskFinish(504))
         {
            this.showShenNuoYaTask();
            return;
         }
         var _loc1_:int = int(this._taskService.getTaskDoingStep(504));
         switch(_loc1_)
         {
            case 1:
               if(!this._interactHelper.doSthTheFirstTime(XiaoNuoGuide_PlayMovie,this.playStartmovie))
               {
                  this.showXiaoNuoGet();
               }
               break;
            case 2:
               if(this.checkZhanDouLi(XiaoNuoTaskConfig.ZDLConfig[0]))
               {
                  this._taskService.finishTask("504_2");
                  this._interactHelper.loadPlayMovie(FileUrl + "nuoyao_movie",ClsStr + "NuoYaMovie",this.showNuoYaTask);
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
         this._interactHelper.loadPlayMovie(FileUrl + "xiaonuo_movie",ClsStr + "XiaoNuoMovie",this.showXiaoNuoGet);
      }
      
      public function showXiaoNuoGet() : void
      {
         var cl:CustomLoader;
         var onGameLoaded:Function;
         var tmpDomain:ApplicationDomain = null;
         if(this.checkGetXiaoNuo())
         {
            return;
         }
         tmpDomain = ApplicationDomainGetter.getTempDomain();
         cl = new CustomLoader(ResPriority.HIGH,true,tmpDomain);
         onGameLoaded = function(param1:CustomLoaderEvent):*
         {
            var _loc2_:Class = tmpDomain.getDefinition("mmo.interact.ext.xiaonuoget.XiaonuoGet") as Class;
            var _loc3_:IShowPanel = new _loc2_() as IShowPanel;
            IExecutable(_loc3_).exec(["setGetPetCallBack",onGetXiaoNuo]);
            IExecutable(_loc3_).exec(["setInitCallBack",onXiaoNuoGetPanelInit]);
            IShowPanel(_loc3_).showPanel();
         };
         cl.addEventListener(CustomLoaderEvent.onLoadCompleted,onGameLoaded);
         cl.load(["interactext/xiaonuoget/xiaonuoget"],LoadingSpriteType.DIALOG_WITHOUT_CANCLE,true,"正在加载...");
      }
      
      private function checkGetXiaoNuo() : Boolean
      {
         if(this._taskService.isUserTaskFinish(GetXiaoNuoTaskId))
         {
            this.onGetXiaoNuo();
            return true;
         }
         return false;
      }
      
      private function onGetXiaoNuo() : void
      {
         TaskEventDispatcher.instance.addEventListener(TaskEvent.ON_USER_TASK_UPDATE,this.afterGetXiaoNuo);
         this._taskService.finishTask("504_1");
      }
      
      private function afterGetXiaoNuo(param1:TaskEvent) : void
      {
         var evt:TaskEvent = param1;
         var userTask:UserTask = evt.params.t;
         if(userTask.taskId == 504)
         {
            TaskEventDispatcher.instance.removeEventListener(TaskEvent.ON_USER_TASK_UPDATE,this.afterGetXiaoNuo);
            if(this.checkZhanDouLi(XiaoNuoTaskConfig.ZDLConfig[0]))
            {
               this._interactHelper.loadPlayMovie(FileUrl + "nuoyao_movie",ClsStr + "NuoYaMovie",function():*
               {
                  _taskService.finishTask("504_2");
                  showNuoYaTask();
               });
            }
            else
            {
               ResScheduler.getResource(FileUrl + "xiaonuo_res",function(param1:Sprite):*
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
      
      private function showNuoYaTest() : void
      {
         var tmpDomain:ApplicationDomain = null;
         tmpDomain = ApplicationDomainGetter.getTempDomain();
         var cl:CustomLoader = new CustomLoader(ResPriority.HIGH,true,tmpDomain);
         var onGameLoaded:Function = function(param1:CustomLoaderEvent):*
         {
            var _loc2_:Class = tmpDomain.getDefinition("mmo.interact.ext.nuoyatest.NuoYaTest") as Class;
            var _loc3_:IShowPanel = new _loc2_() as IShowPanel;
            IExecutable(_loc3_).exec(["setFinishCallBack",onGetNuoYa]);
            IShowPanel(_loc3_).showPanel();
         };
         cl.addEventListener(CustomLoaderEvent.onLoadCompleted,onGameLoaded);
         cl.load(["interactext/nuoyatest/nuoyatest"],LoadingSpriteType.DIALOG_WITHOUT_CANCLE,true,"正在加载...");
      }
      
      private function onGetNuoYa() : void
      {
         TaskEventDispatcher.instance.addEventListener(TaskEvent.ON_USER_TASK_UPDATE,this.afterGetNuoYa);
         this._taskService.finishTask("504_4");
      }
      
      private function afterGetNuoYa(param1:TaskEvent) : void
      {
         var _loc2_:UserTask = param1.params.t;
         if(_loc2_.taskId == 504)
         {
            TaskEventDispatcher.instance.removeEventListener(TaskEvent.ON_USER_TASK_UPDATE,this.afterGetNuoYa);
            this._interactHelper.loadPlayMovie(FileUrl + "shennuoya_movie",ClsStr + "ShenNuoYaMovie",this.showPanel);
         }
      }
      
      private function onXiaoNuoGetPanelInit(param1:MovieClip) : void
      {
         this.regPowerBonus(param1["bonus"]);
         var _loc2_:ClickHelper = new ClickHelper(param1);
         _loc2_.regClickFunc("story",this.showXiaoNuoStory);
      }
      
      public function regPowerBonus(param1:Sprite) : void
      {
         new PowerBonus(param1);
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
            IExecutable(_loc3_).exec(["ShowMainPanel",onNuoYaTaskFinish,"504_3",0]);
         };
         cl.addEventListener(CustomLoaderEvent.onLoadCompleted,onGameLoaded);
         cl.load(["aoqiguide/nuoya/aoqiguide_nuoya"],LoadingSpriteType.DIALOG_WITHOUT_CANCLE,true,"正在加载...");
      }
      
      private function onNuoYaTaskFinish() : void
      {
         this.showPanel();
      }
      
      private function showShenNuoYaTask() : void
      {
      }
      
      public function showXiaoNuoStory() : void
      {
         ResScheduler.getResource("aoqiguide/fivekingguide/xiaonuo/xiaonuo_comic",function(param1:MovieClip):*
         {
            new InteractDialogBase().showHelper(param1);
         },"mmo.fivekingguide.xiaonuo.XiaoNuoComic");
      }
   }
}

