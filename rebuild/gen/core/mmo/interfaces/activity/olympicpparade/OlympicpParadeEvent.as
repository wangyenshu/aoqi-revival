// LATER: decompiled from the live library_interfaces.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.interfaces.activity.olympicpparade
{
   import flash.events.Event;
   
   public class OlympicpParadeEvent extends Event
   {
      
      public static const TruckComeAndStopInScene:String = "TruckComeAndStopInScene";
      
      public static const clearCD_OK:String = "clearCD_OK";
      
      private var _params:Object;
      
      public function OlympicpParadeEvent(param1:String, param2:Object)
      {
         super(param1);
         this._params = param2;
      }
      
      public function get params() : Object
      {
         return this._params;
      }
      
      override public function clone() : Event
      {
         return new OlympicpParadeEvent(this.type,this.params);
      }
   }
}

