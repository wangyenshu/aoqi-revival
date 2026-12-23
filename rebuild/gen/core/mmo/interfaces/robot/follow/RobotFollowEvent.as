// LATER: decompiled from the live library_interfaces.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.interfaces.robot.follow
{
   import flash.events.Event;
   
   public class RobotFollowEvent extends Event
   {
      
      public static const ROBOT_FOLLOW:String = "robot_follow";
      
      public static const ROBOT_UNFOLLOW:String = "robot_unfollow";
      
      private var _params:Object;
      
      public function RobotFollowEvent(param1:String, param2:Object)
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

