// LATER: decompiled from the live library_common.swf (the 2014 copy is lost), taken by tools/gen_core.py, as a stub (its code needs what the 2014 client lacks).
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
      protected var _clickHelper:ClickHelper;
      protected var _setResPacker:SetGResPacker;
      protected var res:GComponent;
      protected var alignType:int = -1;
      protected var _fileOwnerName:String = "";
      protected var _bricks:Vector.<IAQPanelBrick>;
      public function AQGPanel(param1:*, param2:String = "", param3:Boolean = false, param4:Boolean = true)
      {
         super();
      }
      final protected function get domain() : CompactDomain
      {
         return null;
      }
      final protected function set domain(param1:CompactDomain) : void
      {
         
      }
      final protected function get domainC() : CompactDomain
      {
         return null;
      }
      final protected function get domainNullButH5() : ApplicationDomain
      {
         return null;
      }
      public function showForH5(param1:Boolean = false) : void
      {
         
      }
      public function show(param1:Number = NaN, param2:CompactDomain = null, param3:Boolean = false) : void
      {
         
      }
      protected function needDelayDisposeDomain() : Boolean
      {
         return false;
      }
      public function close() : void
      {
         
      }
      public function addStrategy(param1:DialogStrategy) : AQGPanel
      {
         return null;
      }
      public function regClickFunc(param1:*, param2:Function, param3:Boolean = false, param4:Array = null, param5:* = null) : AQGPanel
      {
         return null;
      }
      public function setText(param1:*, param2:*) : AQGPanel
      {
         return null;
      }
      public function setVisible(param1:*, param2:Boolean = false) : AQGPanel
      {
         return null;
      }
      public function setVisibleIfDebug(param1:*) : AQGPanel
      {
         return null;
      }
      public function setFrame(param1:*, param2:*) : AQGPanel
      {
         return null;
      }
      public function setArtNum(param1:*, param2:Number, param3:Boolean = false, param4:Boolean = false) : AQGPanel
      {
         return null;
      }
      public function setArtNumS(param1:*, param2:Number) : AQGPanel
      {
         return null;
      }
      public function setMouseState(param1:*, param2:Boolean = false) : AQGPanel
      {
         return null;
      }
      public function setEnabled(param1:*, param2:*, param3:String = null, param4:Boolean = false) : AQGPanel
      {
         return null;
      }
      public function setRotation(param1:*, param2:Number) : AQGPanel
      {
         return null;
      }
      public function setAlpha(param1:*, param2:Number) : AQGPanel
      {
         return null;
      }
      public function setProperties(param1:*, param2:*) : AQGPanel
      {
         return null;
      }
      public function setTips(param1:*, param2:String = null) : AQGPanel
      {
         return null;
      }
      public function setComplexTips(param1:*, param2:String = null, param3:String = null) : AQGPanel
      {
         return null;
      }
      public function setProgressBar(param1:*, param2:Number, param3:Number = -1) : AQGPanel
      {
         return null;
      }
      public function setUnevenProgressBar(param1:*, param2:int, param3:Array, param4:Array) : AQGPanel
      {
         return null;
      }
      public function setAnything(param1:*, param2:Object, param3:Array = null) : AQGPanel
      {
         return null;
      }
      public function setTheChild(param1:*, param2:*) : AQGPanel
      {
         return null;
      }
      public function setByObj(param1:Object) : AQGPanel
      {
         return null;
      }
      public function setGTextVar(param1:*, param2:String, param3:String) : AQGPanel
      {
         return null;
      }
      public function setGTextVarByObj(param1:*, param2:Object) : AQGPanel
      {
         return null;
      }
      public function then(param1:Function) : AQGPanel
      {
         return null;
      }
      public function dispose() : void
      {
         
      }
      protected function initBaseComponents() : void
      {
         
      }
      protected function initComponents() : void
      {
         
      }
      protected function setComponents(param1:uint = 0) : void
      {
         
      }
      protected function setAddMaterialViews() : void
      {
         
      }
      protected function setAddMaterialTips() : void
      {
         
      }
      protected function setAddChallengeInterface() : void
      {
         
      }
      protected function addListeners() : void
      {
         
      }
      protected function initClickMap(param1:Object) : void
      {
         
      }
      protected function addClickFuncs(param1:uint = 4294967295) : void
      {
         
      }
      protected function removeListeners() : void
      {
         
      }
      protected function releaseResource() : void
      {
         
      }
      protected function beforeInitPanel() : void
      {
         
      }
      protected function beforeAddToStage() : void
      {
         
      }
      protected function initPanel() : void
      {
         
      }
      protected function addToStage() : void
      {
         
      }
      public function bringToFront() : void
      {
         
      }
      protected function applyThen() : void
      {
         
      }
      protected function playAppearAnim() : void
      {
         
      }
      protected function afterAddToStage() : void
      {
         
      }
      protected function onClickClose() : void
      {
         
      }
      protected function getChildEx(param1:*) : *
      {
         return null;
      }
      protected function set enabledThrowError(param1:Boolean) : void
      {
         
      }
      protected function get enabledThrowError() : Boolean
      {
         return false;
      }
      protected function set enabledSkipSelection(param1:Boolean) : void
      {
         
      }
      protected function get enabledSkipSelection() : Boolean
      {
         return false;
      }
      protected function series(param1:*, ... rest) : AQGPanel
      {
         return null;
      }
      protected function parallel(param1:*, ... rest) : AQGPanel
      {
         return null;
      }
      final protected function bind(param1:IEventDispatcher, param2:String, param3:Function) : void
      {
         
      }
      final protected function get iHelper() : IInteractHelper
      {
         return null;
      }
      final protected function get tHelper() : ITaskHelper
      {
         return null;
      }
      protected function trySetRes(param1:String, param2:Array) : AQGPanel
      {
         return null;
      }
      internal function get defalutClickOptions() : uint
      {
         return 0;
      }
      final protected function set errorPreprocessor(param1:Function) : void
      {
         
      }
      final protected function markAsResourceAnchor() : void
      {
         
      }
      final public function regResourceCleanFunc(param1:Function) : void
      {
         
      }
      protected function buildBrickWall() : void
      {
         
      }
      protected function addBrick(param1:IAQPanelBrick) : void
      {
         
      }
      protected function updateBricks() : void
      {
         
      }
      protected function addAssociationOfTipsWithClickableObj(param1:GObject, param2:GObject, param3:String = null, param4:String = null) : void
      {
         
      }
      public function get setResPacker() : SetGResPacker
      {
         return null;
      }
   }
}
