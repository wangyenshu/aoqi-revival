// LATER: decompiled from the live aoqiguide/aoqiguideservice.swf (the 2014 copy is lost), written by tools/gen_module.py.
package mmo.aoqiguide.ui.component
{
   import flash.display.MovieClip;
   import flash.display.Sprite;
   import flash.events.Event;
   import flash.system.ApplicationDomain;
   import mmo.aoqiguide.AoqiGuideData;
   import mmo.aoqiguide.AoqiGuideDefine;
   import mmo.aoqiguide.event.NewAoqiGuideEvent;
   import mmo.common.DisplayUtil;
   import mmo.common.InstanceUtil;
   import mmo.common.loader.LoadResUtil;
   import mmo.common.utils.panel.helper.ClickHelper;
   import mmo.common.utils.tips.TipsManager;
   import mmo.interfaces.ServiceContainer;
   import mmo.interfaces.aoqiguide.IAoqiGuideService;
   import mmo.interfaces.commonhud.ICommonHud;
   import mmo.interfaces.task.ITaskService;
   
   public class PowerBonus
   {
      
      private var taskService:ITaskService;
      
      private var aoqiGuideService:IAoqiGuideService;
      
      private var _clickHelper:ClickHelper;
      
      private var _res:Sprite;
      
      private var dropBar:DropBar;
      
      private var _mcPrize:MovieClip;
      
      private var _mcGet:MovieClip;
      
      private var currentShowDefine:AoqiGuideDefine;
      
      private var canGetBonus:Boolean;
      
      private var isGettingBonus:Boolean = false;
      
      public function PowerBonus(param1:Sprite)
      {
         var res:Sprite = param1;
         this.taskService = ServiceContainer.getService(ITaskService) as ITaskService;
         this.aoqiGuideService = ServiceContainer.getService(IAoqiGuideService) as IAoqiGuideService;
         super();
         this._res = res;
         this._res.visible = false;
         this._res.addEventListener(Event.REMOVED_FROM_STAGE,this.onRemoveFromStage);
         LoadResUtil.downloadTempResHelper("aoqiguide/aoqiguidepowerbonus_res","mmo.aoqiguide.DropBar_res",function(param1:MovieClip, param2:ApplicationDomain):*
         {
            if(_res == null)
            {
               return;
            }
            _res.visible = true;
            DisplayUtil.clearContainer(_res["dropbar"]);
            _res["dropbar"].addChild(param1);
            dropBar = new DropBar(param1);
            _mcPrize = InstanceUtil.getInstance("mmo.aoqiguide.PowerBonus_Prize_res",param2);
            _res["mcPrize"].gotoAndStop(1);
            DisplayUtil.clearContainer(_res["mcPrize"]);
            _res["mcPrize"].addChild(_mcPrize);
            initComponent();
            initListener();
         },this,true);
      }
      
      private function initComponent() : void
      {
         this._mcGet = this._res["mcGet"];
         this.setPage(AoqiGuideData.instance.getCurrentDefineId());
      }
      
      private function initListener() : void
      {
         this._clickHelper = new ClickHelper(this._res);
         this._clickHelper.regClickFunc("mcGet",this.onGetClick);
         this.aoqiGuideService.addEventListener(NewAoqiGuideEvent.REFRESH_MAIN_PANEL,this.refreshPanel);
         this.dropBar.addEventListener(DropBar.ON_TITLE_CHANGE,this.onTitleChange);
      }
      
      private function onRemoveFromStage(param1:Event) : void
      {
         if(this.dropBar != null)
         {
            this.dropBar.removeEventListener(DropBar.ON_TITLE_CHANGE,this.onTitleChange);
            this.dropBar = null;
         }
         this.aoqiGuideService.removeEventListener(NewAoqiGuideEvent.REFRESH_MAIN_PANEL,this.refreshPanel);
         this._res = null;
      }
      
      private function refreshPanel(param1:NewAoqiGuideEvent = null) : void
      {
         this._mcPrize.gotoAndStop(AoqiGuideData.instance.getCurrentDefineId() + 1);
         this.dropBar.reset();
         this.onTitleChange(null);
         this.isGettingBonus = false;
      }
      
      private function onTitleChange(param1:Event) : void
      {
         this.setPage(this.dropBar.getCurrentPage());
      }
      
      private function setPage(param1:int) : void
      {
         this._mcPrize.gotoAndStop(param1 + 1);
         this.currentShowDefine = AoqiGuideData.instance.getGuideDefineById(param1);
         TipsManager.getInstance().removeTips(this._mcGet);
         this._mcGet.mouseChildren = false;
         this._mcGet.gotoAndStop(1);
         this._mcGet.buttonMode = true;
         this.canGetBonus = true;
         DisplayUtil.clearFilters(this._mcGet);
         if(this.taskService.isUserTaskFinish(this.currentShowDefine._taskId))
         {
            this.canGetBonus = false;
            this._mcGet.buttonMode = false;
            DisplayUtil.clearFilters(this._mcGet);
            this._mcGet.gotoAndStop(2);
         }
         else if(!AoqiGuideData.instance.hasAchievedTarget())
         {
            this._mcGet.gotoAndStop(1);
            this.canGetBonus = false;
            DisplayUtil.applyGray(this._mcGet);
            TipsManager.getInstance().addTips(this._mcGet,"你还没有达到目标战斗力哦！");
         }
         else if(this.currentShowDefine._id > AoqiGuideData.instance.getCurrentDefineId())
         {
            this._mcGet.gotoAndStop(1);
            this.canGetBonus = false;
            DisplayUtil.applyGray(this._mcGet);
            TipsManager.getInstance().addTips(this._mcGet,"先领取完前面的奖励吧！");
         }
         this.updateAoqiGuiderHud();
      }
      
      private function updateAoqiGuiderHud() : void
      {
         ServiceContainer.instance.tryGetService("CommonHud",function(param1:ICommonHud, param2:Object):void
         {
            param1.lightHudIcon("aoqiguide",canGetBonus,false);
         });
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
   }
}

