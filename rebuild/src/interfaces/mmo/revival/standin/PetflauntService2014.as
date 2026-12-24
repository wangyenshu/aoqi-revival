// REVIVAL: a stand-in written by tools/gen_standins.py: showing off a new 精灵 (炫耀) came after 2014: none; the reward panel asks for it when a reward holds a 精灵
package mmo.revival.standin
{
   import flash.display.Sprite;
   import flash.events.EventDispatcher;
   import mmo.interfaces.InitServiceEvent;
   import mmo.interfaces.petflaunt.IPetflauntService;

   public class PetflauntService2014 extends EventDispatcher implements IPetflauntService
   {
      public function PetflauntService2014()
      {
         super();
      }

      public function init() : void
      {
         this.dispatchEvent(new InitServiceEvent(InitServiceEvent.onInited, {}));
      }

      public function showDefaultPanel(param1:int, param2:Function) : void
      {
         if(param2 != null)
         {
            try
            {
               param2();
            }
            catch(e:Error)
            {
            }
         }
      }

      public function showCustomPanel(param1:Sprite, param2:int, param3:Function, param4:int = -1) : void
      {
         if(param3 != null)
         {
            try
            {
               param3();
            }
            catch(e:Error)
            {
            }
         }
      }
   }
}
