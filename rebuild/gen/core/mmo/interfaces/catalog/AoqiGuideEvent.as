// LATER: decompiled from the live library_interfaces.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.interfaces.catalog
{
   import flash.events.Event;
   
   public class AoqiGuideEvent extends Event
   {
      
      public static const ON_AOQI_GUIDE_SHOWN:String = "on_aoqi_guide_shown";
      
      private var _params:Object;
      
      public function AoqiGuideEvent(param1:String, param2:Object = null)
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

