// LATER: decompiled from the live interact/interacthelper (the 2014 copy is lost), written by tools/gen_module.py.
package mmo.interacthelper.exchange
{
   import flash.display.SimpleButton;
   import flash.display.Sprite;
   import flash.events.Event;
   import flash.events.EventDispatcher;
   import mmo.common.DisplayUtil;
   import mmo.common.McDigitHelper;
   import mmo.common.utils.panel.helper.ClickHelper;
   import mmo.common.utils.tips.TipsHelper;
   import mmo.common.utils.tips.TipsManager;
   import mmo.interfaces.ServiceContainer;
   import mmo.interfaces.buymaterial.IBuyMaterialService;
   import mmo.interfaces.exchange.ExchangeConfig;
   import mmo.interfaces.exchange.IExchangePacker;
   import mmo.interfaces.interacthelper.IInteractHelper;
   import mmo.interfaces.material.AmountUpdateEvent;
   import mmo.interfaces.material.IAmountUpdateService;
   import mmo.interfaces.material.IMaterialService;
   import mmo.interfaces.material.UserMaterial;
   import mmo.play.dialog.InteractUtil;
   
   public class ExchangePacker extends EventDispatcher implements IExchangePacker
   {
      
      private var interactHelper:IInteractHelper = ServiceContainer.getService(IInteractHelper);
      
      private var amountUpdateService:IAmountUpdateService = ServiceContainer.getService(IAmountUpdateService);
      
      private var _res:Sprite;
      
      private var _clickHelper:ClickHelper;
      
      private var _exchangeConfig:ExchangeConfig;
      
      private var _exchangeNumArray:Array = [];
      
      private var _updateCallbackMap:Object = {};
      
      private var _clothesExchangeHandle:ExchangeClothesHandle;
      
      private var _exchangeHandle:ExchangeHandle;
      
      private var _curSelectIndex:int;
      
      public function ExchangePacker(param1:Sprite, param2:ExchangeConfig)
      {
         super();
         this._res = param1;
         this._clickHelper = new ClickHelper(this._res);
         this._exchangeConfig = param2;
         this._clothesExchangeHandle = new ExchangeClothesHandle(this._res,this._exchangeConfig);
         this._clothesExchangeHandle.setCurSelecetIndex = this.setCurSelecetIndex;
         this._clothesExchangeHandle.updateComponentsFunc = this.updateComponents;
         this._exchangeHandle = new ExchangeHandle(this._res,this._exchangeConfig);
         this._exchangeHandle.setCurSelecetIndex = this.setCurSelecetIndex;
      }
      
      public function get curSelecetIndex() : int
      {
         return this._curSelectIndex;
      }
      
      private function setCurSelecetIndex(param1:int) : void
      {
         this._curSelectIndex = param1;
      }
      
      public function getExchangeInfo(param1:Function) : void
      {
         var callback:Function = param1;
         ExchangeUtil.onGetExchangeInfo(this._exchangeConfig.exchangeFormulaIds,function(param1:Array):*
         {
            _exchangeNumArray = param1;
            initPacker();
            callback.apply();
         });
      }
      
      public function getExchangeNumArray() : Array
      {
         return this._exchangeNumArray;
      }
      
      public function addUpdateCallback(param1:int, param2:Function, param3:Boolean = true) : void
      {
         this._updateCallbackMap[param1] = {
            "callback":param2,
            "isOverLap":param3
         };
      }
      
      public function addExComfirmCallback(param1:int, param2:Function) : void
      {
         throw new Error("通过 ExchangeConfig 的 exConfirmCallbacks 实现!!");
      }
      
      private function initClickHelper() : void
      {
         this._clickHelper.setStateButtonEnbale(false);
         this._clickHelper.regRegexFunc("btnExchange_*",this.onExchangeClick);
         this._clickHelper.regRegexFunc("btnBuySingle_([0-9]+[_])*",this.onBuySingleClick);
         this._clickHelper.regRegexFunc("btnBuySet_([0-9]+[_])*",this.onBuySetClick);
         this._clickHelper.regRegexFunc("btnClothesExchange_([0-9]+[_])*",this.onExchangeClothesClick);
      }
      
      private function updateComponents() : void
      {
         var _loc6_:int = 0;
         var _loc7_:int = 0;
         var _loc8_:Object = null;
         TipsHelper.addSingleConainerMaterialsTips(this._res,true);
         var _loc1_:Array = [];
         var _loc2_:int = 0;
         while(_loc2_ < this._exchangeConfig.exchangeNeedItemIds.length)
         {
            _loc6_ = int(this._exchangeConfig.exchangeNeedItemIds[_loc2_]);
            _loc7_ = int(InteractUtil.getItemNum(_loc6_));
            _loc1_.push(_loc7_);
            DisplayUtil.updateTxtField("txtNeedNums_" + _loc2_,_loc7_,this._res);
            _loc2_++;
         }
         var _loc3_:int = int(InteractUtil.getItemNum(this._exchangeConfig.clothesExchangeNeedItemId));
         DisplayUtil.updateTxtField("txtCINeedNums",_loc3_,this._res);
         var _loc4_:int = 0;
         while(_loc4_ < this._exchangeConfig.exchangeFormulaIds.length)
         {
            this.upadteExchangeItemNeedCompoents(_loc4_,false);
            this.tryUpdateBtnNormalExchange(_loc4_,_loc1_);
            _loc4_++;
         }
         var _loc5_:int = 1;
         while(true)
         {
            _loc8_ = this._exchangeConfig.clothesExchangeConfig[_loc5_];
            if(_loc8_ == null)
            {
               break;
            }
            this.upadteExchangeItemNeedCompoents(_loc5_,true);
            this.updateBtnClothesExchange(_loc5_,_loc3_);
            _loc5_++;
         }
         this.updateTxtLables();
      }
      
      private function upadteExchangeItemNeedCompoents(param1:int, param2:Boolean) : void
      {
         var _loc3_:int = int(this._exchangeConfig.exchangeItemNeeds[param1]);
         var _loc4_:int = _loc4_ = param2 ? this.getClothesExhcangeNeedNum(param1) : _loc3_;
         var _loc5_:String = param2 ? "txtClExNeedsNum" + param1 : "txtExNeedsNum" + param1;
         DisplayUtil.updateTxtField(_loc5_,_loc4_,this._res);
         var _loc6_:String = param2 ? "spClExNeedsNum" + param1 : "spExNeedsNum" + param1;
         var _loc7_:Sprite = Sprite(this._res[_loc6_]);
         if(_loc7_ != null)
         {
            McDigitHelper.updateMcNum("en",_loc4_,_loc7_);
         }
      }
      
      private function updateTxtLables() : void
      {
         var _loc2_:int = 0;
         var _loc3_:int = 0;
         var _loc4_:int = 0;
         var _loc5_:String = null;
         var _loc6_:int = 0;
         var _loc7_:int = 0;
         var _loc1_:int = 0;
         while(_loc1_ < this._exchangeConfig.exchangeFormulaIds.length)
         {
            _loc2_ = _loc1_ + 1;
            _loc3_ = int(this._exchangeNumArray[_loc1_]);
            _loc4_ = int(this._exchangeConfig.exchangeTimeCounts[_loc1_]);
            _loc5_ = _loc3_.toString() + "/每天" + _loc4_ + "次";
            if(_loc4_ < 0)
            {
               _loc5_ = _loc3_.toString() + "/仅限" + (0 - _loc4_) + "次";
            }
            DisplayUtil.updateTxtField("txtLeftNum_" + _loc2_,_loc5_,this._res);
            _loc6_ = _loc4_ < 0 ? int(1 - _loc3_) : int(_loc4_ - _loc3_);
            DisplayUtil.updateTxtField("txtSimpleLeftNum_" + _loc2_,_loc6_,this._res);
            DisplayUtil.updateTxtField("txtUseCount_" + _loc2_,_loc3_,this._res);
            _loc7_ = _loc4_ < 0 ? 1 : _loc4_;
            DisplayUtil.updateTxtField("txtMaxCount_" + _loc2_,_loc7_,this._res);
            DisplayUtil.updateTxtField("txtUse2MaxCount_" + _loc2_,_loc3_ + "/" + _loc7_,this._res);
            _loc1_++;
         }
      }
      
      private function updateBtnClothesExchange(param1:int, param2:int) : void
      {
         var _loc6_:String = null;
         var _loc7_:String = null;
         var _loc3_:SimpleButton = this._res["btnClothesExchange_" + param1] as SimpleButton;
         if(_loc3_ == null)
         {
            throw new Error("btnClothesExchange" + _loc3_);
         }
         this.interactHelper.clearFiltersWithTips(_loc3_);
         var _loc4_:Boolean = this.isNotEnoughClothesNeedItem(param1,param2);
         var _loc5_:Boolean = this.isClothesReachMax(param1);
         if(_loc4_ || _loc5_)
         {
            this.interactHelper.applyGrayWithTips(_loc3_);
         }
         TipsManager.getInstance().removeTips(_loc3_);
         if(_loc5_)
         {
            _loc6_ = "你已经拥有这件服饰了喔，无需再兑换了！";
            TipsManager.getInstance().addTips(_loc3_,_loc6_);
         }
         else if(_loc4_)
         {
            _loc7_ = InteractUtil.getItemName(this._exchangeConfig.clothesExchangeNeedItemId);
            TipsManager.getInstance().addTips(_loc3_,"你背包中的" + _loc7_ + "数量不足！");
         }
      }
      
      private function updateBtnNormalExchange(param1:int, param2:Array) : void
      {
         var _loc6_:String = null;
         var _loc7_:String = null;
         var _loc3_:SimpleButton = this._res["btnExchange_" + param1] as SimpleButton;
         if(_loc3_ == null)
         {
            throw new Error("btnExchange_缺失" + param1);
         }
         this.interactHelper.clearFiltersWithTips(_loc3_);
         var _loc4_:Boolean = this.isNotEnoughNormalExchangeItem(param1,param2);
         var _loc5_:Boolean = this.isNoNormalExhcangeTime(param1);
         if(_loc4_ || _loc5_)
         {
            this.interactHelper.applyGrayWithTips(_loc3_);
         }
         TipsManager.getInstance().removeTips(_loc3_);
         if(_loc5_)
         {
            _loc6_ = this.getConfigItemUpperLimitTips(param1);
            if(_loc6_ == null)
            {
               _loc6_ = "已经达到兑换上限了！";
            }
            TipsManager.getInstance().addTips(_loc3_,_loc6_);
         }
         else if(_loc4_)
         {
            _loc7_ = this.getConfigItemNoEnoughTips(param1);
            if(_loc7_ == null)
            {
               _loc7_ = this.getDefaultItemNotEnoughTips(this._exchangeConfig.exchangeNeedItemIndexs[param1]);
            }
            TipsManager.getInstance().addTips(_loc3_,_loc7_);
         }
      }
      
      private function tryUpdateBtnNormalExchange(param1:int, param2:Array) : void
      {
         var _loc3_:int = int(this._exchangeConfig.exchangeFormulaIds[param1]);
         var _loc4_:Object = this._updateCallbackMap[_loc3_];
         if(_loc4_ == null)
         {
            this.updateBtnNormalExchange(param1,param2);
            return;
         }
         var _loc5_:Function = _loc4_.callback;
         var _loc6_:Boolean = Boolean(_loc4_.isOverLap);
         if(_loc6_)
         {
            _loc5_.apply();
         }
         else
         {
            this.updateBtnNormalExchange(param1,param2);
            _loc5_.apply();
         }
      }
      
      private function onExchangeClick(param1:String) : void
      {
         this._exchangeHandle.onExchangeClick(param1,this.exchangeEndHandler);
      }
      
      private function exchangeEndHandler(param1:int, param2:int, param3:int) : void
      {
         var _loc4_:Function = null;
         this._exchangeNumArray[param1] += param3;
         this.updateComponents();
         if(this._exchangeConfig.exchangeCallbacks != null || this._exchangeConfig.exchangeCallbacks.length > 0)
         {
            _loc4_ = this._exchangeConfig.exchangeCallbacks[param1];
            if(_loc4_ != null)
            {
               _loc4_.apply(null,[param2]);
            }
            else
            {
               this.interactHelper.showBonus(param2);
            }
         }
         else
         {
            this.interactHelper.showBonus(param2);
         }
      }
      
      private function onBuySingleClick(param1:String) : void
      {
         var _loc2_:Array = param1.split("_");
         var _loc3_:IBuyMaterialService = ServiceContainer.getService(IBuyMaterialService) as IBuyMaterialService;
         _loc3_.showBuySingleMaterialPanel(parseInt(_loc2_[1]),parseInt(_loc2_[2]));
      }
      
      private function onBuySetClick(param1:String) : void
      {
         this._clothesExchangeHandle.onBuySetClick(param1);
      }
      
      private function onExchangeClothesClick(param1:String) : void
      {
         this._clothesExchangeHandle.onExchangeClothes(param1);
      }
      
      private function getConfigItemUpperLimitTips(param1:int) : String
      {
         var _loc2_:String = null;
         if(this._exchangeConfig.exchangeUpperLimitTips != null && this._exchangeConfig.exchangeUpperLimitTips.length > 0)
         {
            if(this._exchangeConfig.exchangeUpperLimitTips[param1] != null)
            {
               _loc2_ = this._exchangeConfig.exchangeUpperLimitTips[param1];
            }
         }
         return _loc2_;
      }
      
      private function getDefaultItemNotEnoughTips(param1:int) : String
      {
         var _loc2_:String = "你背包中的";
         _loc2_ += InteractUtil.getItemName(this._exchangeConfig.exchangeNeedItemIds[param1]);
         return _loc2_ + "数量不足！";
      }
      
      private function getConfigItemNoEnoughTips(param1:int) : String
      {
         var _loc2_:String = null;
         if(this._exchangeConfig.exchangeItemNoEnoughTips != null && this._exchangeConfig.exchangeItemNoEnoughTips.length > 0)
         {
            if(this._exchangeConfig.exchangeItemNoEnoughTips[param1] != null)
            {
               _loc2_ = this._exchangeConfig.exchangeItemNoEnoughTips[param1];
            }
         }
         return _loc2_;
      }
      
      private function isNotEnoughNormalExchangeItem(param1:int, param2:Array) : Boolean
      {
         var _loc3_:int = int(this._exchangeConfig.exchangeNeedItemIndexs[param1]);
         return param2[_loc3_] < this._exchangeConfig.exchangeItemNeeds[param1];
      }
      
      private function isNoNormalExhcangeTime(param1:int) : Boolean
      {
         var _loc2_:int = this._exchangeConfig.exchangeTimeCounts[param1] < 0 ? 1 : int(this._exchangeConfig.exchangeTimeCounts[param1]);
         return this._exchangeNumArray[param1] >= _loc2_;
      }
      
      private function getClothesExhcangeNeedNum(param1:int) : int
      {
         var _loc2_:Object = this._exchangeConfig.clothesExchangeConfig[param1];
         var _loc3_:int = int(_loc2_.excahngeId);
         return _loc2_.needNum;
      }
      
      private function isNotEnoughClothesNeedItem(param1:int, param2:int) : Boolean
      {
         var _loc3_:Object = this._exchangeConfig.clothesExchangeConfig[param1];
         var _loc4_:int = int(_loc3_.excahngeId);
         var _loc5_:int = int(_loc3_.needNum);
         var _loc6_:String = _loc3_.material;
         return param2 < _loc5_;
      }
      
      private function isClothesReachMax(param1:int) : Boolean
      {
         var _loc2_:Object = this._exchangeConfig.clothesExchangeConfig[param1];
         var _loc3_:int = int(_loc2_.excahngeId);
         var _loc4_:int = int(_loc2_.needNum);
         var _loc5_:String = _loc2_.material;
         var _loc6_:Array = _loc5_.split("_");
         var _loc7_:int = parseInt(_loc6_[0]);
         var _loc8_:int = parseInt(_loc6_[1]);
         var _loc9_:IMaterialService = ServiceContainer.getMaterialService(_loc7_);
         var _loc10_:UserMaterial = _loc9_.getMyMaterialById(_loc8_);
         return InteractUtil.reachMax(_loc10_);
      }
      
      private function initPacker() : void
      {
         this.initClickHelper();
         this.addLisenters();
         this.updateComponents();
      }
      
      private function addLisenters() : void
      {
         this.amountUpdateService.addEventListener(AmountUpdateEvent.ON_USERMATERIAL_CHANGED,this.onMaterialChanged);
         this._res.addEventListener(Event.REMOVED_FROM_STAGE,this.onRemoved);
      }
      
      private function onMaterialChanged(param1:AmountUpdateEvent) : void
      {
         this.updateComponents();
      }
      
      private function onRemoved(param1:Event) : void
      {
         this.dispose();
      }
      
      private function removeLisenters() : void
      {
         this.amountUpdateService.removeEventListener(AmountUpdateEvent.ON_USERMATERIAL_CHANGED,this.onMaterialChanged);
         this._res.removeEventListener(Event.REMOVED_FROM_STAGE,this.onRemoved);
      }
      
      private function dispose() : void
      {
         this.removeLisenters();
         this._updateCallbackMap = {};
      }
   }
}

