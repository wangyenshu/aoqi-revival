// REVIVAL: a stand-in written by tools/gen_standins.py: 联盟 (the league) came after 2014: no league
package mmo.revival.standin
{
   import flash.display.Sprite;
   import flash.events.EventDispatcher;
   import mmo.interfaces.InitServiceEvent;
   import mmo.interfaces.league.ILeagueArsenalBuffDefine;
   import mmo.interfaces.league.ILeagueBriefInfo;
   import mmo.interfaces.league.ILeagueBriefMember;
   import mmo.interfaces.league.ILeagueService;

   public class LeagueService2014 extends EventDispatcher implements ILeagueService
   {
      public function LeagueService2014()
      {
         super();
      }

      public function init() : void
      {
         this.dispatchEvent(new InitServiceEvent(InitServiceEvent.onInited, {}));
      }

      public function getOtherLeagueInfo(param1:Function, param2:int, param3:Boolean = true, param4:Function = null) : void
      {
         if(param1 != null)
         {
            try
            {
               param1();
            }
            catch(e:Error)
            {
            }
         }
         if(param4 != null)
         {
            try
            {
               param4();
            }
            catch(e:Error)
            {
            }
         }
      }

      public function showOtherLeaguePanel(param1:int) : void
      {
      }

      public function get isOnline() : Boolean
      {
         return false;
      }

      public function showMyLeaguePanel(param1:int = 0, param2:Object = null) : void
      {
      }

      public function tryEnterLeague() : void
      {
      }

      public function joinLeague(param1:int, param2:Function = null) : void
      {
         if(param2 != null)
         {
            try
            {
               param2();
            }
            catch(e:Error)
            {
            }
         }
      }

      public function enterLeagueScene(param1:String = "leaguehall", param2:int = -1) : void
      {
      }

      public function addMessage(param1:Object, param2:int, param3:Number, param4:int, param5:String, param6:Object) : void
      {
      }

      public function get myMemberInfo() : ILeagueBriefMember
      {
         return null;
      }

      public function get isInMyLeague() : Boolean
      {
         return false;
      }

      public function get myLeagueBriefInfo() : ILeagueBriefInfo
      {
         return null;
      }

      public function get hasLeague() : Boolean
      {
         return false;
      }

      public function getMyLeagueInfo(param1:Function, param2:Boolean = true) : void
      {
         if(param1 != null)
         {
            try
            {
               param1();
            }
            catch(e:Error)
            {
            }
         }
      }

      public function getMyLeagueMemberList(param1:Function) : void
      {
         if(param1 != null)
         {
            try
            {
               param1();
            }
            catch(e:Error)
            {
            }
         }
      }

      public function getMyBuildingList(param1:Function) : void
      {
         if(param1 != null)
         {
            try
            {
               param1();
            }
            catch(e:Error)
            {
            }
         }
      }

      public function getMyBuildingById(param1:int, param2:Function, param3:Boolean = true) : void
      {
         if(param2 != null)
         {
            try
            {
               param2();
            }
            catch(e:Error)
            {
            }
         }
      }

      public function showBuildingUpgradePanel(param1:int, param2:Function = null) : void
      {
         if(param2 != null)
         {
            try
            {
               param2();
            }
            catch(e:Error)
            {
            }
         }
      }

      public function invite(param1:String, param2:String, param3:Function, param4:int = -1) : void
      {
         if(param3 != null)
         {
            try
            {
               param3();
            }
            catch(e:Error)
            {
            }
         }
      }

      public function showApplyList() : void
      {
      }

      public function showLeagueListPanel(param1:int) : void
      {
      }

      public function getMoneyConf(param1:int) : Object
      {
         return null;
      }

      public function getLeagueUpgradeCost(param1:int) : int
      {
         return 0;
      }

      public function showArsenal() : void
      {
      }

      public function getArsenalBuffDefine(param1:int) : ILeagueArsenalBuffDefine
      {
         return null;
      }

      public function getArsenalBuffIcon(param1:int, param2:int = 0, param3:int = 0, param4:Boolean = true, param5:Function = null) : Sprite
      {
         if(param5 != null)
         {
            try
            {
               param5();
            }
            catch(e:Error)
            {
            }
         }
         return null;
      }

      public function showLeagueHallPanel(param1:int = -1) : void
      {
      }

      public function doBuildingHandler(param1:int) : void
      {
      }

      public function showBulletinBoardPanel() : void
      {
      }

      public function getLeagueIcon(param1:int, param2:int = 45, param3:int = 45) : Sprite
      {
         return null;
      }

      public function convertLv(param1:int) : int
      {
         return 0;
      }

      public function chat(param1:String, param2:Boolean = false, param3:Function = null) : void
      {
         if(param3 != null)
         {
            try
            {
               param3();
            }
            catch(e:Error)
            {
            }
         }
      }

      public function showPublicityPanel() : void
      {
      }

      public function leagueRecruit(param1:int, param2:Boolean) : void
      {
      }
   }
}
