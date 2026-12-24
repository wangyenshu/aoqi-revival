// REVIVAL: a stand-in written by tools/gen_standins.py: 双倍收益 (the farm's days of double crops) came after 2014: none; the farm's bar asks for it after its first movie and stopped there
package mmo.revival.standin
{
   import flash.events.EventDispatcher;
   import mmo.interfaces.InitServiceEvent;
   import mmo.interfaces.farm.IDoubleIncome;

   public class DoubleIncomeService2014 extends EventDispatcher implements IDoubleIncome
   {
      public function DoubleIncomeService2014()
      {
         super();
      }

      public function init() : void
      {
         this.dispatchEvent(new InitServiceEvent(InitServiceEvent.onInited, {}));
      }

      public function isOnline() : Boolean
      {
         return false;
      }

      public function hasWeeklyNewUpdate() : Boolean
      {
         return false;
      }

      public function setHasWeeklyNewUpdate() : void
      {
      }

      public function isDoubleDay() : Boolean
      {
         return false;
      }

      public function getWeekOnlineSeedIds() : Array
      {
         return [];
      }

      public function getCurWeeklyDates() : Array
      {
         return [];
      }

      public function showMainPanel() : void
      {
      }

      public function showIntroMovie(param1:Function = null) : void
      {
         if(param1 != null)
         {
            try
            {
               param1();
            }
            catch(e:Error)
            {
            }
         }
      }
   }
}
