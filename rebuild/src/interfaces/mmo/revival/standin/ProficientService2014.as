// REVIVAL: a stand-in written by tools/gen_standins.py: 潜能 came after 2014: none; the 精灵 bag's panel asks for it
package mmo.revival.standin
{
   import flash.display.Sprite;
   import flash.events.EventDispatcher;
   import mmo.interfaces.InitServiceEvent;
   import mmo.interfaces.proficient.IProficientService;
   import mmo.interfaces.proficient.ProficientInfo;

   public class ProficientService2014 extends EventDispatcher implements IProficientService
   {
      public function ProficientService2014()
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

      public function showAllProficient() : void
      {
      }

      public function showSelectProficient(param1:int, param2:int, param3:int, param4:int, param5:Function = null) : void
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
      }

      public function showActivatePanel(param1:int, param2:int) : void
      {
      }

      public function showUpgradePanel(param1:int, param2:int, param3:int) : void
      {
      }

      public function showProficientInroduce(param1:ProficientInfo) : void
      {
      }

      public function showGetItemPanel() : void
      {
      }

      public function showNewProficient() : void
      {
      }

      public function getProficientIcon(param1:int, param2:int, param3:int, param4:Boolean = true) : Sprite
      {
         return null;
      }

      public function getProficientInfo(param1:int) : ProficientInfo
      {
         return null;
      }

      public function getProficientTips(param1:int, param2:int) : String
      {
         return "";
      }

      public function isOpenProficient(param1:int, param2:int) : Boolean
      {
         return false;
      }
   }
}
