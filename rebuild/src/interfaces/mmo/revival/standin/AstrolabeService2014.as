// REVIVAL: a stand-in written by tools/gen_standins.py: 天迹星轮 came after 2014: none; the 精灵 bag's panel asks for it
package mmo.revival.standin
{
   import flash.display.Sprite;
   import flash.events.EventDispatcher;
   import mmo.interfaces.InitServiceEvent;
   import mmo.interfaces.astrolabe.IAstrolabeService;
   import mmo.interfaces.astrolabe.IAstrolabeTraceDefine;
   import mmo.interfaces.pet.battle.IBattlePropertySource;
   import mmo.interfaces.pet.data.PetAstrolabe;
   import mmo.interfaces.pet.data.PetAstrolabeTraceSlot;
   import mmo.interfaces.pet.data.PetBriefInfo;

   public class AstrolabeService2014 extends EventDispatcher implements IAstrolabeService
   {
      public function AstrolabeService2014()
      {
         super();
      }

      public function init() : void
      {
         this.dispatchEvent(new InitServiceEvent(InitServiceEvent.onInited, {}));
      }

      public function showGuidePanel() : void
      {
      }

      public function showOperationPanel(param1:int) : void
      {
      }

      public function getTraceDefine(param1:int) : IAstrolabeTraceDefine
      {
         return null;
      }

      public function getTraceSlotIcon(param1:PetAstrolabeTraceSlot, param2:Boolean = true) : Sprite
      {
         return null;
      }

      public function getAstrolabeView(param1:PetAstrolabe, param2:PetBriefInfo = null, param3:Boolean = false) : Sprite
      {
         return null;
      }

      public function showLightAllPanel(param1:PetBriefInfo) : void
      {
      }

      public function showBreakthroughPanel(param1:PetBriefInfo) : void
      {
      }

      public function isPetNeedLightAll(param1:PetBriefInfo) : Boolean
      {
         return false;
      }

      public function isPetAlreadyLightAll(param1:PetBriefInfo, param2:Boolean = false) : Boolean
      {
         return false;
      }

      public function getBattleProperty(param1:PetAstrolabe) : IBattlePropertySource
      {
         return null;
      }
   }
}
