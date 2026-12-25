// LATER: decompiled from the live petcollectionv4/petcollection.swf (the 2014 copy is lost), written by tools/gen_module.py.
package mmo.petcollectionv4.filter.checker
{
   import mmo.common.helper.ActUtil;
   import mmo.interfaces.pet.data.PetDictionaryDataItem;
   import mmo.petcollectionv4.other.Pcv4Psychics;
   
   public class PsychicsChecker extends BehalfChecker
   {
      
      private var _psychics:Pcv4Psychics;
      
      private var _name:String;
      
      public function PsychicsChecker(param1:Pcv4Psychics)
      {
         super();
         this._psychics = param1;
         var _loc2_:Array = ActUtil.getPetNameByRaceId(this._psychics.raceId).split("·");
         this._name = _loc2_[_loc2_.length - 1];
      }
      
      override public function get name() : String
      {
         return this._name;
      }
      
      public function get raceId() : int
      {
         return this._psychics.raceId;
      }
      
      override protected function accept(param1:PetDictionaryDataItem) : Boolean
      {
         return this._psychics.contains(param1);
      }
   }
}

