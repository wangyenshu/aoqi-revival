// REVIVAL: a stand-in written by tools/gen_standins.py: the 坐骑图鉴 of later years (v2): none; the 精灵 bag's panel asks for it
package mmo.revival.standin
{
   import flash.events.EventDispatcher;
   import mmo.interfaces.InitServiceEvent;
   import mmo.interfaces.ridecardhandbook.IRidecardHandbookService;

   public class RideCardHandbookService2014 extends EventDispatcher implements IRidecardHandbookService
   {
      public function RideCardHandbookService2014()
      {
         super();
      }

      public function init() : void
      {
         this.dispatchEvent(new InitServiceEvent(InitServiceEvent.onInited, {}));
      }

      public function hasDone(param1:Array) : void
      {
      }

      public function handle(param1:int, param2:int) : void
      {
      }

      public function show() : void
      {
      }

      public function showWithPet(param1:int) : void
      {
      }
   }
}
