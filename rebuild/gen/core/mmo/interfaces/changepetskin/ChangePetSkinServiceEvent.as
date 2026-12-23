// LATER: decompiled from the live library_interfaces.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.interfaces.changepetskin
{
   import flash.events.Event;
   
   public class ChangePetSkinServiceEvent extends Event
   {
      
      public static const ON_GET_NEW_SKIN:String = "onGetNewSkin";
      
      public static const ON_EVOLVE_NEW_SKIN:String = "onEvolveNewSkin";
      
      public static const ON_TOKEN_NUM_CHANGE:String = "onTokenNumChange";
      
      public static const ON_PET_SWITCH_SKIN_SUCCESS:String = "onPetSwitchSkinSuccess";
      
      public static const INTERACTIVE_HD_POSTER_UNIT_LOADED:* = "INTERACTIVE_HD_POSTER_UNIT_LOADED";
      
      public static const INTERACTIVE_HD_POSTER_UNIT_ACTION_PLAYED:* = "INTERACTIVE_HD_POSTER_UNIT_ACTION_PLAYED";
      
      private var _params:Object;
      
      public function ChangePetSkinServiceEvent(param1:String, param2:Object)
      {
         this._params = param2;
         super(param1);
      }
      
      public function get params() : Object
      {
         return this._params;
      }
   }
}

