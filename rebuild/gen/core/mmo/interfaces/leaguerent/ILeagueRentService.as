// LATER: decompiled from the live library_interfaces.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.interfaces.leaguerent
{
   import mmo.interfaces.IInitService;
   import mmo.interfaces.pet.data.PetBriefInfo;
   
   public interface ILeagueRentService extends IInitService
   {
      
      function get isOnline() : Boolean;
      
      function showLeagueRentPanel(param1:String = "PET") : void;
      
      function hasAnyHire() : Boolean;
      
      function getRentPets() : Array;
      
      function getRentPetById(param1:int) : PetBriefInfo;
      
      function getRentPetExpireTime(param1:int) : Number;
      
      function isRentPet(param1:int) : Boolean;
      
      function wasRentPet(param1:int) : Boolean;
      
      function get leaseVersion() : uint;
      
      function guardPetLeaseCallback(param1:Function, param2:Array, param3:Function = null) : Function;
      
      function hasSkinRentPermission(param1:int) : Boolean;
      
      function getRentSkinExpireTime(param1:int) : Number;
   }
}

