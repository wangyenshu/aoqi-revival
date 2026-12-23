// LATER: decompiled from the live library_common.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.common.dialog.common.strategy
{
   import flash.display.MovieClip;
   import flash.text.TextField;
   import mmo.common.DateUtil;
   import mmo.interfaces.ServiceContainer;
   import mmo.interfaces.material.MaterialCommonData;
   import mmo.interfaces.material.money.IMoneyService;
   import mmo.interfaces.material.money.MoneyType;
   import mmo.region.RegionInfo;
   
   public class DiamondCouponStrategy extends ConsumeStrategy
   {
      
      private static const VERSION_CONFIG:Array = [{
         "OFFLINE_TIME":new Date("2017/10/20").time,
         "tenDiamondCouponId":MoneyType.TEN_DIAMOND_COUPON,
         "hundredDiamondCouponId":MoneyType.HUNDRED_DIAMOND_COUPON,
         "desc":"17国庆版本"
      },{
         "OFFLINE_TIME":DateUtil.parseDate("20180309").time,
         "tenDiamondCouponId":MoneyType.TEN_DIAMOND_COUPON_NEWYEAR_2018,
         "hundredDiamondCouponId":MoneyType.HUNDRED_DIAMOND_COUPON_NEWYEAR_2018,
         "desc":"18新春版本"
      },{
         "OFFLINE_TIME":DateUtil.parseDate("20180817").time,
         "tenDiamondCouponId":MoneyType.TEN_DIAMOND_COUPON_VIP_2018,
         "hundredDiamondCouponId":MoneyType.HUNDRED_DIAMOND_COUPON_VIP_2018,
         "desc":"18VIP周年庆版本"
      },{
         "OFFLINE_TIME":DateUtil.parseDate("20190222").time,
         "TW_OFFLINE_TIME":DateUtil.parseDate("20190301").time,
         "tenDiamondCouponId":MoneyType.TEN_DIAMOND_COUPON_NEWYEAR_2019,
         "hundredDiamondCouponId":MoneyType.HUNDRED_DIAMOND_COUPON_NEWYEAR_2019,
         "twoHundredDiamondCouponId":MoneyType.TWO_HUNDRED_DIAMOND_COUPON_NEWYEAR_2019,
         "desc":"19春节版本"
      },{
         "OFFLINE_TIME":DateUtil.parseDate("20190524").time,
         "TW_OFFLINE_TIME":DateUtil.parseDate("20200101").time,
         "tenDiamondCouponId":MoneyType.TEN_DIAMOND_7TH,
         "hundredDiamondCouponId":MoneyType.HUNDRED_DIAMOND_7TH,
         "desc":"7周年版本"
      },{
         "OFFLINE_TIME":DateUtil.parseDate("20190830").time,
         "tenDiamondCouponId":MoneyType.TEN_DIAMOND_COUPON_VIP_2019,
         "hundredDiamondCouponId":MoneyType.HUNDRED_DIAMOND_COUPON_VIP_2019,
         "desc":"19VIP周年庆版本"
      },{
         "OFFLINE_TIME":DateUtil.parseDate("20191018").time,
         "tenDiamondCouponId":MoneyType.FIFTEEN_DIAMOND_COUPON,
         "hundredDiamondCouponId":MoneyType.HUNDRED_AND_TEN_DIAMOND_COUPON,
         "tenDiamondCouponValue":15,
         "hundredDiamondCouponValue":110,
         "desc":"19国庆版本"
      }];
      
      private static const VALUES:Array = [10,100,200];
      
      private static const TWO_HUNDRED_DIAMOND_COUPON_ID:int = 2;
      
      private static const HUNDRED_DIAMOND_COUPON_ID:int = 1;
      
      private static const TEN_DIAMOND_COUPON_ID:int = 0;
      
      private static const NO_DIAMOND_COUPON_ID:int = -1;
      
      private var _originalPrice:int;
      
      private var _useFrame:int;
      
      private var _notUseFrame:int;
      
      private var _hasNoCouponFrame:int;
      
      private var _diamondCouponId:int = -1;
      
      private var _diamondCouponPackers:Vector.<DiamondCouponPacker>;
      
      private var _version:int;
      
      public function DiamondCouponStrategy(param1:int, param2:Function, param3:int, param4:int, param5:int = 0, param6:int = -1)
      {
         var originalPrice:int = param1;
         var confirmCall:Function = param2;
         var useFrame:int = param3;
         var notUseFrame:int = param4;
         var version:int = param5;
         var hasNoCouponFrame:int = param6;
         this._diamondCouponPackers = new Vector.<DiamondCouponPacker>();
         this._originalPrice = originalPrice;
         this._useFrame = useFrame;
         this._notUseFrame = notUseFrame;
         this._version = version;
         this._hasNoCouponFrame = hasNoCouponFrame == -1 ? notUseFrame : hasNoCouponFrame;
         super(new MaterialCommonData("8:2:" + originalPrice),function():void
         {
            if(confirmCall != null)
            {
               confirmCall(_diamondCouponId);
            }
         });
      }
      
      public function get diamondCouponId() : int
      {
         return this._diamondCouponId;
      }
      
      private function get versionObj() : Object
      {
         return VERSION_CONFIG[this._version];
      }
      
      private function get OFFLINE_TIME() : Number
      {
         return RegionInfo.isChinaInland ? Number(this.versionObj["OFFLINE_TIME"]) : Number(this.versionObj["TW_OFFLINE_TIME"]);
      }
      
      private function get DIAMOND_COUPON_IDS() : Array
      {
         if(this.versionObj["twoHundredDiamondCouponId"] != null)
         {
            return [this.versionObj["tenDiamondCouponId"],this.versionObj["hundredDiamondCouponId"],this.versionObj["twoHundredDiamondCouponId"]];
         }
         return [this.versionObj["tenDiamondCouponId"],this.versionObj["hundredDiamondCouponId"]];
      }
      
      private function get DIAMOND_COUPON_VALUES() : Array
      {
         if(this.versionObj["tenDiamondCouponValue"] != null)
         {
            return [this.versionObj["tenDiamondCouponValue"],this.versionObj["hundredDiamondCouponValue"]];
         }
         return VALUES.concat();
      }
      
      override public function dispose() : void
      {
         var _loc1_:DiamondCouponPacker = null;
         for each(_loc1_ in this._diamondCouponPackers)
         {
            _loc1_.dispose();
         }
         super.dispose();
      }
      
      override protected function initComponents() : void
      {
         var _loc1_:Boolean = false;
         var _loc2_:int = 0;
         var _loc3_:DiamondCouponPacker = null;
         if(DateUtil.getServerTimeInMS() >= this.OFFLINE_TIME)
         {
            MovieClip(res).gotoAndStop(this._notUseFrame);
            super.initComponents();
            this.setFinalPriceDesc(this._originalPrice,0);
         }
         else if(this._hasNoCouponFrame > 0 && !this.hasAnyOneCoupon())
         {
            MovieClip(res).gotoAndStop(this._hasNoCouponFrame);
            super.initComponents();
            this.setFinalPriceDesc(this._originalPrice,0);
         }
         else
         {
            MovieClip(res).gotoAndStop(this._useFrame);
            super.initComponents();
            if(res["spTHDC"] != null)
            {
               this._diamondCouponPackers.push(new DiamondCouponPacker(res["spTHDC"],this.DIAMOND_COUPON_IDS[TWO_HUNDRED_DIAMOND_COUPON_ID],VALUES[TWO_HUNDRED_DIAMOND_COUPON_ID],this.onSelectCoupon,this._originalPrice));
            }
            this._diamondCouponPackers.push(new DiamondCouponPacker(res["spHDC"],this.DIAMOND_COUPON_IDS[HUNDRED_DIAMOND_COUPON_ID],this.DIAMOND_COUPON_VALUES[HUNDRED_DIAMOND_COUPON_ID],this.onSelectCoupon,this._originalPrice));
            this._diamondCouponPackers.push(new DiamondCouponPacker(res["spTDC"],this.DIAMOND_COUPON_IDS[TEN_DIAMOND_COUPON_ID],this.DIAMOND_COUPON_VALUES[TEN_DIAMOND_COUPON_ID],this.onSelectCoupon,this._originalPrice));
            _loc1_ = false;
            _loc2_ = 0;
            while(_loc2_ < this._diamondCouponPackers.length)
            {
               _loc3_ = this._diamondCouponPackers[_loc2_];
               if(_loc3_.canUse)
               {
                  this._diamondCouponId = this.getIdByType(_loc3_.moneyType);
                  this.updatePrice(new MaterialCommonData("8:2:" + (this._originalPrice - _loc3_.value)));
                  this.setFinalPriceDesc(this._originalPrice - _loc3_.value,_loc3_.value);
                  _loc3_.useCoupon(true);
                  _loc1_ = true;
                  if(Boolean(res["mcUseTips"]))
                  {
                     res["mcUseTips"].gotoAndStop(1);
                  }
                  break;
               }
               this.setFinalPriceDesc(this._originalPrice,0);
               _loc2_++;
            }
            if(!_loc1_ && res["mcUseTips"] != null)
            {
               res["mcUseTips"].gotoAndStop(2);
            }
         }
      }
      
      private function hasAnyOneCoupon() : Boolean
      {
         var _loc1_:IMoneyService = ServiceContainer.getService(IMoneyService);
         if(_loc1_.getMoneyByMoneytpye(this.DIAMOND_COUPON_IDS[TEN_DIAMOND_COUPON_ID]) > 0 || _loc1_.getMoneyByMoneytpye(this.DIAMOND_COUPON_IDS[HUNDRED_DIAMOND_COUPON_ID]) > 0 || _loc1_.getMoneyByMoneytpye(this.DIAMOND_COUPON_IDS[TWO_HUNDRED_DIAMOND_COUPON_ID]) > 0)
         {
            return true;
         }
         return false;
      }
      
      private function onSelectCoupon(param1:int) : void
      {
         var _loc2_:DiamondCouponPacker = null;
         for each(_loc2_ in this._diamondCouponPackers)
         {
            if(_loc2_.canUse)
            {
               if(_loc2_.moneyType == param1)
               {
                  if(!_loc2_.isUsed)
                  {
                     this._diamondCouponId = this.getIdByType(param1);
                     this.updatePrice(new MaterialCommonData("8:2:" + (this._originalPrice - _loc2_.value)));
                     this.setFinalPriceDesc(this._originalPrice - _loc2_.value,_loc2_.value);
                     _loc2_.useCoupon(true);
                  }
                  else
                  {
                     this._diamondCouponId = NO_DIAMOND_COUPON_ID;
                     this.updatePrice(new MaterialCommonData("8:2:" + this._originalPrice));
                     this.setFinalPriceDesc(this._originalPrice,0);
                     _loc2_.useCoupon(false);
                  }
               }
               else
               {
                  _loc2_.useCoupon(false);
               }
            }
         }
      }
      
      private function setFinalPriceDesc(param1:int, param2:int) : void
      {
         var _loc3_:TextField = res["txtFinalPriceDesc"];
         if(Boolean(_loc3_))
         {
            _loc3_.text = "（已减" + param2 + "钻）";
         }
      }
      
      private function getIdByType(param1:int) : int
      {
         switch(param1)
         {
            case this.DIAMOND_COUPON_IDS[TWO_HUNDRED_DIAMOND_COUPON_ID]:
               return TWO_HUNDRED_DIAMOND_COUPON_ID;
            case this.DIAMOND_COUPON_IDS[HUNDRED_DIAMOND_COUPON_ID]:
               return HUNDRED_DIAMOND_COUPON_ID;
            case this.DIAMOND_COUPON_IDS[TEN_DIAMOND_COUPON_ID]:
               return TEN_DIAMOND_COUPON_ID;
            default:
               return NO_DIAMOND_COUPON_ID;
         }
      }
   }
}

