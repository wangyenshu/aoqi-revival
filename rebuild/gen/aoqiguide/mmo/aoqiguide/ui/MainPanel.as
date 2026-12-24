// LATER: decompiled from the live aoqiguide/aoqiguideservice.swf (the 2014 copy is lost), written by tools/gen_module.py.
package mmo.aoqiguide.ui
{
   import flash.display.DisplayObject;
   import flash.display.MovieClip;
   import flash.display.SimpleButton;
   import flash.display.Sprite;
   import flash.events.Event;
   import flash.events.MouseEvent;
   import mmo.aoqiguide.AoqiGuideData;
   import mmo.aoqiguide.AoqiGuideDefine;
   import mmo.aoqiguide.AoqiGuideManager;
   import mmo.aoqiguide.event.NewAoqiGuideEvent;
   import mmo.aoqiguide.ui.component.DropBar;
   import mmo.common.AlignType;
   import mmo.common.DisplayUtil;
   import mmo.common.McDigitHelper;
   import mmo.common.ProgressFullSprite;
   import mmo.common.eventdispatcher.CommonEvent;
   import mmo.common.eventdispatcher.CommonEventDispatcher;
   import mmo.common.utils.panel.modaldialog.ModalDialogManager;
   import mmo.common.utils.tips.TipsManager;
   import mmo.interfaces.ServiceContainer;
   import mmo.interfaces.aoqiguide.IAoqiGuideService;
   import mmo.interfaces.catalog.CatalogNames;
   import mmo.interfaces.catalog.IBookService;
   import mmo.interfaces.chargeactivity.IChargeActivity;
   import mmo.interfaces.navigate.INavigateService;
   import mmo.interfaces.task.ITaskHelper;
   import mmo.interfaces.task.ITaskService;
   import mmo.loader.scheduler.ResScheduler;
   
   public class MainPanel extends PanelBase
   {
      
      private const PAGE_FILE_PATH_PREFIX:String = "aoqiguide/panelpageres/page";
      
      private const PAGE_CLS_NAME_PREFIX:String = "mmo.aoqiguide.Page";
      
      private const CLS_NAME:String = "mmo.aoqiguide.MainPanel_res";
      
      private var taskService:ITaskService = ServiceContainer.getService(ITaskService) as ITaskService;
      
      private var taskHelper:ITaskHelper = ServiceContainer.getService(ITaskHelper) as ITaskHelper;
      
      private var aoqiGuideService:IAoqiGuideService;
      
      private const TIPS_ARRAY:Array = ["","王者无敌—泰格","最强萌星—哆哆咔","新手满级精灵—幻光圣亚特","平民神宠—武月天","不死小强—星•不死星","吃经验果","精灵宝藏","游泳升级","挑战勇者之塔","打怪岛打怪","锻炼塔升级","10钻大礼包","至尊首充豪礼"];
      
      private var myMaxPowerSp:Sprite;
      
      private var _mcGetPrize:MovieClip;
      
      private var targetPowerSp:Sprite;
      
      private var _mcPrize:MovieClip;
      
      private var _mcFight:MovieClip;
      
      private var _mcFightTest:MovieClip;
      
      private var dropBar:DropBar;
      
      private var targetPowerMcList:Array = [];
      
      private var myPowerMcList:Array = [];
      
      private var canGetBonus:Boolean;
      
      private var currentShowDefine:AoqiGuideDefine;
      
      private var isGettingBonus:Boolean = false;
      
      public function MainPanel()
      {
         super(this.CLS_NAME);
      }
      
      override protected function initPanel() : void
      {
         super.initPanel();
         this.aoqiGuideService = ServiceContainer.getService(IAoqiGuideService) as IAoqiGuideService;
         this.aoqiGuideService.addEventListener(NewAoqiGuideEvent.REFRESH_MAIN_PANEL,this.onRefreshPanel);
         var _loc1_:Sprite = panel.getChildByName("dropbar") as Sprite;
         this.dropBar = new DropBar(_loc1_);
         this.dropBar.addEventListener(DropBar.ON_TITLE_CHANGE,this.onTitleChange);
         this.myMaxPowerSp = panel.getChildByName("user") as Sprite;
         this.targetPowerSp = panel.getChildByName("target") as Sprite;
         this._mcGetPrize = panel.getChildByName("mcGetPrize") as MovieClip;
         this._mcPrize = panel.getChildByName("mcPrize") as MovieClip;
         this.initDigitMcList();
         this.setPage(AoqiGuideData.instance.getCurrentDefineId());
         regClickListener("btnGo",this.onGoClick);
         regClickListener("mcGet",this.onGetClick);
         regClickListener("btnGotoVip",this.onGotoVip);
         regClickListener("btnHelp",this.onHelp);
         regClickListener("btnHighPanel",this.onHighPanel);
         regClickListener("btnFightTest",this.onFightTest);
         regClickListener("btnRecommad",this.onOpenRecommandPet);
         CommonEventDispatcher.instance.dispatchEvent(new CommonEvent("GetNewComerWishStatus",{}));
         panel.addEventListener(Event.REMOVED_FROM_STAGE,this.onRemoveFromStage);
         this._mcFight = panel["mcFight"];
         this._mcFight.gotoAndStop(2);
         this._mcFightTest = panel["mcFightTest"];
         this._mcFightTest.gotoAndStop(1);
         this._mcFightTest.buttonMode = true;
         this.initTips();
         if(Boolean(this.taskService.isUserTaskFinish(308)) && Boolean(this.taskService.isUserTaskDoingKey("440_1")))
         {
            this.taskService.finishTask("440_1");
         }
      }
      
      private function initTips() : void
      {
         var _loc2_:SimpleButton = null;
         var _loc1_:int = 1;
         while(_loc1_ < this.TIPS_ARRAY.length)
         {
            _loc2_ = panel["tip" + _loc1_];
            _loc2_.addEventListener(MouseEvent.CLICK,this.onClickMcTip);
            TipsManager.getInstance().addTips(_loc2_,this.TIPS_ARRAY[_loc1_]);
            _loc1_++;
         }
      }
      
      private function onClickMcTip(param1:MouseEvent) : void
      {
         var tipsPanel:TipsPanel = null;
         var evt:MouseEvent = param1;
         var targetName:String = DisplayObject(evt.currentTarget).name;
         var id:int = parseInt(targetName.substring(3));
         if(id == 12)
         {
            ResScheduler.getResource("aoqiguide/aoqiguidepanelvip_res",function():*
            {
               new ToBeVipPanel().show();
            });
         }
         else if(id == 13)
         {
            this.onChargeAct("btnChargeAct_nyxe20140328");
         }
         else
         {
            tipsPanel = new TipsPanel("aoqiguide/tipsres/tipsres" + id,"mmo.aoqiguide.TipsRes" + id);
            tipsPanel.showPanel();
         }
      }
      
      private function onChargeAct(param1:String) : void
      {
         var name:String = null;
         var targetName:String = param1;
         name = targetName.split("_")[1];
         ProgressFullSprite.show();
         ServiceContainer.tryGetService(IChargeActivity,function(param1:IChargeActivity, param2:Object):void
         {
            ProgressFullSprite.close();
            param1.showMainPanelByName(name);
         });
      }
      
      private function onFightTest() : void
      {
         AoqiGuideManager.instance.dismissMainPanel();
         AoqiGuideManager.instance.showPowerMeterPanel();
      }
      
      private function onHighPanel() : void
      {
         AoqiGuideManager.instance.dismissMainPanel();
         AoqiGuideManager.instance.showHighPanel();
      }
      
      private function onOpenRecommandPet() : void
      {
         AoqiGuideManager.instance.dismissMainPanel();
         AoqiGuideManager.instance.showRecommandStrongestPetPanel();
      }
      
      private function onGotoVip() : void
      {
         ProgressFullSprite.show();
         ServiceContainer.tryGetService(INavigateService,function(param1:INavigateService, param2:Object):void
         {
            ProgressFullSprite.close();
            param1.goToVip();
         });
      }
      
      private function onHelp() : void
      {
         ProgressFullSprite.show();
         ServiceContainer.instance.tryGetService(IBookService,function(param1:IBookService, param2:Object):void
         {
            ProgressFullSprite.close();
            param1.showCatalogAt(CatalogNames.PET_CATALOG,8,1);
         });
      }
      
      private function onRemoveFromStage(param1:Event) : void
      {
         this.aoqiGuideService.removeEventListener(NewAoqiGuideEvent.REFRESH_MAIN_PANEL,this.onRefreshPanel);
         this.disposeSysMsg();
      }
      
      override protected function onCloseClick() : void
      {
         AoqiGuideManager.instance.dismissMainPanel();
      }
      
      private function onTitleChange(param1:Event) : void
      {
         this.setPage(this.dropBar.getCurrentPage());
      }
      
      private function setPage(param1:int) : void
      {
         this._mcPrize.gotoAndStop(param1 + 1);
         this.currentShowDefine = AoqiGuideData.instance.getGuideDefineById(param1);
         this.setBattlePower(this.currentShowDefine._fightPower,AoqiGuideData.instance.maxPower);
         var _loc2_:MovieClip = panel.getChildByName("mcGet") as MovieClip;
         TipsManager.getInstance().removeTips(_loc2_);
         _loc2_.mouseChildren = false;
         _loc2_.gotoAndStop(1);
         _loc2_.buttonMode = true;
         this.canGetBonus = true;
         DisplayUtil.clearFilters(_loc2_);
         if(this.taskService.isUserTaskFinish(this.currentShowDefine._taskId))
         {
            this.canGetBonus = false;
            _loc2_.buttonMode = false;
            DisplayUtil.clearFilters(_loc2_);
            _loc2_.gotoAndStop(2);
         }
         else if(!AoqiGuideData.instance.hasAchievedTarget())
         {
            _loc2_.gotoAndStop(1);
            this.canGetBonus = false;
            DisplayUtil.applyGray(_loc2_);
            TipsManager.getInstance().addTips(_loc2_,"你还没有达到目标战斗力哦！");
         }
         else if(this.currentShowDefine._id > AoqiGuideData.instance.getCurrentDefineId())
         {
            _loc2_.gotoAndStop(1);
            this.canGetBonus = false;
            DisplayUtil.applyGray(_loc2_);
            TipsManager.getInstance().addTips(_loc2_,"先领取完前面的奖励吧！");
         }
      }
      
      private function initDigitMcList() : void
      {
         var _loc2_:MovieClip = null;
         var _loc1_:* = 4;
         while(_loc1_ >= 0)
         {
            _loc2_ = this.myMaxPowerSp.getChildByName("mc" + _loc1_) as MovieClip;
            this.myPowerMcList.push(_loc2_);
            _loc2_ = this.targetPowerSp.getChildByName("mc" + _loc1_) as MovieClip;
            this.targetPowerMcList.push(_loc2_);
            _loc1_--;
         }
      }
      
      private function setBattlePower(param1:int, param2:int) : void
      {
         if(param1 > param2)
         {
            this.targetPowerSp.visible = true;
            this._mcGetPrize.gotoAndStop(1);
            McDigitHelper.intToMC(param1 - param2,this.targetPowerMcList,{
               "needZero":0,
               "numByRight":1
            });
         }
         else
         {
            this.targetPowerSp.visible = false;
            this._mcGetPrize.gotoAndStop(2);
         }
         McDigitHelper.intToMC(param2,this.myPowerMcList,{
            "needZero":0,
            "numByRight":1
         });
      }
      
      private function onGoClick() : void
      {
         this.currentShowDefine._guide.guide();
      }
      
      private function onGetClick() : void
      {
         var _loc2_:int = 0;
         if(!this.canGetBonus)
         {
            return;
         }
         if(this.isGettingBonus)
         {
            return;
         }
         var _loc1_:AoqiGuideDefine = AoqiGuideData.instance.getCurrentGuideDefine();
         var _loc3_:int = _loc1_._id;
         if(AoqiGuideData.instance.isLastDefine(_loc3_))
         {
            _loc2_ = -1;
         }
         else
         {
            _loc2_ = AoqiGuideData.instance.getGuideDefineById(_loc3_ + 1)._fightPower;
         }
         _loc1_._achieveTarget.achieveTarget(_loc1_._taskId,_loc1_._fightPower,_loc2_);
         this.isGettingBonus = true;
      }
      
      private function onRefreshPanel(param1:NewAoqiGuideEvent) : void
      {
         AoqiGuideManager.instance.checkHighLightIcon(null);
         this.refreshPanel();
      }
      
      private function refreshPanel() : void
      {
         this._mcPrize.gotoAndStop(AoqiGuideData.instance.getCurrentDefineId() + 1);
         this.dropBar.reset();
         this.onTitleChange(null);
         this.isGettingBonus = false;
      }
      
      override public function dismiss() : void
      {
         this.aoqiGuideService.removeEventListener(NewAoqiGuideEvent.REFRESH_MAIN_PANEL,this.onRefreshPanel);
         super.dismiss();
         this.disposeSysMsg();
      }
      
      override protected function addToStage() : void
      {
         ModalDialogManager.getInstance().addModalDialogWithChangLayer(panel,AlignType.NONE);
      }
      
      private function disposeSysMsg() : void
      {
      }
   }
}

