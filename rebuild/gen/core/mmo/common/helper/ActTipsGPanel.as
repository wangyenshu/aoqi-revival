// LATER: decompiled from the live library_common.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.common.helper
{
   import com.fairygui.GObject;
   import mmo.common.aoqi.core.AQGPanel;
   import mmo.interfaces.ServiceContainer;
   import mmo.interfaces.changeable.ChangeableCollectionEvent;
   import mmo.interfaces.material.money.IMoneyService;
   
   public class ActTipsGPanel extends AQGPanel
   {
      
      protected var _tipsFrame:int;
      
      protected var _arrayArg:Array;
      
      protected var _arrayArgs:Array;
      
      protected var _okCallBak:Function;
      
      protected var _cancelCallBack:Function;
      
      private var _moneyService:IMoneyService = ServiceContainer.getService(IMoneyService);
      
      private const ArrayBtnNames_Flash_Left:Array = ["btnOK","btnOk","btnConfirm","btnOKNoClose","btnBuy"];
      
      private const ArrayBtnNames_Flash_Right:Array = ["btnClose","_btnClose","btnCancel"];
      
      public function ActTipsGPanel(param1:*, param2:String, param3:int, param4:Array = null, param5:Function = null, param6:Function = null, param7:Boolean = true)
      {
         super(param1,param2,param7);
         this._tipsFrame = param3;
         this._arrayArg = param4;
         if(this._arrayArg == null)
         {
            this._arrayArg = [];
         }
         this._okCallBak = param5;
         this._cancelCallBack = param6;
         this._arrayArgs = this._arrayArg;
      }
      
      override protected function addListeners() : void
      {
         super.addListeners();
         this._moneyService.addEventListener(ChangeableCollectionEvent.onObjectPropertyChanged,this.refreshMoney);
      }
      
      override protected function removeListeners() : void
      {
         super.removeListeners();
         this._moneyService.removeEventListener(ChangeableCollectionEvent.onObjectPropertyChanged,this.refreshMoney);
      }
      
      override public function dispose() : void
      {
         this.disposeSubPanel();
         super.dispose();
      }
      
      protected function handelOkCallBack() : void
      {
         this.close();
         ActUtil.applyCallback(this._okCallBak);
      }
      
      protected function handelOkNoCloseCallBack() : void
      {
         ActUtil.applyCallback(this._okCallBak,[this.close]);
      }
      
      protected function handelCancelCallBack() : void
      {
         this.close();
         ActUtil.applyCallback(this._cancelCallBack);
      }
      
      protected function initSubPanel() : void
      {
      }
      
      protected function disposeSubPanel() : void
      {
      }
      
      override protected function initComponents() : void
      {
         super.initComponents();
         this.setFrame(this.res,this._tipsFrame);
         this.setAddMaterialTips();
         this.setAddChallengeInterface();
         this.regClickFunc("btnOK",this.handelOkCallBack);
         this.regClickFunc("btnOk",this.handelOkCallBack);
         this.regClickFunc("btnConfirm",this.handelOkCallBack);
         this.regClickFunc("btnOKNoClose",this.handelOkNoCloseCallBack);
         this.regClickFunc("_btnClose",this.handelCancelCallBack);
         this.regClickFunc("btnCancel",this.handelCancelCallBack);
         var _loc1_:int = 0;
         while(_loc1_ < 20)
         {
            if(Boolean(this.getChildEx("arg" + _loc1_)))
            {
               this.setText(this.getChildEx("arg" + _loc1_),this._arrayArg[_loc1_]);
            }
            if(Boolean(this.getChildEx("txt" + _loc1_)))
            {
               this.setText(this.getChildEx("txt" + _loc1_),this._arrayArg[_loc1_]);
            }
            if(Boolean(this.getChildEx("gtxt" + _loc1_)))
            {
               this.setGTextVar(this.getChildEx("gtxt" + _loc1_),"gt",this._arrayArg[_loc1_]);
            }
            if(Boolean(this.getChildEx("mc" + _loc1_)))
            {
               this.setFrame(this.getChildEx("mc" + _loc1_),int(this._arrayArg[_loc1_]));
            }
            if(Boolean(this.getChildEx("mc_" + _loc1_)))
            {
               this.setFrame(this.getChildEx("mc_" + _loc1_),int(this._arrayArg[_loc1_]));
            }
            if(Boolean(this.getChildEx("artNum" + _loc1_)))
            {
               this.setArtNum(this.getChildEx("artNum" + _loc1_),int(this._arrayArg[_loc1_]),true,true);
            }
            _loc1_++;
         }
         this.refreshMoney();
         this.initSubPanel();
         this.autoSwapConfirmAndCancel();
      }
      
      private function autoSwapConfirmAndCancel() : void
      {
         var _loc4_:Boolean = false;
         var _loc5_:Number = NaN;
         var _loc1_:GObject = this.getAnyTargetBtn(this.ArrayBtnNames_Flash_Left);
         var _loc2_:GObject = this.getAnyTargetBtn(this.ArrayBtnNames_Flash_Right);
         var _loc3_:Boolean = Boolean(_loc1_) && Boolean(_loc2_) && this.isHorizontal(_loc1_,_loc2_);
         if(_loc3_)
         {
            _loc4_ = _loc1_.x > _loc2_.x;
            if(_loc4_)
            {
               _loc5_ = Number(_loc1_.x);
               _loc1_.x = _loc2_.x;
               _loc2_.x = _loc5_;
            }
         }
      }
      
      private function isHorizontal(param1:GObject, param2:GObject) : Boolean
      {
         var _loc3_:Number = Math.abs(param1.y - param2.y);
         return _loc3_ <= 10;
      }
      
      private function getAnyTargetBtn(param1:Array) : GObject
      {
         var _loc2_:GObject = null;
         var _loc3_:int = 0;
         while(_loc3_ < param1.length)
         {
            _loc2_ = this.getChildEx(param1[_loc3_]);
            if(_loc2_ != null)
            {
               return _loc2_;
            }
            _loc3_++;
         }
         return null;
      }
      
      private function refreshMoney(param1:ChangeableCollectionEvent = null) : void
      {
         if(Boolean(this.getChildEx("txtMyDiamond")))
         {
            this.setText("txtMyDiamond",ActUtil.getMyDiamond());
         }
         if(Boolean(this.getChildEx("txtDiamond")))
         {
            this.setText("txtDiamond",ActUtil.getMyDiamond());
         }
         if(Boolean(this.getChildEx("txtMyGold")))
         {
            this.setText("txtMyGold",ActUtil.getMyGold());
         }
      }
   }
}

