// LATER: decompiled from the live aoqiguide/aoqiguideservice.swf (the 2014 copy is lost), written by tools/gen_module.py.
package mmo.aoqiguide
{
   import flash.display.MovieClip;
   import flash.events.Event;
   import flash.events.MouseEvent;
   import flash.utils.getDefinitionByName;
   import mmo.aoqiguide.client.AoqiGuideClient;
   import mmo.aoqiguide.event.NewAoqiGuideEvent;
   import mmo.aoqiguide.powermeter.PowerMeterMainPanel;
   import mmo.aoqiguide.powermeter.uppanel.UpAttbutePanel;
   import mmo.aoqiguide.powermeter.uppanel.UpCombinePanel;
   import mmo.aoqiguide.powermeter.uppanel.UpStudyPanel;
   import mmo.aoqiguide.question.QuestionEvent;
   import mmo.aoqiguide.question.QuestionManager;
   import mmo.aoqiguide.recommand.RecommandStrongestPetPanel;
   import mmo.aoqiguide.ui.HighPanel;
   import mmo.aoqiguide.ui.MainPanel;
   import mmo.common.DisplayUtil;
   import mmo.common.ProgressFullSprite;
   import mmo.common.dialog.NewDialog;
   import mmo.common.loader.LoadResUtil;
   import mmo.framework.comm.SocketClient;
   import mmo.framework.comm.SocketClientEvent;
   import mmo.interfaces.ServiceContainer;
   import mmo.interfaces.antiaddiction.AntiAddictionEvent;
   import mmo.interfaces.antiaddiction.IAntiAddiction;
   import mmo.interfaces.aoqiguide.IAoqiGuideService;
   import mmo.interfaces.commonhud.ICommonHud;
   import mmo.interfaces.icon.IIconService;
   import mmo.interfaces.interacthelper.IInteractHelper;
   import mmo.interfaces.task.ITaskService;
   import mmo.loader.scheduler.ResScheduler;
   
   public class AoqiGuideManager
   {
      
      private static var _instance:AoqiGuideManager;
      
      private const ICON_CLS_NAME:String = "mmo.aoqiguide.Icon";
      
      private const HUDTIPS_CLS_NAME:String = "mmo.aoqiguide.HudTips";
      
      private var icon:MovieClip;
      
      private const RES_PATH:String = "aoqiguide/aoqiguidepanel_res";
      
      private var callback:Function;
      
      private var semaphore:int;
      
      private var leftIconService:IIconService;
      
      private var taskService:ITaskService;
      
      private var aoguideService:IAoqiGuideService;
      
      private var iantiaddiction:IAntiAddiction;
      
      private var _hudTips:MovieClip;
      
      private var mainPanel:MainPanel;
      
      private var hasAddFront:Boolean;
      
      public function AoqiGuideManager()
      {
         super();
         this.leftIconService = ServiceContainer.getService("IconServiceLeftTop") as IIconService;
         this.taskService = ServiceContainer.getService(ITaskService) as ITaskService;
         this.aoguideService = ServiceContainer.getService(IAoqiGuideService) as IAoqiGuideService;
         this.iantiaddiction = ServiceContainer.getService(IAntiAddiction) as IAntiAddiction;
      }
      
      public static function get instance() : AoqiGuideManager
      {
         if(_instance == null)
         {
            _instance = new AoqiGuideManager();
         }
         return _instance;
      }
      
      public function init(param1:Function = null) : void
      {
         this.callback = param1;
         SocketClient.instance.addEventListener(AoqiGuideClient.onGetUpdateMaxBattleEffectiveness,this.onBattlePowerChange);
         this.semaphore = 2;
         this.getMaxPower();
         this.onInited();
      }
      
      public function initIcon() : void
      {
      }
      
      private function initIconR() : void
      {
         var cls:Class = getDefinitionByName(this.ICON_CLS_NAME) as Class;
         this.icon = new cls() as MovieClip;
         this.icon.addEventListener(Event.ADDED_TO_STAGE,this.onIconAddedToStage);
         ServiceContainer.instance.tryGetService("CommonHud",function(param1:ICommonHud, param2:Object):void
         {
            param1.addHudIcon("aoqiguide",false,icon,!taskService.isUserTaskFinish(1));
         });
         this.icon.addEventListener(MouseEvent.CLICK,this.onIconClick);
      }
      
      private function onIconRemoveFromStage(param1:Event) : void
      {
         this.removeHudTipListener();
         DisplayUtil.stopAndRemove(this._hudTips);
         this.hasAddFront = false;
      }
      
      private function onIconAddedToStage(param1:Event) : void
      {
         this.checkHighLightIcon(null);
      }
      
      private function getMaxPower() : void
      {
         SocketClient.instance.addEventListener(AoqiGuideClient.cmdGetMaxBattleEffectiveness,this.onGetMaxBattlePower);
         AoqiGuideClient.instance.getMaxBattlePower();
      }
      
      private function onGetMaxBattlePower(param1:SocketClientEvent) : void
      {
         SocketClient.instance.removeEventListener(AoqiGuideClient.cmdGetMaxBattleEffectiveness,this.onGetMaxBattlePower);
         AoqiGuideData.instance.maxPower = param1.params.mx;
         this.onInited();
      }
      
      private function onInited() : void
      {
         --this.semaphore;
         if(this.semaphore <= 0)
         {
            this.callback.apply();
         }
      }
      
      private function onBattlePowerChange(param1:SocketClientEvent) : void
      {
         if(int(param1.params.um) > AoqiGuideData.instance.maxPower)
         {
            AoqiGuideData.instance.maxPower = int(param1.params.um);
            this.aoguideService.dispatchEvent(new NewAoqiGuideEvent(NewAoqiGuideEvent.REFRESH_MAIN_PANEL,null));
            this.checkHighLightIcon(null);
         }
      }
      
      public function checkHighLightIcon(param1:QuestionEvent) : void
      {
         var evt:QuestionEvent = param1;
         if(this.icon == null)
         {
            return;
         }
         if(AoqiGuideData.instance.hasAchievedTarget() && !AoqiGuideData.instance.hasGetCurrentBonus())
         {
            ServiceContainer.instance.tryGetService("CommonHud",function(param1:ICommonHud, param2:Object):void
            {
               param1.lightHudIcon("aoqiguide",true,false);
            });
            this.icon.buttonMode = true;
         }
         else
         {
            ServiceContainer.instance.tryGetService("CommonHud",function(param1:ICommonHud, param2:Object):void
            {
               param1.lightHudIcon("aoqiguide",false,false);
            });
            this.icon.buttonMode = true;
         }
      }
      
      public function show() : void
      {
         this.showMainPanel();
      }
      
      public function showPowerMeterPanel(param1:int = 0) : void
      {
         var _loc2_:IInteractHelper = ServiceContainer.getService(IInteractHelper) as IInteractHelper;
         if(_loc2_.isVeryTired())
         {
            NewDialog.showSucceedMessage("主人，你今天太累了喔，明天再来吧！");
            return;
         }
         var _loc3_:PowerMeterMainPanel = new PowerMeterMainPanel(param1);
         _loc3_.show();
      }
      
      public function showHighPanel() : void
      {
         ResScheduler.getResource("aoqiguide/aoqiguidehighpanel_res",function():*
         {
            var _loc1_:HighPanel = new HighPanel();
            _loc1_.show();
         });
      }
      
      public function showRecommandStrongestPetPanel(param1:int = 0) : void
      {
         var defaultTabId:int = param1;
         this.loadRecommandConfig(function():void
         {
            ResScheduler.getResource("aoqiguide/aoqiguiderecommad_res",function():*
            {
               var _loc1_:RecommandStrongestPetPanel = new RecommandStrongestPetPanel(defaultTabId);
               _loc1_.show();
            });
         });
      }
      
      private function loadRecommandConfig(param1:Function) : void
      {
         var callback:Function = param1;
         LoadResUtil.downloadResHelper("aoqiguide/aoqiguiderecommandconfig","mmo.aoqiguide.recommandconfig.RecommandConfig",function(param1:*):void
         {
            callback.apply();
         });
      }
      
      public function showMainPanel() : void
      {
         if(this.mainPanel == null)
         {
            ProgressFullSprite.show();
            this.loadRes();
         }
         else
         {
            this.mainPanel.show();
         }
      }
      
      private function loadRes() : void
      {
         ResScheduler.getResource(this.RES_PATH,this.onGetRes);
      }
      
      private function onGetRes(param1:*) : void
      {
         ProgressFullSprite.close();
         this.mainPanel = new MainPanel();
         this.mainPanel.show();
      }
      
      public function dismissMainPanel() : void
      {
         if(this.mainPanel == null)
         {
            return;
         }
         this.mainPanel.dismiss();
         this.mainPanel = null;
      }
      
      private function onIconClick(param1:MouseEvent) : void
      {
         this.aoguideService.showMainPanel();
      }
      
      public function updateQuestionReminder(param1:QuestionEvent) : void
      {
         var _loc3_:Class = null;
         if(this.icon == null)
         {
            return;
         }
         var _loc2_:IInteractHelper = ServiceContainer.getService(IInteractHelper) as IInteractHelper;
         if(QuestionManager.instance.isTimeForQuestion && !_loc2_.isVeryTired())
         {
            if(this.hasAddFront)
            {
               return;
            }
            _loc3_ = getDefinitionByName(this.HUDTIPS_CLS_NAME) as Class;
            this._hudTips = new _loc3_() as MovieClip;
            this._hudTips.x = this.icon.x - 36.05;
            this._hudTips.y = this.icon.y + 65.95;
            if(this.icon.parent == null)
            {
               return;
            }
            this.icon.parent.addChild(this._hudTips);
            this._hudTips.mouseEnabled = true;
            this._hudTips.addEventListener(MouseEvent.CLICK,this.onClickHudTip);
            this.hasAddFront = true;
         }
         else
         {
            this.removeHudTipListener();
            DisplayUtil.stopAndRemove(this._hudTips);
            this.hasAddFront = false;
         }
      }
      
      private function onClickHudTip(param1:MouseEvent) : void
      {
         this.aoguideService.showMainPanel();
      }
      
      private function removeHudTipListener() : void
      {
         if(this._hudTips != null)
         {
            this._hudTips.removeEventListener(MouseEvent.CLICK,this.onClickHudTip);
         }
      }
      
      private function onVeryTired(param1:AntiAddictionEvent) : void
      {
         DisplayUtil.stopAndRemove(this._hudTips);
         this.hasAddFront = false;
         this.iantiaddiction.removeEventListener(AntiAddictionEvent.AVAILABLE_TIME_OVER,this.onVeryTired);
      }
      
      public function showUpLevel() : void
      {
         new UpCombinePanel(0).show();
      }
      
      public function showUpGift() : void
      {
         new UpCombinePanel(2).show();
      }
      
      public function showUpPotential() : void
      {
         new UpCombinePanel(4).show();
      }
      
      public function showUpStudy() : void
      {
         new UpStudyPanel().show();
      }
      
      public function showUpGod() : void
      {
         new UpCombinePanel(3).show();
      }
      
      public function showUpAttbute() : void
      {
         new UpAttbutePanel().show();
      }
      
      public function showUpGoldCoin() : void
      {
         new UpCombinePanel(1).show();
      }
      
      public function showUpJinDou() : void
      {
         new UpCombinePanel(5).show();
      }
   }
}

