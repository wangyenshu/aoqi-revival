// LATER: decompiled from the live weekly/weekly.swf (the 2014 copy is lost), written by tools/gen_module.py.
// REVIVAL: patched (tools/data/module-patches.json): the live 周刊 opens the catalog "weekly" of the later configuration; the 2014 configuration (config.swf?140929) names each issue (weekly0 … weekly127) and its newest in <weekly>, so the newest 2014 issue is opened (奥奇快报第127期, its pages of 29 September 2014).
package mmo.weekly
{
   import flash.display.MovieClip;
   import flash.events.EventDispatcher;
   import flash.events.MouseEvent;
   import flash.system.ApplicationDomain;
   import mmo.common.loader.LoadResUtil;
   import mmo.common.shareobject.LocalStore;
   import mmo.config.ConfigReader;
   import mmo.framework.comm.SocketClient;
   import mmo.interfaces.InitServiceEvent;
   import mmo.interfaces.ServiceContainer;
   import mmo.interfaces.catalog.IBookService;
   import mmo.interfaces.icon.IIconService;
   import mmo.interfaces.survey.ISurvey;
   import mmo.interfaces.task.ITaskService;
   import mmo.interfaces.weekly.IWeeklyService;
   
   public class WeeklyService extends EventDispatcher implements IWeeklyService
   {
      
      private const WeeklyKey:String = "weekly";
      
      private const newStateKey:String = "newStateKey";
      
      private var _pageNum:int;
      
      private var weeklyNo:String;
      
      private var taskService:ITaskService = ServiceContainer.getService(ITaskService) as ITaskService;
      
      private var weeklyIcon:MovieClip;
      
      public function WeeklyService()
      {
         super();
      }
      
      public function init() : void
      {
         var _loc1_:ITaskService = ServiceContainer.getService("TaskService") as ITaskService;
         this.dispatchEvent(new InitServiceEvent(InitServiceEvent.onInited,{}));
      }
      
      public function showLastestWeekly(param1:MovieClip = null, param2:int = 0) : void
      {
         this._pageNum = param2;
         ServiceContainer.instance.tryGetService(IBookService,this.onGetBookService);
         var _loc3_:ITaskService = ServiceContainer.getService(ITaskService) as ITaskService;
         if(_loc3_.isUserTaskFinish(1))
         {
            if(param1 != null)
            {
               this.weeklyIcon = param1;
               this.addIcon();
            }
            this.setRead();
         }
      }
      
      public function showWeeklyAt(param1:String, param2:int = 0) : void
      {
         this.showLastestWeekly(null,param2);
      }
      
      public function addIcon() : void
      {
         var doIt:Function = function(param1:MovieClip):void
         {
            if(isRead())
            {
               param1.gotoAndStop(1);
            }
            else
            {
               param1.gotoAndStop(2);
            }
            param1.buttonMode = true;
            var _loc2_:IIconService = ServiceContainer.getService("IconServiceLeftTop") as IIconService;
            _loc2_.insert("weekly",param1,11,"本周热点");
            param1.addEventListener(MouseEvent.CLICK,showWeekly);
         };
         if(this.weeklyIcon != null)
         {
            doIt(this.weeklyIcon);
            return;
         }
         LoadResUtil.loadRes("weekly/weekly_hud","mmo.weekly.WeeklyButton",function(param1:MovieClip):*
         {
            doIt(weeklyIcon = param1);
         },ApplicationDomain.currentDomain,false);
      }
      
      private function showWeekly(param1:MouseEvent) : void
      {
         var _loc2_:ISurvey = ServiceContainer.getService(ISurvey) as ISurvey;
         _loc2_.sendStatisticsInTwoMin(20001);
         this.showLastestWeekly();
      }
      
      private function onGetBookService(param1:IBookService, param2:Object) : void
      {
         param1.showCatalog(ConfigReader.instance.weekly,this._pageNum);
      }
      
      private function onGetBookServiceByIndex(param1:IBookService, param2:Object) : void
      {
         param1.showCatalog(this.weeklyNo);
      }
      
      public function isRead() : Boolean
      {
         if(LocalStore.getValue(SocketClient.instance.myUserId,this.newStateKey) != ConfigReader.instance.weekly)
         {
            return false;
         }
         return true;
      }
      
      private function setRead() : void
      {
         if(this.isRead())
         {
            return;
         }
         LocalStore.setValue(SocketClient.instance.myUserId,ConfigReader.instance.weekly,this.newStateKey);
         if(this.weeklyIcon)
         {
            this.weeklyIcon.gotoAndStop(1);
         }
      }
   }
}

