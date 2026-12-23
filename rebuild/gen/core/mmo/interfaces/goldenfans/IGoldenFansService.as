// LATER: decompiled from the live library_interfaces.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.interfaces.goldenfans
{
   import flash.display.Sprite;
   import mmo.interfaces.IInitService;
   
   public interface IGoldenFansService extends IInitService
   {
      
      function showGoldenFansMainPanelDirectly(param1:int = 1) : void;
      
      function showGoldenFansMainPanel() : void;
      
      function showFollowFansGroup(param1:String, param2:String, param3:Function = null) : void;
      
      function getGoldenFansInfoPanel(param1:String, param2:String, param3:Function) : void;
      
      function getGoldenFansInfo(param1:String, param2:String, param3:Function) : void;
      
      function shoWorldGroupPanel() : void;
      
      function showApplyGoldenGroup(param1:Object, param2:Function = null) : void;
      
      function getFansGroundLogo(param1:String, param2:Function = null) : Sprite;
      
      function showMakeLogoPanel() : void;
      
      function showGoldenFansGroupStarInfoPanel(param1:GoldenFansGroupInfo) : void;
   }
}

