// LATER: decompiled from the live library_interfaces.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.interfaces.squad
{
   import mmo.interfaces.IInitService;
   
   public interface ISquadService extends IInitService
   {
      
      function getMySquad() : SquadInfo;
      
      function getMyMember() : SquadMemberInfo;
      
      function getMyAllMembers() : Array;
      
      function getOtherSquadInfo(param1:int) : void;
      
      function getAllMembersOfOtherSquad(param1:int) : void;
      
      function applyCreateSquad() : void;
      
      function createSquad(param1:String, param2:String, param3:String) : void;
      
      function joinRequest(param1:int) : void;
      
      function invite(param1:String) : void;
      
      function deleteMember(param1:String) : void;
      
      function leaveSquad() : void;
      
      function authorizePosition(param1:String, param2:int) : void;
      
      function searchSquadById(param1:String) : void;
      
      function searchAllSquad(param1:int, param2:Boolean) : void;
      
      function replyInvition(param1:String, param2:Boolean, param3:int) : void;
      
      function auditJoinApplication(param1:String, param2:Boolean, param3:int) : void;
      
      function setShieldState(param1:Boolean) : void;
      
      function getShieldState() : Boolean;
      
      function setSquadTalkPanelOpenState(param1:Boolean) : void;
      
      function getSquadTalkPanelOpenState() : Boolean;
      
      function get isHaveJoinedSquad() : Boolean;
      
      function showSquadPanel() : void;
      
      function addSquadPanelMsg(param1:Object) : void;
      
      function showMsgPanel() : void;
      
      function getPanelMsgArr() : Array;
      
      function getTips(param1:String, param2:Function = null) : void;
      
      function getComfirmModalDialog(param1:String) : Object;
      
      function isTeamNameExists(param1:String) : void;
      
      function modifySlogan(param1:String) : void;
      
      function getIconSprite(param1:String, param2:Function) : void;
      
      function get fightBossId() : int;
      
      function set fightBossId(param1:int) : void;
      
      function get isFightingSquadBoss() : Boolean;
      
      function set isFightingSquadBoss(param1:Boolean) : void;
      
      function showContributionAndHonorTip(param1:int = 0, param2:int = 0, param3:int = 0) : void;
   }
}

