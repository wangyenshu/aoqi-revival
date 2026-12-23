// LATER: decompiled from the live play.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.play.camera
{
   import flash.display.DisplayObject;
   import flash.display.MovieClip;
   import flash.display.Sprite;
   import flash.events.EventDispatcher;
   import flash.geom.Point;
   import mmo.play.camera.helper.BackgroundMovieHelper;
   import mmo.play.camera.helper.ColorReverseHelper;
   import mmo.play.camera.helper.RollScreenHelper;
   import mmo.play.camera.helper.ShockScreenHelper;
   import mmo.play.camera.helper.SkillMovieHelper;
   import mmo.play.camera.helper.SlidingShadowHelper;
   import mmo.play.camera.helper.SpotLightHelper;
   import mmo.play.camera.helper.ZoomHelper;
   import mmo.play.scene.SceneBase;
   
   public class CameraController extends EventDispatcher
   {
      
      private static var _instance:CameraController;
      
      private var _root:SceneBase;
      
      private var _stageWidth:Number = 960;
      
      private var _stageHeight:Number = 560;
      
      public function CameraController()
      {
         super();
      }
      
      public static function get instance() : CameraController
      {
         if(_instance == null)
         {
            _instance = new CameraController();
         }
         return _instance;
      }
      
      public function shockScreen(param1:Number = 30, param2:Number = 0, param3:Number = 2) : void
      {
         ShockScreenHelper.instance.shockScreen(null,param1,param2,param3);
      }
      
      public function shockScreenByContainer(param1:Sprite, param2:Number = 30, param3:Number = 0, param4:Number = 2) : void
      {
         ShockScreenHelper.instance.shockScreen(param1,param2,param3,param4);
      }
      
      public function reverseColor(param1:int = -1) : void
      {
         ColorReverseHelper.instance.reverseColor(param1);
      }
      
      public function clearBlendMode() : void
      {
         ColorReverseHelper.instance.clearBlendMode();
      }
      
      public function zoomIn(param1:DisplayObject, param2:Number, param3:int) : void
      {
         ZoomHelper.instance.zoomIn(param1,param2,param3);
      }
      
      public function zoomOut() : void
      {
         ZoomHelper.instance.zoomOut();
      }
      
      public function playBackgroundMovie(param1:MovieClip, param2:Function = null) : void
      {
         BackgroundMovieHelper.instance.playBackgroundMovie(param1,param2);
      }
      
      public function playSkillMovie(param1:MovieClip, param2:MovieClip, param3:MovieClip, param4:Function = null) : void
      {
         SkillMovieHelper.instance.playSkillMovie(param1,param2,param3,param4);
      }
      
      public function applySlidingShadow(param1:DisplayObject, param2:Number = 800, param3:int = -1) : void
      {
         new SlidingShadowHelper().applySlidingShadow(param1,param2,param3);
      }
      
      public function rollScreen(param1:Point = null, param2:Number = 3, param3:Function = null) : void
      {
         RollScreenHelper.instanece.rollScreen(param1,param2,param3);
      }
      
      public function setSpotLight(param1:DisplayObject, param2:Number) : void
      {
         SpotLightHelper.instance.setSpotLight(param1,param2);
      }
      
      public function clearSpotLight() : void
      {
         SpotLightHelper.instance.clearSpotLight();
      }
   }
}

