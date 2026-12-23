// LATER: decompiled from the live library_interfaces.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.interfaces.equipment4pet
{
   import mmo.interfaces.pet.data.PetBriefInfo;
   
   public interface EInfo
   {
      
      function get id() : int;
      
      function get name() : String;
      
      function get canEquip() : Boolean;
      
      function get desc() : String;
      
      function get maxProperty() : String;
      
      function getWholeValueWithoutExclusive(param1:int) : Array;
      
      function getWholeValueWithExclusive(param1:int, param2:PetBriefInfo = null, param3:Boolean = false) : Array;
      
      function getWholeValueWithExclusiveByRace(param1:int, param2:int) : Array;
      
      function getWholeHideValueWithExclusiveByRace(param1:int) : Array;
      
      function getPropertyDescWithoutExclusive(param1:int, param2:Boolean = true) : String;
      
      function getPropertyDescWithExclusive(param1:int, param2:PetBriefInfo = null, param3:Boolean = false, param4:Boolean = true) : String;
      
      function getTitleDesc(param1:int, param2:Boolean = true) : String;
      
      function getContentDesc(param1:int, param2:PetBriefInfo = null, param3:Boolean = false) : String;
      
      function getWholeDesc(param1:int, param2:PetBriefInfo = null, param3:Boolean = false) : String;
      
      function validateExclusive(param1:PetBriefInfo) : Boolean;
      
      function isExpItem() : Boolean;
      
      function get equipmentType() : int;
      
      function isExclusive() : Boolean;
      
      function isExclusiveGod() : Boolean;
      
      function get idAfterBreak() : int;
      
      function get breakCostStoneNum() : int;
      
      function get oneKeyBreakCost() : int;
      
      function canBreakThrough(param1:PetBriefInfo) : Boolean;
      
      function getBattlePowerByRace(param1:int, param2:int) : int;
   }
}

