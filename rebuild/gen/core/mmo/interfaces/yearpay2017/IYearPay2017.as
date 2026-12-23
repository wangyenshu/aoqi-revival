// LATER: decompiled from the live library_interfaces.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.interfaces.yearpay2017
{
   import mmo.interfaces.IDownloadInitService;
   
   public interface IYearPay2017 extends IDownloadInitService
   {
      
      function showMainPanel() : void;
      
      function showHowToBeYearPayUserPanel() : void;
      
      function isYearPayUser() : Boolean;
      
      function canBeYearPayUserByExchangeDiamond() : Boolean;
      
      function getExchangeDiamondCount() : int;
      
      function hasPrize() : Boolean;
   }
}

