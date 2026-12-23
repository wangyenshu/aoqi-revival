// LATER: decompiled from the live library_interfaces.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.interfaces.survey
{
   import flash.events.Event;
   
   public class SurveyEvent extends Event
   {
      
      public static const SendFeedBackRes:String = "sendfeedbackres";
      
      public static const SendReportRes:String = "sendreportres";
      
      private var _params:Object;
      
      public function SurveyEvent(param1:String, param2:Object)
      {
         super(param1);
         this._params = param2;
      }
      
      public function get params() : Object
      {
         return this._params;
      }
   }
}

