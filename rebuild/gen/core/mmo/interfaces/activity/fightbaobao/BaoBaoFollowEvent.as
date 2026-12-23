// LATER: decompiled from the live library_interfaces.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.interfaces.activity.fightbaobao
{
   import flash.events.Event;
   
   public class BaoBaoFollowEvent extends Event
   {
      
      public static const secUpdate:String = "ON_SecUpdate";
      
      public static const clearCD_OK:String = "clearCD_OK";
      
      private var _params:Object;
      
      public function BaoBaoFollowEvent(param1:String, param2:Object)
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
         return new BaoBaoFollowEvent(this.type,this.params);
      }
   }
}

