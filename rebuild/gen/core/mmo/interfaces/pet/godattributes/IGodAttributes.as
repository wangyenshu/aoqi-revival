// LATER: decompiled from the live library_interfaces.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.interfaces.pet.godattributes
{
   import mmo.interfaces.IDownloadInitService;
   import mmo.interfaces.pet.data.PetBriefInfo;
   
   public interface IGodAttributes extends IDownloadInitService
   {
      
      function showMainPanel() : void;
      
      function showIntroPanel() : void;
      
      function showBookPanel(param1:int = 0) : void;
      
      function showAttributesPetChoosePanel(param1:Function = null) : void;
      
      function showFreeWakeUpPanel(param1:Object, param2:Function) : void;
      
      function showWakenSucPanel(param1:int, param2:Boolean = true, param3:Function = null) : void;
      
      function showWakeUpPanel(param1:PetBriefInfo, param2:Object = null) : void;
      
      function getAllDoublePreAttSourceRaceIds(param1:int = 0) : Array;
      
      function getAllGodAttributesDatas(param1:int = 0) : Array;
      
      function getGodAttributesData(param1:int) : GodAttributesData;
      
      function getWakePetTargetRaceIds(param1:Function) : void;
      
      function getAtt2AntiPetData(param1:String) : Att2AntiPetData;
      
      function getOnlineWeekAttType() : int;
      
      function isOnlineWeekPet(param1:String, param2:int = 0) : Boolean;
      
      function get isWakeUpFavourableOnLine() : Boolean;
      
      function showDoubleExpPetListPanel() : void;
      
      function showTaoBaoPanel() : void;
   }
}

