// LATER: decompiled from the live library_interfaces.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.interfaces.feedback
{
   import mmo.interfaces.IService;
   
   public interface IFeedbackService extends IService
   {
      
      function showFeedbackWin(param1:String = "list", param2:Object = null) : void;
      
      function showReportDialog(param1:String) : void;
      
      function showFeedBackList() : void;
      
      function showWeeklyFeedbackPanel(param1:String = null) : void;
      
      function getFeedbackProxy(param1:String, param2:String) : IFeedbackProxy;
   }
}

