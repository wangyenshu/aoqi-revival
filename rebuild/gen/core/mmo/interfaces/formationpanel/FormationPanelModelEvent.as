// LATER: decompiled from the live library_interfaces.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.interfaces.formationpanel
{
   import flash.events.Event;
   
   public class FormationPanelModelEvent extends Event
   {
      
      public static const FORMATION_BEFORE_SAVE_PET_SERIES:String = "formation_before_save_pet_series";
      
      public static const CURRENT_FORMATIONID_UPDATE:String = "current_formationId_update";
      
      public static const FORMATION_LIST_UPDATE:String = "formation_list_update";
      
      public static const FORMATION_HEROSKILL_UPDATE:String = "formation_heroskill_update";
      
      public static const FORMATION_PET_SERIES_UPDATE:String = "formation_pet_series_update";
      
      public static const ATTACT_ORDER_STATE_UPDATE:String = "attact_order_state_update";
      
      public static const FORMATION_LEVELUP:String = "formation_levelup";
      
      public static const LEARN_NEW_FORMATION:String = "learn_new_formation";
      
      public static const FORMATION_RENAME:String = "formation_rename";
      
      public static const PACKAGE_ICON_TAB_CHANGE:String = "package_icon_tab_change";
      
      public static const FORMATION_PSYCHICSSKILL_UPDATE:String = "formation_psychicsskill_update";
      
      public static const FORMATION_TRANSFORMSKILL_UPDATE:String = "formation_transformskill_update";
      
      public static const PET_CHANGE:String = "pet_change";
      
      public static const FORMATION_AFFIXATTRIBUTE_UPDATE:String = "formation_affixattribute_update";
      
      public static const PACKAGE_PET_PAGE_CHANGED:String = "package_pet_page_changed";
      
      public static const CLICK_NO_LEARN_FORMATION_BAR:String = "click_no_learn_formation_bar";
      
      public static const SELECT_TRANSFORM_TARGET:String = "select_transform_target";
      
      public static const ON_MORE_SUMMON:String = "on_more_summon";
      
      public static const REFRESH_PET:String = "refresh_pet";
      
      public static const REFRESH_FORMATION_NAME:String = "refresh_formation_name";
      
      public static const KEYBOARD_ACTION:String = "keyboard_action";
      
      public static const KEYBOARD_LOCK:String = "keyboard_lock";
      
      public static const CLOSE_ALL:String = "close_all";
      
      public static const FORMATION_PANEL_DISPOSE:String = "formation_panel_dispose";
      
      public var params:Object;
      
      public function FormationPanelModelEvent(param1:String, param2:Object = null)
      {
         super(param1);
         this.params = param2;
      }
   }
}

