// LATER: decompiled from the live library_common.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.common.dialog.common
{
   import flash.display.DisplayObject;
   import flash.display.MovieClip;
   import flash.display.SimpleButton;
   import flash.display.Sprite;
   import flash.events.Event;
   import flash.system.ApplicationDomain;
   import flash.text.TextField;
   import mmo.common.DisplayUtil;
   import mmo.common.NumberUtil;
   import mmo.common.ProgressFullSprite;
   import mmo.common.aoqi.helper.ClickEffectHelper;
   import mmo.common.aoqi.packer.SetResPacker;
   import mmo.common.dialog.common.event.CommonDialogEvent;
   import mmo.common.dialog.common.strategy.DialogStrategy;
   import mmo.common.eventdispatcher.CommonEvent;
   import mmo.common.eventdispatcher.CommonEventDispatcher;
   import mmo.common.loader.LoadResUtil;
   import mmo.common.utils.panel.helper.ClickHelper;
   import mmo.common.utils.panel.modaldialog.ModalDialogManager;
   import mmo.interfaces.IService;
   import mmo.interfaces.ServiceContainer;
   import mmo.interfaces.antiaddiction.IAntiAddiction;
   import mmo.interfaces.interacthelper.IInteractHelper;
   import mmo.interfaces.robot.data.IRobotDataService;
   import mmo.interfaces.task.ITaskHelper;
   import mmo.loader.domain.ApplicationDomainGetter;
   import mmo.region.Translator;
   
   public class CommonDialogBase extends Sprite
   {
      
      public var res:MovieClip;
      
      private var _clsName:String;
      
      private var _urlName:String;
      
      private var _domain:ApplicationDomain;
      
      private var _alignType:int;
      
      private var _clickHelper:ClickHelper;
      
      private var _interactHelper:IInteractHelper = ServiceContainer.getService(IInteractHelper);
      
      private var _taskHelper:ITaskHelper = ServiceContainer.getService(ITaskHelper);
      
      private var _strategies:Vector.<DialogStrategy> = new Vector.<DialogStrategy>();
      
      private var _tempObj:Object = {};
      
      private var _setResPacker:SetResPacker;
      
      public function CommonDialogBase(param1:String = "", param2:String = "")
      {
         super();
         this._urlName = param1;
         this._clsName = param2;
         this._clickHelper = new ClickHelper(this);
         this._clickHelper.setStateButtonEnbale(false);
      }
      
      public function show(param1:ApplicationDomain = null, param2:int = -1, param3:MovieClip = null) : void
      {
         if(param1 == null && param3 == null)
         {
            param1 = ApplicationDomainGetter.getTempDomain();
         }
         this._domain = param1;
         this._alignType = param2;
         if(Boolean(param3))
         {
            this.onGetRes(param3);
         }
         else
         {
            LoadResUtil.getResInDomian(this._urlName,this._clsName,this.onGetRes,this._domain);
         }
      }
      
      public function close() : void
      {
         ModalDialogManager.getInstance().removeModalDialog(this);
      }
      
      public function get domain() : ApplicationDomain
      {
         return this._domain;
      }
      
      public function regClickFunc(param1:String, param2:Function, param3:Array = null, param4:* = null) : CommonDialogBase
      {
         this._clickHelper.regClickFunc(param1,param2,param4,param3);
         return this;
      }
      
      public function regRegexFunc(param1:*, param2:Function, param3:Array = null, param4:* = null) : CommonDialogBase
      {
         this._clickHelper.regRegexFunc(param1,param2,param4,param3);
         return this;
      }
      
      public function regClickFuncWithTarget(param1:String, param2:Function, param3:Array = null, param4:* = null) : CommonDialogBase
      {
         this._clickHelper.regClickFuncWithTarget(param1,param2,param4,param3);
         return this;
      }
      
      public function regRegexFuncWithTarget(param1:*, param2:Function, param3:Array = null, param4:* = null) : CommonDialogBase
      {
         this._clickHelper.regRegexFuncWithTarget(param1,param2,param4,param3);
         return this;
      }
      
      public function addStrategy(param1:DialogStrategy) : CommonDialogBase
      {
         this._strategies.push(param1);
         if(Boolean(this.res))
         {
            param1.init(this);
         }
         return this;
      }
      
      public function setTextField(param1:String, param2:*) : CommonDialogBase
      {
         if(Boolean(this.res))
         {
            this._setResPacker.setText(param1,Translator.translate(param2));
         }
         else
         {
            this.addArgumentsToTempObj("setTextField",arguments);
         }
         return this;
      }
      
      public function setMovieClip(param1:String, param2:Object) : CommonDialogBase
      {
         if(Boolean(this.res))
         {
            MovieClip(this.res[param1]).gotoAndStop(param2);
         }
         else
         {
            this.addArgumentsToTempObj("setMovieClip",arguments);
         }
         return this;
      }
      
      public function setVisible(param1:String, param2:Boolean = false) : CommonDialogBase
      {
         if(Boolean(this.res))
         {
            DisplayObject(this.res[param1]).visible = param2;
         }
         else
         {
            this.addArgumentsToTempObj("setVisible",arguments);
         }
         return this;
      }
      
      public function setArtNum(param1:String, param2:int) : CommonDialogBase
      {
         if(Boolean(this.res))
         {
            NumberUtil.instance.setArtNum(this.res[param1],param2);
         }
         else
         {
            this.addArgumentsToTempObj("setArtNum",arguments);
         }
         return this;
      }
      
      public function attachTiredTip(param1:Object) : CommonDialogBase
      {
         if(Boolean(this.res))
         {
            this.check2attachTiredTip(param1);
         }
         else
         {
            this.addArgumentsToTempObj("attachTiredTip",arguments);
         }
         return this;
      }
      
      private function check2attachTiredTip(param1:Object) : void
      {
         var _loc2_:IAntiAddiction = null;
         if(param1 != null)
         {
            if(Boolean(param1["isAdd"]))
            {
               _loc2_ = ServiceContainer.getService(IAntiAddiction);
               _loc2_.addTiredTip2Container(this.res,param1["pos"]);
            }
         }
      }
      
      protected function dispose() : void
      {
      }
      
      protected function initComponents() : void
      {
      }
      
      protected function addListeners() : void
      {
         this.res.addEventListener(Event.REMOVED_FROM_STAGE,this.onRemovedFromStage);
         this.regClickFunc("btnClose",this.onClickClose);
         this.regClickFunc("btnVipPetHouse",this.onClickVipPetHouse);
         this.regRegexFunc("btnArrow_*",this.onClickArrow);
         this.regRegexFunc("btnGetService_[A-z]+(_[0-9]+)*",this.onClickGetService);
         this.regRegexFunc("btnNewAct_[A-z]+(_[0-9]+)*",ClickEffectHelper.onNewAct);
         this.regRegexFunc("btnCEvent[A-z]",this.onClickCEvent);
         this.dispatchEvent(new CommonDialogEvent(CommonDialogEvent.SHOW));
      }
      
      protected function removeListeners() : void
      {
         var _loc1_:DialogStrategy = null;
         this.res.removeEventListener(Event.REMOVED_FROM_STAGE,this.onRemovedFromStage);
         this._clickHelper.dispose();
         this._clickHelper = null;
         for each(_loc1_ in this._strategies)
         {
            _loc1_.dispose();
         }
         this._strategies = null;
         DisplayUtil.stop(this.res);
         this.dispatchEvent(new CommonDialogEvent(CommonDialogEvent.CLOSE));
      }
      
      protected function beforeAddToStage() : void
      {
         this.addToStage();
      }
      
      protected function addToStage() : void
      {
         ModalDialogManager.getInstance().addModalDialogWithChangLayer(this,this._alignType);
         this._setResPacker = new SetResPacker(this.res);
         this.initComponents();
         this.setComponents();
         this.addListeners();
      }
      
      protected function onClickClose() : void
      {
         this.close();
      }
      
      protected function get interactHelper() : IInteractHelper
      {
         return this._interactHelper;
      }
      
      protected function get taskHelper() : ITaskHelper
      {
         return this._taskHelper;
      }
      
      private function addArgumentsToTempObj(param1:String, param2:Array) : void
      {
         if(this._tempObj.hasOwnProperty(param1))
         {
            (this._tempObj[param1] as Array).push(param2);
         }
         else
         {
            this._tempObj[param1] = [param2];
         }
      }
      
      private function onGetRes(param1:MovieClip) : void
      {
         this.res = param1;
         this.addChild(param1);
         this.beforeAddToStage();
      }
      
      private function onRemovedFromStage(param1:Event) : void
      {
         this.dispose();
         this.removeListeners();
      }
      
      protected function setComponents() : void
      {
         var _loc1_:DialogStrategy = null;
         var _loc2_:String = null;
         var _loc3_:Array = null;
         for each(_loc1_ in this._strategies)
         {
            if(!_loc1_.inited)
            {
               _loc1_.init(this);
            }
         }
         for(_loc2_ in this._tempObj)
         {
            for each(_loc3_ in this._tempObj[_loc2_])
            {
               (this[_loc2_] as Function).apply(this,_loc3_);
            }
         }
         this._tempObj = null;
      }
      
      private function onClickVipPetHouse() : void
      {
         var _loc1_:IRobotDataService = ServiceContainer.getService(IRobotDataService);
         _loc1_.vipWarehouseWithTipPanel();
      }
      
      private function onClickArrow(param1:String) : void
      {
         ModalDialogManager.getInstance().clearAll();
         var _loc2_:String = param1.split("_")[1];
         var _loc3_:IInteractHelper = ServiceContainer.getService(IInteractHelper);
         _loc3_.addGuideArrowByKey(_loc2_,true);
      }
      
      private function onClickGetService(param1:String) : void
      {
         var serviceName:String;
         var argArray:Array = null;
         var functionName:String = null;
         var targetName:String = param1;
         if(targetName.indexOf("_clearAll") != -1)
         {
            ModalDialogManager.getInstance().clearAll();
            targetName = targetName.replace("_clearAll","");
         }
         argArray = targetName.split("_");
         argArray.shift();
         serviceName = argArray.shift();
         functionName = argArray.shift();
         ProgressFullSprite.show();
         ServiceContainer.tryGetService(serviceName,function(param1:IService, param2:Object):void
         {
            ProgressFullSprite.close();
            var _loc3_:Function = param1[functionName] as Function;
            _loc3_.apply(null,argArray);
         });
      }
      
      private function onClickCEvent(param1:String) : void
      {
         param1 = param1.replace("btnCEvent","");
         if(param1.indexOf("_clearAll") != -1)
         {
            ModalDialogManager.getInstance().clearAll();
            param1 = param1.replace("_clearAll","");
         }
         var _loc2_:Array = param1.split("_SPLIT_");
         var _loc3_:String = _loc2_[0];
         var _loc4_:String = _loc2_[1];
         CommonEventDispatcher.instance.dispatchEvent(new CommonEvent(_loc3_,{"value":_loc4_}));
      }
      
      public function getMc(param1:String) : MovieClip
      {
         return this.res[param1];
      }
      
      public function getBtn(param1:String) : SimpleButton
      {
         return this.res[param1];
      }
      
      public function getSp(param1:String) : Sprite
      {
         return this.res[param1];
      }
      
      public function getDis(param1:String) : DisplayObject
      {
         return this.res[param1];
      }
      
      public function getTxt(param1:String) : TextField
      {
         return this.res[param1];
      }
   }
}

