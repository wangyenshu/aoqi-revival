// LATER: decompiled from the live library_common.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.common
{
   import flash.display.DisplayObject;
   import flash.display.Sprite;
   import flash.utils.Dictionary;
   import mmo.common.utils.panel.modaldialog.ModalDialogManager;
   
   public class ModalDialog extends Sprite
   {
      
      private static var dialogTable:Dictionary = new Dictionary();
      
      public var dialogSprite:DisplayObject;
      
      public var params:Object = {};
      
      private var isClosed:Boolean = false;
      
      public function ModalDialog()
      {
         super();
      }
      
      public static function getCustomDialog(param1:DisplayObject) : ModalDialog
      {
         var _loc2_:ModalDialog = new ModalDialog();
         _loc2_.dialogSprite = param1;
         return _loc2_;
      }
      
      public static function closeDialog(param1:DisplayObject, param2:Boolean = false) : void
      {
         if(dialogTable[param1] != null)
         {
            (dialogTable[param1] as ModalDialog).close(param2);
            delete dialogTable[param1];
            return;
         }
         throw new Error("customSprite不是ModalDialog.show()方法打开的");
      }
      
      public function show() : void
      {
         dialogTable[this.dialogSprite] = this;
         ModalDialogManager.getInstance().addModalDialogWithChangLayer(this.dialogSprite);
      }
      
      public function close(param1:Boolean = false) : void
      {
         ModalDialogManager.getInstance().removeModalDialog(this.dialogSprite);
         if(param1)
         {
            this.dispatchEvent(new ModalDialogEvent(ModalDialogEvent.CANCEL));
         }
         else
         {
            this.dispatchEvent(new ModalDialogEvent(ModalDialogEvent.OK));
         }
         this.dispatchEvent(new ModalDialogEvent(ModalDialogEvent.CLOSE));
      }
   }
}

