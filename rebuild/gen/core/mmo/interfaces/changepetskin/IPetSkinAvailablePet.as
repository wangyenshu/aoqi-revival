// LATER: decompiled from the live library_interfaces.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.interfaces.changepetskin
{
   import mmo.interfaces.pet.data.PetDictionaryDataItem;
   
   public interface IPetSkinAvailablePet
   {
      
      function get raceId() : int;
      
      function get raceIdNeed() : int;
      
      function get dicData() : PetDictionaryDataItem;
      
      function get dicDataNeed() : PetDictionaryDataItem;
   }
}

