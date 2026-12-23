// LATER: decompiled from the live library_interfaces.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.interfaces.robot.assist
{
   import mmo.interfaces.IInitService;
   
   public interface IRobotAssistService extends IInitService
   {
      
      function showQiQiIconPanel(param1:int = 0) : void;
      
      function closeQiqiPanel() : void;
      
      function showQiQiButler() : void;
      
      function hasVipGift() : Boolean;
      
      function haveRedGift() : Boolean;
      
      function vipRedShopUpdate() : Boolean;
      
      function vipPurpleShopUpdate() : Boolean;
      
      function vipOtherActUpdate() : Boolean;
      
      function getVipOtherActKey() : String;
      
      function haveVipOneKeyGift() : Boolean;
   }
}

