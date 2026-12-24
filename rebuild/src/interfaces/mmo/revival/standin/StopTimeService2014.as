// REVIVAL: a stand-in written by tools/gen_standins.py: 停止时间 (a later timer of the 机器人 icon) came after 2014: none; the robot icon service asks for it at every scene and threw
package mmo.revival.standin
{
   import flash.events.EventDispatcher;
   import mmo.interfaces.InitServiceEvent;
   import mmo.interfaces.stoptime.IStopTimeService;

   public class StopTimeService2014 extends EventDispatcher implements IStopTimeService
   {
      public function StopTimeService2014()
      {
         super();
      }

      public function init() : void
      {
         this.dispatchEvent(new InitServiceEvent(InitServiceEvent.onInited, {}));
      }

      public function setCountTimeFuncReverse(param1:Function) : void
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

      public function setCountTimeClose() : void
      {
      }

      public function setCountTimeOpen() : void
      {
      }

      public function getFuncState() : Boolean
      {
         return false;
      }

      public function isPanelOpen() : Boolean
      {
         return false;
      }

      public function setIsPause(param1:Boolean) : void
      {
      }
   }
}
