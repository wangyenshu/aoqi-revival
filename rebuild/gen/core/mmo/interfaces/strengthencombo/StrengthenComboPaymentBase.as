// LATER: decompiled from the live library_interfaces.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.interfaces.strengthencombo
{
   import mmo.common.aoqi.strengthen.AQSOutDetails;
   import mmo.interfaces.pet.data.PetBriefInfo;
   
   public class StrengthenComboPaymentBase implements IStrengthenComboPayment
   {
      
      public function StrengthenComboPaymentBase()
      {
         super();
      }
      
      public function whenPetHasBeenPut(param1:StrengthenComboItem, param2:PetBriefInfo, param3:StrengthenComboPutChecker, param4:Function, param5:Array) : void
      {
         this.whenPetPut(param1,param2,param3,param4,param5);
      }
      
      public function beforePayConfirm(param1:StrengthenComboItem, param2:AQSOutDetails, param3:Function) : void
      {
         this.beforePay(param1,param2,param3);
      }
      
      public function doPayment(param1:StrengthenComboItem, param2:AQSOutDetails, param3:Function) : void
      {
         this.doPay(param1,param2,param3);
      }
      
      public function afterPayment(param1:StrengthenComboItem, param2:AQSOutDetails, param3:Function) : void
      {
         this.afterPay(param1,param2,param3);
      }
      
      protected function whenPetPut(param1:StrengthenComboItem, param2:PetBriefInfo, param3:StrengthenComboPutChecker, param4:Function, param5:Array) : void
      {
         if(!this.isRequirePet2Compensation())
         {
            param3.checkCanPutWithTips(param2,param4,true,true);
         }
         else
         {
            if(!param3.checkQualified(param2))
            {
               param3.showTipsUnqualified(param2,param4);
               return;
            }
            if(param3.checkReached(param2))
            {
               param5[0].apply();
               return;
            }
         }
      }
      
      protected function beforePay(param1:StrengthenComboItem, param2:AQSOutDetails, param3:Function) : void
      {
         param3.apply();
      }
      
      protected function doPay(param1:StrengthenComboItem, param2:AQSOutDetails, param3:Function) : void
      {
         param3.apply();
      }
      
      protected function afterPay(param1:StrengthenComboItem, param2:AQSOutDetails, param3:Function) : void
      {
         param3.apply();
      }
      
      public function doBeforeNoPetDefault() : Boolean
      {
         return false;
      }
      
      public function panelParams() : Object
      {
         return {};
      }
      
      public function isUseCompensationInquiry() : Boolean
      {
         return true;
      }
      
      public function isUseStrengthenCompletion() : Boolean
      {
         return true;
      }
      
      public function isRequirePet2Compensation() : Boolean
      {
         return false;
      }
   }
}

