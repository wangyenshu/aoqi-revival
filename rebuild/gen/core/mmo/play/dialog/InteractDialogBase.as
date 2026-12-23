// LATER: decompiled from the live play.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.play.dialog
{
   import flash.display.MovieClip;
   import flash.display.Sprite;
   import flash.events.Event;
   import flash.system.ApplicationDomain;
   import mmo.common.DisplayUtil;
   import mmo.common.FunctionSignals;
   import mmo.common.InstanceUtil;
   import mmo.common.aoqi.packer.SetResPacker;
   import mmo.common.loader.LoadResUtil;
   import mmo.common.utils.panel.PanelEffect;
   import mmo.common.utils.panel.helper.ClickHelper;
   import mmo.common.utils.panel.modaldialog.ModalDialogManager;
   import mmo.common.utils.tips.TipsHelper;
   import mmo.interfaces.IDispose;
   
   public class InteractDialogBase extends Sprite implements IDispose
   {
      
      public var onDispose:Function;
      
      protected var _res:MovieClip;
      
      protected var _clickHelper:ClickHelper;
      
      protected var _functionSignals:FunctionSignals;
      
      private var _fileUrl:String;
      
      private var _clsStr:String;
      
      private var _isTempRes:Boolean = false;
      
      private var _changeLayer:Boolean = true;
      
      private var _alignType:int = -1;
      
      private var _curDomain:ApplicationDomain;
      
      public var needAutoAddExtClick:Boolean = false;
      
      private var _showPanelEndFunc:Function = null;
      
      private var _argArray:* = null;
      
      private var _thisArg:* = null;
      
      protected var _setResPacker:SetResPacker;
      
      public function InteractDialogBase(param1:String = "", param2:String = "", param3:Boolean = false)
      {
         super();
         this._fileUrl = param1;
         this._clsStr = param2;
         this._functionSignals = new FunctionSignals();
         this._isTempRes = param3;
      }
      
      public function get dialogRes() : MovieClip
      {
         return this._res;
      }
      
      public function get clickHelepr() : ClickHelper
      {
         return this._clickHelper;
      }
      
      public function get functionSignals() : FunctionSignals
      {
         return this._functionSignals;
      }
      
      public function setFunctionSignals(param1:FunctionSignals) : *
      {
         this._functionSignals = param1;
      }
      
      public function get curDomain() : ApplicationDomain
      {
         return this._curDomain;
      }
      
      public function setCurDomain(param1:ApplicationDomain) : void
      {
         this._curDomain = param1;
      }
      
      public function show(param1:Boolean = true, param2:int = -1) : void
      {
         var changeLayer:Boolean = param1;
         var alignType:int = param2;
         this._changeLayer = changeLayer;
         this._alignType = alignType;
         if(!this._isTempRes)
         {
            LoadResUtil.downloadResHelper(this._fileUrl,this._clsStr,function(param1:*):*
            {
               _curDomain = ApplicationDomain.currentDomain;
               showHelper(param1);
            });
         }
         else
         {
            LoadResUtil.downloadTempResHelper(this._fileUrl,this._clsStr,function(param1:*, param2:ApplicationDomain):*
            {
               _curDomain = param2;
               showHelper(param1);
            },this,true);
         }
      }
      
      public function showByDomain(param1:ApplicationDomain, param2:String = "") : void
      {
         var _loc3_:String = param2 != "" ? param2 : this._clsStr;
         var _loc4_:MovieClip = InstanceUtil.getInstance(_loc3_,param1);
         if(_loc4_ == null)
         {
            throw new Error("showByDomain -- " + _loc3_);
         }
         this.showHelper(_loc4_);
      }
      
      public function showAutoPanelByDomain(param1:ApplicationDomain) : void
      {
         var domain:ApplicationDomain = param1;
         if(this._fileUrl == "" || this._fileUrl == null)
         {
            throw new Error("autoShowPanelByDomain -- file url empty");
         }
         LoadResUtil.getResInDomian(this._fileUrl,this._clsStr,function(param1:MovieClip):void
         {
            _curDomain = domain;
            showHelper(param1);
         },domain);
      }
      
      public function showHelper(param1:MovieClip) : void
      {
         this.initComponent(param1);
         this.initClickHelper();
         this.addLisenters();
         this.beforeAddToStage();
      }
      
      protected function initComponent(param1:MovieClip) : void
      {
         this._res = param1;
         this.addChild(this._res);
         this._setResPacker = new SetResPacker(this._res);
         TipsHelper.addSingleConainerMaterialsTips(this._res,true);
      }
      
      protected function initClickHelper() : void
      {
         this._clickHelper = new ClickHelper(this._res);
         this._clickHelper.setStateButtonEnbale(false);
         this._clickHelper.regRegexFunc("btnGo_[a-z]*",this.onGoClick);
         this._clickHelper.regRegexFunc("btnBuy_([0-9]+[_])*",this.onBuyClick);
         this._clickHelper.regClickFunc("btnFarm",this.onFarmClick);
         this._clickHelper.regClickFunc("btnHome",this.onHomeClick);
         this._clickHelper.regClickFunc("btnTask",this.onTaskClick);
         this._clickHelper.regClickFunc("btnGoToVip",this.onGoToVipClick);
         this._clickHelper.regClickFunc("btnShop",this.onShopClick);
         this._clickHelper.regClickFunc("btnClose",this.removeFromStage);
         if(this.needAutoAddExtClick)
         {
            this.regArrowBtns();
            this.regCommonEventClick();
            this.regServiceClick();
            this.regNewActClick();
         }
      }
      
      public function regArrowBtns() : void
      {
         InteractUtil.regArrowBtns(this._res);
      }
      
      public function regCommonEventClick() : void
      {
         InteractUtil.regCommonEventClick(this._res);
      }
      
      public function regServiceClick() : void
      {
         InteractUtil.regServiceClick(this._res);
      }
      
      public function regNewActClick() : void
      {
         InteractUtil.regNewActivityClick(this._res,true);
      }
      
      public function regSuitBuyClick(param1:Boolean) : void
      {
         InteractUtil.regSuitBuyClick(this._res,param1);
      }
      
      protected function addLisenters() : void
      {
         this._res.addEventListener(Event.REMOVED_FROM_STAGE,this.onRemoved);
      }
      
      private function onRemoved(param1:Event) : void
      {
         this._res.removeEventListener(Event.REMOVED_FROM_STAGE,this.onRemoved);
         this.removeLisenters();
         this._clickHelper = null;
      }
      
      protected function removeLisenters() : void
      {
         if(this._res != null)
         {
            this._res.removeEventListener(Event.REMOVED_FROM_STAGE,this.onRemoved);
         }
      }
      
      protected function beforeAddToStage() : void
      {
         this.addToStage();
      }
      
      protected function addToStage() : void
      {
         ModalDialogManager.getInstance().addModalDialog(this,this._alignType,PanelEffect.NONE,true,0,0,this._changeLayer);
         this.applyShowPanelEndFunc();
      }
      
      public function applyShowPanelEndFunc() : void
      {
         InteractUtil.applyCallback(this._showPanelEndFunc,this._argArray,this._thisArg);
      }
      
      public function addShowPanelEndFunc(param1:Function, param2:* = null, param3:* = null) : void
      {
         this._showPanelEndFunc = param1;
         this._argArray = param2;
         this._thisArg = param3;
      }
      
      public function close() : void
      {
         if(this.parent == null)
         {
            return;
         }
         this.removeFromStage();
      }
      
      protected function removeFromStage() : void
      {
         ModalDialogManager.getInstance().removeModalDialog(this);
      }
      
      public function dispose() : void
      {
         if(this._functionSignals != null)
         {
            this._functionSignals = null;
         }
         this.removeLisenters();
         DisplayUtil.stop(this._res);
         this._res = null;
         InteractUtil.applyCallback(this.onDispose);
      }
      
      protected function applyCallback(param1:Function, param2:* = null, param3:* = null) : void
      {
         InteractUtil.applyCallback(param1,param2,param3);
      }
      
      private function onGoClick(param1:String) : void
      {
         this.removeFromStage();
         var _loc2_:String = param1.split("btnGo_")[1];
         if(null == _loc2_ || "" == _loc2_)
         {
            return;
         }
         InteractUtil.jumpScene(_loc2_);
      }
      
      protected function onBuyClick(param1:String) : void
      {
         var _loc2_:Array = param1.split("_");
         var _loc3_:int = parseInt(_loc2_[1]);
         var _loc4_:int = parseInt(_loc2_[2]);
         InteractUtil.showBuySingleMaterialPanel(_loc3_,_loc4_);
      }
      
      private function onFarmClick() : void
      {
         this.removeFromStage();
         InteractUtil.enterUserFarm();
      }
      
      private function onHomeClick() : void
      {
         this.removeFromStage();
         InteractUtil.loadUserHouse();
      }
      
      private function onTaskClick() : void
      {
         InteractUtil.showTaskPanel();
      }
      
      private function onGoToVipClick() : void
      {
         InteractUtil.goToVip();
      }
      
      private function onShopClick() : void
      {
         InteractUtil.showRmbShop();
      }
   }
}

