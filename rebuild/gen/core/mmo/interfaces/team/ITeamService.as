// LATER: decompiled from the live library_interfaces.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.interfaces.team
{
   import mmo.interfaces.IInitService;
   
   public interface ITeamService extends IInitService
   {
      
      function showTeamPanel(param1:int = 1) : void;
      
      function getMyTeam() : TeamInfo;
      
      function isLeader() : Boolean;
      
      function isMember() : Boolean;
      
      function createTeam(param1:String = null, param2:* = null) : void;
      
      function joinRequest(param1:int, param2:String) : void;
      
      function invite(param1:String) : void;
      
      function deleteMember(param1:String) : void;
      
      function leaveTeam() : void;
      
      function appointLeader(param1:String, param2:String) : void;
      
      function refuseInvite(param1:Boolean) : void;
      
      function get isRefuse() : Boolean;
      
      function showTeamFormationPanel() : void;
      
      function showTeamInfoPanel(param1:Boolean) : void;
      
      function modifyTeamInfo(param1:String, param2:String) : void;
      
      function changeLeaderState(param1:int) : void;
      
      function getTeamTotalPower() : int;
      
      function healPet() : void;
      
      function checkCanFight(param1:Boolean = false) : Boolean;
      
      function showTeamIntroductionPanel() : void;
      
      function showTeamAwardPanel() : void;
      
      function banChangeLeader() : void;
      
      function allowChangeLeader() : void;
      
      function showTeamTreasurePanel() : void;
   }
}

