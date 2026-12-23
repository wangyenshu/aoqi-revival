// LATER: decompiled from the live library_interfaces.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.interfaces.strengthencombo
{
   import flash.display.Sprite;
   import mmo.interfaces.IInitService;
   import mmo.interfaces.pet.data.PetBriefInfo;
   
   public interface IStrengthenComboService extends IInitService
   {
      
      function showPanelOnSale() : void;
      
      function showPanelCombo(param1:String = "") : void;
      
      function getStrengthenItemDesc(param1:StrengthenComboItem, param2:int = -1) : String;
      
      function getStrengthenItemIcon(param1:StrengthenComboItem, param2:int = -1) : Sprite;
      
      function getStrengthenDisplayWindow(param1:StrengthenComboDisplayType, param2:StrengthenComboItem, param3:int = -1) : Sprite;
      
      function showStrengthenPanel(param1:StrengthenComboItem, param2:StrengthenComboPaymentBase, param3:*) : void;
      
      function checkPetIsReachCombo(param1:PetBriefInfo, param2:StrengthenComboItem) : Boolean;
      
      function showPetList(param1:*) : void;
   }
}

