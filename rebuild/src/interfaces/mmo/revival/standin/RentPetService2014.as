// REVIVAL: a stand-in written by tools/gen_standins.py: 精灵租借 (renting 精灵) came after 2014: none; the 精灵 bag's data service waits for it before it reads the bag
package mmo.revival.standin
{
   import flash.display.Sprite;
   import flash.events.EventDispatcher;
   import mmo.interfaces.InitServiceEvent;
   import mmo.interfaces.rentpet.IRentPetActConf;
   import mmo.interfaces.rentpet.IRentPetService;
   import mmo.interfaces.rentpet.ISystemRentPet;
   import mmo.interfaces.rentpet.RentPetInfo;

   public class RentPetService2014 extends EventDispatcher implements IRentPetService
   {
      public function RentPetService2014()
      {
         super();
      }

      public function init() : void
      {
         this.dispatchEvent(new InitServiceEvent(InitServiceEvent.onInited, {}));
      }

      public function showRentPetPanel() : void
      {
      }

      public function showSetLoanPetPanel() : void
      {
      }

      public function showIntroducePanel() : void
      {
      }

      public function showBroadcastPanel() : void
      {
      }

      public function getRentPetInfo() : RentPetInfo
      {
         return null;
      }

      public function getSystemPetList() : Array
      {
         return [];
      }

      public function getSystemPetById(param1:int) : ISystemRentPet
      {
         return null;
      }

      public function getAllowFormationEmptyAct() : Array
      {
         return [];
      }

      public function getActConf(param1:int) : IRentPetActConf
      {
         return null;
      }

      public function addRentPetTips(param1:Sprite, param2:int, param3:int) : void
      {
      }

      public function getCnt(param1:int) : int
      {
         return 0;
      }

      public function hasCntLimit(param1:int) : Boolean
      {
         return false;
      }

      public function tryPlayRecyclePetMov() : void
      {
      }

      public function isRentPet(param1:int) : Boolean
      {
         return false;
      }

      public function switchSummonedPet(param1:int, param2:int, param3:Function) : void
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

      public function hasGotNewRentPet() : Boolean
      {
         return false;
      }

      public function resetHasGotNewRentPet() : void
      {
      }
   }
}
