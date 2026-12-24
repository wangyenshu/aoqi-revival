// LATER: decompiled from the live library_common.swf (the 2014 copy is lost), taken by tools/gen_core.py.
// REVIVAL: patched (tools/data/core-patches.json): the live panels scale themselves from the live design size (LoaderContainer.designWidth, designHeight: 1136×640) to the stage; the 2014 loader has neither, and its stage is the design (960×560).
package mmo.common.aoqi.core
{
   import com.fairygui.Controller;
   import com.fairygui.GComponent;
   import com.fairygui.GObject;
   import flash.events.Event;
   import flash.events.IEventDispatcher;
   import flash.events.MouseEvent;
   import flash.system.ApplicationDomain;
   import flash.utils.getQualifiedClassName;
   import mmo.common.AlignType;
   import mmo.common.EventBinder;
   import mmo.common.Loading;
   import mmo.common.aoqi.core.brick.IAQPanelBrick;
   import mmo.common.aoqi.helper.BasePanelChecker;
   import mmo.common.aoqi.helper.ClickEffectHelper;
   import mmo.common.aoqi.helper.MaterialViewHelper;
   import mmo.common.aoqi.packer.SetGResPacker;
   import mmo.common.dialog.common.strategy.DialogStrategy;
   import mmo.common.utils.dt.ClickMap;
   import mmo.common.utils.panel.helper.ClickHelper;
   import mmo.common.utils.panel.modaldialog.ModalDialogManager;
   import mmo.common.utils.tips.TipsHelper;
   import mmo.interfaces.ServiceContainer;
   import mmo.interfaces.battle.service.BattleServiceEvent;
   import mmo.interfaces.battle.service.IBattleService;
   import mmo.interfaces.interacthelper.IInteractHelper;
   import mmo.interfaces.pet.data.IPetCV;
   import mmo.interfaces.pet.data.IPetDictionaryDataService;
   import mmo.interfaces.task.ITaskHelper;
   import mmo.loader.CompactDomain;
   import mmo.loader.Loader;
   import mmo.loader.LoaderContainer;
   import mmo.loader.SceneDomain;
   import mmo.play.globalfunctions.forSvc;
   
   public class AQGPanel extends GComponent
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
      
      protected static const OPT_REG_SKIN_EFFECT:uint = 128;
      
      protected static const OPT_REG_PET_CV:uint = 256;
      
      private var _url:Array;
      
      private var _cls:String;
      
      protected var _clickHelper:ClickHelper;
      
      protected var _setResPacker:SetGResPacker;
      
      private var _strategies:Vector.<DialogStrategy> = new Vector.<DialogStrategy>();
      
      private var _binder:EventBinder;
      
      private var _tempArr:Array = [];
      
      private var _isAQGPanel:Boolean;
      
      private var _enabledThrowError:Boolean;
      
      private var _enabledSkipSelection:Boolean;
      
      private var _isInited:Boolean;
      
      private var _then:Function;
      
      protected var res:GComponent;
      
      private var _petCV:IPetCV;
      
      protected var alignType:int = -1;
      
      private var _initX:Number = 0;
      
      private var _initY:Number = 0;
      
      private var _defalutClickOptions:uint;
      
      private var _domainC:CompactDomain = null;
      
      private var _resourceAnchor:Boolean = false;
      
      private var _resourceCleanFunc:Function = null;
      
      private var _fightBegun:Boolean = false;
      
      protected var _fileOwnerName:String = "";
      
      protected var _bricks:Vector.<IAQPanelBrick> = new Vector.<IAQPanelBrick>();
      
      private var _associationsOfTipsWithClickableObj:Array = null;
      
      public function AQGPanel(param1:*, param2:String = "", param3:Boolean = false, param4:Boolean = true)
      {
         var _loc5_:* = undefined;
         super();
         this._isAQGPanel = getQualifiedClassName(this) == "mmo.common.aoqi.core::AQGPanel";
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
            this._fileOwnerName = this._url[0];
         }
      }
      
      final protected function get domain() : CompactDomain
      {
         return this._domainC;
      }
      
      final protected function set domain(param1:CompactDomain) : void
      {
         this._domainC = param1;
      }
      
      final protected function get domainC() : CompactDomain
      {
         return this._domainC;
      }
      
      final protected function get domainNullButH5() : ApplicationDomain
      {
         return null;
      }
      
      public function showForH5(param1:Boolean = false) : void
      {
         this.show();
      }
      
      public function show(param1:Number = NaN, param2:CompactDomain = null, param3:Boolean = false) : void
      {
         var _loc4_:GComponent = null;
         if(!isNaN(param1))
         {
            this.alignType = param1;
         }
         if(Boolean(this.res) && !this.res.isDisposed)
         {
            if(param2 == null)
            {
               param2 = SceneDomain.domain;
            }
            this._domainC = param2;
            this.onGetRes(this.res);
            return;
         }
         if(this.isDisposed)
         {
            this.createDisplayObject();
            this.setScale(1,1);
         }
         if(param2 == null)
         {
            param2 = SceneDomain.instance.getActAutoDomain(this._cls,this._url,true,this.needDelayDisposeDomain(),this._fileOwnerName);
         }
         else
         {
            SceneDomain.instance.checkAddOwnerByDomainC(param2,this._fileOwnerName);
         }
         this._domainC = param2;
         if(param2.checkHasDefinition(this._cls,this._url))
         {
            _loc4_ = param2.newObj(this._cls,this._fileOwnerName);
            if(_loc4_ == null)
            {
               Loading.show();
               Loader.load(this._url,this.onLoaded,null,null,param2);
            }
            else
            {
               this.onGetRes(_loc4_);
            }
         }
         else
         {
            Loading.show();
            Loader.load(this._url,this.onLoaded,null,null,param2);
         }
      }
      
      protected function needDelayDisposeDomain() : Boolean
      {
         return false;
      }
      
      public function close() : void
      {
         ModalDialogManager.getInstance().removeModalDialog(this);
      }
      
      public function addStrategy(param1:DialogStrategy) : AQGPanel
      {
         if(Boolean(this.res))
         {
            this._strategies.push(param1);
            param1.init(this.res);
         }
         else
         {
            if(!this._isAQGPanel)
            {
               throw new Error("addStrategy can\'t be called outside!");
            }
            this.addArgumentsToTempArr("addStrategy",arguments);
         }
         return this;
      }
      
      public function regClickFunc(param1:*, param2:Function, param3:Boolean = false, param4:Array = null, param5:* = null) : AQGPanel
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
            if(!this._isAQGPanel)
            {
               throw new Error("regClickFunc can\'t be called outside!");
            }
            this.addArgumentsToTempArr("regClickFunc",arguments);
         }
         return this;
      }
      
      public function setText(param1:*, param2:*) : AQGPanel
      {
         return this.trySetRes("setText",arguments);
      }
      
      public function setVisible(param1:*, param2:Boolean = false) : AQGPanel
      {
         return this.trySetRes("setVisible",arguments);
      }
      
      public function setVisibleIfDebug(param1:*) : AQGPanel
      {
         return this.trySetRes("setVisibleIfDebug",arguments);
      }
      
      public function setFrame(param1:*, param2:*) : AQGPanel
      {
         return this.trySetRes("setFrame",arguments);
      }
      
      public function setArtNum(param1:*, param2:Number, param3:Boolean = false, param4:Boolean = false) : AQGPanel
      {
         return this.trySetRes("setArtNum",arguments);
      }
      
      public function setArtNumS(param1:*, param2:Number) : AQGPanel
      {
         return this.trySetRes("setArtNumS",arguments);
      }
      
      public function setMouseState(param1:*, param2:Boolean = false) : AQGPanel
      {
         return this.trySetRes("setMouseState",arguments);
      }
      
      public function setEnabled(param1:*, param2:*, param3:String = null, param4:Boolean = false) : AQGPanel
      {
         return this.trySetRes("setEnabled",arguments);
      }
      
      public function setRotation(param1:*, param2:Number) : AQGPanel
      {
         return this.trySetRes("setRotation",arguments);
      }
      
      public function setAlpha(param1:*, param2:Number) : AQGPanel
      {
         return this.trySetRes("setAlpha",arguments);
      }
      
      public function setProperties(param1:*, param2:*) : AQGPanel
      {
         return this.trySetRes("setProperties",arguments);
      }
      
      public function setTips(param1:*, param2:String = null) : AQGPanel
      {
         return this.trySetRes("setTips",arguments);
      }
      
      public function setComplexTips(param1:*, param2:String = null, param3:String = null) : AQGPanel
      {
         if(param3 == null)
         {
            return this.trySetRes("setTips",[param1,param2]);
         }
         var _loc4_:Object = {
            "content":param2,
            "title":param3
         };
         return this.trySetRes("setTips",[param1,_loc4_]);
      }
      
      public function setProgressBar(param1:*, param2:Number, param3:Number = -1) : AQGPanel
      {
         return this.trySetRes("setProgressBar",arguments);
      }
      
      public function setUnevenProgressBar(param1:*, param2:int, param3:Array, param4:Array) : AQGPanel
      {
         return this.trySetRes("setUnevenProgressBar",arguments);
      }
      
      public function setAnything(param1:*, param2:Object, param3:Array = null) : AQGPanel
      {
         return this.trySetRes("setAnything",arguments);
      }
      
      public function setTheChild(param1:*, param2:*) : AQGPanel
      {
         return this.trySetRes("setTheChild",arguments);
      }
      
      public function setByObj(param1:Object) : AQGPanel
      {
         return this.trySetRes("setByObj",arguments);
      }
      
      public function setGTextVar(param1:*, param2:String, param3:String) : AQGPanel
      {
         return this.trySetRes("setGTextVar",arguments);
      }
      
      public function setGTextVarByObj(param1:*, param2:Object) : AQGPanel
      {
         return this.trySetRes("setGTextVarByObj",arguments);
      }
      
      public function then(param1:Function) : AQGPanel
      {
         this._then = param1;
         return this;
      }
      
      override public function dispose() : void
      {
         var _loc1_:* = undefined;
         var _loc2_:* = undefined;
         if(Boolean(this.isDisposed) || !this._isInited)
         {
            return;
         }
         if(this._petCV != null)
         {
            this._petCV.stop();
            this._petCV = null;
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
         for each(_loc1_ in this._strategies)
         {
            _loc1_.dispose();
         }
         this._strategies.length = 0;
         super.dispose();
         if(this._resourceAnchor && !this._fightBegun)
         {
            this.releaseResource();
         }
         this._fightBegun = false;
         for each(_loc2_ in this._bricks)
         {
            this._bricks.shift();
         }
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
         this.setScale(_loc1_,_loc1_);
         var _loc2_:Number = LoaderContainer.stageWidth / _loc1_;
         var _loc3_:Number = 1;
         if(this.res.width > _loc2_)
         {
            _loc3_ = this.res.width / _loc2_;
            this.res.width = _loc2_;
         }
         if(this.alignType == AlignType.MIDDLE_CENTER)
         {
            this._initX = (LoaderContainer.stageWidth - this.res.width * _loc1_ * _loc3_) / 2 / _loc1_;
            this._initY = (LoaderContainer.stageHeight - this.res.height * _loc1_) / 2 / _loc1_;
         }
         this.setDifference(this.res);
         this.buildBrickWall();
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
                  throw new Error("infinite loop! Method initComponents of AQGPanel subclass must have super.initComponents()!");
               }
            }
            this._tempArr = null;
         }
         if(this.match(param1,AQGPanel.OPT_SET_MATERIAL_TIPS))
         {
            this.setAddMaterialTips();
         }
         if(this.match(param1,AQGPanel.OPT_SET_CHALLENGE_INTERFACE))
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
         this.addEventListener(Event.ADDED_TO_STAGE,this.onAddedToStage);
         this.addEventListener(Event.REMOVED_FROM_STAGE,this.onRemovedFromStage);
      }
      
      protected function initClickMap(param1:Object) : void
      {
      }
      
      protected function addClickFuncs(param1:uint = 4294967295) : void
      {
         this._defalutClickOptions = param1;
         this.regClickFunc("btnClose",this.onClickClose);
         this.regClickFunc("btnCloseTop",this.onClickClose);
         if(this.match(param1,AQGPanel.OPT_REG_ARROW))
         {
            this.regClickFunc(/btnArrow_[a-zA-Z0-9]+/,ClickEffectHelper.onArrow);
         }
         if(this.match(param1,AQGPanel.OPT_REG_SERVICE))
         {
            this.regClickFunc(/btn(Get){0,1}Service(_[a-zA-Z0-9]+)+/,ClickEffectHelper.onGetService);
         }
         if(this.match(param1,AQGPanel.OPT_REG_CEVENT))
         {
            this.regClickFunc(/btnCEvent(_[a-zA-Z0-9]+)+/,ClickEffectHelper.onDispatchCommonEvent);
         }
         if(this.match(param1,AQGPanel.OPT_REG_SCENE))
         {
            this.regClickFunc(/btnScene_[a-zA-Z0-9]+/,ClickEffectHelper.onScene);
         }
         if(this.match(param1,AQGPanel.OPT_REG_NEW_ACT))
         {
            this.regClickFunc(/btnNewAct(_[a-zA-Z0-9]+)+/,ClickEffectHelper.onNewAct);
         }
         if(this.match(param1,AQGPanel.OPT_REG_PET_INFO))
         {
            this.regClickFunc(/btnPetInfo_[0-9]+/,ClickEffectHelper.onPetInfo);
         }
         if(this.match(param1,AQGPanel.OPT_REG_Challenge_Strategies))
         {
            this.regClickFunc(/btnChallengeStrategies_[0-9]+/,ClickEffectHelper.onChallengeStrategies);
         }
         if(this.match(param1,AQGPanel.OPT_REG_SKIN_EFFECT))
         {
            this.regClickFunc(/btnSkinEffectWithRaceId_[0-9]+/,ClickEffectHelper.onShowSkinEffect);
         }
         if(this.match(param1,AQGPanel.OPT_REG_PET_CV))
         {
            this.regClickFunc(/btnPetCVWithRaceId_[0-9]+/,this.onPlayPetCV);
         }
      }
      
      protected function removeListeners() : void
      {
         this.removeEventListener(Event.REMOVED_FROM_STAGE,this.onRemovedFromStage);
         this.removeEventListener(Event.ADDED_TO_STAGE,this.onAddedToStage);
      }
      
      protected function releaseResource() : void
      {
         if(this._resourceCleanFunc != null)
         {
            this._resourceCleanFunc.call(null);
         }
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
         var associations:Array = null;
         ModalDialogManager.getInstance().addModalDialogWithChangLayer(this,AlignType.NONE);
         this.res.x = this._initX;
         this.res.y = this._initY;
         this.afterAddToStage();
         this.applyThen();
         this.playAppearAnim();
         if(this._resourceAnchor)
         {
            this._binder.bind(forSvc(IBattleService),BattleServiceEvent.ON_START_FIGHT,function(param1:BattleServiceEvent):*
            {
               _fightBegun = true;
            });
         }
         if(this._associationsOfTipsWithClickableObj != null)
         {
            associations = this._associationsOfTipsWithClickableObj;
            this.bind(this.res.displayObject.stage,MouseEvent.MOUSE_MOVE,function(param1:MouseEvent):*
            {
               var _loc3_:GObject = null;
               var _loc4_:GObject = null;
               var _loc2_:int = 0;
               while(_loc2_ < associations.length)
               {
                  _loc3_ = associations[_loc2_]["trigger"];
                  _loc4_ = associations[_loc2_]["tips"];
                  if(_loc4_.visible)
                  {
                     if(_loc4_.displayObject.hitTestPoint(param1.stageX,param1.stageY))
                     {
                        return;
                     }
                  }
                  if(_loc3_.displayObject.hitTestPoint(param1.stageX,param1.stageY,true))
                  {
                     if(!_loc4_.visible)
                     {
                        _loc4_.x = getTipsX(associations[_loc2_]);
                        _loc4_.y = getTipsY(associations[_loc2_]);
                        _loc4_.visible = true;
                     }
                     return;
                  }
                  if(_loc4_.visible)
                  {
                     _loc4_.visible = false;
                  }
                  _loc2_++;
               }
            });
         }
      }
      
      public function bringToFront() : void
      {
         ModalDialogManager.getInstance().bringToFront(this);
      }
      
      protected function applyThen() : void
      {
         if(Boolean(this._then))
         {
            if(this._then.length == 1)
            {
               this._then(this);
               this._then = null;
            }
            else
            {
               this._then();
               this._then = null;
            }
         }
      }
      
      protected function playAppearAnim() : void
      {
         var _loc1_:Controller = this.res.getController("$appear");
         if(Boolean(_loc1_))
         {
            _loc1_.selectedIndex = 1;
            _loc1_.selectedIndex = 0;
            _loc1_.runActions();
         }
      }
      
      protected function afterAddToStage() : void
      {
      }
      
      protected function onClickClose() : void
      {
         this.close();
      }
      
      private function onPlayPetCV(param1:String) : void
      {
         var raceId:int = 0;
         var targetName:String = param1;
         raceId = parseInt(targetName.split("_")[1]);
         if(raceId <= 0)
         {
            return;
         }
         if(this._petCV != null)
         {
            this._petCV.stop();
            this._petCV = null;
         }
         forSvc(IPetDictionaryDataService,function(param1:IPetDictionaryDataService):void
         {
            _petCV = param1.getPetCV(raceId);
            _petCV.play(-1);
         });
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
      
      protected function series(param1:*, ... rest) : AQGPanel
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
      
      protected function parallel(param1:*, ... rest) : AQGPanel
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
      
      private function onLoaded() : void
      {
         Loading.close();
         var _loc1_:GObject = Loader.createObject(this._fileOwnerName,this._cls);
         if(_loc1_ == null)
         {
            throw new Error("Can not create GObject by url: " + this._fileOwnerName + ", cls: " + this._cls);
         }
         this.onGetRes(_loc1_.asCom);
      }
      
      private function addArgumentsToTempArr(param1:String, param2:Array) : void
      {
         this._tempArr.push([param1,param2]);
      }
      
      private function onGetRes(param1:GComponent) : void
      {
         this.res = param1;
         this.addChild(param1);
         this.beforeInitPanel();
      }
      
      protected function trySetRes(param1:String, param2:Array) : AQGPanel
      {
         if(Boolean(this._setResPacker))
         {
            (this._setResPacker[param1] as Function).apply(this,param2);
         }
         else
         {
            if(!this._isAQGPanel)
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
         if(this.match(param1,AQGPanel.OPT_REG_ARROW))
         {
            this._clickHelper.rmClickFunc(/btnArrow_[a-zA-Z0-9]+/);
         }
         if(this.match(param1,AQGPanel.OPT_REG_SERVICE))
         {
            this._clickHelper.rmClickFunc(/btn(Get){0,1}Service(_[a-zA-Z0-9]+)+/);
         }
         if(this.match(param1,AQGPanel.OPT_REG_CEVENT))
         {
            this._clickHelper.rmClickFunc(/btnCEvent(_[a-zA-Z0-9]+)+/);
         }
         if(this.match(param1,AQGPanel.OPT_REG_SCENE))
         {
            this._clickHelper.rmClickFunc(/btnScene_[a-zA-Z0-9]+/);
         }
         if(this.match(param1,AQGPanel.OPT_REG_NEW_ACT))
         {
            this._clickHelper.rmClickFunc(/btnNewAct(_[a-zA-Z0-9]+)+/);
         }
         if(this.match(param1,AQGPanel.OPT_REG_PET_INFO))
         {
            this._clickHelper.rmClickFunc(/btnPetInfo_[0-9]+/);
         }
         if(this.match(param1,AQGPanel.OPT_REG_Challenge_Strategies))
         {
            this._clickHelper.rmClickFunc(/btnChallengeStrategies_[0-9]+/);
         }
         if(this.match(param1,AQGPanel.OPT_REG_SKIN_EFFECT))
         {
            this._clickHelper.rmClickFunc(/btnSkinEffectWithRaceId_[0-9]+/);
         }
         if(this.match(param1,AQGPanel.OPT_REG_PET_CV))
         {
            this._clickHelper.rmClickFunc(/btnPetCVWithRaceId_[0-9]+/);
         }
      }
      
      internal function get defalutClickOptions() : uint
      {
         return this._defalutClickOptions;
      }
      
      private function match(param1:uint, param2:uint) : Boolean
      {
         return param1 == Number.MAX_VALUE || (param1 & param2) != 0;
      }
      
      private function parseClickMap() : void
      {
         var clickMap:* = undefined;
         clickMap = new Object();
         this._bricks.forEach(function(param1:IAQPanelBrick, ... rest):void
         {
            param1.initClickMap(clickMap);
         });
         this.initClickMap(clickMap);
         ClickMap.initS(this._clickHelper,clickMap,this._setResPacker);
      }
      
      final protected function set errorPreprocessor(param1:Function) : void
      {
         this._setResPacker.errorPreprocessor = param1;
      }
      
      final protected function markAsResourceAnchor() : void
      {
         this._resourceAnchor = true;
      }
      
      final public function regResourceCleanFunc(param1:Function) : void
      {
         if(this._resourceAnchor)
         {
            this._resourceCleanFunc = param1;
         }
      }
      
      protected function buildBrickWall() : void
      {
      }
      
      protected function addBrick(param1:IAQPanelBrick) : void
      {
         param1.setPacker(this._setResPacker);
         param1.doInit();
         this._bricks.push(param1);
      }
      
      protected function updateBricks() : void
      {
         this._bricks.forEach(function(param1:IAQPanelBrick, ... rest):void
         {
            param1.doUpdate();
         });
      }
      
      protected function addAssociationOfTipsWithClickableObj(param1:GObject, param2:GObject, param3:String = null, param4:String = null) : void
      {
         if(this._associationsOfTipsWithClickableObj == null)
         {
            this._associationsOfTipsWithClickableObj = [];
         }
         this._associationsOfTipsWithClickableObj.push({
            "trigger":param1,
            "tips":param2,
            "triggerPos":param3,
            "tipsPos":param4
         });
      }
      
      private function getTipsX(param1:Object) : Number
      {
         var _loc8_:String = null;
         var _loc2_:GObject = param1["trigger"];
         var _loc3_:GObject = param1["tips"];
         var _loc4_:String = param1["triggerPos"];
         var _loc5_:String = param1["tipsPos"];
         var _loc6_:Number = 2;
         var _loc7_:Number = 0;
         if(_loc4_ != null)
         {
            if(_loc4_.indexOf(",") != -1)
            {
               _loc6_ = parseFloat(_loc4_.split(",")[0]);
            }
            else if(_loc4_.indexOf("-") != -1)
            {
               _loc8_ = _loc4_.split("-")[0];
               switch(_loc8_)
               {
                  case "middle":
                     _loc6_ = _loc2_.width / 2;
                     break;
                  case "right":
                     _loc6_ = _loc2_.width - 2;
               }
            }
         }
         if(_loc5_ != null)
         {
            if(_loc5_.indexOf(",") != -1)
            {
               _loc7_ = parseFloat(_loc5_.split(",")[0]);
            }
            else if(_loc5_.indexOf("-") != -1)
            {
               _loc8_ = _loc5_.split("-")[0];
               switch(_loc8_)
               {
                  case "middle":
                     _loc7_ = _loc3_.width / 2;
                     break;
                  case "right":
                     _loc7_ = Number(_loc3_.width);
               }
            }
         }
         return _loc2_.x + _loc6_ - _loc7_;
      }
      
      private function getTipsY(param1:Object) : Number
      {
         var _loc8_:String = null;
         var _loc2_:GObject = param1["trigger"];
         var _loc3_:GObject = param1["tips"];
         var _loc4_:String = param1["triggerPos"];
         var _loc5_:String = param1["tipsPos"];
         var _loc6_:Number = 2;
         var _loc7_:Number = 0;
         if(_loc4_ != null)
         {
            if(_loc4_.indexOf(",") != -1)
            {
               _loc6_ = parseFloat(_loc4_.split(",")[1]);
            }
            else if(_loc4_.indexOf("-") != -1)
            {
               _loc8_ = _loc4_.split("-")[1];
               switch(_loc8_)
               {
                  case "center":
                     _loc6_ = _loc2_.height / 2;
                     break;
                  case "bottom":
                     _loc6_ = _loc2_.height - 2;
               }
            }
         }
         if(_loc5_ != null)
         {
            if(_loc5_.indexOf(",") != -1)
            {
               _loc7_ = parseFloat(_loc5_.split(",")[1]);
            }
            else if(_loc5_.indexOf("-") != -1)
            {
               _loc8_ = _loc5_.split("-")[1];
               switch(_loc8_)
               {
                  case "center":
                     _loc7_ = _loc3_.height / 2;
                     break;
                  case "bottom":
                     _loc7_ = Number(_loc3_.height);
               }
            }
         }
         return _loc2_.y + _loc6_ - _loc7_;
      }
      
      public function get setResPacker() : SetGResPacker
      {
         return this._setResPacker;
      }
   }
}

