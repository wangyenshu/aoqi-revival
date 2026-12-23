// LATER: decompiled from the live library_interfaces.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.interfaces.goldroll
{
   import mmo.interfaces.IInitService;
   
   public interface IGoldRollService extends IInitService
   {
      
      function showMainPanel() : void;
      
      function isSnowBall() : Boolean;
      
      function showMessage(param1:String, param2:Function = null) : void;
   }
}

