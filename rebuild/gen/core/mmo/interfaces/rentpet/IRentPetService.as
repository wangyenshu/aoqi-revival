// LATER: decompiled from the live library_interfaces.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.interfaces.rentpet
{
   import flash.display.Sprite;
   import mmo.interfaces.IInitService;
   
   public interface IRentPetService extends IInitService
   {
      
      function showRentPetPanel() : void;
      
      function showSetLoanPetPanel() : void;
      
      function showIntroducePanel() : void;
      
      function showBroadcastPanel() : void;
      
      function getRentPetInfo() : RentPetInfo;
      
      function getSystemPetList() : Array;
      
      function getSystemPetById(param1:int) : ISystemRentPet;
      
      function getAllowFormationEmptyAct() : Array;
      
      function getActConf(param1:int) : IRentPetActConf;
      
      function addRentPetTips(param1:Sprite, param2:int, param3:int) : void;
      
      function getCnt(param1:int) : int;
      
      function hasCntLimit(param1:int) : Boolean;
      
      function tryPlayRecyclePetMov() : void;
      
      function isRentPet(param1:int) : Boolean;
      
      function switchSummonedPet(param1:int, param2:int, param3:Function) : void;
      
      function hasGotNewRentPet() : Boolean;
      
      function resetHasGotNewRentPet() : void;
   }
}

