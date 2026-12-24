// REVIVAL: a stand-in written by tools/gen_standins.py: the live table's 酷宠 service (its state unknown, no module): none; the 精灵 bag's panel asks for it
package mmo.revival.standin
{
   import flash.events.EventDispatcher;
   import mmo.interfaces.InitServiceEvent;
   import mmo.interfaces.coolpet.ICoolPetService;

   public class CoolPetService2014 extends EventDispatcher implements ICoolPetService
   {
      public function CoolPetService2014()
      {
         super();
      }

      public function init() : void
      {
         this.dispatchEvent(new InitServiceEvent(InitServiceEvent.onInited, {}));
      }

      public function showMainPanel() : void
      {
      }

      public function getCanChangeRaceIds() : Array
      {
         return [];
      }

      public function getCoolPetRaceIds() : Array
      {
         return [];
      }

      public function showHow2GetPanel() : void
      {
      }

      public function showIntro() : void
      {
      }
   }
}
