// LATER: decompiled from the live library_interfaces.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.interfaces.yearpayx
{
   import mmo.interfaces.IDownloadInitService;
   import mmo.interfaces.yearpayx.enumerations.YearPayRange;
   
   public interface IYearPay extends IDownloadInitService
   {
      
      function showMainPanel(param1:YearPayRange = null) : void;
      
      function showMainPanelTrial(param1:int, param2:int = -1) : void;
      
      function showMainPanelWithSpecTab(param1:int) : void;
      
      function showHowToBeYearPayUserPanel(param1:YearPayRange = null) : void;
      
      function isYearPayUser(param1:YearPayRange = null) : Boolean;
      
      function getExchangeDiamondCount(param1:YearPayRange = null) : int;
      
      function canBeYearPayUserByExchangeDiamond(param1:YearPayRange = null) : Boolean;
      
      function showOtherPanel(param1:Object, param2:YearPayRange = null) : void;
   }
}

