// LATER: decompiled from the live library_interfaces.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.interfaces.battle.service
{
   import flash.events.Event;
   
   public class BattleServiceEvent extends Event
   {
      
      public static const ON_FIGHT_WITH_WILDPET:String = "on_fight_with_wildpet";
      
      public static const ON_FIGHT_WITH_TASKPET:String = "on_fight_with_taskpet";
      
      public static const ON_HOMESTEAD_CHALLENGE:String = "on_homestead_challenge";
      
      public static const ON_START_FIGHT:String = "on_start_fight";
      
      public static const ON_FIGHT_END:String = "on_fight_end";
      
      public static const ON_FIGHT_MIRRO_PLAYER_END:String = "on_fight_with_MirroPlayer";
      
      private var _params:Object;
      
      public function BattleServiceEvent(param1:String, param2:Object = null)
      {
         super(param1);
         this._params = param2;
      }
      
      public function get params() : Object
      {
         return this._params;
      }
   }
}

