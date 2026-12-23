// LATER: decompiled from the live library_interfaces.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.interfaces.summon
{
   import mmo.interfaces.IInitService;
   import mmo.interfaces.formation.FormationPetInfo;
   import mmo.interfaces.pet.data.PetBriefInfo;
   
   public interface ISummonService extends IInitService
   {
      
      function showSummonPanel(param1:int, param2:int = -1) : void;
      
      function showSummonScenePanel() : void;
      
      function showCollectionPanel(param1:int = 1) : void;
      
      function getSummonInfo(param1:int, param2:int) : ISummonInfo;
      
      function getContractPet(param1:int) : PetBriefInfo;
      
      function getLeagueRentSummonees(param1:FormationPetInfo) : Array;
      
      function switchSummonedPet(param1:Object, param2:Object, param3:Function = null) : void;
      
      function cancelSummonedPet(param1:Object, param2:Object, param3:Function = null) : void;
      
      function showSummonerPanel() : void;
   }
}

