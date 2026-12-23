// LATER: decompiled from the live library_common.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.common
{
   import flash.events.Event;
   
   public class CommonPanelEvent extends Event
   {
      
      public static const SHOW_PANEL:String = "SHOW_PANEL";
      
      public static const CLICK_PANEL:String = "CLICK_PANEL";
      
      public static const CLOSE_PANEL:String = "CLOSE_PANEL";
      
      private var _params:Object;
      
      public function CommonPanelEvent(param1:String, param2:Object = null)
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

