// LATER: decompiled from the live library_interfaces.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.interfaces.notify
{
   import mmo.interfaces.IService;
   
   public interface INotifyService extends IService
   {
      
      function addNotifyMessage(param1:Object, param2:int, param3:String = null, param4:int = 1) : void;
      
      function addSysNotify(param1:String, param2:String = null) : Object;
      
      function addMemberMessage(param1:Object, param2:int) : void;
      
      function addFightMessage(param1:Object, param2:int) : void;
      
      function contain(param1:String) : Boolean;
      
      function removeNotify(param1:String) : void;
      
      function popMessage(param1:int) : void;
      
      function getMessageCount(param1:int) : int;
   }
}

