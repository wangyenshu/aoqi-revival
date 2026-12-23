// LATER: decompiled from the live library_interfaces.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.interfaces.kingroad
{
   import flash.events.Event;
   
   public class KingRoadEvent extends Event
   {
      
      public static const DATA_INIT:String = "data_init";
      
      public static const HUD_UPDATE:String = "hud_update";
      
      public static const GUARD_ID_UPDATE:String = "guard_id_upate";
      
      public static const GOT_PRIZE_AFTER_FIGHT:String = "got_prize_after_fight";
      
      public var params:Object;
      
      public function KingRoadEvent(param1:String, param2:Object = null)
      {
         super(param1);
         this.params = param2;
      }
   }
}

