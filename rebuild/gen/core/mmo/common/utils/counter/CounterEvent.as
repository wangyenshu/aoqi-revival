// LATER: decompiled from the live library_common.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.common.utils.counter
{
   import flash.events.Event;
   
   public class CounterEvent extends Event
   {
      
      public static const COUNTER_INTERVAL:String = "counter_interval_notify";
      
      public static const COUNTER_END:String = "counter_end_notify";
      
      private var _params:Object;
      
      public function CounterEvent(param1:String, param2:Object)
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

