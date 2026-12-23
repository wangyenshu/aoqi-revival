// LATER: decompiled from the live library_interfaces.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.interfaces.feedback
{
   public class FeedbackInfo
   {
      
      private var _title:String = "";
      
      private var _content:String = "";
      
      public function FeedbackInfo()
      {
         super();
      }
      
      public function get title() : String
      {
         return this._title;
      }
      
      public function set title(param1:String) : void
      {
         if(null == param1)
         {
            return;
         }
         this._title = param1;
      }
      
      public function get content() : String
      {
         return this._content;
      }
      
      public function set content(param1:String) : void
      {
         if(null == param1)
         {
            return;
         }
         this._content = param1;
      }
   }
}

