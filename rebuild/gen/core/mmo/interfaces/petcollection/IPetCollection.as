// LATER: decompiled from the live library_interfaces.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.interfaces.petcollection
{
   import flash.display.InteractiveObject;
   import mmo.interfaces.IInitService;
   import mmo.interfaces.pet.data.PetDictionaryDataItem;
   
   public interface IPetCollection extends IInitService
   {
      
      function showBonusPanel() : void;
      
      function showPetCollectionPanel(param1:int = 0) : void;
      
      function showPsychicsPanel() : void;
      
      function addPetAttributeTips(param1:int, param2:InteractiveObject) : void;
      
      function goToGetPet(param1:int, param2:String = "该精灵已经绝版了喔！") : void;
      
      function getMaxZDL(param1:PetDictionaryDataItem) : int;
      
      function hasGotPet(param1:int) : Boolean;
      
      function ensureDataInited(param1:Function) : void;
      
      function getPetRaceFilter(param1:*, param2:Function) : IPetRaceFilter;
      
      function getAllPsychics() : Vector.<IPetCollectionPsychics>;
   }
}

