// LATER: decompiled from the live library_interfaces.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.interfaces.petbadge
{
   import flash.display.Sprite;
   import mmo.interfaces.IInitService;
   import mmo.interfaces.pet.battle.IBattlePropertySource;
   import mmo.interfaces.pet.data.PetBadge;
   import mmo.interfaces.pet.data.PetBadgeSlot;
   
   public interface IPetBadgeService extends IInitService
   {
      
      function showMainPanel(param1:int, param2:int = 0, param3:int = 0) : void;
      
      function showJobLevelEffect(param1:int) : void;
      
      function getBadgeIcon(param1:PetBadgeSlot, param2:Boolean) : Sprite;
      
      function getBadgeJobNameWithLevel(param1:PetBadgeSlot) : String;
      
      function getBadgeName(param1:int) : String;
      
      function getBadgeDescWithColor(param1:PetBadgeSlot) : String;
      
      function getMaxBattlePower(param1:PetBadge) : int;
      
      function getBattlePower(param1:PetBadge) : int;
      
      function isPerfect(param1:PetBadge) : Boolean;
      
      function getMaxLevel(param1:int) : int;
      
      function isAvailableId(param1:int) : Boolean;
      
      function getUpgradeMaterial(param1:int) : Array;
      
      function getBattleProperty(param1:PetBadge) : IBattlePropertySource;
   }
}

