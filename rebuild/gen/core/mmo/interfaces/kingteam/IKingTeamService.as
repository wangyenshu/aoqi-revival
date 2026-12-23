// LATER: decompiled from the live library_interfaces.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.interfaces.kingteam
{
   import mmo.interfaces.IInitService;
   
   public interface IKingTeamService extends IInitService
   {
      
      function get hasTeam() : Boolean;
      
      function get myTeamId() : int;
      
      function showMainPanel() : void;
      
      function showJoinTeamPanel(param1:int, param2:Function = null) : void;
      
      function showTeamDetailPanel(param1:int) : void;
      
      function showCommonTipsPanel(param1:String, param2:Function = null) : void;
      
      function showConfirmTipsPanel(param1:String, param2:Function = null, param3:Function = null) : void;
      
      function showKingTeamMovie(param1:Function = null) : void;
   }
}

