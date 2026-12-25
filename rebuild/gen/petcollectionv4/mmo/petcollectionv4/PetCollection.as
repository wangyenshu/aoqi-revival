// LATER: decompiled from the live petcollectionv4/petcollection.swf (the 2014 copy is lost), written by tools/gen_module.py.
package mmo.petcollectionv4
{
   import flash.display.InteractiveObject;
   import flash.events.EventDispatcher;
   import mmo.interfaces.InitServiceEvent;
   import mmo.interfaces.pet.data.IPetDictionaryDataService;
   import mmo.interfaces.pet.data.PetDictionaryDataItem;
   import mmo.interfaces.petcollection.IPetCollection;
   import mmo.interfaces.petcollection.IPetCollectionPsychics;
   import mmo.interfaces.petcollection.IPetRaceFilter;
   import mmo.petcollectionv4.controller.Pcv4Controller;
   import mmo.petcollectionv4.filter.Pcv4RaceFilter;
   import mmo.petcollectionv4.other.Pcv4Psychics;
   import mmo.petcollectionv4.other.Pcv4Util;
   import mmo.play.globalfunctions.forSvc;
   
   public class PetCollection extends EventDispatcher implements IPetCollection
   {
      
      public function PetCollection()
      {
         super();
      }
      
      public function showBonusPanel() : void
      {
      }
      
      public function showPetCollectionPanel(param1:int = 0) : void
      {
         Pcv4Controller.instance().showMainPanelWithChecking(param1);
      }
      
      public function showPsychicsPanel() : void
      {
         Pcv4Controller.instance().showPsychicsPanelWithChecking();
      }
      
      public function addPetAttributeTips(param1:int, param2:InteractiveObject) : void
      {
      }
      
      public function goToGetPet(param1:int, param2:String = "该精灵已经绝版了喔！") : void
      {
         var _loc3_:IPetDictionaryDataService = forSvc(IPetDictionaryDataService);
         var _loc4_:PetDictionaryDataItem = _loc3_.getDataItemByRaceId(param1);
         Pcv4Controller.instance().goToGetPet(_loc4_,param2);
      }
      
      public function getMaxZDL(param1:PetDictionaryDataItem) : int
      {
         return Pcv4Util.calMaxBattlePower(param1);
      }
      
      public function hasGotPet(param1:int) : Boolean
      {
         if(!Pcv4Controller.instance().getModel().hasInited())
         {
            throw new Error("Data has not inited.");
         }
         return Pcv4Controller.instance().getModel().hasGotPet(param1);
      }
      
      public function ensureDataInited(param1:Function) : void
      {
         Pcv4Controller.instance().ensureModelInited(param1);
      }
      
      public function getPetRaceFilter(param1:*, param2:Function) : IPetRaceFilter
      {
         return new Pcv4RaceFilter(param1,param2);
      }
      
      public function getAllPsychics() : Vector.<IPetCollectionPsychics>
      {
         return Vector.<IPetCollectionPsychics>(Pcv4Psychics.values());
      }
      
      public function init() : void
      {
         Pcv4Controller.instance().init();
         dispatchEvent(new InitServiceEvent(InitServiceEvent.onInited,{}));
      }
   }
}

