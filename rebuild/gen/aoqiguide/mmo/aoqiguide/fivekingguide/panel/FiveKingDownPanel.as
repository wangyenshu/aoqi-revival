// LATER: decompiled from the live aoqiguide/aoqiguideservice.swf (the 2014 copy is lost), written by tools/gen_module.py.
package mmo.aoqiguide.fivekingguide.panel
{
   import mmo.play.dialog.InteractDialogBase;
   
   public class FiveKingDownPanel extends InteractDialogBase
   {
      
      private static const ClsStr:String = "mmo.fivekingguide.DownTips";
      
      private static const FileUrl:String = "aoqiguide/fivekingguide/fivekingguide_downtips";
      
      private var _isOpen:Boolean;
      
      public function FiveKingDownPanel(param1:Boolean = false)
      {
         super(FileUrl,ClsStr);
         this._isOpen = param1;
      }
      
      override protected function initClickHelper() : void
      {
         super.initClickHelper();
         _clickHelper.regClickFunc("btnShowMain",function():void
         {
            if(_isOpen)
            {
               close();
            }
            else
            {
               close();
               new FiveKingMainPanel().show();
            }
         });
      }
   }
}

