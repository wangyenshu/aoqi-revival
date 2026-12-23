// LATER: decompiled from the live library_interfaces.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.interfaces.robot.data
{
   import flash.display.MovieClip;
   import flash.display.Sprite;
   import mmo.interfaces.IInitService;
   
   public interface IRobotDataService extends IInitService
   {
      
      function showExperienceVipPanel() : void;
      
      function get isRobotFollowing() : Boolean;
      
      function followRobot(param1:int = 0) : void;
      
      function unfollowRobot() : void;
      
      function showPrivilegePanel() : void;
      
      function showOtherPrivilegePanel(param1:String) : void;
      
      function vipHealWithTipPanel(param1:MovieClip = null) : void;
      
      function vipWarehouseWithTipPanel(param1:MovieClip = null) : void;
      
      function showChangeRobotPanel() : void;
      
      function get followRobotInfo() : RobotInfo;
      
      function get MyAllRobotInfo() : Vector.<UserRobotInfo>;
      
      function getRobotInfoById(param1:int) : RobotInfo;
      
      function getRobotView(param1:int, param2:int = 1, param3:Number = 0, param4:Number = 0) : Sprite;
   }
}

