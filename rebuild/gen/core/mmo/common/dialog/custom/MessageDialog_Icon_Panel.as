// LATER: decompiled from the live library_common.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.common.dialog.custom
{
   import flash.display.DisplayObject;
   import flash.display.Sprite;
   import flash.events.MouseEvent;
   import mmo.common.dialog.MessageDialog_Icon;
   
   public class MessageDialog_Icon_Panel extends MessageDialog_Icon
   {
      
      private var _callback:Function;
      
      private var _callbackWhenCancel:Boolean;
      
      public function MessageDialog_Icon_Panel(param1:Sprite, param2:String, param3:DisplayObject, param4:Function = null, param5:Boolean = true)
      {
         super(param1,param2,param3);
         this._callback = param4;
         this._callbackWhenCancel = param5;
      }
      
      override protected function clickOK(param1:MouseEvent) : void
      {
         super.clickOK(param1);
         if(this._callback != null)
         {
            this._callback.apply();
         }
      }
      
      override protected function clickCancel(param1:MouseEvent) : void
      {
         super.clickCancel(param1);
         if(this._callbackWhenCancel && this._callback != null)
         {
            this._callback.apply();
         }
      }
   }
}

