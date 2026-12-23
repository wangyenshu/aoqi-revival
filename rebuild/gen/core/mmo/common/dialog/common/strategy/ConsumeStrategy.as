// LATER: decompiled from the live library_common.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.common.dialog.common.strategy
{
   import mmo.common.EventBinder;
   import mmo.common.dialog.NewDialogWithCallback;
   import mmo.common.helper.ActUtil;
   import mmo.common.utils.panel.helper.ClickHelper;
   import mmo.interfaces.ServiceContainer;
   import mmo.interfaces.changeable.ChangeableCollectionEvent;
   import mmo.interfaces.material.MaterialCommonData;
   import mmo.interfaces.material.money.IMoneyService;
   import mmo.interfaces.material.money.MoneyType;
   
   public class ConsumeStrategy extends DialogStrategy
   {
      
      private var _price:MaterialCommonData;
      
      private var _confirmCall:Function;
      
      private var _autoClose:Boolean;
      
      private var _useItemPush:Boolean;
      
      private var _disposed:Boolean;
      
      private var _myMoney:int;
      
      private var _clickHelper:ClickHelper;
      
      private var _binder:EventBinder;
      
      private var _moneyService:IMoneyService = ServiceContainer.getService(IMoneyService) as IMoneyService;
      
      public function ConsumeStrategy(param1:*, param2:Function = null, param3:Boolean = true, param4:Boolean = false)
      {
         super();
         this._price = this.parsePrice(param1);
         this._confirmCall = param2;
         this._autoClose = param3;
         this._useItemPush = param4;
      }
      
      override public function init(param1:*) : void
      {
         super.init(param1);
         this.initComponents();
      }
      
      public function testEnough() : Boolean
      {
         return this._myMoney >= this._price.num;
      }
      
      public function updatePrice(param1:*) : void
      {
         this._price = this.parsePrice(param1);
         if(setRes.hasChild("txtPrice"))
         {
            setRes.setText("txtPrice",this._price.num.toString());
         }
         else if(setRes.hasChild("numPrice"))
         {
            setRes.setArtNum("numPrice",this._price.num);
         }
         if(setRes.hasChild("txtPriceT"))
         {
            setRes.setGTextVar("txtPriceT","txtPrice",this._price.num.toString());
         }
      }
      
      protected function initComponents() : void
      {
         this._clickHelper = new ClickHelper(res);
         this._clickHelper.setStateButtonEnbale(false);
         this._clickHelper.regClickFunc("btnConfirm",this.onClickConfirm);
         this.updatePrice(this._price);
         this.updateMyMoney();
         this._binder = new EventBinder();
         this._binder.bind(this._moneyService,ChangeableCollectionEvent.onObjectPropertyChanged,this.onMoneyChanged);
         this._binder.attachDisplayObject(_dialogBase);
      }
      
      private function onClickConfirm() : void
      {
         if(this._myMoney < this._price.num)
         {
            if(this._useItemPush)
            {
               ActUtil.checkMaterialsAndPush(this._price,this.onItemPushComplete,this.onItemPushComplete,this.showNotEnoughDialog);
            }
            else
            {
               this.showNotEnoughDialog();
            }
            return;
         }
         if(this._confirmCall != null)
         {
            if(this._confirmCall.length == 1)
            {
               this._confirmCall(_dialogBase);
            }
            else
            {
               this._confirmCall();
            }
         }
         if(this._autoClose)
         {
            close();
         }
      }
      
      private function showNotEnoughDialog(... rest) : void
      {
         if(this._disposed)
         {
            return;
         }
         switch(this._price.id)
         {
            case MoneyType.NORMAL_JIN_BI:
               NewDialogWithCallback.showNotEnoughGoldDialog(this.updateMyMoney,"",this._price.num);
               break;
            case MoneyType.DIAMOND:
               NewDialogWithCallback.showNotEnoughDiamondDialog(this.updateMyMoney,this._price.num);
         }
      }
      
      private function onItemPushComplete() : void
      {
         if(!this._disposed)
         {
            this.updateMyMoney();
         }
      }
      
      private function updateMyMoney() : void
      {
         this._myMoney = this._moneyService.getMoneyByMoneytpye(this._price.id);
         if(setRes.hasChild("txtMyMoney"))
         {
            setRes.setText("txtMyMoney",this._myMoney.toString());
         }
         else if(setRes.hasChild("numMyMoney"))
         {
            setRes.setArtNum("numMyMoney",this._myMoney);
         }
         if(setRes.hasChild("txtMyMoneyT"))
         {
            setRes.setGTextVar("txtMyMoneyT","txtMyMoney",this._myMoney.toString());
         }
      }
      
      private function onMoneyChanged(param1:ChangeableCollectionEvent) : void
      {
         this.updateMyMoney();
      }
      
      private function parsePrice(param1:*) : MaterialCommonData
      {
         if(param1 is String)
         {
            return new MaterialCommonData(param1);
         }
         return param1;
      }
      
      override public function dispose() : void
      {
         this._disposed = true;
         this._binder.unBindAll();
      }
   }
}

