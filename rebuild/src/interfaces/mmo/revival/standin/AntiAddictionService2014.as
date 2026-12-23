// REVIVAL: a stand-in written by tools/gen_standins.py: the anti-addiction time of 2014 (the live module reads later ConfigReader settings and threw every second): no limit in the single-player revival, a whole day of battles left
package mmo.revival.standin
{
   import flash.display.Sprite;
   import flash.events.EventDispatcher;
   import flash.geom.Point;
   import mmo.interfaces.InitServiceEvent;
   import mmo.interfaces.antiaddiction.IAntiAddiction;

   public class AntiAddictionService2014 extends EventDispatcher implements IAntiAddiction
   {
      public function AntiAddictionService2014()
      {
         super();
      }

      public function init() : void
      {
         this.dispatchEvent(new InitServiceEvent(InitServiceEvent.onInited, {}));
      }

      public function getAvailableTime() : int
      {
         return 1440;
      }

      public function isOverHalfTime() : Boolean
      {
         return false;
      }

      public function isHoliday() : Boolean
      {
         return false;
      }

      public function stopAvailableTime() : void
      {
      }

      public function startAvailableTime() : void
      {
      }

      public function getOnlineTime() : int
      {
         return 0;
      }

      public function showAntiPanel(param1:String) : void
      {
      }

      public function maxAvailableTime() : int
      {
         return 1440;
      }

      public function addTiredTip2Container(param1:Sprite, param2:Point = null) : void
      {
      }

      public function getOnlineTimeInSec() : int
      {
         return 0;
      }

      public function checkIsLimitOnlineTime() : Boolean
      {
         return false;
      }
   }
}
