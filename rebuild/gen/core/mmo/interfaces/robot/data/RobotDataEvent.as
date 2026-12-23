// LATER: decompiled from the live library_interfaces.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.interfaces.robot.data
{
   import flash.events.Event;
   
   public class RobotDataEvent extends Event
   {
      
      public static const FREE_HEAL:String = "robot_free_heal";
      
      public static const FOLLOW_ROBOT_ID_UPDATE:String = "follow_robot_id_update";
      
      public static const ROBOT_OWN_UPDATE:String = "robot_own_update";
      
      private var _params:Object;
      
      public function RobotDataEvent(param1:String, param2:Object)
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

