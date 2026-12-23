// LATER: decompiled from the live library_interfaces.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.interfaces.systemmessage
{
   import mmo.interfaces.IInitService;
   
   public interface ISystemMsgService extends IInitService
   {
      
      function showSystemMessage(param1:String, param2:int = 1, param3:Object = null, param4:Boolean = false) : void;
      
      function setSystemMessageFlag(param1:Boolean) : void;
      
      function getServerMsgById(param1:int) : String;
      
      function submitSystemMessage(param1:*, param2:String, param3:int = 1, param4:Object = null, param5:Boolean = false) : void;
   }
}

