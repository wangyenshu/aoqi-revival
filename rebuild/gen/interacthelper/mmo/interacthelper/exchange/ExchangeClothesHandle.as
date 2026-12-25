// LATER: decompiled from the live interact/interacthelper (the 2014 copy is lost), written by tools/gen_module.py.
package mmo.interacthelper.exchange
{
   import flash.display.Sprite;
   import mmo.common.dialog.NewDialog;
   import mmo.interfaces.ServiceContainer;
   import mmo.interfaces.buymaterial.IBuyMaterialService;
   import mmo.interfaces.exchange.ExchangeConfig;
   import mmo.interfaces.interacthelper.IInteractHelper;
   import mmo.interfaces.material.IMaterialService;
   import mmo.interfaces.material.UserMaterial;
   import mmo.interfaces.material.clothes.IClothesService;
   import mmo.play.dialog.InteractUtil;
   
   public class ExchangeClothesHandle
   {
      
      private var interactHelper:IInteractHelper = ServiceContainer.getService(IInteractHelper);
      
      private var clothesService:IClothesService = ServiceContainer.getService(IClothesService);
      
      private var buyMaterialService:IBuyMaterialService = ServiceContainer.getService(IBuyMaterialService);
      
      private var _res:Sprite;
      
      private var _exchangeConfig:ExchangeConfig;
      
      public var setCurSelecetIndex:Function;
      
      public var updateComponentsFunc:Function;
      
      public function ExchangeClothesHandle(param1:Sprite, param2:ExchangeConfig)
      {
         super();
         this._res = param1;
         this._exchangeConfig = param2;
      }
      
      public function onBuySetClick(param1:String) : void
      {
         var _loc2_:Array = param1.split("_");
         var _loc3_:Boolean = Boolean(this.buyMaterialService.showBuyMulClothMaterialPanel(this.clothesService.getSuitDataById(parseInt(_loc2_[1])).clothesList));
         if(_loc3_ == false)
         {
            NewDialog.showFailMessage("你已经全部拥有了！");
         }
      }
      
      public function onExchangeClothes(param1:String) : void
      {
         var arr:Array;
         var selectIndex:int;
         var exchangeObject:Object;
         var exhcangeFormulaId:int;
         var needNum:int;
         var materialStr:String;
         var materialValue:Array;
         var materialType:int;
         var materialId:int;
         var materialService:IMaterialService;
         var userMaterial:UserMaterial;
         var curNum:int;
         var changeSetId:int = 0;
         var str:String = param1;
         if(this.interactHelper.isVeryTiredWithTips())
         {
            return;
         }
         arr = str.split("_");
         selectIndex = parseInt(arr[1]);
         InteractUtil.applyCallback(this.setCurSelecetIndex,[selectIndex]);
         exchangeObject = this._exchangeConfig.clothesExchangeConfig[selectIndex];
         exhcangeFormulaId = int(exchangeObject.excahngeId);
         needNum = int(exchangeObject.needNum);
         materialStr = exchangeObject.material;
         materialValue = materialStr.split("_");
         materialType = parseInt(materialValue[0]);
         materialId = parseInt(materialValue[1]);
         materialService = ServiceContainer.getMaterialService(materialType);
         userMaterial = materialService.getMyMaterialById(materialId);
         if(InteractUtil.reachMax(userMaterial))
         {
            return;
         }
         curNum = int(InteractUtil.getItemNum(this._exchangeConfig.clothesExchangeNeedItemId));
         if(curNum < needNum)
         {
            NewDialog.showFailMessage("你背包中的" + InteractUtil.getItemName(this._exchangeConfig.clothesExchangeNeedItemId) + "数量不足！");
            return;
         }
         changeSetId = int(this.interactHelper.getNewChangeSetId());
         ExchangeUtil.onFormulaExchange(exhcangeFormulaId,changeSetId,function FormulaExchangeRsp():*
         {
            InteractUtil.applyCallback(updateComponentsFunc);
            interactHelper.showBonus(changeSetId);
         });
      }
   }
}

