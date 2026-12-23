// LATER: decompiled from the live library_interfaces.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.interfaces.formation
{
   import flash.events.Event;
   
   public class FormationEvent extends Event
   {
      
      public static const FORMATION_PS_CHANGE:String = "formation_ps_change";
      
      public static const FORMATION_CHANGE:String = "formation_change";
      
      public static const LEVEL_UP_FORMATION:String = "level_up_formation";
      
      public static const UPGRADE_FORMATION:String = "upgrade_formation";
      
      public static const LEARN_NEW_FORMATION:String = "learn_new_formation";
      
      public static const DOWNLOAD_FORMATIONIMAGE_SUC:String = "download_formation_suc";
      
      public static const FORMATION_POSITION_CHANGE:String = "formation_position_change";
      
      public static const BATTLE_POWER_CHANGE:String = "battle_power_change";
      
      public static const SERVER_DATA_UPDATE:String = "server_data_update";
      
      public static const STUDY_CARTOON_END:String = "study_cartoon_end";
      
      public static const DOWNLOAD_FORMATIONHANDLE_SUC:String = "download_formationhandle_suc";
      
      public static const FORMATIONHANDLE_PET_CHANGE:String = "formationhandle_pet_change";
      
      public static const FORMATIONHANDLE_FORMATION_CHANGE:String = "formationhandle_formation_change";
      
      public static const FORMATIONHANDLE_PET_ADD:String = "formationhandle_formation_add";
      
      public static const FORMATIONHANDLE_PET_DELETE:String = "formationhandle_formation_delete";
      
      public static const SHOW_SELECT_TRANSFORM_TARGET:String = "show_select_transform_target";
      
      public static const FORMATION_MAIN_PANEL_SHOW:String = "formation_mainpanel_show";
      
      public static const FORMATION_MAIN_PANEL_CLOSE:String = "formation_mainpanel_close";
      
      public static const FORMATION_MAIN_PANEL_EXIT:String = "formation_mainpanel_exit";
      
      public static const ON_ADD_FORMATION_TIPS:String = "on_add_formation_tips";
      
      public static const RENAME_FORMATION:String = "rename_formation";
      
      public var params:Object;
      
      public function FormationEvent(param1:String, param2:Object = null)
      {
         super(param1);
         this.params = param2;
      }
   }
}

