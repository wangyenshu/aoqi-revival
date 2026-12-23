// LATER: decompiled from the live library_interfaces.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.interfaces.robot.icon
{
   import flash.display.DisplayObjectContainer;
   import mmo.interfaces.IDispose;
   
   public interface IRobotExpression extends IDispose
   {
      
      function show(param1:DisplayObjectContainer, param2:Function, param3:Function) : void;
      
      function get isFinish() : Boolean;
      
      function get priority() : int;
      
      function get expId() : int;
      
      function clickExpression() : void;
   }
}

