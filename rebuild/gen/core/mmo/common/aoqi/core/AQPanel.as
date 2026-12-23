// LATER: decompiled from the live library_common.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.common.aoqi.core
{
   import flash.display.MovieClip;
   import flash.display.Sprite;
   import flash.events.Event;
   import flash.events.IEventDispatcher;
   import flash.system.ApplicationDomain;
   import flash.utils.getQualifiedClassName;
   import mmo.common.AlignType;
   import mmo.common.DisplayUtil;
   import mmo.common.EventBinder;
   import mmo.common.aoqi.helper.BasePanelChecker;
   import mmo.common.aoqi.helper.ClickEffectHelper;
   import mmo.common.aoqi.packer.SetResPacker;
   import mmo.common.dialog.common.strategy.DialogStrategy;
   import mmo.common.loader.LoadResUtil;
   import mmo.common.utils.dt.ClickMap;
   import mmo.common.utils.panel.helper.ClickHelper;
   import mmo.common.utils.panel.modaldialog.ModalDialogManager;
   import mmo.common.utils.tips.TipsHelper;
   import mmo.interfaces.ServiceContainer;
   import mmo.interfaces.interacthelper.IInteractHelper;
   import mmo.interfaces.task.ITaskHelper;
   import mmo.loader.SceneDomain;
   import mmo.loader.domain.ApplicationDomainGetter;
   
   public class AQPanel extends Sprite
   {
      
      protected static const OPT_SET_MATERIAL_TIPS:uint = 1;
      
      protected static const OPT_SET_CHALLENGE_INTERFACE:uint = 2;
      
      protected static const OPT_REG_ARROW:uint = 1;
      
      protected static const OPT_REG_SERVICE:uint = 2;
      
      protected static const OPT_REG_CEVENT:uint = 4;
      
      protected static const OPT_REG_SCENE:uint = 8;
      
      protected static const OPT_REG_NEW_ACT:uint = 16;
      
      protected static const OPT_REG_PET_INFO:uint = 32;
      
      protected static const OPT_REG_Challenge_Strategies:uint = 64;
      
      private var _url:String;
      
      private var _cls:String;
      
      protected var _clickHelper:ClickHelper;
      
      private var _setResPacker:SetResPacker;
      
      private var _strategies:Vector.<DialogStrategy> = new Vector.<DialogStrategy>();
      
      private var _binder:EventBinder;
      
      private var _tempArr:Array = [];
      
      private var _isAQPanel:Boolean;
      
      private var _enabledThrowError:Boolean;
      
      private var _then:Function;
      
      protected var res:MovieClip;
      
      protected var domain:ApplicationDomain;
      
      protected var _fileOwnerName:String = "";
      
      private var _defalutClickOptions:uint;
      
      public function AQPanel(param1:*, param2:String = "", param3:Boolean = false)
      {
         super();
         this._isAQPanel = getQualifiedClassName(this) == "mmo.common.aoqi.core::AQPanel";
         this._enabledThrowError = param3;
         if(param1 is MovieClip)
         {
            this.res = param1;
         }
         else
         {
            if(param1 != null && !(param1 is String))
            {
               throw new Error("The url is not a string.");
            }
            this._url = param1;
            this._cls = param2;
            this._fileOwnerName = this._url;
         }
      }
      
      public function show(param1:ApplicationDomain = null, param2:Boolean = false) : void
      {
         if(Boolean(this.res))
         {
            if(param1 == null)
            {
               param1 = ApplicationDomainGetter.getTempDomain();
            }
            this.domain = param1;
            if(param2)
            {
               DisplayUtil.play(this.res);
            }
            this.onGetRes(this.res);
            return;
         }
         if(param1 == null)
         {
            param1 = SceneDomain.instance.getActAutoDomain(this._cls,[this._url],true,this.needDelayDisposeDomain(),this._fileOwnerName).app();
         }
         else
         {
            SceneDomain.instance.checkAddOwnerByDomain(param1,this._fileOwnerName);
         }
         this.domain = param1;
         LoadResUtil.getResInDomian(this._url,this._cls,this.onGetRes,param1);
      }
      
      protected function needDelayDisposeDomain() : Boolean
      {
         return false;
      }
      
      public function close() : void
      {
         ModalDialogManager.getInstance().removeModalDialog(this);
      }
      
      public function addStrategy(param1:DialogStrategy) : AQPanel
      {
         if(Boolean(this.res))
         {
            this._strategies.push(param1);
            param1.init(this.res);
         }
         else
         {
            if(!this._isAQPanel)
            {
               throw new Error("addStrategy can\'t be called outside!");
            }
            this.addArgumentsToTempArr("addStrategy",arguments);
         }
         return this;
      }
      
      public function regClickFunc(param1:*, param2:Function, param3:Boolean = false, param4:Array = null, param5:* = null) : AQPanel
      {
         if(Boolean(this._clickHelper))
         {
            if(param1 is String)
            {
               if(param3)
               {
                  this._clickHelper.regClickFuncWithTarget(param1,param2,param5,param4);
               }
               else
               {
                  this._clickHelper.regClickFunc(param1,param2,param5,param4);
               }
            }
            else if(param3)
            {
               this._clickHelper.regRegexFuncWithTarget(param1,param2,param5,param4);
            }
            else
            {
               this._clickHelper.regRegexFunc(param1,param2,param5,param4);
            }
         }
         else
         {
            if(!this._isAQPanel)
            {
               throw new Error("regClickFunc can\'t be called outside!");
            }
            this.addArgumentsToTempArr("regClickFunc",arguments);
         }
         return this;
      }
      
      public function setText(param1:*, param2:*) : AQPanel
      {
         return this.trySetRes("setText",arguments);
      }
      
      public function setHtmlText(param1:*, param2:String) : AQPanel
      {
         return this.trySetRes("setHtmlText",arguments);
      }
      
      public function setHyperLinkText(param1:*, param2:*, param3:String) : AQPanel
      {
         return this.trySetRes("setHyperLinkText",arguments);
      }
      
      public function setVisible(param1:*, param2:Boolean = false) : AQPanel
      {
         return this.trySetRes("setVisible",arguments);
      }
      
      public function setVisibleIfDebug(param1:*) : AQPanel
      {
         return this.trySetRes("setVisibleIfDebug",arguments);
      }
      
      public function setFrame(param1:*, param2:Object) : AQPanel
      {
         return this.trySetRes("setFrame",arguments);
      }
      
      public function setArtNum(param1:*, param2:Number, param3:Boolean = false, param4:Boolean = false) : AQPanel
      {
         return this.trySetRes("setArtNum",arguments);
      }
      
      public function setSize(param1:*, param2:Number, param3:Number) : AQPanel
      {
         return this.trySetRes("setSize",arguments);
      }
      
      public function setPos(param1:*, param2:Number, param3:Number) : AQPanel
      {
         return this.trySetRes("setPos",arguments);
      }
      
      public function setScale(param1:*, param2:Number, param3:Number) : AQPanel
      {
         return this.trySetRes("setScale",arguments);
      }
      
      public function setMouseState(param1:*, param2:Boolean = false, param3:Boolean = false) : AQPanel
      {
         return this.trySetRes("setMouseState",arguments);
      }
      
      public function setEnabled(param1:*, param2:*, param3:String = null, param4:Boolean = false) : AQPanel
      {
         return this.trySetRes("setEnabled",arguments);
      }
      
      public function setButtonMode(param1:*, param2:Boolean = false) : AQPanel
      {
         return this.trySetRes("setButtonMode",arguments);
      }
      
      public function setRotation(param1:*, param2:Number) : AQPanel
      {
         return this.trySetRes("setRotation",arguments);
      }
      
      public function setAlpha(param1:*, param2:Number) : AQPanel
      {
         return this.trySetRes("setAlpha",arguments);
      }
      
      public function setProperties(param1:*, param2:Object) : AQPanel
      {
         return this.trySetRes("setProperties",arguments);
      }
      
      public function setAsBitmap(param1:*) : AQPanel
      {
         return this.trySetRes("setAsBitmap",arguments);
      }
      
      public function setTips(param1:*, param2:String = null) : AQPanel
      {
         return this.trySetRes("setTips",arguments);
      }
      
      public function setAnything(param1:*, param2:Object, param3:Array = null) : AQPanel
      {
         return this.trySetRes("setAnything",arguments);
      }
      
      public function setTheChild(param1:*, param2:Object) : AQPanel
      {
         return this.trySetRes("setTheChild",arguments);
      }
      
      public function setByObj(param1:Object) : AQPanel
      {
         return this.trySetRes("setByObj",arguments);
      }
      
      public function then(param1:Function) : AQPanel
      {
         this._then = param1;
         return this;
      }
      
      public function get isDisposed() : Boolean
      {
         return this._clickHelper == null;
      }
      
      protected function dispose() : void
      {
         var _loc1_:DialogStrategy = null;
         this._clickHelper.dispose();
         this._binder.unBindAll();
         this._clickHelper = null;
         this._binder = null;
         for each(_loc1_ in this._strategies)
         {
            _loc1_.dispose();
         }
         this._strategies.length = 0;
         DisplayUtil.stop(this.res);
      }
      
      protected function initBaseComponents() : void
      {
         this._clickHelper = new ClickHelper(this.res);
         this._clickHelper.setStateButtonEnbale(false);
         this._binder = new EventBinder();
         this._setResPacker = new SetResPacker(this.res);
         this._setResPacker.enabledThrowError = this._enabledThrowError;
         this.initComponents();
      }
      
      protected function initComponents() : void
      {
      }
      
      protected function setComponents(param1:uint = 0) : void
      {
         var _loc2_:Array = null;
         for each(_loc2_ in this._tempArr)
         {
            (this[_loc2_[0]] as Function).apply(this,_loc2_[1]);
         }
         this._tempArr = null;
         if(this.match(param1,AQPanel.OPT_SET_MATERIAL_TIPS))
         {
            this.setAddMaterialTips();
         }
         if(this.match(param1,AQPanel.OPT_SET_CHALLENGE_INTERFACE))
         {
            this.setAddChallengeInterface();
         }
      }
      
      protected function setAddMaterialTips(param1:Boolean = false) : void
      {
         TipsHelper.addSingleConainerMaterialsTips(this.res,true,TipsHelper.DefaultNamePre,param1);
      }
      
      protected function setAddChallengeInterface() : void
      {
         this.iHelper.challengeInterfacePack(this.res);
      }
      
      protected function addListeners() : void
      {
         this.addEventListener(Event.ADDED_TO_STAGE,this.onAddedToStage);
         this.res.addEventListener(Event.REMOVED_FROM_STAGE,this.onRemovedFromStage);
      }
      
      protected function initClickMap(param1:Object) : void
      {
      }
      
      protected function addClickFuncs(param1:uint = 4294967295) : void
      {
         this._defalutClickOptions = param1;
         this.regClickFunc("btnClose",this.onClickClose);
         if(this.match(param1,AQPanel.OPT_REG_ARROW))
         {
            this.regClickFunc(/btnArrow_[a-zA-Z0-9]+/,ClickEffectHelper.onArrow);
         }
         if(this.match(param1,AQPanel.OPT_REG_SERVICE))
         {
            this.regClickFunc(/btn(Get){0,1}Service(_[a-zA-Z0-9]+)+/,ClickEffectHelper.onGetService);
         }
         if(this.match(param1,AQPanel.OPT_REG_CEVENT))
         {
            this.regClickFunc(/btnCEvent(_[a-zA-Z0-9]+)+/,ClickEffectHelper.onDispatchCommonEvent);
         }
         if(this.match(param1,AQPanel.OPT_REG_SCENE))
         {
            this.regClickFunc(/btnScene_[a-zA-Z0-9]+/,ClickEffectHelper.onScene);
         }
         if(this.match(param1,AQPanel.OPT_REG_NEW_ACT))
         {
            this.regClickFunc(/btnNewAct(_[a-zA-Z0-9]+)+/,ClickEffectHelper.onNewAct);
         }
         if(this.match(param1,AQPanel.OPT_REG_PET_INFO))
         {
            this.regClickFunc(/btnPetInfo_[0-9]+/,ClickEffectHelper.onPetInfo);
         }
         if(this.match(param1,AQPanel.OPT_REG_Challenge_Strategies))
         {
            this.regClickFunc(/btnChallengeStrategies_[0-9]+/,ClickEffectHelper.onChallengeStrategies);
         }
      }
      
      protected function removeListeners() : void
      {
         this.res.removeEventListener(Event.REMOVED_FROM_STAGE,this.onRemovedFromStage);
         this.removeEventListener(Event.ADDED_TO_STAGE,this.onAddedToStage);
      }
      
      protected function beforeInitPanel() : void
      {
         this.initPanel();
      }
      
      protected function beforeAddToStage() : void
      {
         this.addToStage();
      }
      
      protected function initPanel() : void
      {
         this.initBaseComponents();
         this.setComponents();
         this.addListeners();
         this.addClickFuncs();
         this.parseClickMap();
         this.beforeAddToStage();
      }
      
      protected function addToStage() : void
      {
         ModalDialogManager.getInstance().addModalDialogWithChangLayer(this,AlignType.NONE);
         this.afterAddToStage();
         this.applyThen();
      }
      
      public function bringToFront() : void
      {
         ModalDialogManager.getInstance().bringToFront(this);
      }
      
      protected function applyThen() : void
      {
         if(Boolean(this._then))
         {
            this._then();
            this._then = null;
         }
      }
      
      protected function afterAddToStage() : void
      {
      }
      
      protected function onClickClose() : void
      {
         this.close();
      }
      
      protected function getChild(param1:*) : *
      {
         return this._setResPacker.getChild(param1);
      }
      
      protected function getChildEx(param1:*) : *
      {
         return this.getChild(param1);
      }
      
      protected function set enabledThrowError(param1:Boolean) : void
      {
         this._setResPacker.enabledThrowError = this._enabledThrowError = param1;
      }
      
      protected function get enabledThrowError() : Boolean
      {
         return this._enabledThrowError;
      }
      
      protected function series(param1:*, ... rest) : AQPanel
      {
         var index:int = 0;
         var next:Function = null;
         var target:* = param1;
         var tasks:Array = rest;
         index = 0;
         next = function():void
         {
            if(index < tasks.length)
            {
               (tasks[index] as Function).apply(null,[next,target].concat(tasks[index + 1]));
               index += 2;
            }
         };
         return this;
      }
      
      protected function parallel(param1:*, ... rest) : AQPanel
      {
         var _loc3_:int = 0;
         while(_loc3_ < rest.length / 2)
         {
            (rest[_loc3_ * 2] as Function).apply(this,[param1].concat(rest[_loc3_ * 2 + 1]));
            _loc3_++;
         }
         return this;
      }
      
      final protected function bind(param1:IEventDispatcher, param2:String, param3:Function) : void
      {
         this._binder.bind(param1,param2,param3);
      }
      
      final protected function get iHelper() : IInteractHelper
      {
         return ServiceContainer.getService(IInteractHelper);
      }
      
      final protected function get tHelper() : ITaskHelper
      {
         return ServiceContainer.getService(ITaskHelper);
      }
      
      private function addArgumentsToTempArr(param1:String, param2:Array) : void
      {
         this._tempArr.push([param1,param2]);
      }
      
      private function onGetRes(param1:MovieClip) : void
      {
         this.res = param1;
         this.addChild(param1);
         this.beforeInitPanel();
      }
      
      private function trySetRes(param1:String, param2:Array) : AQPanel
      {
         if(Boolean(this._setResPacker))
         {
            (this._setResPacker[param1] as Function).apply(this,param2);
         }
         else
         {
            if(!this._isAQPanel)
            {
               throw new Error(param1 + " can\'t be called outside!");
            }
            this.addArgumentsToTempArr(param1,param2);
         }
         return this;
      }
      
      private function onRemovedFromStage(param1:Event) : void
      {
         this.removeListeners();
         this.dispose();
         SceneDomain.instance.tryReduceUrlCounter(this._fileOwnerName,getQualifiedClassName(this));
      }
      
      private function onAddedToStage(param1:Event) : void
      {
         var _loc2_:* = undefined;
         var _loc3_:uint = 0;
         this.removeEventListener(Event.ADDED_TO_STAGE,this.onAddedToStage);
         if(Boolean(this.parent))
         {
            _loc2_ = BasePanelChecker.findFirstParentBelongToType(this.parent,AQGPanel);
            if(_loc2_ == null)
            {
               _loc2_ = BasePanelChecker.findFirstParentBelongToType(this.parent,AQPanel);
            }
            if(_loc2_ != null)
            {
               _loc3_ = uint(this._defalutClickOptions & _loc2_.defalutClickOptions);
               this.cancelDefaultClickFuncs(_loc3_);
            }
         }
         SceneDomain.instance.tryAddUrlCounter(this._fileOwnerName,getQualifiedClassName(this));
      }
      
      private function cancelDefaultClickFuncs(param1:uint) : void
      {
         if(this.match(param1,AQPanel.OPT_REG_ARROW))
         {
            this._clickHelper.rmClickFunc(/btnArrow_[a-zA-Z0-9]+/);
         }
         if(this.match(param1,AQPanel.OPT_REG_SERVICE))
         {
            this._clickHelper.rmClickFunc(/btn(Get){0,1}Service(_[a-zA-Z0-9]+)+/);
         }
         if(this.match(param1,AQPanel.OPT_REG_CEVENT))
         {
            this._clickHelper.rmClickFunc(/btnCEvent(_[a-zA-Z0-9]+)+/);
         }
         if(this.match(param1,AQPanel.OPT_REG_SCENE))
         {
            this._clickHelper.rmClickFunc(/btnScene_[a-zA-Z0-9]+/);
         }
         if(this.match(param1,AQPanel.OPT_REG_NEW_ACT))
         {
            this._clickHelper.rmClickFunc(/btnNewAct(_[a-zA-Z0-9]+)+/);
         }
         if(this.match(param1,AQPanel.OPT_REG_PET_INFO))
         {
            this._clickHelper.rmClickFunc(/btnPetInfo_[0-9]+/);
         }
         if(this.match(param1,AQPanel.OPT_REG_Challenge_Strategies))
         {
            this._clickHelper.rmClickFunc(/btnChallengeStrategies_[0-9]+/);
         }
      }
      
      internal function get defalutClickOptions() : uint
      {
         return this._defalutClickOptions;
      }
      
      private function match(param1:uint, param2:uint) : Boolean
      {
         return param1 == uint.MAX_VALUE || (param1 & param2) != 0;
      }
      
      private function parseClickMap() : void
      {
         var _loc1_:Object = new Object();
         this.initClickMap(_loc1_);
         ClickMap.initS(this._clickHelper,_loc1_);
      }
      
      final protected function set errorPreprocessor(param1:Function) : void
      {
         this._setResPacker.errorPreprocessor = param1;
      }
   }
}

