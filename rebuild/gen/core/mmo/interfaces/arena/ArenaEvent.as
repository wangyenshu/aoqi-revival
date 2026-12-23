// LATER: decompiled from the live library_interfaces.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.interfaces.arena
{
   import flash.events.Event;
   
   public class ArenaEvent extends Event
   {
      
      public static const ARENA_CHANGE:String = "arena_change";
      
      public static const APPEAR_ARENARAREPET:String = "appear_arenararepet";
      
      public static const ARENA_MSG_UPDATE:String = "arena_msg_update";
      
      public static const ARENA_SCORE_CHANGE_BY_EXCHANGE:String = "arena_score_change_by_exchange";
      
      public static const ARENA_CAN_FIGHT:String = "arena_can_fight";
      
      public static const ARENA_CANNOT_FIGHT:String = "arena_cannot_fight";
      
      public static const ARENA_COUNTER_END:String = "arena_counter_end";
      
      public static const ARENA_TASK_BONUS:String = "arena_task_bonus";
      
      public static const ARENA_PANEL_SHOW:String = "arena_panel_show";
      
      public static const ARENA_FIGHT_END:String = "arena_fight_end";
      
      public static const ARENE_EXCHANGE_NUM_CHANGE:String = "arene_exchange_num_change";
      
      public var params:Object;
      
      public function ArenaEvent(param1:String, param2:Object = null)
      {
         super(param1);
         this.params = param2;
      }
   }
}

