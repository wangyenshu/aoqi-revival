// LATER: decompiled from the live play.swf (the 2014 copy is lost), taken by tools/gen_core.py, as a stub (its code needs what the 2014 client lacks).
package mmo.play.xpanel
{
   import flash.display.Bitmap;
   import flash.display.BitmapData;
   import flash.display.DisplayObject;
   import flash.display.DisplayObjectContainer;
   import flash.display.InteractiveObject;
   import flash.display.MovieClip;
   import flash.display.SimpleButton;
   import flash.display.Sprite;
   import flash.events.IEventDispatcher;
   import flash.geom.Matrix;
   import flash.net.URLRequest;
   import flash.net.navigateToURL;
   import flash.text.TextField;
   import mmo.common.DisplayUtil;
   import mmo.common.EventBinder;
   import mmo.common.McDigitHelper;
   import mmo.common.ProgressFullSprite;
   import mmo.common.aoqi.packer.SetResPacker;
   import mmo.common.eventdispatcher.CommonEvent;
   import mmo.common.eventdispatcher.CommonEventDispatcher;
   import mmo.common.utils.panel.helper.ClickHelper;
   import mmo.common.utils.panel.modaldialog.ModalDialogManager;
   import mmo.common.utils.tips.TipsHelper;
   import mmo.common.utils.tips.TipsManager;
   import mmo.interfaces.ICacheablePanel;
   import mmo.interfaces.IService;
   import mmo.interfaces.ServiceContainer;
   import mmo.interfaces.interacthelper.IInteractHelper;
   import mmo.interfaces.newactivity.INewActivityService;
   import mmo.play.dialog.InteractDialogBase;
   import mmo.play.scene.SceneManager;
   import mmo.region.Translator;

   public class XPanel extends InteractDialogBase implements ICacheablePanel
   {
      protected static const OPT_REG_ARROW:uint = 1;
      protected static const OPT_REG_SERVICE:uint = 2;
      protected static const OPT_REG_CEVENT:uint = 4;
      protected static const OPT_REG_SCENE:uint = 8;
      protected static const OPT_REG_NEW_ACT:uint = 16;
      protected static const OPT_REG_CHALLENGE_INTERFACE:uint = 32;
      protected static const OPT_REG_JUMP_URL:uint = 64;
      protected static const OPT_DO_NOT_ADD_RES_TO_THIS:uint = 536870912;
      protected static const OPT_ATTACH_RES_TO_BINDER:uint = 1073741824;
      protected static const OPT_MATERIAL_TIPS:uint = 2147483648;
      public function XPanel(param1:String, param2:String, param3:uint = 0)
      {
         super(param1,param2);
      }
      protected static function excuteAsClick(param1:uint, param2:String) : void
      {
         
      }
      protected static function executeAsClick(param1:uint, param2:String) : void
      {
         
      }
      protected static function executeAsClickAuto(param1:String) : void
      {
         
      }
      public function showFromCache() : void
      {
         
      }
      override protected function initComponent(param1:MovieClip) : void
      {
         
      }
      override protected function initClickHelper() : void
      {
         
      }
      protected function initClickMap(param1:Object) : void
      {
         
      }
      override protected function addLisenters() : void
      {
         
      }
      override protected function removeLisenters() : void
      {
         
      }
      protected function getSpecRoot() : MovieClip
      {
         return null;
      }
      final protected function bind(param1:IEventDispatcher, param2:String, param3:Function) : void
      {
         
      }
      final protected function setOptions(param1:uint, param2:Boolean = true) : void
      {
         
      }
      final protected function setAnything(param1:Object, ... rest) : void
      {
         
      }
      final protected function setAnything1(param1:Function, param2:Array, ... rest) : void
      {
         
      }
      final protected function setAlpha(param1:Number, ... rest) : void
      {
         
      }
      final protected function setRotation(param1:Number, ... rest) : void
      {
         
      }
      final protected function setText(param1:Object, ... rest) : void
      {
         
      }
      final protected function setTextNT(param1:Object, ... rest) : void
      {
         
      }
      final protected function setHtmlText(param1:String, ... rest) : void
      {
         
      }
      final protected function setHtmlTextNT(param1:String, ... rest) : void
      {
         
      }
      final protected function setHyperLinkText(param1:String, param2:String, ... rest) : void
      {
         
      }
      final protected function setHyperLinkTextNT(param1:String, param2:String, ... rest) : void
      {
         
      }
      final protected function setButtonMode(param1:Boolean, ... rest) : void
      {
         
      }
      final protected function setButtonEnabled(param1:Object, ... rest) : void
      {
         
      }
      final protected function setButtonContainerEnabled(param1:Object, ... rest) : void
      {
         
      }
      final protected function setMcDigit(param1:Number, ... rest) : void
      {
         
      }
      final protected function setVisible(param1:Boolean, ... rest) : void
      {
         
      }
      final protected function setFrame(param1:Object, ... rest) : void
      {
         
      }
      final protected function setPlaying(param1:Boolean, ... rest) : void
      {
         
      }
      final protected function setLocation(param1:Number, param2:Number, ... rest) : void
      {
         
      }
      final protected function setLocationX(param1:Object, ... rest) : void
      {
         
      }
      final protected function setLocationBy(param1:Object, param2:Object, ... rest) : void
      {
         
      }
      final protected function setScale(param1:Number, param2:Number, ... rest) : void
      {
         
      }
      final protected function setScaleX(param1:Object, ... rest) : void
      {
         
      }
      final protected function setMouseEnabled(param1:Boolean, param2:Boolean, ... rest) : void
      {
         
      }
      final protected function setTheChild(param1:Object, ... rest) : void
      {
         
      }
      final protected function setAsBitmap(... rest) : void
      {
         
      }
      final protected function setTipsFromFrameLabel(... rest) : void
      {
         
      }
      protected function lockOperation() : void
      {
         
      }
      protected function unlockOperation() : void
      {
         
      }
      final protected function findViewCombo(... rest) : *
      {
         return null;
      }
      final protected function findViews(param1:String, param2:int, ... rest) : *
      {
         return null;
      }
   }
}
