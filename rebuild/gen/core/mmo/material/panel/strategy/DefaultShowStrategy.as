// LATER: decompiled from the live material_materialservice.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.material.panel.strategy
{
   import flash.display.DisplayObject;
   import flash.display.MovieClip;
   import flash.display.SimpleButton;
   import flash.events.MouseEvent;
   import mmo.common.AlignType;
   import mmo.common.utils.panel.PanelEffect;
   import mmo.common.utils.panel.modaldialog.ModalDialogManager;
   
   public class DefaultShowStrategy implements IShowStrategy
   {
      
      private var onClose:Function;
      
      public function DefaultShowStrategy()
      {
         super();
      }
      
      public function show(param1:MovieClip, param2:Function) : void
      {
         this.onClose = param2;
         param1.addEventListener(MouseEvent.CLICK,this.onClickClosePanel);
         ModalDialogManager.getInstance().addModalDialog(param1,AlignType.NONE,PanelEffect.NONE,false,320,173,false);
      }
      
      private function onClickClosePanel(param1:MouseEvent) : void
      {
         var _loc2_:SimpleButton = param1.target as SimpleButton;
         if(_loc2_ == null)
         {
            return;
         }
         if(_loc2_.name == "btnClose" || _loc2_.name == "btnOK")
         {
            ModalDialogManager.getInstance().removeModalDialog(param1.currentTarget as DisplayObject);
            this.onClose(true);
         }
      }
   }
}

