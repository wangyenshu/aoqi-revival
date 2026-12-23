// LATER: decompiled from the live library_interfaces.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.interfaces.donate
{
   import flash.events.Event;
   
   public class DonateEvent extends Event
   {
      
      public static const ON_DONATE_FINISH:String = "ON_DONATE_FINISH";
      
      private var _params:Object;
      
      public function DonateEvent(param1:String, param2:Object = null)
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

