// REBUILT: the 2014 activity HUD service (commonhud/commonhud.swf of 2014 is lost; the live one
// of 2026 does not load: its menus extend FairyGUI's classes). The services that ask for it at
// start (the task service among them) get it; it shows no activity icons yet (the 2014 list of
// them is lost; their pictures survive under commonhud/hudres).
package mmo.commonhudv2
{
   import flash.display.MovieClip;
   import flash.events.EventDispatcher;
   import mmo.interfaces.InitServiceEvent;
   import mmo.interfaces.commonhud.ICommonHud;
   import mmo.interfaces.commonhud.ICommonHudData;

   public class CommonHud extends EventDispatcher implements ICommonHud
   {
      public function CommonHud()
      {
         super();
      }

      public function init() : void
      {
         dispatchEvent(new InitServiceEvent(InitServiceEvent.onInited, {}));
      }

      public function showHudPanel(param1:String) : void
      {
      }

      public function getHudIcon(param1:String) : MovieClip
      {
         return null;
      }

      public function getHudData(param1:String) : ICommonHudData
      {
         return null;
      }

      public function refreshHud(param1:String) : void
      {
      }

      public function enableHudTips(param1:String, param2:String, param3:Boolean) : void
      {
      }

      public function showHudExpPanel(param1:String, param2:int, param3:int = -1) : void
      {
      }

      public function addHudIcon(param1:String, param2:Boolean = false, param3:MovieClip = null, param4:Boolean = false, param5:Object = null) : void
      {
      }

      public function deleteHudIcon(param1:String) : void
      {
      }

      public function showMenuBoardByName(param1:String) : void
      {
      }

      public function hideMenuBoardByName(param1:String) : void
      {
      }

      public function lightHudIcon(param1:String, param2:Boolean = true, param3:* = true) : void
      {
      }

      public function setHudIconTips(param1:String, param2:String, param3:Boolean = true) : void
      {
      }

      public function setYellowShine(param1:MovieClip, param2:Boolean = true) : void
      {
      }

      public function setHudMenuVisible(param1:String, param2:Boolean) : void
      {
      }

      public function checkHudValidToAppear(param1:String) : Boolean
      {
         return false;
      }

      public function hasConfig(param1:String) : Boolean
      {
         return false;
      }

      public function setHudCD(param1:String, param2:Number, param3:Function = null, param4:int = 0) : void
      {
      }

      public function setHudAnything(param1:String, param2:*, param3:Number = NaN, param4:Number = NaN) : void
      {
      }

      public function setHudRaceId(param1:String, param2:int) : void
      {
      }
   }
}
