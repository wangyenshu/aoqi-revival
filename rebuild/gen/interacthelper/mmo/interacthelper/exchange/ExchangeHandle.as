// LATER: decompiled from the live interact/interacthelper (the 2014 copy is lost), written by tools/gen_module.py.
package mmo.interacthelper.exchange
{
   import flash.display.Sprite;
   import mmo.interfaces.ServiceContainer;
   import mmo.interfaces.buymaterial.IBuyMaterialService;
   import mmo.interfaces.exchange.ExchangeConfig;
   import mmo.interfaces.interacthelper.IInteractHelper;
   import mmo.interfaces.material.clothes.IClothesService;
   import mmo.play.dialog.InteractUtil;
   
   public class ExchangeHandle
   {
      
      private static const ExchangeNumDefault:int = 1;
      
      private var interactHelper:IInteractHelper = ServiceContainer.getService(IInteractHelper);
      
      private var clothesService:IClothesService = ServiceContainer.getService(IClothesService);
      
      private var buyMaterialService:IBuyMaterialService = ServiceContainer.getService(IBuyMaterialService);
      
      private var _res:Sprite;
      
      private var _exchangeConfig:ExchangeConfig;
      
      private var selectIndex:int = 0;
      
      public var setCurSelecetIndex:Function;
      
      private var _exchangeEndFunc:Function;
      
      public function ExchangeHandle(param1:Sprite, param2:ExchangeConfig)
      {
         super();
         this._res = param1;
         this._exchangeConfig = param2;
      }
      
      public function onExchangeClick(param1:String, param2:Function) : void
      {
         var _loc3_:Function = null;
         this.selectIndex = parseInt(param1.split("_")[1]);
         InteractUtil.applyCallback(this.setCurSelecetIndex,[this.selectIndex]);
         this._exchangeEndFunc = param2;
         if(this._exchangeConfig.exConfirmCallbacks != null || this._exchangeConfig.exConfirmCallbacks.length > 0)
         {
            _loc3_ = this._exchangeConfig.exConfirmCallbacks[this.selectIndex];
            if(_loc3_ != null)
            {
               _loc3_.apply(null,[this.exchangeHandler]);
               return;
            }
         }
         this.exchangeHandler(ExchangeNumDefault);
      }
      
      private function exchangeHandler(param1:int = 1) : void
      {
         var changeSetId:int = 0;
         var exchangeNum:int = param1;
         var formulaId:int = int(this._exchangeConfig.exchangeFormulaIds[this.selectIndex]);
         changeSetId = int(this.interactHelper.getNewChangeSetId());
         ExchangeUtil.onFormulaExchange(formulaId,changeSetId,function FormulaExchangeRsp():*
         {
            InteractUtil.applyCallback(_exchangeEndFunc,[selectIndex,changeSetId,exchangeNum]);
         },exchangeNum);
      }
   }
}

