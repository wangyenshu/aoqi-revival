// LATER: decompiled from the live interact/interacthelper (the 2014 copy is lost), written by tools/gen_module.py.
package mmo.interacthelper.buy
{
   import flash.display.Sprite;
   import flash.events.Event;
   import flash.text.TextField;
   import mmo.common.DisplayUtil;
   import mmo.common.ProgressFullSprite;
   import mmo.common.dialog.NewDialog;
   import mmo.common.dialog.NewDialogWithCallback;
   import mmo.common.utils.panel.helper.ClickPanelProxy;
   import mmo.common.utils.tips.TipsHelper;
   import mmo.interfaces.ServiceContainer;
   import mmo.interfaces.material.Material;
   import mmo.interfaces.material.MaterialTypes;
   import mmo.interfaces.material.MaterialViewContainer;
   import mmo.interfaces.material.item.IItemService;
   import mmo.interfaces.material.money.IMoneyService;
   import mmo.interfaces.material.money.MoneyType;
   import mmo.interfaces.material.view.IMaterialViewLoader;
   import mmo.interfaces.wealthmanager.IWealthManagerService;
   import mmo.util.component.numcount.NumCount;
   import mmo.util.component.numcount.NumCountEvent;
   
   public class StrangeBuyPael
   {
      
      private static const TargetItemTypeParams:String = "targetItemType";
      
      private var moneyService:IMoneyService = ServiceContainer.getService(IMoneyService) as IMoneyService;
      
      private var itemService:IItemService = ServiceContainer.getService(IItemService);
      
      private var _panel:Sprite;
      
      private var _iconContainer:Sprite;
      
      private var _iconScale:Number = 1;
      
      private var _price:int;
      
      private var _eachAddNum:int;
      
      private var _callback:Function;
      
      private var _targetItemType:int = 4;
      
      private var _targetItemId:int;
      
      private var _useMaterialType:int;
      
      private var _useMaterialId:int;
      
      private var _extParams:Object;
      
      private var numCount:NumCount;
      
      public function StrangeBuyPael(param1:Sprite, param2:int, param3:int, param4:Function, param5:int = -1, param6:int = 8, param7:int = 2, param8:Object = null)
      {
         super();
         this._panel = param1;
         this._price = param2;
         this._eachAddNum = param3;
         this._callback = param4;
         this._targetItemId = param5;
         this._useMaterialType = param6;
         this._useMaterialId = param7;
         this._extParams = param8;
         if(this._extParams != null && this._extParams.hasOwnProperty(TargetItemTypeParams))
         {
            this._targetItemType = int(this._extParams[TargetItemTypeParams]);
            this._targetItemType = this._targetItemType <= 0 ? int(MaterialTypes.ITEM) : this._targetItemType;
         }
         this._panel.addEventListener(Event.REMOVED_FROM_STAGE,this.onRemoveed);
      }
      
      public function showPanel() : void
      {
         var proxy:ClickPanelProxy = null;
         var maxValue:int = this.getMaxValue();
         var defaultValue:int = 1;
         if(this._extParams != null && this._extParams.hasOwnProperty("defaultValue"))
         {
            defaultValue = int(this._extParams.defaultValue);
            defaultValue = defaultValue <= 0 ? -1 : defaultValue;
         }
         this.numCount = new NumCount(this._panel["btnR"],this._panel["btnL"],this._panel["txtCount"],maxValue,this._eachAddNum,true,defaultValue,this._eachAddNum);
         this.numCount.addEventListener(NumCountEvent.VALUE_UPDATE,this.onNumCountUpdate);
         this.onNumCountUpdate(null);
         this.updateNums();
         proxy = new ClickPanelProxy(this._panel,true,false);
         proxy.regClickFunc("btnOK",function():*
         {
            if(!handleOwnPriceEnough())
            {
               return;
            }
            var _loc1_:int = getPriceCost() / _price;
            proxy.close();
            confirmBuyHandler(_loc1_);
         },this);
         proxy.regClickFunc("btnCancel",function():*
         {
            proxy.close();
         },this);
         proxy.regClickFunc("btnDiamondExchange",function():*
         {
            ProgressFullSprite.show(false);
            ServiceContainer.tryGetService(IWealthManagerService,function(param1:IWealthManagerService, param2:Object):*
            {
               ProgressFullSprite.close();
               param1.showExchange();
            });
         },this);
         this.addItemIcon_Name();
      }
      
      private function addItemIcon_Name() : void
      {
         this._iconContainer = this._panel["itemIconContainer"];
         if(this._iconContainer != null && this._targetItemId > 0)
         {
            TipsHelper.addTips_TypeIdNum(this._iconContainer,this._targetItemType,this._targetItemId);
            this.getIcon();
         }
         if(this._targetItemId > 0)
         {
            DisplayUtil.updateTxtField("txtItemName",TipsHelper.getMaterialsName(this._targetItemType,this._targetItemId),this._panel);
         }
      }
      
      private function getIcon() : void
      {
         this._iconScale = this._iconContainer.scaleX;
         if(this._iconScale < 0.1)
         {
            this._iconScale = 1;
         }
         DisplayUtil.clearContainer(this._iconContainer);
         var _loc1_:IMaterialViewLoader = ServiceContainer.getService(IMaterialViewLoader) as IMaterialViewLoader;
         var _loc2_:MaterialViewContainer = _loc1_.getView(this._targetItemType,this._targetItemId,70 * this._iconScale,70 * this._iconScale,this.onGet);
         this._iconContainer.addChild(_loc2_);
      }
      
      private function onGet(param1:Sprite) : void
      {
         if(this._iconContainer == null)
         {
            return;
         }
         DisplayUtil.middleDisplay(param1,80 * this._iconScale,80 * this._iconScale);
      }
      
      private function getMaxValue() : int
      {
         var _loc3_:Material = null;
         var _loc4_:int = 0;
         var _loc1_:int = 99;
         if(this._extParams != null && this._extParams.hasOwnProperty("maxValue"))
         {
            if(int(this._extParams.maxValue) > 0)
            {
               _loc1_ = int(this._extParams.maxValue);
            }
         }
         else if(this._targetItemType == MaterialTypes.ITEM && this._targetItemId > 0)
         {
            _loc3_ = this.itemService.getMaterialById(this._targetItemId);
            _loc4_ = int(_loc3_.dailyLimit);
            _loc1_ = int(Math.ceil(_loc4_ / this._eachAddNum)) * this._eachAddNum;
         }
         var _loc2_:int = int(Math.floor(this.getOwnPriceNum() / this._price)) * this._eachAddNum;
         _loc1_ = Math.min(_loc2_,_loc1_);
         _loc1_ = Math.max(_loc1_,1);
         return int(int(Math.ceil(_loc1_ / this._eachAddNum)) * this._eachAddNum);
      }
      
      private function updateNums() : void
      {
         if(TextField(this._panel["txtOwnPrice"]) != null)
         {
            TextField(this._panel["txtOwnPrice"]).text = this.getOwnPriceNum().toString();
         }
         var _loc1_:int = 0;
         if(this._targetItemType == MaterialTypes.ITEM && this._targetItemId > 0)
         {
            _loc1_ = this.getMyItemQuantityById(this._targetItemId);
            if(TextField(this._panel["txtItemNum"]) != null)
            {
               TextField(this._panel["txtItemNum"]).text = _loc1_.toString();
            }
         }
         if(this.numCount != null)
         {
            this.numCount.maxValue = this.getMaxValue();
         }
      }
      
      private function onNumCountUpdate(param1:NumCountEvent) : void
      {
         if(this._panel["txtCost"] != null)
         {
            TextField(this._panel["txtCost"]).text = this.getPriceCost().toString();
         }
      }
      
      private function getOwnPriceNum() : int
      {
         var _loc1_:int = 0;
         if(this._useMaterialType == MaterialTypes.MONEY)
         {
            _loc1_ = int(this.moneyService.getMoneyByMoneytpye(this._useMaterialId));
         }
         else
         {
            if(this._useMaterialType != MaterialTypes.ITEM)
            {
               throw new Error("can\'t handle this material type by now!");
            }
            _loc1_ = this.getMyItemQuantityById(this._useMaterialId);
         }
         return _loc1_;
      }
      
      private function handleOwnPriceEnough() : Boolean
      {
         var _loc1_:int = this.getOwnPriceNum();
         var _loc2_:Boolean = _loc1_ < this.getPriceCost() ? false : true;
         if(_loc2_)
         {
            return true;
         }
         if(this._useMaterialType == MaterialTypes.MONEY)
         {
            if(this._useMaterialId == MoneyType.DIAMOND)
            {
               NewDialogWithCallback.showNotEnoughDiamondDialog(this.updateNums);
            }
            else
            {
               NewDialogWithCallback.showNotEnoughGoldDialog(this.updateNums);
            }
         }
         else
         {
            if(this._useMaterialType != MaterialTypes.ITEM)
            {
               throw new Error("can\'t handle this material type by now!");
            }
            NewDialog.showFailMessage("你背包中的" + this.getNeedItemName(this._useMaterialId) + "数量不足！");
         }
         return false;
      }
      
      private function getPriceCost() : int
      {
         return int(int(Math.ceil(this.numCount.value / this._eachAddNum)) * this._price);
      }
      
      private function getMyItemQuantityById(param1:int) : int
      {
         return this.itemService.getMyItemQuantityById(param1);
      }
      
      private function getNeedItemName(param1:int) : String
      {
         return this.itemService.getMaterialById(param1).name;
      }
      
      private function confirmBuyHandler(param1:int) : void
      {
         this._callback.apply(null,[param1]);
      }
      
      private function onRemoveed(param1:Event) : void
      {
         this._panel = null;
         if(this.numCount != null)
         {
            this.numCount.removeEventListener(NumCountEvent.VALUE_UPDATE,this.onNumCountUpdate);
            this.numCount = null;
         }
      }
   }
}

