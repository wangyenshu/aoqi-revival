// LATER: decompiled from the live library_interfaces.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.interfaces.rentpet
{
   import mmo.interfaces.pet.data.PetBriefInfo;
   
   public class RentPetInfo
   {
      
      private var petBriefInfo:PetBriefInfo;
      
      private var usernameRentFrom:String;
      
      private var prePetId:int;
      
      public function RentPetInfo()
      {
         super();
      }
      
      public static function parseInfo(param1:Object) : RentPetInfo
      {
         var _loc2_:RentPetInfo = new RentPetInfo();
         param1["isRentPet"] = true;
         param1["ownership"] = 2;
         _loc2_.petBriefInfo = PetBriefInfo.parseInfo(param1);
         _loc2_.usernameRentFrom = param1["everun"];
         _loc2_.prePetId = param1["everpi"];
         return _loc2_;
      }
      
      public function getBriefInfo() : PetBriefInfo
      {
         return this.petBriefInfo;
      }
      
      public function getUsernameRentFrom() : String
      {
         return this.usernameRentFrom;
      }
      
      public function getPrePetId() : int
      {
         return this.prePetId;
      }
   }
}

