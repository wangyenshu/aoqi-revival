// LATER: decompiled from the live library_interfaces.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.interfaces.invite
{
   import mmo.interfaces.IInitService;
   
   public interface IInviteService extends IInitService
   {
      
      function showMainPanel() : void;
      
      function showInvitePanel() : void;
      
      function showCallPanel(param1:Function = null) : void;
      
      function showCallFriendPanel(param1:Function = null) : void;
      
      function getInvitedNum() : int;
   }
}

