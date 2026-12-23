// LATER: decompiled from the live library_common.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.common.aoqi.reward.process
{
   import mmo.common.aoqi.reward.ActReward;
   import mmo.interfaces.strengthencombo.IStrengthenComboService;
   import mmo.interfaces.strengthencombo.StrengthenComboItem;
   import mmo.interfaces.strengthencombo.StrengthenComboPaymentBase;
   import mmo.play.globalfunctions.forSvc;
   
   public class ActRewardProcessStrengthen extends ActRewardProcessBase
   {
      
      private var _scItem:StrengthenComboItem;
      
      private var _filter:*;
      
      private var _claimFunc:Function;
      
      private var _finFunc:Function;
      
      public function ActRewardProcessStrengthen(param1:ActReward, param2:StrengthenComboItem, param3:*)
      {
         super(param1);
         this._scItem = param2;
         this._filter = param3;
      }
      
      public function get claimFunc() : Function
      {
         return this._claimFunc;
      }
      
      public function get finFunc() : Function
      {
         return this._finFunc;
      }
      
      override public function claimReward(param1:Function, param2:Function) : void
      {
         var func:Function = param1;
         var finFunc:Function = param2;
         this._claimFunc = func;
         this._finFunc = finFunc;
         forSvc(IStrengthenComboService,function(param1:IStrengthenComboService):void
         {
            param1.showStrengthenPanel(_scItem,getSCPayment(),_filter);
         });
      }
      
      protected function getSCPayment() : StrengthenComboPaymentBase
      {
         return new ActStrengthenPayment(this);
      }
   }
}

