// REVIVAL: a stand-in written by tools/gen_standins.py: 元魂 (精灵 badges) came after 2014: none; the 精灵 bag's panel asks for it
package mmo.revival.standin
{
   import flash.display.Sprite;
   import flash.events.EventDispatcher;
   import mmo.interfaces.InitServiceEvent;
   import mmo.interfaces.pet.battle.IBattlePropertySource;
   import mmo.interfaces.pet.data.PetBadge;
   import mmo.interfaces.pet.data.PetBadgeSlot;
   import mmo.interfaces.petbadge.IPetBadgeService;

   public class PetBadgeService2014 extends EventDispatcher implements IPetBadgeService
   {
      public function PetBadgeService2014()
      {
         super();
      }

      public function init() : void
      {
         this.dispatchEvent(new InitServiceEvent(InitServiceEvent.onInited, {}));
      }

      public function showMainPanel(param1:int, param2:int = 0, param3:int = 0) : void
      {
      }

      public function showJobLevelEffect(param1:int) : void
      {
      }

      public function getBadgeIcon(param1:PetBadgeSlot, param2:Boolean) : Sprite
      {
         return null;
      }

      public function getBadgeJobNameWithLevel(param1:PetBadgeSlot) : String
      {
         return "";
      }

      public function getBadgeName(param1:int) : String
      {
         return "";
      }

      public function getBadgeDescWithColor(param1:PetBadgeSlot) : String
      {
         return "";
      }

      public function getMaxBattlePower(param1:PetBadge) : int
      {
         return 0;
      }

      public function getBattlePower(param1:PetBadge) : int
      {
         return 0;
      }

      public function isPerfect(param1:PetBadge) : Boolean
      {
         return false;
      }

      public function getMaxLevel(param1:int) : int
      {
         return 0;
      }

      public function isAvailableId(param1:int) : Boolean
      {
         return false;
      }

      public function getUpgradeMaterial(param1:int) : Array
      {
         return [];
      }

      public function getBattleProperty(param1:PetBadge) : IBattlePropertySource
      {
         return null;
      }
   }
}
