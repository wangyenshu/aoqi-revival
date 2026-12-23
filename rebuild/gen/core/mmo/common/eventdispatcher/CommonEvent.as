// LATER: decompiled from the live library_common.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.common.eventdispatcher
{
   import flash.events.Event;
   
   public class CommonEvent extends Event
   {
      
      public static const league_state_scene:String = "league_state_scene";
      
      public static const delMail:String = "delMail";
      
      public static const sceneInited:String = "sceneInited";
      
      public static const getMemberTypeFinish:String = "getMemberTypeFinish";
      
      public static const enterSceneFromMap:String = "enterSceneFromMap";
      
      public static const EnterRoomPlayerInited:String = "enterRoomPlayerInited";
      
      public static const Show_CampWar_MianPanel:String = "Show_CampWar_MianPanel";
      
      public static const SHOW_AUTO_FIGHT_PANEL:String = "SHOW_AUTO_FIGHT_PANEL";
      
      public static const SHOW_GET_LULU_PANEL:String = "SHOW_GET_LULU_PANEL";
      
      public static const SHOW_DIG_PANEL:String = "show_dig_panel";
      
      public static const SHOW_RIDDLING_PET_PANEL:String = "show_riddling_pet_panel";
      
      public static const SHOW_PANEL:String = "SHOW_PANEL";
      
      public static const UPDATE_SKIN_SUBSTITUTE:String = "UPDATE_SKIN_SUBSTITUTE";
      
      public static const CLEAR_SKIN_SUBSTITUTE:String = "CLEAR_SKIN_SUBSTITUTE";
      
      public static const UPDATE_RENT_PET:String = "update_rent_pet_in_petdata";
      
      public static const GROWTH_KING_TASK:String = "GROWTH_KING_TASK";
      
      public static const GROWTH_KING_STEP_NEXT_FRAME:String = "GROWTH_KING_STEP_NEXT_FRAME";
      
      public static const SWIMMING_BATH_HOUSE_PANEL_SHOW:String = "SWIMMING_BATH_HOUSE_PANEL_SHOW";
      
      public static const WAKE_UP_RACE_ID:String = "WAKE_UP_RACE_ID";
      
      public static const BIND_SUMMON_SUCC:String = "BIND_SUMMON_SUCC";
      
      public static const HUD_UNLOCK_FINISH:String = "HUD_UNLOCK_FINISH";
      
      public static const CHANGE_QUALIFYING_STATE:String = "CHANGE_QUALIFYING_STATE";
      
      public static const AQ_TAB_FRAME_CONTAINER_ON_CLOSE:String = "aq_tab_frame_container_on_close";
      
      public static const UPDATE_PETS_RELATION_EFFECT:String = "updatePetsRelationEffect";
      
      public static const ON_DIRECT_PAY_SUC:String = "ON_DIRECT_PAY_SUC";
      
      public static const ON_WEALTH_EXCHANGE_UPDATE:String = "ON_WEALTH_EXCHANGE_UPDATE";
      
      public static const ON_FINISH_FARM_FIRST_MOV:String = "ON_FINISH_FARM_FIRST_MOV";
      
      public var params:Object;
      
      public function CommonEvent(param1:String, param2:Object)
      {
         this.params = param2;
         super(param1);
      }
   }
}

