// LATER: decompiled from the live library_interfaces.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.interfaces.pet.petdress
{
   import mmo.interfaces.pet.data.PetBriefInfo;
   
   public interface IPetDress
   {
      
      function freshDressPanelByPetId(param1:PetBriefInfo) : void;
      
      function cancelPetDress(param1:PetBriefInfo) : void;
      
      function closePetDress() : void;
      
      function isAbleToBeDress(param1:int) : Boolean;
   }
}

