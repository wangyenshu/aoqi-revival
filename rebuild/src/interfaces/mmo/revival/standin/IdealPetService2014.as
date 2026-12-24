// REVIVAL: a stand-in written by tools/gen_standins.py: 精灵配置汇总 came after 2014: none; the 精灵 bag's panel asks for it
package mmo.revival.standin
{
   import flash.events.EventDispatcher;
   import mmo.interfaces.InitServiceEvent;
   import mmo.interfaces.ideal.pet.IIdealPetService;
   import mmo.interfaces.ideal.pet.IdealHypotheticalPet;

   public class IdealPetService2014 extends EventDispatcher implements IIdealPetService
   {
      public function IdealPetService2014()
      {
         super();
      }

      public function init() : void
      {
         this.dispatchEvent(new InitServiceEvent(InitServiceEvent.onInited, {}));
      }

      public function getFormationPetInfoObject(param1:int, param2:int) : Object
      {
         return null;
      }

      public function getHypotheticalPet(param1:int, param2:Array) : IdealHypotheticalPet
      {
         return null;
      }

      public function getHypotheticalPetBySetId(param1:int, param2:int) : IdealHypotheticalPet
      {
         return null;
      }

      public function hasConfig(param1:int) : Boolean
      {
         return false;
      }
   }
}
