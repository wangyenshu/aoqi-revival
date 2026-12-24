// REVIVAL: a stand-in written by tools/gen_standins.py: 双形态精灵 (a 精灵 of two forms) came after 2014: none switch form
package mmo.revival.standin
{
   import flash.events.EventDispatcher;
   import mmo.interfaces.InitServiceEvent;
   import mmo.interfaces.multipleformpet.IMultipleFormPetService;

   public class MultipleFormPetService2014 extends EventDispatcher implements IMultipleFormPetService
   {
      public function MultipleFormPetService2014()
      {
         super();
      }

      public function init() : void
      {
         this.dispatchEvent(new InitServiceEvent(InitServiceEvent.onInited, {}));
      }

      public function getSwitchPetRaceIds(param1:int) : Array
      {
         return [];
      }

      public function switchForm(param1:int, param2:int, param3:int = -1, param4:Function = null, param5:Function = null) : void
      {
         if(param4 != null)
         {
            try
            {
               param4();
            }
            catch(e:Error)
            {
            }
         }
         if(param5 != null)
         {
            try
            {
               param5();
            }
            catch(e:Error)
            {
            }
         }
      }

      public function customSwitchFormWithServer(param1:Object, param2:int = -1, param3:String = "", param4:Object = null, param5:Function = null, param6:Function = null) : void
      {
         if(param5 != null)
         {
            try
            {
               param5();
            }
            catch(e:Error)
            {
            }
         }
         if(param6 != null)
         {
            try
            {
               param6();
            }
            catch(e:Error)
            {
            }
         }
      }

      public function customSwitchForm(param1:Object, param2:int = -1, param3:Array = null, param4:Function = null, param5:Array = null) : Object
      {
         if(param4 != null)
         {
            try
            {
               param4();
            }
            catch(e:Error)
            {
            }
         }
         return null;
      }
   }
}
