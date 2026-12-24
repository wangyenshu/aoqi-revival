// LATER: decompiled from the live aoqiguide/aoqiguideservice.swf (the 2014 copy is lost), written by tools/gen_module.py.
package mmo.aoqiguide.question
{
   import mmo.aoqiguide.AoqiGuideData;
   import mmo.aoqiguide.AoqiGuideManager;
   import mmo.aoqiguide.fivekingguide.FiveKingGuideManager;
   import mmo.common.dialog.NewDialog;
   import mmo.framework.comm.ActivityClient;
   import mmo.framework.comm.SocketClient;
   import mmo.framework.comm.SocketClientEvent;
   import mmo.interfaces.ServiceContainer;
   import mmo.interfaces.aoqiguide.IAoqiGuideService;
   import mmo.interfaces.material.IAmountUpdateService;
   import mmo.interfaces.material.IMaterialGetPanel;
   
   public class PrizeHandler
   {
      
      private static const CD_TIME:Number = 15 * 60;
      
      private const ACTIVITY_ID:int = 32;
      
      private var aus:IAmountUpdateService;
      
      private var _changeSetId:int;
      
      public function PrizeHandler()
      {
         super();
      }
      
      public function doPrizeHandle(param1:Boolean) : void
      {
         SocketClient.instance.addEventListener(ActivityClient.cmdAct,this.onActPrize);
         this.aus = ServiceContainer.getService(IAmountUpdateService);
         this._changeSetId = this.aus.getServerMaterialKey();
         if(param1)
         {
            ActivityClient.instance.act(this.ACTIVITY_ID,2,this._changeSetId);
         }
         else
         {
            ActivityClient.instance.act(this.ACTIVITY_ID,3,this._changeSetId);
         }
      }
      
      private function onActPrize(param1:SocketClientEvent) : void
      {
         var _loc3_:IAoqiGuideService = null;
         var _loc4_:TimeCounter = null;
         var _loc5_:String = null;
         var _loc6_:String = null;
         if(param1.params.ai != this.ACTIVITY_ID)
         {
            return;
         }
         SocketClient.instance.removeEventListener(ActivityClient.cmdAct,this.onActPrize);
         var _loc2_:Boolean = Boolean(param1.params.r);
         if(_loc2_)
         {
            QuestionManager.instance.plusCountNum();
            QuestionManager.instance.isTimeForQuestion = false;
            _loc3_ = ServiceContainer.getService(IAoqiGuideService) as IAoqiGuideService;
            AoqiGuideManager.instance.checkHighLightIcon(null);
            this.showBonus();
            if(!QuestionManager.instance.isReachDayNum())
            {
               _loc4_ = new TimeCounter(CD_TIME);
            }
         }
         else
         {
            _loc5_ = param1.params.er;
            _loc6_ = param1.params.ev;
            NewDialog.showFailMessage("答题失败 ，er/ev: " + _loc5_ + ", " + _loc6_);
         }
      }
      
      private function showBonus() : void
      {
         var _loc1_:IMaterialGetPanel = ServiceContainer.getService(IMaterialGetPanel) as IMaterialGetPanel;
         _loc1_.showPanelWithChangeSet(this._changeSetId,this.openGuidePanel,true);
      }
      
      private function openGuidePanel() : void
      {
         if(!AoqiGuideData.instance.hasAllBonusGet())
         {
            FiveKingGuideManager.instance.showPanel();
         }
      }
   }
}

