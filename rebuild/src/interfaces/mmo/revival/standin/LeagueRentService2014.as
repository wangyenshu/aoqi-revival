// REVIVAL: a stand-in written by tools/gen_standins.py: 联盟租借 (renting a league's 精灵) came after 2014: none; the 战术 (formation) service asks for it at the first scene and threw
package mmo.revival.standin
{
   import flash.events.EventDispatcher;
   import mmo.interfaces.InitServiceEvent;
   import mmo.interfaces.leaguerent.ILeagueRentService;
   import mmo.interfaces.pet.data.PetBriefInfo;

   public class LeagueRentService2014 extends EventDispatcher implements ILeagueRentService
   {
      public function LeagueRentService2014()
      {
         super();
      }

      public function init() : void
      {
         this.dispatchEvent(new InitServiceEvent(InitServiceEvent.onInited, {}));
      }

      public function get isOnline() : Boolean
      {
         return false;
      }

      public function showLeagueRentPanel(param1:String = "PET") : void
      {
      }

      public function hasAnyHire() : Boolean
      {
         return false;
      }

      public function getRentPets() : Array
      {
         return [];
      }

      public function getRentPetById(param1:int) : PetBriefInfo
      {
         return null;
      }

      public function getRentPetExpireTime(param1:int) : Number
      {
         return 0;
      }

      public function isRentPet(param1:int) : Boolean
      {
         return false;
      }

      public function wasRentPet(param1:int) : Boolean
      {
         return false;
      }

      public function get leaseVersion() : uint
      {
         return 0;
      }

      public function guardPetLeaseCallback(param1:Function, param2:Array, param3:Function = null) : Function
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
         return null;
      }

      public function hasSkinRentPermission(param1:int) : Boolean
      {
         return false;
      }

      public function getRentSkinExpireTime(param1:int) : Number
      {
         return 0;
      }
   }
}
