// LATER: decompiled from the live library_interfaces.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.interfaces.disable
{
   import mmo.interfaces.IService;
   
   public interface IDisableService extends IService
   {
      
      function recoverAll() : void;
      
      function checkDisabled(param1:int, param2:Boolean = true, param3:String = null) : Boolean;
      
      function disablePlayerAction(param1:int) : void;
      
      function recoverPlayerAction(param1:int) : void;
   }
}

