// LATER: decompiled from the live aoqiguide/aoqiguideservice.swf (the 2014 copy is lost), written by tools/gen_module.py.
package mmo.aoqiguide.question
{
   import flash.events.Event;
   
   public class QuestionEvent extends Event
   {
      
      public static const TIME_FOR_QUESTION:String = "time_for_question";
      
      public static const TIME_OUT_OF_QUESTION:String = "time_out_of_question";
      
      private var _params:Object;
      
      public function QuestionEvent(param1:String, param2:Object)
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

