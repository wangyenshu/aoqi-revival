// LATER: decompiled from the live library_interfaces.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.interfaces.rentpet
{
   import mmo.interfaces.pet.data.PetBriefInfo;
   
   public class LoanPetInfo
   {
      
      private var petBriefInfo:PetBriefInfo;
      
      private var ownerUsername:String;
      
      public function LoanPetInfo()
      {
         super();
      }
      
      public static function parseInfo(param1:Object) : LoanPetInfo
      {
         var _loc2_:LoanPetInfo = new LoanPetInfo();
         _loc2_.petBriefInfo = PetBriefInfo.parseInfo(param1);
         _loc2_.ownerUsername = param1["un"];
         return _loc2_;
      }
      
      public function RentPetInfo() : *
      {
      }
      
      public function getBriefInfo() : PetBriefInfo
      {
         return this.petBriefInfo;
      }
      
      public function getOwnerUsername() : String
      {
         return this.ownerUsername;
      }
   }
}

