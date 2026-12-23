// LATER: decompiled from the live material_materialservice.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.material.panel.strategy
{
   import flash.display.MovieClip;
   import mmo.common.AlignType;
   import mmo.common.utils.panel.helper.ClickHelper;
   import mmo.common.utils.panel.modaldialog.ModalDialogManager;
   
   public class SummaryShowStrategy implements IShowStrategy
   {
      
      private var _content:MovieClip;
      
      private var _onClose:Function;
      
      public function SummaryShowStrategy()
      {
         super();
      }
      
      public function show(param1:MovieClip, param2:Function) : void
      {
         this._content = param1;
         this._onClose = param2;
         var _loc3_:ClickHelper = new ClickHelper(param1);
         _loc3_.regClickFunc("btnClose",this.onClickClose);
         _loc3_.regClickFunc("btnOK",this.onClickClose);
         ModalDialogManager.getInstance().addModalDialogWithChangLayer(param1,AlignType.NONE);
      }
      
      private function onClickClose() : void
      {
         ModalDialogManager.getInstance().removeModalDialog(this._content);
         this._onClose(true);
      }
   }
}

