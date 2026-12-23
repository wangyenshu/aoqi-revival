// LATER: decompiled from the live library_common.swf (the 2014 copy is lost), taken by tools/gen_core.py, as a stub (its code needs what the 2014 client lacks).
package mmo.common.helper
{
   import com.fairygui.GComponent;
   import com.fairygui.GMovieClip;
   import com.fairygui.GObject;
   import com.greensock.TweenLite;
   import com.greensock.easing.Linear;
   import flash.display.DisplayObjectContainer;
   import flash.display.FrameLabel;
   import flash.display.MovieClip;
   import flash.display.Sprite;
   import flash.errors.IOError;
   import flash.events.IOErrorEvent;
   import flash.system.ApplicationDomain;
   import flash.utils.setTimeout;
   import mmo.common.AlignType;
   import mmo.common.ProgressFullSprite;
   import mmo.common.aoqi.core.AQGPanel;
   import mmo.common.aoqi.packer.ISetResPacker;
   import mmo.common.aoqi.packer.SetGResPacker;
   import mmo.common.aoqi.packer.SetResPacker;
   import mmo.common.event.EnterFrameManager;
   import mmo.common.utils.panel.modaldialog.ModalDialogManager;
   import mmo.interfaces.pet.data.IPetDictionaryDataService;
   import mmo.interfaces.task.ITaskHelper;
   import mmo.loader.CompactDomain;
   import mmo.loader.Loader;
   import mmo.loader.LoaderContainer;
   import mmo.loader.SceneDomain;
   import mmo.loader.domain.ApplicationDomainGetter;
   import mmo.loader.scheduler.ResPriority;
   import mmo.loader.scheduler.ResScheduler;
   import mmo.play.dialog.InteractUtil;
   import mmo.play.globalfunctions.forSvc;

   public class ActMovieHelper
   {
      public function ActMovieHelper()
      {
         
      }
      public static function addBackGroundInContainer(param1:*) : void
      {
         
      }
      public static function getBackGround() : Sprite
      {
         return null;
      }
      public static function playMovieClip(param1:*, param2:int, param3:Function) : void
      {
         
      }
      public static function playLotteryMovieMutilTarget(param1:MovieClip, param2:Array, param3:Function) : void
      {
         
      }
      public static function lateralEaseMove(param1:Object, param2:Object, param3:Function) : void
      {
         
      }
      public static function easeMoveRes(param1:Object, param2:Object) : void
      {
         
      }
      public static function playLotteryObjs(param1:Object) : void
      {
         
      }
      public static function getValue(param1:Object, param2:Array, param3:* = null) : *
      {
         return null;
      }
      public static function loadAndPlayMov(param1:String, param2:String, param3:Function = null, param4:Boolean = false, param5:String = "") : void
      {
         
      }
      public static function loadAndPlaySpineMov(param1:String, param2:String, param3:Function = null, param4:Boolean = false) : void
      {
         
      }
      public static function loadAndPlayMovToFrame(param1:String, param2:String, param3:*, param4:Function = null, param5:Boolean = true) : void
      {
         
      }
      public static function playMov(param1:MovieClip, param2:Function = null, param3:* = null) : *
      {
         return null;
      }
      public static function loadAndPlayComicMov(param1:String, param2:String, param3:Function, param4:Boolean = true) : void
      {
         
      }
      public static function loadAndPlayPetStartMov(param1:int, param2:GComponent, param3:Function = null, param4:int = 1) : void
      {
         
      }
      public static function loadAndPlayPetStartMovWithUrl(param1:int, param2:String, param3:String, param4:Function = null, param5:CompactDomain = null) : void
      {
         
      }
      public static function shake(param1:GComponent, param2:Number = 6, param3:int = 8, param4:Number = 0.05, param5:Function = null) : void
      {
         
      }
      public static function applyCallback(param1:Function, param2:* = null, param3:* = null) : void
      {
         
      }
      public static function loadAndAddParticleAnimationToPanel(param1:String, param2:GComponent, param3:Function = null) : void
      {
         
      }
   }
}
