// REVIVAL: a stand-in written by tools/gen_standins.py: 荣誉勋章 (honour medals) came after 2014: none; the 人物 card's tabs ask for it
package mmo.revival.standin
{
   import flash.display.Sprite;
   import flash.events.EventDispatcher;
   import mmo.interfaces.InitServiceEvent;
   import mmo.interfaces.honormedal.IHonorMedalService;

   public class HonorMedalService2014 extends EventDispatcher implements IHonorMedalService
   {
      public function HonorMedalService2014()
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

      public function getMyTotalHonorValue() : int
      {
         return 0;
      }

      public function getMyMedalNum() : int
      {
         return 0;
      }

      public function renderMyShowedMedal(param1:Sprite, param2:Object = null) : void
      {
      }

      public function chooseMedalShowInUserCard(param1:int, param2:Function) : void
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

      public function hasNewOnlineAchievement() : Boolean
      {
         return false;
      }

      public function getMedalDetails(param1:int) : Object
      {
         return null;
      }

      public function loadMedalIcon(param1:int, param2:Function) : void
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
   }
}
