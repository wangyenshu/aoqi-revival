// REVIVAL: a stand-in written by tools/gen_standins.py: 精灵称号 (精灵 titles) came after 2014: no titles
package mmo.revival.standin
{
   import flash.display.Sprite;
   import flash.events.EventDispatcher;
   import flash.system.ApplicationDomain;
   import mmo.interfaces.InitServiceEvent;
   import mmo.interfaces.pettitle.IPetTitleService;

   public class PetTitleService2014 extends EventDispatcher implements IPetTitleService
   {
      public function PetTitleService2014()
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

      public function showCollectionPanel(param1:int = 0) : void
      {
      }

      public function getTitleMovie(param1:int, param2:Number = 0, param3:Number = 0, param4:ApplicationDomain = null, param5:Function = null) : Sprite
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
         return null;
      }

      public function playTitleBattleDemo(param1:int, param2:Function = null) : void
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
