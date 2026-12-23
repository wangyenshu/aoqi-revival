// LATER: decompiled from the live library_interfaces.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.interfaces.ciyuanshengshi
{
   import mmo.interfaces.IDownloadInitService;
   
   public interface ICiYuanShengshi extends IDownloadInitService
   {
      
      function showCiYuanShengshiMainPanel() : void;
      
      function showBackPanel() : void;
      
      function get isCiYuanShengshi() : Boolean;
      
      function get hadGotCiYuanDragon() : Boolean;
      
      function get hadGotStarGod() : Boolean;
      
      function get remainMonthsTobeShengshi() : int;
      
      function get hadGot14Prize() : Boolean;
      
      function get isShiKongShengshi() : Boolean;
   }
}

