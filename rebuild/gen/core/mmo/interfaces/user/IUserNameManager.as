// LATER: decompiled from the live library_interfaces.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.interfaces.user
{
   import mmo.interfaces.IInitService;
   
   public interface IUserNameManager extends IInitService
   {
      
      function setNickName(param1:String, param2:String) : void;
      
      function getNickName(param1:String) : String;
      
      function getNameById(param1:Array) : void;
      
      function getNicknameByName(param1:String) : void;
      
      function changeNickname(param1:String) : void;
      
      function getSign(param1:String = null) : void;
      
      function getNameByNickname(param1:String) : void;
      
      function getNicknameByNameCb(param1:String, param2:Function) : void;
      
      function getNameByNicknameCb(param1:String, param2:Function) : void;
   }
}

