// REVIVAL: a stand-in written by tools/gen_standins.py: 精灵强化 came after 2014: none; the 精灵 bag's panel asks for it
package mmo.revival.standin
{
   import flash.display.Sprite;
   import flash.events.EventDispatcher;
   import mmo.interfaces.InitServiceEvent;
   import mmo.interfaces.pet.data.PetBriefInfo;
   import mmo.interfaces.strengthencombo.IStrengthenComboService;
   import mmo.interfaces.strengthencombo.StrengthenComboDisplayType;
   import mmo.interfaces.strengthencombo.StrengthenComboItem;
   import mmo.interfaces.strengthencombo.StrengthenComboPaymentBase;

   public class StrengthenComboService2014 extends EventDispatcher implements IStrengthenComboService
   {
      public function StrengthenComboService2014()
      {
         super();
      }

      public function init() : void
      {
         this.dispatchEvent(new InitServiceEvent(InitServiceEvent.onInited, {}));
      }

      public function showPanelOnSale() : void
      {
      }

      public function showPanelCombo(param1:String = "") : void
      {
      }

      public function getStrengthenItemDesc(param1:StrengthenComboItem, param2:int = -1) : String
      {
         return "";
      }

      public function getStrengthenItemIcon(param1:StrengthenComboItem, param2:int = -1) : Sprite
      {
         return null;
      }

      public function getStrengthenDisplayWindow(param1:StrengthenComboDisplayType, param2:StrengthenComboItem, param3:int = -1) : Sprite
      {
         return null;
      }

      public function showStrengthenPanel(param1:StrengthenComboItem, param2:StrengthenComboPaymentBase, param3:*) : void
      {
      }

      public function checkPetIsReachCombo(param1:PetBriefInfo, param2:StrengthenComboItem) : Boolean
      {
         return false;
      }

      public function showPetList(param1:*) : void
      {
      }
   }
}
