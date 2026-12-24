// LATER: decompiled from the live aoqiguide/aoqiguideservice.swf (the 2014 copy is lost), written by tools/gen_module.py.
package mmo.aoqiguide.ui
{
   import flash.display.Sprite;
   import flash.text.TextField;
   import flash.utils.getDefinitionByName;
   import mmo.common.ProgressFullSprite;
   import mmo.common.dialog.NewDialog;
   import mmo.common.dialog.NewDialogWithCallback;
   import mmo.common.utils.tips.TipsManager;
   import mmo.interfaces.ServiceContainer;
   import mmo.interfaces.buymaterial.BuyMaterialEvent;
   import mmo.interfaces.buymaterial.IBuyMaterialService;
   import mmo.interfaces.chargeactivity.IChargeActivity;
   import mmo.interfaces.material.IMaterialGetPanel;
   import mmo.interfaces.material.IMaterialService;
   import mmo.interfaces.material.Material;
   import mmo.interfaces.material.MaterialTypes;
   import mmo.interfaces.material.ResultConst;
   import mmo.interfaces.material.money.IMoneyService;
   import mmo.interfaces.material.money.MoneyType;
   import mmo.interfaces.navigate.INavigateService;
   import mmo.interfaces.viphandbook.IVipHandbookService;
   import mmo.interfaces.viphandbook.VipHanbookType;
   
   public class ToBeVipPanel extends PanelBase
   {
      
      private const CLS_NAME:String = "mmo.aoqiguide.RapidUpGradePanel_res";
      
      private var materialService:IMaterialService;
      
      private var key:int;
      
      private var moneyService:IMoneyService = ServiceContainer.getService(IMoneyService);
      
      public function ToBeVipPanel()
      {
         super(this.CLS_NAME);
      }
      
      override protected function initPanel() : void
      {
         super.initPanel();
         regRegexListener("buy_[0-9]*_[0-9]*_[0-9]*",this.onBuyClick);
         regClickListener("btnToBeVIP",this.onToBeVIPClick);
         regClickListener("viphb",this.onVipHbClick);
         regClickListener("btnDetail",this.onDetail);
         this.initGiftTips();
      }
      
      private function onDetail() : void
      {
         this.onChargeAct("btnChargeAct_wdhl");
      }
      
      private function onChargeAct(param1:String) : void
      {
         var name:String = null;
         var targetName:String = param1;
         name = targetName.split("_")[1];
         ProgressFullSprite.show();
         ServiceContainer.tryGetService(IChargeActivity,function(param1:IChargeActivity, param2:Object):void
         {
            ProgressFullSprite.close();
            param1.showMainPanelByName(name);
         });
      }
      
      private function onVipHbClick() : void
      {
         ProgressFullSprite.show(false);
         ServiceContainer.tryGetService(IVipHandbookService,function(param1:IVipHandbookService, param2:Object):void
         {
            ProgressFullSprite.close();
            param1.show();
         });
      }
      
      private function initGiftTips() : void
      {
         var _loc2_:Sprite = null;
         var _loc3_:Array = null;
         var _loc4_:int = 0;
         var _loc5_:int = 0;
         var _loc6_:int = 0;
         var _loc7_:Material = null;
         var _loc1_:int = 0;
         while(_loc1_ < panel.numChildren)
         {
            _loc2_ = panel.getChildAt(_loc1_) as Sprite;
            if(_loc2_ != null)
            {
               if(_loc2_.name.substr(0,5) == "tips_")
               {
                  _loc3_ = _loc2_.name.substr(5).split("_");
                  _loc4_ = int(_loc3_[0]);
                  _loc5_ = int(_loc3_[1]);
                  _loc6_ = int(_loc3_[2]);
                  this.materialService = ServiceContainer.getMaterialService(_loc4_);
                  _loc7_ = this.materialService.getMaterialById(_loc5_);
                  if(_loc4_ == MaterialTypes.TYPE_PACK)
                  {
                     TipsManager.getInstance().addTips(_loc2_,_loc7_.name);
                  }
                  else
                  {
                     TipsManager.getInstance().addTips(_loc2_,_loc7_.name + "*" + _loc6_);
                  }
               }
            }
            _loc1_++;
         }
      }
      
      private function onBuyClick(param1:String) : void
      {
         var _loc2_:Array = param1.substr(4).split("_");
         var _loc3_:int = int(_loc2_[0]);
         var _loc4_:int = int(_loc2_[1]);
         var _loc5_:int = int(_loc2_[2]);
         this.showDiamonUseConfirmPanel(_loc3_,_loc4_,_loc5_);
      }
      
      private function showDiamonUseConfirmPanel(param1:int, param2:int, param3:int) : void
      {
         var type:int = param1;
         var id:int = param2;
         var num:int = param3;
         var cls:Class = getDefinitionByName("mmo.aoqiguide.GiftBuyConfirmPanel_res") as Class;
         var diamonUsePanel:Sprite = new cls() as Sprite;
         (diamonUsePanel["txt_mydiamon"] as TextField).text = this.moneyService.getMoneyByMoneytpye(MoneyType.DIAMOND).toString();
         NewDialogWithCallback.showCustomDialog(diamonUsePanel,function():void
         {
            if(moneyService.getMoneyByMoneytpye(MoneyType.DIAMOND) < 10)
            {
               NewDialog.showNotEnoughDiamondDialog();
               return;
            }
            ProgressFullSprite.show();
            var _loc1_:IBuyMaterialService = ServiceContainer.getService(IBuyMaterialService);
            _loc1_.addEventListener(BuyMaterialEvent.BuyMaterialResult,onBuyMaterial);
            key = _loc1_.buySingleMaterial(type,id,num);
         });
      }
      
      private function onBuyMaterial(param1:BuyMaterialEvent) : void
      {
         var _loc2_:IMaterialGetPanel = null;
         ProgressFullSprite.close();
         param1.target.removeEventListener(BuyMaterialEvent.BuyMaterialResult,this.onBuyMaterial);
         if(param1.result == ResultConst.SUCCESS.resultId)
         {
            _loc2_ = ServiceContainer.getService(IMaterialGetPanel) as IMaterialGetPanel;
            _loc2_.showPanelWithChangeSet(this.key);
         }
         else if(param1.result == ResultConst.EXCEED_BUY_GOODS_MAX_CHANCE.resultId)
         {
            this.showHasBuyGiftPanel();
         }
         else
         {
            NewDialog.showFailMessage(ResultConst.getResultConstById(param1.result).desc);
         }
      }
      
      private function showHasBuyGiftPanel() : void
      {
         var cls:Class = getDefinitionByName("mmo.aoqiguide.HasBuyPanel_res") as Class;
         var hasBuyPanel:Sprite = new cls() as Sprite;
         NewDialogWithCallback.showCustomDialog(hasBuyPanel,function():void
         {
            ProgressFullSprite.show();
            ServiceContainer.tryGetService(IVipHandbookService,function(param1:IVipHandbookService, param2:Object):void
            {
               ProgressFullSprite.close();
               param1.show(VipHanbookType.VIP_HANDBOOK,23);
            });
         });
      }
      
      private function onToBeVIPClick() : void
      {
         ProgressFullSprite.show();
         ServiceContainer.tryGetService(INavigateService,function(param1:INavigateService, param2:Object):void
         {
            ProgressFullSprite.close();
            param1.goToVip();
         });
      }
   }
}

