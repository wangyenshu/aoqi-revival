// REVIVAL: a stand-in written by tools/gen_standins.py: 精灵贴吧 came after 2014: none; the 精灵 bag's panel asks for it
package mmo.revival.standin
{
   import flash.events.EventDispatcher;
   import mmo.interfaces.InitServiceEvent;
   import mmo.interfaces.pet.tiebaservice.ITiebaComment;
   import mmo.interfaces.pet.tiebaservice.ITiebaGroup;
   import mmo.interfaces.pet.tiebaservice.ITiebaService;

   public class TiebaService2014 extends EventDispatcher implements ITiebaService
   {
      public function TiebaService2014()
      {
         super();
      }

      public function init() : void
      {
         this.dispatchEvent(new InitServiceEvent(InitServiceEvent.onInited, {}));
      }

      public function showPetCommentsPanel(param1:int) : void
      {
      }

      public function showPlayerCommentsPanel(param1:int) : void
      {
      }

      public function loadOneComment(param1:int, param2:Function, param3:int = 0) : void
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

      public function giveAGood(param1:ITiebaComment, param2:Function) : void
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

      public function getGroupByRaceId(param1:int) : ITiebaGroup
      {
         return null;
      }

      public function getGroupByGroupId(param1:int) : ITiebaGroup
      {
         return null;
      }
   }
}
