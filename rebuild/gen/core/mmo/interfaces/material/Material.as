// LATER: decompiled from the live library_interfaces.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.interfaces.material
{
   import mmo.interfaces.ServiceContainer;
   import mmo.interfaces.material.goods.Goods;
   import mmo.interfaces.material.goods.IGoodsService;
   import mmo.region.Translator;
   
   public class Material
   {
      
      private var _id:int;
      
      private var _materialType:int;
      
      private var _name:String;
      
      private var _vip:Boolean;
      
      private var _sale:int;
      
      private var _canTrade:Boolean;
      
      private var _maxQuantity:int;
      
      private var _price:int;
      
      private var _rmb:int;
      
      private var _canSale:Boolean;
      
      private var _dailyLimit:int;
      
      private var _description:String;
      
      private var _vipRmb:int;
      
      private var _vipPrice:int;
      
      private var _commonRmb:int;
      
      private var _commonPrice:int;
      
      private var _isOnline:Boolean;
      
      private var _pior:int;
      
      private var _vipLvlLimit:int;
      
      private var _canBuyInMall:Boolean;
      
      private var _rmbCategory:String;
      
      private var _qualityRule:String;
      
      private var _qualityRules:Array;
      
      private var _goodsInited:Boolean = false;
      
      private var sGoodSvc:IGoodsService = null;
      
      public function Material(param1:int, param2:int, param3:String, param4:int, param5:int, param6:Boolean, param7:int, param8:Boolean, param9:int, param10:String, param11:String = null)
      {
         super();
         this._id = param1;
         this._materialType = param2;
         this._name = param3;
         this._vipLvlLimit = param4;
         this._vip = this._vipLvlLimit > 0;
         this._sale = param5;
         this._canTrade = param6;
         this._maxQuantity = param7;
         this._canSale = param8;
         this._dailyLimit = param9;
         this._description = param10;
         this._qualityRule = param11;
      }
      
      private function initQualityRule() : void
      {
         var _loc3_:Object = null;
         this._qualityRules = [];
         if(this._qualityRule == null || this._qualityRule == "")
         {
            return;
         }
         var _loc1_:String = this._qualityRule.toUpperCase();
         if(_loc1_.search(/^\d/) != 0)
         {
            _loc1_ = "0" + _loc1_;
         }
         var _loc2_:RegExp = /(\d+)([A-Z]+)/g;
         var _loc4_:int = 0;
         while(true)
         {
            _loc3_ = _loc2_.exec(_loc1_);
            if(_loc3_ == null)
            {
               break;
            }
            if(_loc3_.index != _loc4_)
            {
               this._qualityRules = [];
               return;
            }
            this._qualityRules.push({
               "quantity":parseInt(_loc3_[1]),
               "quality":MaterialQuality.getByCode(_loc3_[2])
            });
            _loc4_ = _loc2_.lastIndex;
         }
         if(_loc4_ != _loc1_.length)
         {
            this._qualityRules = [];
            return;
         }
         this._qualityRules.sortOn("quantity",Array.NUMERIC);
      }
      
      private function initGoods() : void
      {
         var _loc1_:Goods = this.goods;
         if(_loc1_ == null)
         {
            this._price = 0;
            this._rmb = 0;
            this._commonPrice = 0;
            this._commonRmb = 0;
            this._vipPrice = 0;
            this._vipRmb = 0;
            this._isOnline = false;
            this._pior = 0;
            this._canBuyInMall = false;
            this._rmbCategory = "";
         }
         else
         {
            this._vipLvlLimit = _loc1_.vipLimit;
            this._vip = this._vipLvlLimit > 0;
            this._price = _loc1_.commonPrice;
            this._rmb = _loc1_.commonRMB;
            this._commonPrice = _loc1_.commonPrice;
            this._commonRmb = _loc1_.commonRMB;
            this._vipPrice = _loc1_.vipPrice;
            this._vipRmb = _loc1_.vipRMB;
            this._isOnline = _loc1_.isOnline;
            this._pior = _loc1_.priority;
            this._rmbCategory = _loc1_.rmbCategory;
            if(this._isOnline == false)
            {
               this._canBuyInMall = false;
            }
            else
            {
               this._canBuyInMall = _loc1_.canBuyInMall;
            }
         }
         this._goodsInited = true;
      }
      
      public function get id() : int
      {
         return this._id;
      }
      
      public function get materialType() : int
      {
         return this._materialType;
      }
      
      public function get name() : String
      {
         return Translator.translate(this._name);
      }
      
      public function get vip() : Boolean
      {
         if(!this._goodsInited)
         {
            this.initGoods();
         }
         return this._vip;
      }
      
      public function get sale() : int
      {
         return this._sale;
      }
      
      public function get canTrade() : Boolean
      {
         return this._canTrade;
      }
      
      public function get maxQuantity() : int
      {
         return this._maxQuantity;
      }
      
      public function get price() : int
      {
         if(!this._goodsInited)
         {
            this.initGoods();
         }
         return this._price;
      }
      
      public function get rmb() : int
      {
         if(!this._goodsInited)
         {
            this.initGoods();
         }
         return this._rmb;
      }
      
      public function get canSale() : Boolean
      {
         return this._canSale;
      }
      
      public function get dailyLimit() : int
      {
         return this._dailyLimit;
      }
      
      public function get description() : String
      {
         var _loc1_:* = Translator.getMaterialDesc(this._materialType,this._id);
         return _loc1_ || this._description;
      }
      
      public function getPriceByVipType(param1:Boolean) : int
      {
         if(!this._goodsInited)
         {
            this.initGoods();
         }
         var _loc2_:int = 0;
         return param1 ? this._vipPrice : this._commonPrice;
      }
      
      public function getRmbByVipType(param1:Boolean) : int
      {
         if(!this._goodsInited)
         {
            this.initGoods();
         }
         return param1 ? this._vipRmb : this._commonRmb;
      }
      
      public function get isOnline() : Boolean
      {
         if(!this._goodsInited)
         {
            this.initGoods();
         }
         return this._isOnline;
      }
      
      public function get vipLvlLimit() : int
      {
         if(!this._goodsInited)
         {
            this.initGoods();
         }
         return this._vipLvlLimit;
      }
      
      public function get goods() : Goods
      {
         if(this.sGoodSvc == null)
         {
            this.sGoodSvc = ServiceContainer.getService(IGoodsService) as IGoodsService;
         }
         return this.sGoodSvc.getGoods(this.materialType,this.id);
      }
      
      public function get pior() : int
      {
         if(!this._goodsInited)
         {
            this.initGoods();
         }
         return this._pior;
      }
      
      public function get canBuyInMall() : Boolean
      {
         if(!this._goodsInited)
         {
            this.initGoods();
         }
         return this._canBuyInMall;
      }
      
      public function get rmbCategory() : String
      {
         if(!this._goodsInited)
         {
            this.initGoods();
         }
         return this._rmbCategory;
      }
      
      public function getQualityByQuantity(param1:int) : MaterialQuality
      {
         var _loc3_:Object = null;
         if(this._qualityRules == null)
         {
            this.initQualityRule();
         }
         var _loc2_:MaterialQuality = MaterialQuality.getLowestQuality();
         for each(_loc3_ in this._qualityRules)
         {
            if(param1 < _loc3_.quantity)
            {
               break;
            }
            _loc2_ = _loc3_.quality as MaterialQuality;
         }
         return _loc2_;
      }
      
      public function setQualityRule(param1:String) : void
      {
         this._qualityRule = param1;
         this._qualityRules = null;
      }
   }
}

