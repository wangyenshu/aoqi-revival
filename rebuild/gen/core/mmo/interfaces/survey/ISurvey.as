// LATER: decompiled from the live library_interfaces.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.interfaces.survey
{
   import flash.display.Sprite;
   import mmo.interfaces.IInitService;
   import mmo.interfaces.league.ILeagueInfo;
   
   public interface ISurvey extends IInitService
   {
      
      function showFeedBackPanel(param1:Sprite = null, param2:String = null) : void;
      
      function showReportPanel(param1:String, param2:int = 0) : void;
      
      function showReportFamilyPanel(param1:int) : void;
      
      function showReportHomeLandPanel(param1:int) : void;
      
      function showReportLeaguePanel(param1:ILeagueInfo) : void;
      
      function sendFeedBack(param1:String, param2:String) : void;
      
      function sendStatisticsInTwoMin(param1:int) : void;
      
      function sendStatisticsImmediately(param1:int) : void;
   }
}

