// LATER: decompiled from the live library_interfaces.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.interfaces.crystaltower
{
   import flash.events.Event;
   
   public class CrystalTowerEvent extends Event
   {
      
      public static const WARMING_UP:String = "crystal_tower_warming_up";
      
      public static const COMBAT_START:String = "crystal_tower_combat_start";
      
      public static const COMBAT_END:String = "crystal_tower_combat_end";
      
      public static const TOWER_STATE_UPDTAE:String = "crystal_tower_state_update";
      
      public static const MY_PLAYER_STATE_UPDATE:String = "crystal_tower_my_player_state_update";
      
      public static const CAMP_MEMBER_NUM_UPDATE:String = "crystal_tower_camp_member_num_update";
      
      public static const MY_PLAYER_USE_BOMB:String = "crystal_tower_my_player_use_bomp";
      
      public static const RESULT_NOTIFY:String = "crystal_tower_result_notify";
      
      private var _params:Object;
      
      public function CrystalTowerEvent(param1:String, param2:Object = null)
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

