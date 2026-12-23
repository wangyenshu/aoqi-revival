// LATER: decompiled from the live library_socketclient.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.framework.comm.family
{
   import mmo.framework.comm.SocketClient;
   
   public class FamilyClient
   {
      
      private static var _instance:FamilyClient;
      
      private static var _extensionName:String = "FamilyExtension";
      
      public static var cmdViewRecommendFamilies:String = "7_1A";
      
      public static var cmdViewFamiliesByPage:String = "7_1B";
      
      public static var cmdViewFamiliesByIds:String = "7_1C";
      
      public static var cmdViewSingleFamily:String = "7_1D";
      
      public static var cmdSearchFamilies:String = "7_1E";
      
      public static var cmdViewFamilyDeclaration:String = "7_1G";
      
      public static var cmdViewFamilySimpleInfo:String = "7_1H";
      
      public static var cmdViewFamilyFields:String = "7_1I";
      
      public static var cmdGetMyFamilyInfo:String = "7_2A";
      
      public static var cmdViewMyFamilyDetail:String = "7_2B";
      
      public static var cmdViewMyFamilyMembersByPage:String = "7_2C";
      
      public static var cmdViewFamilyJoinRequests:String = "7_2D";
      
      public static var cmdViewMyFamilyStory:String = "7_2E";
      
      public static var cmdCreateFamily:String = "7_3A";
      
      public static var cmdRequestJoinFamily:String = "7_3B";
      
      public static var cmdReplyJoinInvite:String = "7_3C";
      
      public static var cmdModifyDeclaration:String = "7_4A";
      
      public static var cmdLeaveFamily:String = "7_4B";
      
      public static var cmdProcessRequest:String = "7_4C";
      
      public static var cmdAppointPosition:String = "7_4D";
      
      public static var cmdInviteJoinFamily:String = "7_4E";
      
      public static var cmdKickOut:String = "7_4F";
      
      public static var cmdDisbandFamily:String = "7_4G";
      
      public static var cmdRefuseAllRequests:String = "7_4J";
      
      public static var cmdSetQQGroupId:String = "7_4K";
      
      public static var cmdModifyActivity:String = "7_4L";
      
      public static var cmdSwitchActivityAlarmClock:* = "7_4M";
      
      public static var cmdAnswerSecretSecurityQuestions:String = "7_6A";
      
      public static var cmdJoinNewcomerFamily:String = "7_7A";
      
      public static var cmdGetUserExchangeInfo:String = "7_0_A";
      
      public static var cmdExchange:String = "7_0_B";
      
      public static var onReceiveJoinRequest:String = "7_0";
      
      public static var onReceiveRequestPass:String = "7_1";
      
      public static var onPositionChanged:String = "7_2";
      
      public static var onReceiveInviteJoinMsg:String = "7_3";
      
      public static var onBeKickedOut:String = "7_4";
      
      public static var onFamilyDisband:String = "7_5";
      
      public static var onFamilyLevelUp:String = "7_6";
      
      public static var onFamilyAlarmClockRing:* = "7_7";
      
      public function FamilyClient()
      {
         super();
      }
      
      public static function get instance() : FamilyClient
      {
         if(_instance == null)
         {
            _instance = new FamilyClient();
         }
         return _instance;
      }
      
      public function getRecommendFamilies(param1:Boolean = false) : void
      {
         this.sendXtMessage(cmdViewRecommendFamilies,{"in":param1});
      }
      
      public function getFamiliesByPage(param1:int, param2:int, param3:int = 0) : void
      {
         this.sendXtMessage(cmdViewFamiliesByPage,{
            "i":param1,
            "s":param2,
            "o":param3
         });
      }
      
      public function getFamiliesByIds(param1:Array) : void
      {
         this.sendXtMessage(cmdViewFamiliesByIds,{"ids":param1});
      }
      
      public function getSingleFamily(param1:int) : void
      {
         this.sendXtMessage(cmdViewSingleFamily,{"f":param1});
      }
      
      public function searchFamilies(param1:String, param2:Boolean = false) : void
      {
         this.sendXtMessage(cmdSearchFamilies,{
            "s":param1,
            "in":param2
         });
      }
      
      public function getFamilySimpleInfo(param1:int) : void
      {
         this.sendXtMessage(cmdViewFamilySimpleInfo,{"f":param1});
      }
      
      public function getFamilyFields(param1:int, param2:Array) : void
      {
         this.sendXtMessage(cmdViewFamilyFields,{
            "f":param1,
            "a":param2
         });
      }
      
      public function getMyFamilyInfo() : void
      {
         this.sendXtMessage(cmdGetMyFamilyInfo);
      }
      
      public function getMyFamilyDetail() : void
      {
         this.sendXtMessage(cmdViewMyFamilyDetail);
      }
      
      public function getMyFamilyMembersByPage(param1:int, param2:int, param3:Boolean = false, param4:String = "") : void
      {
         this.sendXtMessage(cmdViewMyFamilyMembersByPage,{
            "i":param1,
            "s":param2,
            "o":param3,
            "b":param4
         });
      }
      
      public function getFamilyJoinRequests() : void
      {
         this.sendXtMessage(cmdViewFamilyJoinRequests);
      }
      
      public function getMyFamilyStory() : void
      {
         this.sendXtMessage(cmdViewMyFamilyStory);
      }
      
      public function createFamily(param1:int, param2:String, param3:Boolean = true) : void
      {
         this.sendXtMessage(cmdCreateFamily,{
            "o":param1,
            "n":param2,
            "c":param3
         });
      }
      
      public function requestJoinFamily(param1:int) : void
      {
         this.sendXtMessage(cmdRequestJoinFamily,{"f":param1});
      }
      
      public function replyJoinInvite(param1:int, param2:Boolean) : void
      {
         this.sendXtMessage(cmdReplyJoinInvite,{
            "f":param1,
            "a":param2
         });
      }
      
      public function updateDeclaration(param1:String, param2:Array = null) : void
      {
         this.sendXtMessage(cmdModifyDeclaration,{
            "d":param1,
            "ssa":param2
         });
      }
      
      public function leaveFamily(param1:Array = null) : void
      {
         this.sendXtMessage(cmdLeaveFamily,{"ssa":param1});
      }
      
      public function processApplication(param1:int, param2:Boolean, param3:Array = null) : void
      {
         this.sendXtMessage(cmdProcessRequest,{
            "u":param1,
            "a":param2,
            "ssa":param3
         });
      }
      
      public function appointPosition(param1:int, param2:int, param3:Array = null) : void
      {
         this.sendXtMessage(cmdAppointPosition,{
            "u":param1,
            "r":param2,
            "ssa":param3
         });
      }
      
      public function inviteToJoinFamily(param1:String, param2:Array = null) : void
      {
         this.sendXtMessage(cmdInviteJoinFamily,{
            "t":param1,
            "ssa":param2
         });
      }
      
      public function kickOutMember(param1:int, param2:Boolean = false, param3:Array = null) : void
      {
         this.sendXtMessage(cmdKickOut,{
            "u":param1,
            "f":param2,
            "ssa":param3
         });
      }
      
      public function disbandFamily(param1:Array = null) : void
      {
         this.sendXtMessage(cmdDisbandFamily,{"ssa":param1});
      }
      
      public function refuseAllRequests(param1:Array = null) : void
      {
         this.sendXtMessage(cmdRefuseAllRequests,{"ssa":param1});
      }
      
      public function answerPasswordProtectionQuestions(param1:Array) : void
      {
         this.sendXtMessage(cmdAnswerSecretSecurityQuestions,{"ssa":param1});
      }
      
      public function joinNewcomerFamily(param1:int) : void
      {
         this.sendXtMessage(cmdJoinNewcomerFamily,{"f":param1});
      }
      
      public function getUserExchangeInfo() : void
      {
         this.sendXtMessage(cmdGetUserExchangeInfo);
      }
      
      public function exchange(param1:int, param2:int, param3:int) : void
      {
         this.sendXtMessage(cmdExchange,{
            "f":param1,
            "n":param2,
            "c":param3
         });
      }
      
      public function modifyActivity(param1:Number, param2:String, param3:Boolean, param4:Array = null) : void
      {
         this.sendXtMessage(cmdModifyActivity,{
            "t":param1,
            "c":param2,
            "o":param3,
            "ssa":param4
         });
      }
      
      public function setQQGroupId(param1:String, param2:Array = null) : void
      {
         this.sendXtMessage(cmdSetQQGroupId,{
            "q":param1,
            "ssa":param2
         });
      }
      
      public function viewFamilyDeclaration() : void
      {
         this.sendXtMessage(cmdViewFamilyDeclaration,{});
      }
      
      private function sendXtMessage(param1:String, param2:Object = null) : *
      {
         SocketClient.instance.sendXtMessage(_extensionName,param1,param2);
      }
   }
}

