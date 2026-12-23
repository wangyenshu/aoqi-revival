// LATER: decompiled from the live library_interfaces.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.interfaces.dragonsoul
{
   import flash.events.Event;
   
   public class DragonSoulEvent extends Event
   {
      
      public static const SOUL_POWER_CHANGE:String = "soulPowerChange";
      
      private var _params:Object;
      
      public function DragonSoulEvent(param1:String, param2:Object = null, param3:Boolean = false, param4:Boolean = false)
      {
         super(param1,param3,param4);
         this._params = param2;
      }
      
      public function get params() : Object
      {
         return this._params;
      }
      
      override public function clone() : Event
      {
         return new DragonSoulEvent(this.type,this.params,this.bubbles,this.cancelable);
      }
   }
}

