// REVIVAL: a stand-in written by tools/gen_standins.py: 羁绊 came after 2014: none; the 精灵 bag's panel asks for it
package mmo.revival.standin
{
   import flash.events.EventDispatcher;
   import mmo.interfaces.InitServiceEvent;
   import mmo.interfaces.relation.IRelationEffect;
   import mmo.interfaces.relation.IRelationService;

   public class RelationService2014 extends EventDispatcher implements IRelationService
   {
      public function RelationService2014()
      {
         super();
      }

      public function init() : void
      {
         this.dispatchEvent(new InitServiceEvent(InitServiceEvent.onInited, {}));
      }

      public function parseRelationData(param1:Array) : Array
      {
         return [];
      }

      public function getPetRelationTeams(param1:int) : Array
      {
         return [];
      }

      public function getRelationEffect(param1:int, param2:Array = null) : IRelationEffect
      {
         return null;
      }

      public function showGuidePanel() : void
      {
      }

      public function showTeamListPanel(param1:int = -1, param2:int = -1) : void
      {
      }

      public function showPetTeamListPanel(param1:int) : void
      {
      }

      public function get isRelationsUpdated() : Boolean
      {
         return false;
      }
   }
}
