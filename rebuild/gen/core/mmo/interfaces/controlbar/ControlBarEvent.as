// LATER: decompiled from the live library_interfaces.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.interfaces.controlbar
{
   import flash.events.Event;
   
   public class ControlBarEvent extends Event
   {
      
      public static const EXPANDED_ICONS:String = "icons_expanded";
      
      public static const COLLAPSED_ICONS:String = "collapsed_icons";
      
      private var _params:Object;
      
      public function ControlBarEvent(param1:String, param2:Object = null)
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

