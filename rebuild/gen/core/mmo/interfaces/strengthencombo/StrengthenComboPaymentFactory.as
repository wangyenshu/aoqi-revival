// LATER: decompiled from the live library_interfaces.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.interfaces.strengthencombo
{
   public class StrengthenComboPaymentFactory
   {
      
      public var beforePay:Function = null;
      
      public var doPay:Function = null;
      
      public var afterPay:Function = null;
      
      public function StrengthenComboPaymentFactory()
      {
         super();
      }
      
      public static function getSimple(param1:Function, param2:Function = null) : StrengthenComboPaymentBase
      {
         var _loc3_:StrengthenComboPaymentFactory = new StrengthenComboPaymentFactory();
         _loc3_.doPay = param1;
         _loc3_.afterPay = param2;
         return _loc3_.newPayment();
      }
      
      public function newPayment() : StrengthenComboPaymentBase
      {
         return new InternalStrengthenComboPayment(this);
      }
   }
}

import mmo.common.aoqi.strengthen.AQSOutDetails;
import mmo.interfaces.strengthencombo.StrengthenComboItem;
import mmo.interfaces.strengthencombo.StrengthenComboPaymentBase;
import mmo.interfaces.strengthencombo.StrengthenComboPaymentFactory;

class InternalStrengthenComboPayment extends StrengthenComboPaymentBase
{
   
   private var _factory:StrengthenComboPaymentFactory;
   
   public function InternalStrengthenComboPayment(param1:StrengthenComboPaymentFactory)
   {
      super();
      this._factory = param1;
   }
   
   override protected function beforePay(param1:StrengthenComboItem, param2:AQSOutDetails, param3:Function) : void
   {
      if(this._factory.beforePay != null)
      {
         this._factory.beforePay(param1,param2,param3);
         return;
      }
      super.beforePay(param1,param2,param3);
   }
   
   override protected function doPay(param1:StrengthenComboItem, param2:AQSOutDetails, param3:Function) : void
   {
      if(this._factory.doPay != null)
      {
         this._factory.doPay(param1,param2,param3);
         return;
      }
      super.doPay(param1,param2,param3);
   }
   
   override protected function afterPay(param1:StrengthenComboItem, param2:AQSOutDetails, param3:Function) : void
   {
      if(this._factory.afterPay != null)
      {
         this._factory.afterPay(param1,param2,param3);
         return;
      }
      super.afterPay(param1,param2,param3);
   }
}
