// LATER: decompiled from the live library_interfaces.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.interfaces.commonhud
{
   import flash.display.MovieClip;
   import mmo.interfaces.IInitService;
   
   public interface ICommonHud extends IInitService
   {
      
      function showHudPanel(param1:String) : void;
      
      function getHudIcon(param1:String) : MovieClip;
      
      function getHudData(param1:String) : ICommonHudData;
      
      function refreshHud(param1:String) : void;
      
      function enableHudTips(param1:String, param2:String, param3:Boolean) : void;
      
      function showHudExpPanel(param1:String, param2:int, param3:int = -1) : void;
      
      function addHudIcon(param1:String, param2:Boolean = false, param3:MovieClip = null, param4:Boolean = false, param5:Object = null) : void;
      
      function deleteHudIcon(param1:String) : void;
      
      function showMenuBoardByName(param1:String) : void;
      
      function hideMenuBoardByName(param1:String) : void;
      
      function lightHudIcon(param1:String, param2:Boolean = true, param3:* = true) : void;
      
      function setHudIconTips(param1:String, param2:String, param3:Boolean = true) : void;
      
      function setYellowShine(param1:MovieClip, param2:Boolean = true) : void;
      
      function setHudMenuVisible(param1:String, param2:Boolean) : void;
      
      function checkHudValidToAppear(param1:String) : Boolean;
      
      function hasConfig(param1:String) : Boolean;
      
      function setHudCD(param1:String, param2:Number, param3:Function = null, param4:int = 0) : void;
      
      function setHudAnything(param1:String, param2:*, param3:Number = NaN, param4:Number = NaN) : void;
      
      function setHudRaceId(param1:String, param2:int) : void;
   }
}

