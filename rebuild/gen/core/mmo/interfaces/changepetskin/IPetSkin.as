// LATER: decompiled from the live library_interfaces.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.interfaces.changepetskin
{
   import mmo.interfaces.pet.data.PetDictionaryDataItem;
   
   public interface IPetSkin
   {
      
      function get id() : int;
      
      function get name() : String;
      
      function get raceIdMin() : int;
      
      function get raceId() : int;
      
      function get dicData() : PetDictionaryDataItem;
      
      function get availablePets() : Vector.<IPetSkinAvailablePet>;
      
      function get group() : Vector.<IPetSkin>;
      
      function isShow() : Boolean;
      
      function isNew() : Boolean;
      
      function isVoice() : Boolean;
      
      function isPoster() : Boolean;
      
      function isInteractive() : Boolean;
      
      function isFusionPoster() : Boolean;
      
      function hasXInteractivePosterRes() : Boolean;
   }
}

