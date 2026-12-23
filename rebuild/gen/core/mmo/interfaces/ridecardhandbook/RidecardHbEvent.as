// LATER: decompiled from the live library_interfaces.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.interfaces.ridecardhandbook
{
   import flash.events.Event;
   
   public class RidecardHbEvent extends Event
   {
      
      public static const ON_GET_INFO:String = "ON_GET_INFO";
      
      public static const ON_HANDLE:String = "ON_HANDLE";
      
      private var _params:Object;
      
      public function RidecardHbEvent(param1:String, param2:Object)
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

