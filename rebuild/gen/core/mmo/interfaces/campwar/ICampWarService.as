// LATER: decompiled from the live library_interfaces.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.interfaces.campwar
{
   import mmo.interfaces.IInitService;
   
   public interface ICampWarService extends IInitService
   {
      
      function get myInfo() : CampWarSingleInfo;
      
      function get myCampId() : int;
      
      function get myScore() : int;
      
      function getSignInInfo(param1:Function, param2:Object) : void;
      
      function viewCampInfo() : void;
      
      function joinCamp(param1:int) : void;
      
      function showJoinSidePanel() : void;
      
      function showRegAttendance(param1:Function = null) : void;
      
      function showWorkForBossPanel() : void;
      
      function showLotteryPanel() : void;
      
      function showMainPanel() : void;
      
      function get workSceneNames() : Array;
      
      function showLuoShaLotteryPanel() : void;
      
      function showLuoShaRegAttendancePanel() : void;
      
      function showStoneDiamondUnLockPanel(param1:Function = null, param2:Function = null) : void;
      
      function setWorkHUDTimer() : void;
   }
}

