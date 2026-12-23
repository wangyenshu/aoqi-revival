// LATER: decompiled from the live library_interfaces.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.interfaces.userstate
{
   import mmo.interfaces.IInitService;
   
   public interface IUserStateService extends IInitService
   {
      
      function setMyState(param1:int, param2:String = "") : void;
      
      function clearMyState() : void;
      
      function getUserState(param1:String) : UserStateInfo;
   }
}

