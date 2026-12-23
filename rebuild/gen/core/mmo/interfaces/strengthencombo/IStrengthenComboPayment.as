// LATER: decompiled from the live library_interfaces.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.interfaces.strengthencombo
{
   import mmo.common.aoqi.strengthen.AQSOutDetails;
   import mmo.interfaces.pet.data.PetBriefInfo;
   
   public interface IStrengthenComboPayment
   {
      
      function whenPetHasBeenPut(param1:StrengthenComboItem, param2:PetBriefInfo, param3:StrengthenComboPutChecker, param4:Function, param5:Array) : void;
      
      function beforePayConfirm(param1:StrengthenComboItem, param2:AQSOutDetails, param3:Function) : void;
      
      function doPayment(param1:StrengthenComboItem, param2:AQSOutDetails, param3:Function) : void;
      
      function afterPayment(param1:StrengthenComboItem, param2:AQSOutDetails, param3:Function) : void;
   }
}

