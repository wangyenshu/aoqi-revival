// LATER: decompiled from the live library_common.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.common.dialog
{
   import flash.display.SimpleButton;
   import flash.display.Sprite;
   import flash.events.MouseEvent;
   import flash.text.TextField;
   import flash.text.TextFieldAutoSize;
   import mmo.common.ModalDialog;
   import mmo.common.utils.panel.PanelEffect;
   import mmo.common.utils.panel.floatpanel.FloatPanelManager;
   import mmo.common.utils.panel.helper.ClickHelper;
   import mmo.region.Translator;
   
   public class DialogBase extends Sprite
   {
      
      private var textField:TextField;
      
      private var clickHelper:ClickHelper;
      
      protected var _res:Sprite;
      
      public function DialogBase(param1:Sprite, param2:String = null)
      {
         var _loc3_:int = 0;
         var _loc4_:Sprite = null;
         var _loc5_:SimpleButton = null;
         var _loc6_:SimpleButton = null;
         super();
         if(param1 == null)
         {
            this._res = this;
         }
         else
         {
            this._res = param1;
            this.addChild(this._res);
         }
         this._res = param1;
         this.clickHelper = new ClickHelper(this._res);
         this.setEvent(true);
         if(param2 != null)
         {
            this.textField = this._res.getChildByName("info") as TextField;
            this.textField.autoSize = TextFieldAutoSize.CENTER;
            this.textField.wordWrap = true;
            this.textField.multiline = true;
            this.textField.selectable = false;
            this.textField.htmlText = Translator.translate(param2);
            _loc3_ = this.textField.height;
            this.textField.height = _loc3_ + 10;
            _loc4_ = this._res.getChildByName("mcBg") as Sprite;
            _loc5_ = this._res.getChildByName("btnOK") as SimpleButton;
            _loc6_ = this._res.getChildByName("btnCancel") as SimpleButton;
            if(_loc4_ != null)
            {
               _loc4_.scaleY = (this.textField.height + 150) / _loc4_.height;
               _loc5_.y = _loc4_.height - 60;
               _loc6_.y = _loc4_.height - 60;
            }
         }
      }
      
      protected function clickCancel(param1:MouseEvent) : void
      {
         this.setEvent(false);
         if(!FloatPanelManager.getInstance().removeFloatPanel(this,PanelEffect.POP))
         {
            ModalDialog.closeDialog(this,true);
         }
      }
      
      protected function clickOK(param1:MouseEvent) : void
      {
         this.setEvent(false);
         if(!FloatPanelManager.getInstance().removeFloatPanel(this,PanelEffect.POP))
         {
            ModalDialog.closeDialog(this);
         }
      }
      
      private function clickCancelhandler() : void
      {
         this.clickCancel(null);
      }
      
      private function clickOKhandler() : void
      {
         this.clickOK(null);
      }
      
      protected function setEvent(param1:Boolean) : void
      {
         if(param1)
         {
            this.clickHelper.regClickFunc("btnOK",this.clickOKhandler);
            this.clickHelper.regClickFunc("btnOk",this.clickOKhandler);
            this.clickHelper.regClickFunc("btnClose",this.clickCancelhandler);
            this.clickHelper.regClickFunc("btnCancel",this.clickCancelhandler);
         }
         else
         {
            this.clickHelper.rmClickFunc("btnOK");
            this.clickHelper.rmClickFunc("btnOk");
            this.clickHelper.rmClickFunc("btnClose");
            this.clickHelper.rmClickFunc("btnCancel");
         }
      }
   }
}

