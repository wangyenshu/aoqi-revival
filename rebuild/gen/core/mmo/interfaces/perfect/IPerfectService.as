// LATER: decompiled from the live library_interfaces.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.interfaces.perfect
{
   import flash.display.DisplayObject;
   import mmo.interfaces.IDownloadInitService;
   import mmo.interfaces.pet.data.PetBriefInfo;
   
   public interface IPerfectService extends IDownloadInitService
   {
      
      function showHuoEr(param1:int) : void;
      
      function showLimitedPerfectMainPanel(param1:int, param2:DisplayObject = null) : void;
      
      function showPerfectMainPanelByConfig(param1:int, param2:Boolean = true, param3:Boolean = true, param4:Boolean = true) : void;
      
      function getPerfectConfigById(param1:int) : PerfectInfo;
      
      function showFreePerfectPanel(param1:int, param2:int) : void;
      
      function getRaceIdInConfig() : Array;
      
      function showSpecialPerfectMainPanel(param1:int = -1, param2:Array = null, param3:* = null, param4:* = true) : void;
      
      function showSimplePerfectPanel(param1:int, param2:int, param3:Function) : void;
      
      function cheakPerfectPetInPack() : Boolean;
      
      function checkIsPerfectPet(param1:PetBriefInfo) : Boolean;
      
      function showFavorPublicizePanel(param1:int = 0, param2:Function = null) : void;
   }
}

