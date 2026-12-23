// LATER: decompiled from the live library_interfaces.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.interfaces.pet.ride
{
   import flash.display.Sprite;
   import mmo.interfaces.material.Material;
   
   public interface IRideServiceV2 extends IRideService
   {
      
      function get ridingPetIdLast() : int;
      
      function showMainPanel() : void;
      
      function showChargePanel(param1:IRideV2PetCardInfo) : void;
      
      function showUnsealedPanel() : void;
      
      function getItemCardMaterialById(param1:int) : Material;
      
      function getSealCardMaterialById(param1:int) : Material;
      
      function getPetCardMaterialById(param1:int) : Material;
      
      function getUserSealCardNumByMaterialId(param1:int) : int;
      
      function getUserAllPetCardInfos(param1:int = -1) : Array;
      
      function getUserAllPetCardInfosRideable() : Array;
      
      function getItemCardViewByMaterialId(param1:int) : Sprite;
      
      function getAllSealCardDefine() : Array;
      
      function getAllItemCardDefine() : Array;
      
      function getAllPetCardDefine() : Array;
      
      function getSkillInfoByIdAndLevel(param1:int, param2:int) : IRideV2SkillInfo;
      
      function getRidePetCardInfoByOwnId(param1:int) : IRideV2PetCardInfo;
   }
}

