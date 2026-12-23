// LATER: decompiled from the live library_common.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.common.dialog
{
   import flash.display.Sprite;
   import flash.text.TextField;
   import mmo.common.DisplayUtil;
   import mmo.common.ModalDialog;
   import mmo.common.ModalDialogEvent;
   import mmo.common.utils.panel.PanelEffect;
   import mmo.common.utils.panel.floatpanel.FloatPanelManager;
   import mmo.common.utils.panel.helper.ClickHelper;
   import mmo.interfaces.ServiceContainer;
   import mmo.interfaces.changeable.ChangeableCollectionEvent;
   import mmo.interfaces.material.money.IMoneyService;
   import mmo.interfaces.material.money.MoneyType;
   
   public class CustomDialogPacktor
   {
      
      private var okCallback:Function;
      
      private var cancelCallback:Function;
      
      private var panel:Sprite;
      
      private var _isUseBtnOK:Boolean = false;
      
      private var _needNum:int;
      
      private var _modalDialog:ModalDialog;
      
      private var clickHelper:ClickHelper;
      
      private var moneyService:IMoneyService = ServiceContainer.getService(IMoneyService) as IMoneyService;
      
      public function CustomDialogPacktor(param1:Sprite, param2:Function = null, param3:Function = null)
      {
         super();
         this.okCallback = param2;
         this.cancelCallback = param3;
         this.panel = param1;
         this.clickHelper = new ClickHelper(param1);
         this.setEvent(true);
         this._modalDialog = NewDialog.getCustomDialog(param1);
         this._modalDialog.addEventListener(ModalDialogEvent.OK,this.onConfirmOk,false,0,true);
         this._modalDialog.addEventListener(ModalDialogEvent.CANCEL,this.onConfirmCancel,false,0,true);
         this._modalDialog.show();
      }
      
      public function ininDiamondInfo(param1:int, param2:Function, param3:Boolean) : void
      {
         var calickHelper:ClickHelper;
         var txtNeedDiamonds:TextField;
         var needNum:int = param1;
         var diamondsEnoughFunction:Function = param2;
         var isUseBtnOK:Boolean = param3;
         this._isUseBtnOK = isUseBtnOK;
         this._needNum = needNum;
         calickHelper = new ClickHelper(this.panel);
         if(!isUseBtnOK)
         {
            calickHelper.regClickFunc("btnDiamonds",function():*
            {
               ModalDialog.closeDialog(panel,true);
               if(!checkEnoughDiamons())
               {
                  return;
               }
               diamondsEnoughFunction.apply();
            });
         }
         calickHelper.regClickFunc("btnDiamondsNoEnoughNoClose",function():*
         {
            if(!checkEnoughDiamons())
            {
               return;
            }
            ModalDialog.closeDialog(panel,true);
            diamondsEnoughFunction.apply();
         });
         txtNeedDiamonds = DisplayUtil.getChildByName(this.panel,"txtNeedDiamonds") as TextField;
         if(txtNeedDiamonds != null)
         {
            txtNeedDiamonds.text = needNum.toString();
         }
         this.moneyService.addEventListener(ChangeableCollectionEvent.onObjectPropertyChanged,this.updateMyDimondsNum);
         this.updateMyDimondsNum();
      }
      
      private function updateMyDimondsNum(param1:ChangeableCollectionEvent = null) : void
      {
         var _loc2_:TextField = DisplayUtil.getChildByName(this.panel,"txtMyDiamonds") as TextField;
         if(_loc2_ != null)
         {
            _loc2_.text = this.moneyService.getMoneyByMoneytpye(MoneyType.DIAMOND).toString();
         }
      }
      
      private function checkEnoughDiamons() : Boolean
      {
         var _loc1_:IMoneyService = ServiceContainer.getService(IMoneyService) as IMoneyService;
         if(_loc1_.getMoneyByMoneytpye(MoneyType.DIAMOND) < this._needNum)
         {
            NewDialogWithCallback.showNotEnoughDiamondDialog(this.updateMyDimondsNum,this._needNum);
            return false;
         }
         return true;
      }
      
      private function onConfirmOk(param1:ModalDialogEvent) : void
      {
         if(this._isUseBtnOK)
         {
            if(!this.checkEnoughDiamons())
            {
               return;
            }
         }
         this.removeDialogEvents(param1);
         if(this.okCallback != null)
         {
            this.okCallback.apply();
         }
      }
      
      private function onConfirmCancel(param1:ModalDialogEvent) : void
      {
         this.removeDialogEvents(param1);
         this.moneyService.removeEventListener(ChangeableCollectionEvent.onObjectPropertyChanged,this.updateMyDimondsNum);
         if(this.cancelCallback != null)
         {
            this.cancelCallback.apply();
         }
      }
      
      private function removeDialogEvents(param1:ModalDialogEvent) : void
      {
         var _loc2_:ModalDialog = param1.target as ModalDialog;
         _loc2_.removeEventListener(ModalDialogEvent.OK,this.onConfirmOk);
         _loc2_.removeEventListener(ModalDialogEvent.CANCEL,this.onConfirmCancel);
      }
      
      protected function clickCancel() : void
      {
         if(this.panel == null)
         {
            return;
         }
         this.setEvent(false);
         if(!FloatPanelManager.getInstance().removeFloatPanel(this.panel,PanelEffect.POP))
         {
            ModalDialog.closeDialog(this.panel,true);
         }
      }
      
      protected function clickOK() : void
      {
         if(this.panel == null)
         {
            return;
         }
         this.setEvent(false);
         if(!FloatPanelManager.getInstance().removeFloatPanel(this.panel,PanelEffect.POP))
         {
            ModalDialog.closeDialog(this.panel);
         }
      }
      
      private function setEvent(param1:Boolean) : void
      {
         if(param1)
         {
            this.clickHelper.regClickFunc("btnOK",this.clickOK);
            this.clickHelper.regClickFunc("btnOk",this.clickOK);
            this.clickHelper.regClickFunc("btnClose",this.clickCancel);
            this.clickHelper.regClickFunc("btnCancel",this.clickCancel);
         }
         else
         {
            this.clickHelper.rmClickFunc("btnOK");
            this.clickHelper.rmClickFunc("btnOk");
            this.clickHelper.rmClickFunc("btnClose");
            this.clickHelper.rmClickFunc("btnCancel");
         }
      }
      
      public function get modalDialog() : ModalDialog
      {
         return this._modalDialog;
      }
      
      private function dispose() : void
      {
         this.okCallback = null;
         this.cancelCallback = null;
         this.panel = null;
         this._modalDialog = null;
      }
   }
}

