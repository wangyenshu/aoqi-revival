// LATER: decompiled from the live interact/interacthelper (the 2014 copy is lost), written by tools/gen_module.py.
package mmo.interacthelper.buy
{
   import com.adobe.utils.StringUtil;
   import flash.display.DisplayObject;
   import flash.display.MovieClip;
   import flash.display.SimpleButton;
   import flash.text.TextField;
   import mmo.common.utils.panel.helper.ClickHelper;
   import mmo.interfaces.ServiceContainer;
   import mmo.interfaces.buymaterial.IBuyMaterialService;
   import mmo.interfaces.interacthelper.IBuyClothesPacker;
   import mmo.interfaces.material.MaterialTypes;
   import mmo.interfaces.material.clothes.IClothesService;
   import mmo.interfaces.material.goods.Goods;
   import mmo.interfaces.material.goods.IGoodsService;
   
   public class BuyClothesPacker implements IBuyClothesPacker
   {
      
      private const BTN_BUY_CLOTHES_PREFIX:String = "btnBuyClothes";
      
      private const BTN_BUY_MULTI_CLOTHES_PREFIX:String = "btnBuyMultiClothes";
      
      private const OWN_BUY_CLOTHES_PREFIX:String = "spOwnClothes";
      
      private const TXT_CLOTHES_COMMON_RMB_PREFIX:String = "txtClothesCommonRmb";
      
      private const TXT_CLOTHES_VIP_RMB_PREFIX:String = "txtClothesVipRmb";
      
      private var _res:MovieClip;
      
      private var _isLoop:Boolean;
      
      private var _depth:int;
      
      private var _clickHelper:ClickHelper;
      
      public function BuyClothesPacker(param1:MovieClip, param2:Boolean = false, param3:int = 3)
      {
         super();
         this._res = param1;
         this._isLoop = param2;
         this._depth = param3;
      }
      
      public function init() : void
      {
         this.initClickHelper();
      }
      
      public function updateComponent() : void
      {
         this.updatePanel(this._res,this._isLoop,this._depth);
      }
      
      private function updatePanel(param1:MovieClip, param2:Boolean, param3:int) : void
      {
         var _loc5_:DisplayObject = null;
         if(this._depth <= 0)
         {
            return;
         }
         var _loc4_:int = 0;
         while(_loc4_ < param1.numChildren)
         {
            _loc5_ = param1.getChildAt(_loc4_);
            if(_loc5_ is SimpleButton)
            {
               if(_loc5_.name.search(this.BTN_BUY_CLOTHES_PREFIX + "(_[0-9]+)") == 0)
               {
                  _loc5_.visible = !this.checkIsOwnAllByClothesStr(_loc5_.name.slice(this.BTN_BUY_CLOTHES_PREFIX.length + 1));
               }
               else if(_loc5_.name.search(this.BTN_BUY_MULTI_CLOTHES_PREFIX + "(_[0-9]+)") == 0)
               {
                  _loc5_.visible = !this.checkIsOwnAllByClothesStr(_loc5_.name.slice(this.BTN_BUY_MULTI_CLOTHES_PREFIX.length + 1));
               }
            }
            else if(_loc5_ is TextField)
            {
               if(_loc5_.name.search(this.TXT_CLOTHES_COMMON_RMB_PREFIX + "(_[0-9]+)+") == 0)
               {
                  TextField(_loc5_).text = this.getMultiClothesRmbPrice(_loc5_.name.slice(this.TXT_CLOTHES_COMMON_RMB_PREFIX.length + 1),false).toString();
               }
               else if(_loc5_.name.search(this.TXT_CLOTHES_VIP_RMB_PREFIX + "(_[0-9]+)") == 0)
               {
                  TextField(_loc5_).text = this.getMultiClothesRmbPrice(_loc5_.name.slice(this.TXT_CLOTHES_VIP_RMB_PREFIX.length + 1),true).toString();
               }
            }
            else if(_loc5_ is MovieClip)
            {
               if(_loc5_.name.search(this.OWN_BUY_CLOTHES_PREFIX + "(_[0-9]+)+") == 0)
               {
                  _loc5_.visible = this.checkIsOwnAllByClothesStr(_loc5_.name.slice(this.OWN_BUY_CLOTHES_PREFIX.length + 1));
               }
               else if(param2)
               {
                  this.updatePanel(MovieClip(_loc5_),param2,param3 - 1);
               }
            }
            _loc4_++;
         }
      }
      
      public function checkIsOwnAllByClothesStr(param1:String) : Boolean
      {
         var _loc2_:Array = StringUtil.split2IntegerArray(param1,"_");
         var _loc3_:int = 0;
         while(_loc3_ < _loc2_.length)
         {
            if(!this.checkIsOwnByClothesId(_loc2_[_loc3_]))
            {
               return false;
            }
            _loc3_++;
         }
         return true;
      }
      
      public function checkIsOwnByClothesId(param1:*) : Boolean
      {
         var _loc2_:IClothesService = ServiceContainer.getService(IClothesService) as IClothesService;
         return _loc2_.hasMaterial(param1);
      }
      
      public function getMultiClothesRmbPrice(param1:String, param2:Boolean) : int
      {
         var _loc3_:Array = StringUtil.split2IntegerArray(param1,"_");
         var _loc4_:int = 0;
         var _loc5_:int = 0;
         while(_loc5_ < _loc3_.length)
         {
            _loc4_ += this.getClothesRmbPrice(_loc3_[_loc5_],param2);
            _loc5_++;
         }
         return _loc4_;
      }
      
      public function getClothesRmbPrice(param1:int, param2:Boolean) : int
      {
         var _loc5_:int = 0;
         var _loc3_:IGoodsService = ServiceContainer.getService(IGoodsService);
         var _loc4_:Goods = _loc3_.getGoods(MaterialTypes.CLOTHES,param1);
         if(_loc4_ != null)
         {
            return param2 ? int(_loc4_.vipRMB) : int(_loc4_.commonRMB);
         }
         return 0;
      }
      
      private function initClickHelper() : void
      {
         this._clickHelper = new ClickHelper(this._res);
         this._clickHelper.regRegexFunc(this.BTN_BUY_CLOTHES_PREFIX + "(_[0-9]+)",this.onBuyClothesClick);
         this._clickHelper.regRegexFunc(this.BTN_BUY_MULTI_CLOTHES_PREFIX + "(_[0-9]+)+",this.onBuyMultiClothesClick);
      }
      
      private function onBuyClothesClick(param1:String) : void
      {
         var _loc2_:int = parseInt(param1.split("_")[1]);
         var _loc3_:IBuyMaterialService = ServiceContainer.getService(IBuyMaterialService) as IBuyMaterialService;
         _loc3_.showBuySingleMaterialPanel(MaterialTypes.CLOTHES,_loc2_);
      }
      
      private function onBuyMultiClothesClick(param1:String) : void
      {
         var _loc2_:Array = StringUtil.split2IntegerArray(param1.slice(this.BTN_BUY_MULTI_CLOTHES_PREFIX.length + 1),"_");
         var _loc3_:IBuyMaterialService = ServiceContainer.getService(IBuyMaterialService) as IBuyMaterialService;
         _loc3_.showBuyMulClothMaterialPanel(_loc2_);
      }
   }
}

