// LATER: decompiled from the live library_interfaces.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.interfaces.shikongshengshi
{
   import mmo.interfaces.IDownloadInitService;
   
   public interface IShikongShengshi extends IDownloadInitService
   {
      
      function showGiftMainPanel() : void;
      
      function showShikongShengshiMainPanel() : void;
      
      function get isYearfareOrder() : Boolean;
      
      function get isShikongShengshi() : Boolean;
      
      function get monthsVipInfos() : Array;
      
      function get superShikongGiftInfos() : Array;
      
      function get hadGotShikongDragon() : Boolean;
      
      function get remainMonthsTobeShengshi() : int;
   }
}

