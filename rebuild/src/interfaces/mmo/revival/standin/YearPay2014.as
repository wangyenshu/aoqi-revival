// REVIVAL: a stand-in written by tools/gen_standins.py: 年费 (the year VIP) came after 2014: not a year VIP; the VIP service waits for it before it says it is ready (VipService.initYearVip)
package mmo.revival.standin
{
   import flash.events.EventDispatcher;
   import mmo.interfaces.InitServiceEvent;
   import mmo.interfaces.yearpayx.IYearPay;
   import mmo.interfaces.yearpayx.enumerations.YearPayRange;

   public class YearPay2014 extends EventDispatcher implements IYearPay
   {
      public function YearPay2014()
      {
         super();
      }

      public function init() : void
      {
         this.dispatchEvent(new InitServiceEvent(InitServiceEvent.onInited, {}));
      }

      public function showMainPanel(param1:YearPayRange = null) : void
      {
      }

      public function showMainPanelTrial(param1:int, param2:int = -1) : void
      {
      }

      public function showMainPanelWithSpecTab(param1:int) : void
      {
      }

      public function showHowToBeYearPayUserPanel(param1:YearPayRange = null) : void
      {
      }

      public function isYearPayUser(param1:YearPayRange = null) : Boolean
      {
         return false;
      }

      public function getExchangeDiamondCount(param1:YearPayRange = null) : int
      {
         return 0;
      }

      public function canBeYearPayUserByExchangeDiamond(param1:YearPayRange = null) : Boolean
      {
         return false;
      }

      public function showOtherPanel(param1:Object, param2:YearPayRange = null) : void
      {
      }
   }
}
