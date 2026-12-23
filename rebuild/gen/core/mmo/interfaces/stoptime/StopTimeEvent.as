// LATER: decompiled from the live library_interfaces.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.interfaces.stoptime
{
   import flash.events.Event;
   
   public class StopTimeEvent extends Event
   {
      
      public static const STOP_TIME_OPEN:String = "stop_time_open";
      
      public static const STOP_TIME_CLOSE:String = "stop_time_close";
      
      private var _params:Object;
      
      public function StopTimeEvent(param1:String, param2:Object = null)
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

