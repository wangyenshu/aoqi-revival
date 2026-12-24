// LATER: decompiled from the live library_common.swf (the 2014 copy is lost), taken by tools/gen_core.py.
// REVIVAL: patched (tools/data/core-patches.json): the live panels scale themselves from the live design size (LoaderContainer.designWidth, designHeight: 1136×640) to the stage; the 2014 loader has neither, and its stage is the design (960×560).
package mmo.common.aoqi.core
{
   import com.fairygui.Controller;
   import com.fairygui.GComponent;
   import com.fairygui.GObject;
   import flash.events.Event;
   import flash.events.IEventDispatcher;
   import flash.utils.getQualifiedClassName;
   import mmo.common.EventBinder;
   import mmo.common.Loading;
   import mmo.common.aoqi.helper.BasePanelChecker;
   import mmo.common.aoqi.helper.ClickEffectHelper;
   import mmo.common.aoqi.helper.MaterialViewHelper;
   import mmo.common.aoqi.packer.SetGResPacker;
   import mmo.common.dialog.common.strategy.DialogStrategy;
   import mmo.common.utils.dt.ClickMap;
   import mmo.common.utils.panel.helper.ClickHelper;
   import mmo.common.utils.tips.TipsHelper;
   import mmo.interfaces.ServiceContainer;
   import mmo.interfaces.interacthelper.IInteractHelper;
   import mmo.interfaces.task.ITaskHelper;
   import mmo.loader.CompactDomain;
   import mmo.loader.Loader;
   import mmo.loader.LoaderContainer;
   import mmo.loader.SceneDomain;
   
   public class AQGComponent extends GComponent
   {
      
      protected static const OPT_SET_MATERIAL_TIPS:uint = 1;
      
      protected static const OPT_SET_CHALLENGE_INTERFACE:uint = 2;
      
      protected static const OPT_REG_ARROW:uint = 1;
      
      protected static const OPT_REG_SERVICE:uint = 2;
      
      protected static const OPT_REG_CEVENT:uint = 4;
      
      protected static const OPT_REG_SCENE:uint = 8;
      
      protected static const OPT_REG_NEW_ACT:uint = 16;
      
      protected static const OPT_REG_PET_INFO:uint = 32;
      
      protected var _url:Array;
      
      protected var _cls:String;
      
      protected var _clickHelper:ClickHelper;
      
      private var _setResPacker:SetGResPacker;
      
      private var _strategies:Vector.<DialogStrategy> = new Vector.<DialogStrategy>();
      
      private var _binder:EventBinder;
      
      private var _tempArr:Array = [];
      
      private var _isAQGComponent:Boolean;
      
      private var _enabledThrowError:Boolean;
      
      private var _enabledSkipSelection:Boolean;
      
      private var _isInited:Boolean;
      
      protected var res:GComponent;
      
      protected var alignType:int = -1;
      
      private var _defalutClickOptions:uint;
      
      public function AQGComponent(param1:*, param2:String = "", param3:Boolean = false, param4:Boolean = true)
      {
         var _loc5_:* = undefined;
         super();
         this._isAQGComponent = getQualifiedClassName(this) == "mmo.common.aoqi.core::AQGComponent";
         this._cls = param2;
         this._enabledThrowError = param3;
         this._enabledSkipSelection = param4;
         if(param1 is GComponent)
         {
            this.res = param1;
         }
         else
         {
            this._url = [];
            if(param1 is String)
            {
               if(param1.length > 0)
               {
                  this._url.push(param1.indexOf(".") != -1 ? param1 : param1 + ".fui");
               }
            }
            else if(param1 != null && param1.length > 0)
            {
               this._url = param1.slice();
               _loc5_ = this._url[0];
               if(_loc5_ is String && _loc5_.indexOf(".") == -1)
               {
                  this._url[0] = _loc5_ + ".fui";
               }
            }
         }
      }
      
      public function load(param1:CompactDomain = null) : void
      {
         if(param1 == null)
         {
            param1 = SceneDomain.domain;
         }
         if(Boolean(this.res))
         {
            this.onGetRes(this.res);
         }
         else if(param1 != null && Boolean(param1.hasDefinition(this._cls,this._url[0])))
         {
            this.onGetRes(param1.newObj(this._cls,this._url[0]));
         }
         else
         {
            Loading.show();
            Loader.load(this._url,this.onLoaded,null,null,param1);
         }
      }
      
      public function addStrategy(param1:DialogStrategy) : AQGComponent
      {
         if(Boolean(this.res))
         {
            this._strategies.push(param1);
            param1.init(this.res);
         }
         else
         {
            if(!this._isAQGComponent)
            {
               throw new Error("addStrategy can\'t be called outside!");
            }
            this.addArgumentsToTempArr("addStrategy",arguments);
         }
         return this;
      }
      
      public function regClickFunc(param1:*, param2:Function, param3:Boolean = false, param4:Array = null, param5:* = null) : AQGComponent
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
            if(!this._isAQGComponent)
            {
               throw new Error("regClickFunc can\'t be called outside!");
            }
            this.addArgumentsToTempArr("regClickFunc",arguments);
         }
         return this;
      }
      
      public function setText(param1:*, param2:*) : AQGComponent
      {
         return this.trySetRes("setText",arguments);
      }
      
      public function setVisible(param1:*, param2:Boolean = false) : AQGComponent
      {
         return this.trySetRes("setVisible",arguments);
      }
      
      public function setFrame(param1:*, param2:*) : AQGComponent
      {
         return this.trySetRes("setFrame",arguments);
      }
      
      public function setArtNum(param1:*, param2:Number, param3:Boolean = false, param4:Boolean = false) : AQGComponent
      {
         return this.trySetRes("setArtNum",arguments);
      }
      
      public function setArtNumS(param1:*, param2:Number) : AQGComponent
      {
         return this.trySetRes("setArtNumS",arguments);
      }
      
      public function setMouseState(param1:*, param2:Boolean = false) : AQGComponent
      {
         return this.trySetRes("setMouseState",arguments);
      }
      
      public function setEnabled(param1:*, param2:*, param3:String = null, param4:Boolean = false) : AQGComponent
      {
         return this.trySetRes("setEnabled",arguments);
      }
      
      public function setRotation(param1:*, param2:Number) : AQGComponent
      {
         return this.trySetRes("setRotation",arguments);
      }
      
      public function setAlpha(param1:*, param2:Number) : AQGComponent
      {
         return this.trySetRes("setAlpha",arguments);
      }
      
      public function setProperties(param1:*, param2:*) : AQGComponent
      {
         return this.trySetRes("setProperties",arguments);
      }
      
      public function setTips(param1:*, param2:String = null) : AQGComponent
      {
         return this.trySetRes("setTips",arguments);
      }
      
      public function setProgressBar(param1:*, param2:Number, param3:Number = -1) : AQGComponent
      {
         return this.trySetRes("setProgressBar",arguments);
      }
      
      public function setAnything(param1:*, param2:Object, param3:Array = null) : AQGComponent
      {
         return this.trySetRes("setAnything",arguments);
      }
      
      public function setTheChild(param1:*, param2:*) : AQGComponent
      {
         return this.trySetRes("setTheChild",arguments);
      }
      
      public function setByObj(param1:Object) : AQGComponent
      {
         return this.trySetRes("setByObj",arguments);
      }
      
      public function setGTextVar(param1:*, param2:String, param3:String) : AQGComponent
      {
         return this.trySetRes("setGTextVar",arguments);
      }
      
      override public function dispose() : void
      {
         var _loc1_:* = undefined;
         if(Boolean(this.isDisposed) || !this._isInited)
         {
            return;
         }
         if(this._clickHelper != null)
         {
            this._clickHelper.dispose();
            this._clickHelper = null;
         }
         if(this._binder != null)
         {
            this._binder.unBindAll();
            this._binder = null;
         }
         if(Boolean(this._strategies))
         {
            for each(_loc1_ in this._strategies)
            {
               _loc1_.dispose();
            }
            this._strategies.length = 0;
         }
         super.dispose();
         Loader.clearRes(this._url);
      }
      
      protected function initBaseComponents() : void
      {
         this._clickHelper = new ClickHelper(this.res);
         this._clickHelper.setStateButtonEnbale(false);
         this._binder = new EventBinder();
         this._setResPacker = new SetGResPacker(this.res);
         this._setResPacker.enabledThrowError = this._enabledThrowError;
         this._setResPacker.enabledSkipSelection = this._enabledSkipSelection;
         var _loc1_:Number = LoaderContainer.stageHeight / LoaderContainer.stageHeight;
         this.res.width = LoaderContainer.stageWidth / _loc1_;
         this.setDifference(this.res);
         this.initComponents();
      }
      
      private function setDifference(param1:GComponent) : void
      {
         var _loc4_:GComponent = null;
         var _loc2_:Controller = param1.getController("df");
         if(Boolean(_loc2_))
         {
            _loc2_.selectedIndex = 1;
         }
         var _loc3_:int = 0;
         while(_loc3_ < param1.numChildren)
         {
            _loc4_ = param1.getChildAt(_loc3_) as GComponent;
            if(Boolean(_loc4_))
            {
               this.setDifference(_loc4_);
            }
            _loc3_++;
         }
      }
      
      protected function initComponents() : void
      {
      }
      
      protected function setComponents(param1:uint = 0) : void
      {
         var _loc2_:int = 0;
         var _loc3_:* = undefined;
         if(this._tempArr != null)
         {
            _loc2_ = int(this._tempArr.length);
            for each(_loc3_ in this._tempArr)
            {
               (this[_loc3_[0]] as Function).apply(this,_loc3_[1]);
               if(this._tempArr.length > _loc2_)
               {
                  throw new Error("infinite loop! Method initComponents of AQGComponent subclass must have super.initComponents()!");
               }
            }
            this._tempArr = null;
         }
         if(this.match(param1,AQGComponent.OPT_SET_MATERIAL_TIPS))
         {
            this.setAddMaterialTips();
         }
         if(this.match(param1,AQGComponent.OPT_SET_CHALLENGE_INTERFACE))
         {
            this.setAddChallengeInterface();
         }
      }
      
      protected function setAddMaterialViews() : void
      {
         MaterialViewHelper.addSingleConainerMaterialsViews(this.res,true);
      }
      
      protected function setAddMaterialTips() : void
      {
         TipsHelper.addSingleConainerMaterialsTips(this.res,true);
      }
      
      protected function setAddChallengeInterface() : void
      {
         this.iHelper.challengeInterfacePack(this.res);
      }
      
      protected function addListeners() : void
      {
         this.addEventListener(Event.REMOVED_FROM_STAGE,this.onRemovedFromStage);
         this.addEventListener(Event.ADDED_TO_STAGE,this.onAddedToStage);
      }
      
      protected function initClickMap(param1:Object) : void
      {
      }
      
      protected function addClickFuncs(param1:uint = 4294967295) : void
      {
         this._defalutClickOptions = param1;
         if(this.match(param1,AQGComponent.OPT_REG_ARROW))
         {
            this.regClickFunc(/btnArrow_[a-zA-Z0-9]+/,ClickEffectHelper.onArrow);
         }
         if(this.match(param1,AQGComponent.OPT_REG_SERVICE))
         {
            this.regClickFunc(/btn(Get){0,1}Service(_[a-zA-Z0-9]+)+/,ClickEffectHelper.onGetService);
         }
         if(this.match(param1,AQGComponent.OPT_REG_CEVENT))
         {
            this.regClickFunc(/btnCEvent(_[a-zA-Z0-9]+)+/,ClickEffectHelper.onDispatchCommonEvent);
         }
         if(this.match(param1,AQGComponent.OPT_REG_SCENE))
         {
            this.regClickFunc(/btnScene_[a-zA-Z0-9]+/,ClickEffectHelper.onScene);
         }
         if(this.match(param1,AQGComponent.OPT_REG_NEW_ACT))
         {
            this.regClickFunc(/btnNewAct(_[a-zA-Z0-9]+)+/,ClickEffectHelper.onNewAct);
         }
         if(this.match(param1,AQGComponent.OPT_REG_PET_INFO))
         {
            this.regClickFunc(/btnPetInfo_[0-9]+/,ClickEffectHelper.onPetInfo);
         }
         if(this.displayObject.stage != null)
         {
            this.onAddedToStage(null);
         }
      }
      
      protected function removeListeners() : void
      {
         this.removeEventListener(Event.ADDED_TO_STAGE,this.onAddedToStage);
         this.removeEventListener(Event.REMOVED_FROM_STAGE,this.onRemovedFromStage);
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
         this._isInited = true;
      }
      
      protected function addToStage() : void
      {
         this.visible = true;
         this.afterAddToStage();
      }
      
      protected function afterAddToStage() : void
      {
      }
      
      protected function getChildEx(param1:*) : *
      {
         return this._setResPacker.getChild(param1);
      }
      
      protected function set enabledThrowError(param1:Boolean) : void
      {
         this._setResPacker.enabledThrowError = this._enabledThrowError = param1;
      }
      
      protected function get enabledThrowError() : Boolean
      {
         return this._enabledThrowError;
      }
      
      protected function set enabledSkipSelection(param1:Boolean) : void
      {
         this._setResPacker.enabledSkipSelection = this._enabledSkipSelection = param1;
      }
      
      protected function get enabledSkipSelection() : Boolean
      {
         return this._enabledSkipSelection;
      }
      
      protected function series(param1:*, ... rest) : AQGComponent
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
      
      protected function parallel(param1:*, ... rest) : AQGComponent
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
      
      protected function onLoaded() : void
      {
         Loading.close();
         var _loc1_:GObject = Loader.createObject(this._url[0],this._cls);
         if(_loc1_ == null)
         {
            throw new Error("Can not create GObject by url: " + this._url[0] + ", cls: " + this._cls);
         }
         this.onGetRes(_loc1_.asCom);
      }
      
      private function addArgumentsToTempArr(param1:String, param2:Array) : void
      {
         this._tempArr.push([param1,param2]);
      }
      
      protected function onGetRes(param1:GComponent) : void
      {
         this.visible = false;
         this.res = param1;
         this.addChild(param1);
         this.beforeInitPanel();
      }
      
      private function trySetRes(param1:String, param2:Array) : AQGComponent
      {
         if(Boolean(this._setResPacker))
         {
            (this._setResPacker[param1] as Function).apply(this,param2);
         }
         else
         {
            if(!this._isAQGComponent)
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
      }
      
      private function cancelDefaultClickFuncs(param1:uint) : void
      {
         if(this.match(param1,AQGComponent.OPT_REG_ARROW))
         {
            this._clickHelper.rmClickFunc(/btnArrow_[a-zA-Z0-9]+/);
         }
         if(this.match(param1,AQGComponent.OPT_REG_SERVICE))
         {
            this._clickHelper.rmClickFunc(/btn(Get){0,1}Service(_[a-zA-Z0-9]+)+/);
         }
         if(this.match(param1,AQGComponent.OPT_REG_CEVENT))
         {
            this._clickHelper.rmClickFunc(/btnCEvent(_[a-zA-Z0-9]+)+/);
         }
         if(this.match(param1,AQGComponent.OPT_REG_SCENE))
         {
            this._clickHelper.rmClickFunc(/btnScene_[a-zA-Z0-9]+/);
         }
         if(this.match(param1,AQGComponent.OPT_REG_NEW_ACT))
         {
            this._clickHelper.rmClickFunc(/btnNewAct(_[a-zA-Z0-9]+)+/);
         }
         if(this.match(param1,AQGComponent.OPT_REG_PET_INFO))
         {
            this._clickHelper.rmClickFunc(/btnPetInfo_[0-9]+/);
         }
      }
      
      private function match(param1:uint, param2:uint) : Boolean
      {
         return param1 == Number.MAX_VALUE || (param1 & param2) != 0;
      }
      
      private function parseClickMap() : void
      {
         var _loc1_:* = new Object();
         this.initClickMap(_loc1_);
         ClickMap.initS(this._clickHelper,_loc1_,this._setResPacker);
      }
   }
}

