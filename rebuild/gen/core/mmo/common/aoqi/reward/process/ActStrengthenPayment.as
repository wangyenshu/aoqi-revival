// LATER: decompiled from the live library_common.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.common.aoqi.reward.process
{
   import mmo.common.aoqi.strengthen.AQSOutDetails;
   import mmo.common.object.ObjectCommon;
   import mmo.interfaces.strengthencombo.StrengthenComboItem;
   import mmo.interfaces.strengthencombo.StrengthenComboPaymentBase;
   import mmo.play.dialog.InteractUtil;
   
   public class ActStrengthenPayment extends StrengthenComboPaymentBase
   {
      
      protected var _process:ActRewardProcessStrengthen;
      
      public function ActStrengthenPayment(param1:ActRewardProcessStrengthen)
      {
         super();
         this._process = param1;
      }
      
      override protected function beforePay(param1:StrengthenComboItem, param2:AQSOutDetails, param3:Function) : void
      {
         this.onSCBeforeClaim(param1,param2);
         this._process.beforeClaim(param3);
      }
      
      override protected function doPay(param1:StrengthenComboItem, param2:AQSOutDetails, param3:Function) : void
      {
         this._process.setNewChangeSetId();
         var _loc4_:Object = {"ch":(param2.isCompensationBeenChosen ? 1 : 0)};
         _loc4_ = ObjectCommon.combine(_loc4_,param2.params);
         _loc4_ = ObjectCommon.combine(_loc4_,this._process.getReturningParams());
         _loc4_ = this.onSCReturnParams(param1,param2,_loc4_);
         InteractUtil.applyCallback(this._process.claimFunc,[_loc4_,param3]);
      }
      
      override protected function afterPay(param1:StrengthenComboItem, param2:AQSOutDetails, param3:Function) : void
      {
         var sComboItem:StrengthenComboItem = param1;
         var aqsOutDetails:AQSOutDetails = param2;
         var doNext:Function = param3;
         this._process.afterClaim(function():void
         {
            onSCAfterClaim(sComboItem,aqsOutDetails);
            InteractUtil.applyCallback(doNext);
            InteractUtil.applyCallback(_process.finFunc);
         });
      }
      
      protected function onSCReturnParams(param1:StrengthenComboItem, param2:AQSOutDetails, param3:Object) : Object
      {
         return param3;
      }
      
      protected function onSCBeforeClaim(param1:StrengthenComboItem, param2:AQSOutDetails) : void
      {
      }
      
      protected function onSCAfterClaim(param1:StrengthenComboItem, param2:AQSOutDetails) : void
      {
      }
   }
}

