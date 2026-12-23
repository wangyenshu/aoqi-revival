// LATER: decompiled from the live library_common.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.common.dialog.custom
{
   import flash.display.DisplayObject;
   import flash.display.Sprite;
   import flash.events.MouseEvent;
   import mmo.common.dialog.ConfirmDialog_Icon;
   
   public class ConfirmDialog_Icon_Panel extends ConfirmDialog_Icon
   {
      
      private var _okCallback:Function;
      
      private var _cancelCallback:Function;
      
      public function ConfirmDialog_Icon_Panel(param1:Sprite, param2:String, param3:DisplayObject, param4:Function = null, param5:Function = null)
      {
         super(param1,param2,param3);
         this._okCallback = param4;
         this._cancelCallback = param5;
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

