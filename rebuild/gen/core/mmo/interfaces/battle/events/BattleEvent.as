// LATER: decompiled from the live library_interfaces.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.interfaces.battle.events
{
   import flash.events.Event;
   
   public class BattleEvent extends Event
   {
      
      public static const ON_BATTLE_INITING:String = "on_battle_initing";
      
      public static const ON_BATTLE_PLAY:String = "on_battle_play";
      
      public static const ON_BATTLE_END:String = "on_battle_end";
      
      public static const RESULT_NOTIFICATION:String = "battle_result_notification";
      
      public static const PICK_CAULT_PET:String = "pick_caught_pet";
      
      public static const FIGHTERS_SETUP_COMPLETE:String = "battle_fighters_setup_complete";
      
      public static const ON_BATTLE_DISPOSE:String = "on_battle_dispose";
      
      public static const SKIP_BATTLE_FLOW:String = "skip_battle_flow";
      
      public static const Force_Skip_Battle_Flow_Evt:String = "onForceSkipBattleFlowEvt";
      
      public static const CHANGE_FLOW_PLAYING_STATE:String = "change_flow_playing_state";
      
      private var _params:Object;
      
      public function BattleEvent(param1:String, param2:Object = null)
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

