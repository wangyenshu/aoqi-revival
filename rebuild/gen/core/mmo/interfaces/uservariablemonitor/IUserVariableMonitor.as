// LATER: decompiled from the live library_interfaces.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.interfaces.uservariablemonitor
{
   import mmo.interfaces.IInitService;
   
   public interface IUserVariableMonitor extends IInitService
   {
      
      function regFunc(param1:String, param2:Function, param3:* = null, param4:Array = null) : void;
   }
}

