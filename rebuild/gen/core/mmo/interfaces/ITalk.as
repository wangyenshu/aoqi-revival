// LATER: decompiled from the live library_interfaces.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.interfaces
{
   public interface ITalk extends IInitService
   {
      
      function push(param1:String, param2:String, param3:int, param4:Function = null, param5:String = null, param6:Object = null) : void;
      
      function getMessage(param1:String, param2:int = 0) : Array;
      
      function hasRegister(param1:String, param2:int = 0) : Boolean;
      
      function showTalkPanel(param1:String, param2:int = 0) : void;
      
      function removeMessageLayout(param1:String, param2:int) : void;
      
      function appendCustomRecvMsg(param1:String, param2:String, param3:Function = null) : void;
      
      function appendCustomRecvMsgWithParams(param1:String, param2:String, param3:Object = null) : void;
   }
}

