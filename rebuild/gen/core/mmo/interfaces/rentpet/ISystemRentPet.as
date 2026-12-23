// LATER: decompiled from the live library_interfaces.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.interfaces.rentpet
{
   import mmo.interfaces.formation.FormationPetInfo;
   import mmo.interfaces.pet.data.PetBriefInfo;
   
   public interface ISystemRentPet
   {
      
      function get id() : int;
      
      function get raceId() : int;
      
      function toFormationPet() : FormationPetInfo;
      
      function toPetBriefInfo() : PetBriefInfo;
      
      function get actConf() : IRentPetActConf;
      
      function get type() : SystemRentPetType;
   }
}

