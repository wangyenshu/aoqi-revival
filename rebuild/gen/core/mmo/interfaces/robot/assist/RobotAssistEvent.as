// LATER: decompiled from the live library_interfaces.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.interfaces.robot.assist
{
   import flash.events.Event;
   
   public class RobotAssistEvent extends Event
   {
      
      public static const MSG_UPDATED:String = "MSG_UPDATED";
      
      public static const BUTLER_GIFT_UPDATED:String = "BUTLER_GIFT_UPDATED";
      
      private var _params:Object;
      
      public function RobotAssistEvent(param1:String, param2:Object)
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

