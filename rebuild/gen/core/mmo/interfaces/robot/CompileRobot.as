// LATER: decompiled from the live library_interfaces.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.interfaces.robot
{
   import mmo.interfaces.robot.assist.AssistTypes;
   import mmo.interfaces.robot.assist.IRobotAssistService;
   import mmo.interfaces.robot.assist.RobotAssistEvent;
   import mmo.interfaces.robot.data.IRobotDataService;
   import mmo.interfaces.robot.data.ProfitRobotInfo;
   import mmo.interfaces.robot.data.RobotDataEvent;
   import mmo.interfaces.robot.follow.RobotFollowEvent;
   import mmo.interfaces.robot.icon.IRobotExpression;
   import mmo.interfaces.robot.icon.IRobotIconService;
   import mmo.interfaces.robot.icon.RobotExpressionPriority;
   import mmo.interfaces.robot.icon.RobotExpressions;
   
   public class CompileRobot
   {
      
      public function CompileRobot()
      {
         super();
      }
      
      public static function compileMe() : void
      {
         var _loc1_:IRobotIconService = null;
         var _loc2_:RobotFollowEvent = null;
         var _loc3_:IRobotDataService = null;
         var _loc4_:RobotDataEvent = null;
         var _loc5_:ProfitRobotInfo = null;
         var _loc6_:RobotExpressions = null;
         var _loc7_:IRobotExpression = null;
         var _loc8_:RobotExpressionPriority = null;
         var _loc9_:IRobotAssistService = null;
         var _loc10_:AssistTypes = null;
         var _loc11_:RobotAssistEvent = null;
      }
   }
}

