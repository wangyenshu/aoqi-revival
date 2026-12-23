// LATER: decompiled from the live library_interfaces.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.interfaces.antiaddiction
{
   import flash.events.Event;
   
   public class AntiAddictionEvent extends Event
   {
      
      public static const AVAILABLE_TIME_HALF:String = "AVAILABLE_TIME_HALF";
      
      public static const AVAILABLE_TIME_OVER:String = "AVAILABLE_TIME_OVER";
      
      public static const TIPS_SHOW:String = "TIPS_SHOW";
      
      public static const TIPS_CLOSE:String = "TIPS_CLOSE";
      
      private var _params:Object;
      
      public function AntiAddictionEvent(param1:String, param2:Object = null)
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

