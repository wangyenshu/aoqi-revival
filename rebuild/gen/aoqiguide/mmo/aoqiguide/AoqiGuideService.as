// LATER: decompiled from the live aoqiguide/aoqiguideservice.swf (the 2014 copy is lost), written by tools/gen_module.py.
// REVIVAL: patched (tools/data/module-patches.json): the live service's showMainPanel is empty (the later game dropped the 奥奇指引 panel); the 2014 star at the right of the scene opened it: it opens the manager's main panel again (aoqiguide/aoqiguidepanel_res, a file of November 2013).
package mmo.aoqiguide
{
   import flash.display.Sprite;
   import flash.events.EventDispatcher;
   import mmo.aoqiguide.fivekingguide.FiveKingGuideManager;
   import mmo.aoqiguide.fivekingguide.task.xiaonuo.XiaoNuoManager;
   import mmo.aoqiguide.question.PrizeHandler;
   import mmo.aoqiguide.ui.TipsPanel;
   import mmo.common.helper.ActUtil;
   import mmo.interfaces.InitServiceEvent;
   import mmo.interfaces.ServiceContainer;
   import mmo.interfaces.antiaddiction.IAntiAddiction;
   import mmo.interfaces.aoqiguide.IAoqiGuideService;
   
   public class AoqiGuideService extends EventDispatcher implements IAoqiGuideService
   {
      
      public function AoqiGuideService()
      {
         super();
      }
      
      public function init() : void
      {
         AoqiGuideManager.instance.init(this.onInited);
      }
      
      public function addIcon() : void
      {
      }
      
      public function showMainPanel() : void
      {
         AoqiGuideManager.instance.showMainPanel();
      }
      
      public function showPowerTest(param1:int = 0) : void
      {
         AoqiGuideManager.instance.showPowerMeterPanel(param1);
      }
      
      public function showGoToHitMonsterPanel() : void
      {
         var _loc1_:int = 10;
         var _loc2_:TipsPanel = new TipsPanel("aoqiguide/tipsres/tipsres" + _loc1_,"mmo.aoqiguide.TipsRes" + _loc1_);
         _loc2_.showPanel();
      }
      
      private function onInited() : void
      {
         this.dispatchEvent(new InitServiceEvent(InitServiceEvent.onInited,{}));
         AoqiGuideManager.instance.initIcon();
      }
      
      private function afterQuestion(param1:Boolean) : void
      {
         new PrizeHandler().doPrizeHandle(param1);
      }
      
      private function isAntiAddiction() : Boolean
      {
         var _loc1_:IAntiAddiction = ServiceContainer.getService(IAntiAddiction) as IAntiAddiction;
         if(_loc1_.getAvailableTime() <= 0)
         {
            return true;
         }
         return false;
      }
      
      public function showUpLevel() : void
      {
         ActUtil.toShowNewAct("strengthguide2023","showMainPanel_1");
      }
      
      public function showUpGift() : void
      {
         ActUtil.toShowNewAct("strengthguide2023","showMainPanel_2");
      }
      
      public function showUpStudy() : void
      {
         ActUtil.toShowNewAct("strengthguide2023","showMainPanel");
      }
      
      public function showUpGod() : void
      {
         ActUtil.toShowNewAct("strengthguide2023","showMainPanel_3");
      }
      
      public function showUpAttbute() : void
      {
         ActUtil.toShowNewAct("strengthguide2023","showMainPanel_1");
      }
      
      public function regPowerBonus(param1:Sprite) : void
      {
         XiaoNuoManager.instance.regPowerBonus(param1);
      }
      
      public function getMyMaxBattlePower() : int
      {
         return AoqiGuideData.instance.maxPower;
      }
      
      public function showUpPotential() : void
      {
         ActUtil.toShowNewAct("strengthguide2023","showMainPanel_4");
      }
      
      public function showUpGoldCoin() : void
      {
         ActUtil.toShowNewAct("strengthguide2023","showMainPanel_2");
      }
      
      public function showUpJinDou() : void
      {
         ActUtil.toShowNewAct("strengthguide2023","showMainPanel_5");
      }
      
      public function showRecommadPetPanel(param1:int = 0) : void
      {
         AoqiGuideManager.instance.showRecommandStrongestPetPanel(param1);
      }
      
      public function showAXiuTask() : void
      {
         FiveKingGuideManager.instance.startTask(1);
      }
   }
}

