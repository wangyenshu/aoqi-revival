// LATER: decompiled from the live library_interfaces.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.interfaces.pet.data
{
   import com.fairygui.GComponent;
   import flash.display.MovieClip;
   import flash.system.ApplicationDomain;
   import mmo.interfaces.IInitService;
   import mmo.interfaces.pet.follow.PetFollowBuffInfo;
   
   public interface IPetDataService extends IInitService
   {
      
      function getPackCapacity() : int;
      
      function getCurFollowPetId() : int;
      
      function getMyPets(param1:int = 2, param2:Boolean = true) : Array;
      
      function getMyPetByPetId(param1:int, param2:Boolean = true, param3:Boolean = false) : PetBriefInfo;
      
      function getPetByPetId(param1:int) : PetBriefInfo;
      
      function deletePetByPetId(param1:int, param2:int) : void;
      
      function sendPet2Storage(param1:int, param2:int) : void;
      
      function sendPet2Package(param1:int, param2:int, param3:int = -1) : void;
      
      function viewSinglePet(param1:int) : void;
      
      function healPetBatch() : void;
      
      function healPetBatchFree() : void;
      
      function healPet(param1:int) : void;
      
      function setPetFollow(param1:int) : void;
      
      function showChoosePetPanel(param1:String = "pet/choosepetpanel", param2:String = "mmo.petdataservice.ChoosePetPanel", param3:Array = null, param4:Boolean = false, param5:Object = null) : void;
      
      function showChoosePetPanelByRes(param1:MovieClip, param2:Array, param3:Function = null, param4:Object = null, param5:Boolean = false) : void;
      
      function showChoosePetPanelWithCallback(param1:String, param2:String, param3:Array = null, param4:Function = null, param5:Function = null, param6:Function = null, param7:Boolean = false, param8:Object = null, param9:ApplicationDomain = null, param10:int = 4, param11:Function = null) : void;
      
      function showChoosePetDefaultPanel(param1:Array = null, param2:Function = null, param3:Function = null, param4:Function = null, param5:Boolean = false, param6:Object = null) : void;
      
      function showChoosePetPanelWithFilter(param1:String = "pet/choosepetpanel", param2:String = "mmo.petdataservice.ChoosePetPanel", param3:Boolean = false, param4:Function = null, param5:Function = null, param6:Function = null) : void;
      
      function showSortPanel(param1:int) : void;
      
      function getSummonedPetPowerCoeff(param1:int, param2:int) : Number;
      
      function checkPetInPack(param1:Array) : Boolean;
      
      function getAvailablePetIconFaceIdAfter10000() : Array;
      
      function getPetDataItemByRaceId(param1:int) : PetDataItem;
      
      function get petData() : Object;
      
      function get levelUpExpStrategyConfig() : Object;
      
      function getPetExpByRaceIdAndLevel(param1:int, param2:int) : int;
      
      function isPetRentSys(param1:int) : Boolean;
      
      function getPetFollowBuffInfo(param1:int) : PetFollowBuffInfo;
      
      function isYuanliSkillOpen(param1:PetBriefInfo) : Boolean;
      
      function showPetInfoPanelByRaceId(param1:int, param2:Function = null) : void;
      
      function isPetInfoPanelExists(param1:int) : Boolean;
      
      function newSequence(param1:Array, param2:int) : void;
      
      function showPetEvoPanelByRaceId(param1:int, param2:Function = null, param3:Boolean = false, param4:Boolean = false, param5:Object = null) : void;
      
      function getPetStateByRaceIds(param1:Array, param2:Function) : void;
      
      function isSetPetPackageAutoHeal() : Boolean;
      
      function setPetPackageAutoHeal(param1:Function = null) : void;
      
      function cancelPetPackageAutoHeal() : void;
      
      function handleDispatchEvt(param1:String, param2:Object = null) : void;
      
      function getPetEvoLinkAllRaceIds(param1:Array, param2:Boolean = true) : Array;
      
      function getPetOrderEvoLink(param1:int) : Array;
      
      function getPetEvoRequiredRace(param1:int) : int;
      
      function checkNeedSendFormtionPs(param1:int) : void;
      
      function changePetName(param1:int, param2:String) : void;
      
      function closePetEffectByRaceId(param1:int, param2:Function) : void;
      
      function openPetEffectByRaceId(param1:int, param2:Function) : void;
      
      function isPetEffectClosedByRaceId(param1:int) : Boolean;
      
      function getClosedEffectRaceIds() : Array;
      
      function openEffectTempByRaceId(param1:int, param2:Function) : void;
      
      function addSkillExtTipsAuto(param1:GComponent, param2:int) : void;
      
      function getPetRelatives(param1:int) : Array;
   }
}

