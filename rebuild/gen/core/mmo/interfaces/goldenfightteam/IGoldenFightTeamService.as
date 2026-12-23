// LATER: decompiled from the live library_interfaces.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.interfaces.goldenfightteam
{
   import mmo.interfaces.IDownloadInitService;
   
   public interface IGoldenFightTeamService extends IDownloadInitService
   {
      
      function get hasTeam() : Boolean;
      
      function get myTeamId() : int;
      
      function get hasMetBoss() : Boolean;
      
      function showJoinTeamPanel(param1:Function = null) : void;
      
      function showStrengthenTeamPanel() : void;
      
      function showTeamMainPanel(param1:Function = null) : void;
      
      function showFightMainPanel() : void;
      
      function showHelpPanel() : void;
      
      function showExchangePanel() : void;
      
      function get hasAddNboss() : Boolean;
      
      function checkCanFight() : Boolean;
      
      function showFormationPanel() : void;
      
      function get myTeamPetInfos() : Array;
   }
}

