// LATER: decompiled from the live library_interfaces.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.interfaces.petcollection
{
   import mmo.interfaces.pet.data.PetDictionaryDataItem;
   
   public interface IPetCollectionPsychics
   {
      
      function get raceId() : int;
      
      function get simpleName() : String;
      
      function contains(param1:PetDictionaryDataItem) : Boolean;
   }
}

