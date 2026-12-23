// LATER: decompiled from the live library_common.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.common.dialog.custom
{
   import flash.display.Sprite;
   import flash.events.MouseEvent;
   import mmo.common.dialog.MessageDialog;
   
   public class NotEnoughDiamondDialog_Panel extends MessageDialog
   {
      
      private var _closeCallback:Function;
      
      public function NotEnoughDiamondDialog_Panel(param1:Sprite, param2:Function = null)
      {
         super(param1,null);
         this._closeCallback = param2;
      }
      
      override protected function setEvent(param1:Boolean) : void
      {
         super.setEvent(param1);
      }
      
      override protected function clickOK(param1:MouseEvent) : void
      {
         super.clickOK(param1);
         this.onClose();
      }
      
      override protected function clickCancel(param1:MouseEvent) : void
      {
         super.clickCancel(param1);
         this.onClose();
      }
      
      private function onClose() : void
      {
         if(this._closeCallback != null)
         {
            this._closeCallback.apply();
         }
      }
   }
}

