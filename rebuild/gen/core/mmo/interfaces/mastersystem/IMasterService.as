// LATER: decompiled from the live library_interfaces.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.interfaces.mastersystem
{
   import mmo.interfaces.IInitService;
   
   public interface IMasterService extends IInitService
   {
      
      function showMainPanel() : void;
      
      function showSearchMasterPanel() : void;
      
      function showSearchApprenticePanel() : void;
      
      function showRankPanel() : void;
      
      function showAtlasPanel(param1:String) : void;
      
      function showInviteMasterPanel(param1:String, param2:int = -1, param3:Function = null) : void;
      
      function showInviteApprenticePanel(param1:String, param2:int = -1, param3:Function = null) : void;
      
      function isMyMaster(param1:String) : Boolean;
      
      function isMyApprentice(param1:String) : Boolean;
      
      function showRequestBeMaster() : void;
      
      function showRequestBeApprentice() : void;
      
      function get myMaster() : INewMasterInfo;
      
      function get myApprentices() : Vector.<INewMasterInfo>;
      
      function getInviteMsgLength(param1:int) : int;
      
      function parseInfo(param1:Object) : INewMasterInfo;
   }
}

