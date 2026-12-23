// LATER: decompiled from the live library_common.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.common.utils.panel
{
   import com.fairygui.GObject;
   import flash.events.Event;
   
   public final class PanelEvent extends Event
   {
      
      public static const ADDED:String = "onPanelAdded";
      
      public static const REMOVED:String = "onPanelRemoved";
      
      public static const WINDOW_ADDED:String = "window_added";
      
      public static const WINDOW_REMOVE:String = "window_remove";
      
      public static const WINDOW_DEACTIVATED:String = "window_deactivate";
      
      public static const WINDOW_ACTIVATED:String = "window_activate";
      
      public static const BEFORE_PRINT_SCREEN:String = "before_print_screen";
      
      public static const AFTER_PRINT_SCREEN:String = "after_print_screen";
      
      public static const CLEAR_ALL_CALL:String = "clear_all_call";
      
      public static const CLEAR_ALL_DONE:String = "clear_all_done";
      
      public static const ADD_THE_VERY_BEGINNING:String = "ADD_THE_VERY_BEGINNING";
      
      private var _params:Object;
      
      public function PanelEvent(param1:String, param2:Object = null)
      {
         super(param1);
         this._params = param2;
      }
      
      public function get params() : Object
      {
         return this._params;
      }
      
      public function isTheWindowFrom(param1:*) : Boolean
      {
         if(!this._params.hasOwnProperty("window"))
         {
            return false;
         }
         if(param1 is GObject)
         {
            return GObject.cast(this._params["window"]) == param1;
         }
         return this._params["window"] == param1;
      }
   }
}

