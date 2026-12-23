// LATER: decompiled from the live library_common.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.common.dialog.custom
{
   import flash.display.Sprite;
   import flash.events.MouseEvent;
   import mmo.common.dialog.ConfirmDialog;
   
   public class ConfirmDialog_Panel extends ConfirmDialog
   {
      
      private var _okCallback:Function;
      
      private var _cancelCallback:Function;
      
      public function ConfirmDialog_Panel(param1:Sprite, param2:String, param3:Function = null, param4:Function = null)
      {
         super(param1,param2);
         this._okCallback = param3;
         this._cancelCallback = param4;
      }
      
      override protected function clickOK(param1:MouseEvent) : void
      {
         super.clickOK(param1);
         if(this._okCallback != null)
         {
            this._okCallback.apply();
         }
      }
      
      override protected function clickCancel(param1:MouseEvent) : void
      {
         super.clickCancel(param1);
         if(this._cancelCallback != null)
         {
            this._cancelCallback.apply();
         }
      }
   }
}

