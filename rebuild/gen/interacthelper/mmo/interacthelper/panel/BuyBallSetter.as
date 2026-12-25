// LATER: decompiled from the live interact/interacthelper (the 2014 copy is lost), written by tools/gen_module.py.
package mmo.interacthelper.panel
{
   import flash.display.MovieClip;
   import flash.display.SimpleButton;
   import flash.events.MouseEvent;
   import mmo.common.utils.panel.modaldialog.ModalDialogManager;
   import mmo.interfaces.newbie.NewbieEvent;
   import mmo.interfaces.newbie.NewbieEventDispatcher;
   
   public class BuyBallSetter
   {
      
      private var _panel:MovieClip;
      
      private var _btnClose:SimpleButton;
      
      public function BuyBallSetter(param1:MovieClip)
      {
         super();
         this._panel = param1;
         this.initComponent();
         this.initListener();
      }
      
      public function show() : void
      {
         ModalDialogManager.getInstance().addModalDialog(this._panel);
      }
      
      private function initComponent() : void
      {
         this._btnClose = this._panel.getChildByName("btnClose") as SimpleButton;
      }
      
      private function initListener() : void
      {
         this._btnClose.addEventListener(MouseEvent.CLICK,this.onClickClose);
      }
      
      private function onClickClose(param1:MouseEvent) : void
      {
         ModalDialogManager.getInstance().removeModalDialog(this._panel);
         NewbieEventDispatcher.getInstance().dispatchEvent(new NewbieEvent(NewbieEvent.CLOSE_BUY_PETBALL_PANEL));
      }
   }
}

