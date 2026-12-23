// LATER: decompiled from the live library_interfaces.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.interfaces.dragontownfight
{
   import flash.events.Event;
   
   public class DragonTownFightEvent extends Event
   {
      
      public static const DRAGONTOWNFIGHT_CHANGE:String = "DragonTownFight_change";
      
      public static const DRAGONTOWNFIGHT_MSG_UPDATE:String = "DragonTownFight_msg_update";
      
      public static const DRAGONTOWNFIGHT_SCORE_CHANGE_BY_EXCHANGE:String = "DragonTownFight_score_change_by_exchange";
      
      public static const DRAGONTOWNFIGHT_CAN_FIGHT:String = "DragonTownFight_can_fight";
      
      public static const DRAGONTOWNFIGHT_CANNOT_FIGHT:String = "DragonTownFight_cannot_fight";
      
      public static const DRAGONTOWNFIGHT_COUNTER_END:String = "DragonTownFight_counter_end";
      
      public static const DRAGONTOWNFIGHT_PANEL_SHOW:String = "DragonTownFight_panel_show";
      
      public static const DRAGONTOWNFIGHT_FIGHT_END:String = "DragonTownFight_fight_end";
      
      public var params:Object;
      
      public function DragonTownFightEvent(param1:String, param2:Object = null)
      {
         super(param1);
         this.params = param2;
      }
   }
}

