// LATER: decompiled from the live library_interfaces.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.interfaces.family
{
   import flash.display.Sprite;
   import mmo.interfaces.IInitService;
   
   public interface IFamilyService extends IInitService
   {
      
      function showFamilyPanel() : void;
      
      function get hasJoinedFamily() : Boolean;
      
      function showCreateFamily() : void;
      
      function showJoinFamily(param1:int = 1) : void;
      
      function showQuitFamily() : void;
      
      function showFamilyAnnounce() : void;
      
      function showFamilyHud(param1:int = 1) : void;
      
      function showFamilyInfo(param1:int) : void;
      
      function updateDeclaraction() : void;
      
      function reportMember() : void;
      
      function submitContribution() : void;
      
      function showFamilyDrumbeating() : void;
      
      function showFamilyExplain(param1:int = 0) : void;
      
      function inviteToJoinFamily(param1:String) : void;
      
      function buyContributionAndFund() : void;
      
      function getFamilyIcon(param1:int, param2:int, param3:int) : Sprite;
      
      function enterFamilyScene(param1:int, param2:String, param3:int) : void;
      
      function get familySceneInfo() : FamilySceneInfo;
      
      function setPasswordProtection(param1:Boolean = false) : void;
      
      function answerPasswordProtection(param1:Array, param2:Array) : void;
      
      function showFamilyQFTPanel() : void;
      
      function showFamilyTips(param1:String, param2:Function = null) : void;
      
      function showRevokeNotice() : void;
   }
}