import flash.display.MovieClip;
import flash.display.Sprite;
import flash.events.MouseEvent;
import mmo.common.DisplayUtil;
import mmo.common.utils.tips.TipsManager;
import mmo.interfaces.IDispose;
import mmo.interfaces.ServiceContainer;
import mmo.interfaces.material.money.IMoneyService;

class DiamondCouponPacker implements IDispose
{
   
   private var _res:Sprite;
   
   private var _moneyType:int;
   
   private var _value:int;
   
   private var _selectCall:Function;
   
   private var _canUse:Boolean;
   
   private var _isUsed:Boolean;
   
   private var _mcSelect:MovieClip;
   
   public function DiamondCouponPacker(param1:Sprite, param2:int, param3:int, param4:Function, param5:int)
   {
      super();
      this._res = param1;
      this._moneyType = param2;
      this._value = param3;
      this._selectCall = param4;
      var _loc6_:IMoneyService = ServiceContainer.getService(IMoneyService) as IMoneyService;
      if(_loc6_.getMoneyByMoneytpye(param2) <= 0)
      {
         TipsManager.getInstance().addTips(this._res,"你当前没有该钻石券哦!");
      }
      else if(this._value > param5)
      {
         TipsManager.getInstance().addTips(this._res,"低于" + param3 + "钻不能使用" + param3 + "钻石券哦！");
      }
      else
      {
         this._canUse = true;
      }
      this.initComponents();
   }
   
   public function dispose() : void
   {
      if(this._canUse)
      {
         this._mcSelect.removeEventListener(MouseEvent.CLICK,this.onClickSelect);
      }
   }
   
   public function get moneyType() : int
   {
      return this._moneyType;
   }
   
   public function get value() : int
   {
      return this._value;
   }
   
   public function get canUse() : Boolean
   {
      return this._canUse;
   }
   
   public function get isUsed() : Boolean
   {
      return this._isUsed;
   }
   
   public function useCoupon(param1:Boolean = true) : void
   {
      this._isUsed = param1;
      this._mcSelect.gotoAndStop(param1 ? 2 : 1);
   }
   
   private function initComponents() : void
   {
      this._mcSelect = this._res["mcSelect"];
      this._mcSelect.mouseChildren = false;
      this._mcSelect.buttonMode = true;
      this._mcSelect.gotoAndStop(1);
      if(!this._canUse)
      {
         this._mcSelect.mouseEnabled = false;
         DisplayUtil.applyGray(this._res);
      }
      else
      {
         this._mcSelect.addEventListener(MouseEvent.CLICK,this.onClickSelect);
      }
   }
   
   private function onClickSelect(param1:MouseEvent) : void
   {
      this._selectCall(this._moneyType);
   }
}
