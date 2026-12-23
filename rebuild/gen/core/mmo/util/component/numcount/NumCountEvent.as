// LATER: decompiled from the live library_util.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.util.component.numcount
{
   import flash.events.Event;
   
   public class NumCountEvent extends Event
   {
      
      public static const VALUE_UPDATE:String = "value_update";
      
      private var _params:Object;
      
      public function NumCountEvent(param1:String, param2:Object = null)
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

