// LATER: decompiled from the live library_interfaces.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.interfaces.sacredequipment
{
   import flash.display.Sprite;
   import mmo.interfaces.IInitService;
   import mmo.interfaces.pet.battle.IBattlePropertySource;
   import mmo.interfaces.pet.data.PetBriefInfo;
   import mmo.interfaces.pet.data.PetSacredEquipment;
   import mmo.interfaces.pet.data.PetSacredEquipmentSlot;
   
   public interface ISacredEquipmentService extends IInitService
   {
      
      function showMainPanel(param1:int, param2:int = 0, param3:Boolean = false) : void;
      
      function showExchangePanel() : void;
      
      function showCostListPanel(param1:int) : void;
      
      function getSacredEquipmentInfo(param1:int, param2:int, param3:int) : ISacredEquipmentInfo;
      
      function getStarPorpetyByPetInfo(param1:PetBriefInfo) : Array;
      
      function getStagePorpetyByPetInfo(param1:PetBriefInfo) : Array;
      
      function getSacredEquipmentIcon(param1:PetSacredEquipmentSlot, param2:int = -1, param3:Boolean = true, param4:Boolean = false) : Sprite;
      
      function getStageIcon(param1:int) : Sprite;
      
      function getStarIcon(param1:int) : Sprite;
      
      function getSacredEquipmentName(param1:int) : String;
      
      function getSacredEquipmentNameWithLevel(param1:PetSacredEquipmentSlot) : String;
      
      function getSacredEquipmentDescWithColor(param1:PetSacredEquipmentSlot) : String;
      
      function getMaxBattlePower(param1:PetSacredEquipment) : int;
      
      function getMaxBattlePowerByInfo(param1:String) : int;
      
      function getBattlePower(param1:PetSacredEquipment) : int;
      
      function isPerfect(param1:PetSacredEquipment) : Boolean;
      
      function getMaxStarLevel(param1:int) : int;
      
      function getMaxStageLevel(param1:int) : int;
      
      function isAvailableId(param1:int) : Boolean;
      
      function getStarUpgradeMaterial(param1:int, param2:int) : Array;
      
      function getStageUpgradeMaterial(param1:int, param2:int, param3:int) : Array;
      
      function showHandBook() : void;
      
      function showHandBookInfoPanel(param1:int) : void;
      
      function getBattleProperty(param1:PetSacredEquipment) : IBattlePropertySource;
   }
}

