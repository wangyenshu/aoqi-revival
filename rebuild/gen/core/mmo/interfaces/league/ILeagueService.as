// LATER: decompiled from the live library_interfaces.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.interfaces.league
{
   import flash.display.Sprite;
   import mmo.interfaces.IInitService;
   
   public interface ILeagueService extends IInitService
   {
      
      function getOtherLeagueInfo(param1:Function, param2:int, param3:Boolean = true, param4:Function = null) : void;
      
      function showOtherLeaguePanel(param1:int) : void;
      
      function get isOnline() : Boolean;
      
      function showMyLeaguePanel(param1:int = 0, param2:Object = null) : void;
      
      function tryEnterLeague() : void;
      
      function joinLeague(param1:int, param2:Function = null) : void;
      
      function enterLeagueScene(param1:String = "leaguehall", param2:int = -1) : void;
      
      function addMessage(param1:Object, param2:int, param3:Number, param4:int, param5:String, param6:Object) : void;
      
      function get myMemberInfo() : ILeagueBriefMember;
      
      function get isInMyLeague() : Boolean;
      
      function get myLeagueBriefInfo() : ILeagueBriefInfo;
      
      function get hasLeague() : Boolean;
      
      function getMyLeagueInfo(param1:Function, param2:Boolean = true) : void;
      
      function getMyLeagueMemberList(param1:Function) : void;
      
      function getMyBuildingList(param1:Function) : void;
      
      function getMyBuildingById(param1:int, param2:Function, param3:Boolean = true) : void;
      
      function showBuildingUpgradePanel(param1:int, param2:Function = null) : void;
      
      function invite(param1:String, param2:String, param3:Function, param4:int = -1) : void;
      
      function showApplyList() : void;
      
      function showLeagueListPanel(param1:int) : void;
      
      function getMoneyConf(param1:int) : Object;
      
      function getLeagueUpgradeCost(param1:int) : int;
      
      function showArsenal() : void;
      
      function getArsenalBuffDefine(param1:int) : ILeagueArsenalBuffDefine;
      
      function getArsenalBuffIcon(param1:int, param2:int = 0, param3:int = 0, param4:Boolean = true, param5:Function = null) : Sprite;
      
      function showLeagueHallPanel(param1:int = -1) : void;
      
      function doBuildingHandler(param1:int) : void;
      
      function showBulletinBoardPanel() : void;
      
      function getLeagueIcon(param1:int, param2:int = 45, param3:int = 45) : Sprite;
      
      function convertLv(param1:int) : int;
      
      function chat(param1:String, param2:Boolean = false, param3:Function = null) : void;
      
      function showPublicityPanel() : void;
      
      function leagueRecruit(param1:int, param2:Boolean) : void;
   }
}

