// REVIVAL: a stand-in written by tools/gen_standins.py: 源兽神觉 came after 2014: none; the 精灵 bag's panel asks for it
package mmo.revival.standin
{
   import flash.display.Sprite;
   import flash.events.EventDispatcher;
   import mmo.interfaces.InitServiceEvent;
   import mmo.interfaces.pet.battle.IBattlePropertySource;
   import mmo.interfaces.pet.data.PetBriefInfo;
   import mmo.interfaces.pet.data.PetSacredEquipment;
   import mmo.interfaces.pet.data.PetSacredEquipmentSlot;
   import mmo.interfaces.sacredequipment.ISacredEquipmentInfo;
   import mmo.interfaces.sacredequipment.ISacredEquipmentService;

   public class SacredEquipmentService2014 extends EventDispatcher implements ISacredEquipmentService
   {
      public function SacredEquipmentService2014()
      {
         super();
      }

      public function init() : void
      {
         this.dispatchEvent(new InitServiceEvent(InitServiceEvent.onInited, {}));
      }

      public function showMainPanel(param1:int, param2:int = 0, param3:Boolean = false) : void
      {
      }

      public function showExchangePanel() : void
      {
      }

      public function showCostListPanel(param1:int) : void
      {
      }

      public function getSacredEquipmentInfo(param1:int, param2:int, param3:int) : ISacredEquipmentInfo
      {
         return null;
      }

      public function getStarPorpetyByPetInfo(param1:PetBriefInfo) : Array
      {
         return [];
      }

      public function getStagePorpetyByPetInfo(param1:PetBriefInfo) : Array
      {
         return [];
      }

      public function getSacredEquipmentIcon(param1:PetSacredEquipmentSlot, param2:int = -1, param3:Boolean = true, param4:Boolean = false) : Sprite
      {
         return null;
      }

      public function getStageIcon(param1:int) : Sprite
      {
         return null;
      }

      public function getStarIcon(param1:int) : Sprite
      {
         return null;
      }

      public function getSacredEquipmentName(param1:int) : String
      {
         return "";
      }

      public function getSacredEquipmentNameWithLevel(param1:PetSacredEquipmentSlot) : String
      {
         return "";
      }

      public function getSacredEquipmentDescWithColor(param1:PetSacredEquipmentSlot) : String
      {
         return "";
      }

      public function getMaxBattlePower(param1:PetSacredEquipment) : int
      {
         return 0;
      }

      public function getMaxBattlePowerByInfo(param1:String) : int
      {
         return 0;
      }

      public function getBattlePower(param1:PetSacredEquipment) : int
      {
         return 0;
      }

      public function isPerfect(param1:PetSacredEquipment) : Boolean
      {
         return false;
      }

      public function getMaxStarLevel(param1:int) : int
      {
         return 0;
      }

      public function getMaxStageLevel(param1:int) : int
      {
         return 0;
      }

      public function isAvailableId(param1:int) : Boolean
      {
         return false;
      }

      public function getStarUpgradeMaterial(param1:int, param2:int) : Array
      {
         return [];
      }

      public function getStageUpgradeMaterial(param1:int, param2:int, param3:int) : Array
      {
         return [];
      }

      public function showHandBook() : void
      {
      }

      public function showHandBookInfoPanel(param1:int) : void
      {
      }

      public function getBattleProperty(param1:PetSacredEquipment) : IBattlePropertySource
      {
         return null;
      }
   }
}
