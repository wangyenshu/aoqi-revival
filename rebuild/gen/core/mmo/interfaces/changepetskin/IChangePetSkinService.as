// LATER: decompiled from the live library_interfaces.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.interfaces.changepetskin
{
   import flash.display.MovieClip;
   import mmo.interfaces.IDownloadInitService;
   import mmo.interfaces.pet.data.IPetCV;
   
   public interface IChangePetSkinService extends IDownloadInitService
   {
      
      function showSkinCollectionPanel() : void;
      
      function showSkinEvolvePanel(param1:Function = null) : void;
      
      function showSkinEvolvePosterPanel(param1:int) : void;
      
      function viewEffectByRaceId(param1:int, param2:Function = null) : void;
      
      function showUseDetailPanel() : void;
      
      function get changedSkinPetIds() : Array;
      
      function showSwithcPetSkinPanel(param1:int, param2:Function = null) : void;
      
      function showSkinSharePanel(param1:int, param2:Function = null, param3:Function = null) : void;
      
      function checkHadGotSkinByRaceId(param1:int) : Boolean;
      
      function getSwitchSkinPetRaceIds(param1:int, param2:Boolean = true) : Array;
      
      function isSkin(param1:int) : Boolean;
      
      function getSuitableRaceIdBySkinId(param1:int) : Array;
      
      function getGroupAllSkinIdByOne(param1:int) : Array;
      
      function showPutPet2GetSkinPanel(param1:int, param2:Function = null, param3:MovieClip = null, param4:Object = null) : void;
      
      function checkHadBuyedSkinByRaceId(param1:int) : Boolean;
      
      function showSkinTransferPanel() : void;
      
      function showSkinDetailPanel(param1:int) : void;
      
      function showSkinDetailPanelNew(param1:int, param2:Function = null) : void;
      
      function hasSkinDetailPanelNew(param1:int) : Boolean;
      
      function getFusionPoster(param1:int) : IPetSkinFusionPoster;
      
      function getMultiForm(param1:int) : IPetSkinMultiForm;
      
      function getAllPetSkins() : Vector.<IPetSkin>;
      
      function getRaceIdByGroupId(param1:int) : int;
      
      function getLatestRaceIdByRaceId(param1:int) : int;
      
      function getPetCV(param1:int) : IPetCV;
      
      function isPoster(param1:int) : Boolean;
      
      function getXChangeableDependentId(param1:int) : int;
      
      function getInteractiveHDPosterUnit(param1:int, param2:Boolean = true) : IInteractiveHDPosterUnit;
      
      function isCustomPosterActive(param1:int) : Boolean;
      
      function rollCustomPoster(param1:int) : Object;
      
      function composeCustomPosterScheme(param1:int, param2:int, param3:int, param4:int, param5:Function) : void;
      
      function startCustomPosterSession() : void;
   }
}

