// LATER: decompiled from the live library_interfaces.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.interfaces.pet.ride
{
   import mmo.interfaces.material.ridepetcard.RidePetCard;
   
   public interface IRideV2PetCardInfo
   {
      
      function get materialId() : int;
      
      function get cardId() : int;
      
      function get exp() : int;
      
      function get level() : int;
      
      function get remainBattleTimes() : int;
      
      function get location() : int;
      
      function get cardItem() : RidePetCard;
      
      function get skillInfo() : IRideV2SkillInfo;
      
      function get skillInfos() : Array;
      
      function isHungry() : Boolean;
   }
}

