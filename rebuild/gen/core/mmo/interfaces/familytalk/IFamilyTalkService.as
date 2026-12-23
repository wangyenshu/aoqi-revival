// LATER: decompiled from the live library_interfaces.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.interfaces.familytalk
{
   import flash.display.MovieClip;
   import mmo.interfaces.IInitService;
   
   public interface IFamilyTalkService extends IInitService
   {
      
      function showPanel() : *;
      
      function getNoticeMc() : MovieClip;
      
      function sendMsg(param1:String) : void;
      
      function getUnreadMessageNum() : int;
      
      function sendSpecialMsg(param1:FamilyTalkSpecialMsgInfo) : void;
      
      function sendSmile(param1:int) : void;
   }
}

