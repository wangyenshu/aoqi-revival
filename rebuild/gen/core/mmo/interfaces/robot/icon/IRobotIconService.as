// LATER: decompiled from the live library_interfaces.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.interfaces.robot.icon
{
   import mmo.interfaces.IInitService;
   
   public interface IRobotIconService extends IInitService
   {
      
      function showExpression(param1:IRobotExpression, param2:Function = null) : void;
      
      function showBubble(param1:String) : void;
      
      function showAssistBubble(param1:String, param2:int = 2, param3:Function = null, param4:Function = null) : void;
      
      function showIcon() : void;
      
      function hideIcon() : void;
      
      function clickRobotIcon() : void;
   }
}

