// LATER: decompiled from the live library_interfaces.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.interfaces.pet.data
{
   import flash.events.Event;
   
   public class PetDataEvent extends Event
   {
      
      public static const EFFECT_PET_UPDATE:String = "effect_pet_update";
      
      public static const FOLLOW_PET_UPDATE:String = "follow_pet_update";
      
      public static const PACK_SEQUENCE_UPDATE:String = "pack_sequence_update";
      
      public static const PET_PROPERTY_CHANDE:String = "pet_property_change";
      
      public static const PET_HEAL_SINGLE:String = "pet_heal_single";
      
      public static const PET_HEAL_BATCH:String = "pet_heal_batch";
      
      public static const PET_CHOOSE:String = "pet_choose";
      
      public static const SHOW_CHOOSE_PANEL:String = "show_choose_panel";
      
      public static const VIEW_SINGLE_PET:String = "view_single_pet";
      
      public static const SwitchSummoneeEvt:String = "onSwitchSummoneeEvt";
      
      private var _param:Object;
      
      public function PetDataEvent(param1:String, param2:Object = null)
      {
         super(param1);
         this._param = param2;
      }
      
      public function get param() : Object
      {
         return this._param;
      }
   }
}

