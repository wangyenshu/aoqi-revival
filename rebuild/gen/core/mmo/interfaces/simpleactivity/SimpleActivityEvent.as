// LATER: decompiled from the live library_interfaces.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.interfaces.simpleactivity
{
   import flash.events.Event;
   
   public class SimpleActivityEvent extends Event
   {
      
      public static const OPERATION_FINISH_CALLBACK:String = "operation_finish_callback";
      
      private var _params:Object;
      
      public function SimpleActivityEvent(param1:String, param2:Object)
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

