// LATER: decompiled from the live library_interfaces.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.interfaces.feedback
{
   import flash.display.MovieClip;
   import flash.text.TextField;
   import mmo.loader.LoaderContainer;
   
   public class FeedbackBase extends MovieClip
   {
      
      private var _feedbackInfo:FeedbackInfo = new FeedbackInfo();
      
      private var _txtTitle:TextField = null;
      
      private var _txtContent:TextField = null;
      
      public function FeedbackBase()
      {
         super();
         this.initPars();
      }
      
      private function initPars() : void
      {
         this._txtTitle = this.getChildByName("txtTitle") as TextField;
         this._txtContent = this.getChildByName("txtContent") as TextField;
         if(null != this._txtContent)
         {
            LoaderContainer.instance.stage.focus = this._txtContent;
         }
      }
      
      public function get feedbackInfo() : FeedbackInfo
      {
         this.updateFeedbackInfo();
         return this._feedbackInfo;
      }
      
      private function updateFeedbackInfo() : void
      {
         if(null != this._txtTitle)
         {
            this._feedbackInfo.title = this._txtTitle.text;
         }
         if(null != this._txtContent)
         {
            this._feedbackInfo.content = this._txtContent.text;
         }
      }
   }
}

