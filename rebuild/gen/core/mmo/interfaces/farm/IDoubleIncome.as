// LATER: decompiled from the live library_interfaces.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.interfaces.farm
{
   import mmo.interfaces.IDownloadInitService;
   
   public interface IDoubleIncome extends IDownloadInitService
   {
      
      function isOnline() : Boolean;
      
      function hasWeeklyNewUpdate() : Boolean;
      
      function setHasWeeklyNewUpdate() : void;
      
      function isDoubleDay() : Boolean;
      
      function getWeekOnlineSeedIds() : Array;
      
      function getCurWeeklyDates() : Array;
      
      function showMainPanel() : void;
      
      function showIntroMovie(param1:Function = null) : void;
   }
}

