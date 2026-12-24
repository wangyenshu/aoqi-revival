// LATER: decompiled from the live library_util.swf (the 2014 copy is lost), taken by tools/gen_core.py, as a stub (its code needs what the 2014 client lacks).
package spine.flash
{
   import flash.display.Bitmap;
   import flash.display.BitmapData;
   import flash.display.BlendMode;
   import flash.display.FrameLabel;
   import flash.display.MovieClip;
   import flash.display.Shader;
   import flash.display.Sprite;
   import flash.events.Event;
   import flash.filters.ShaderFilter;
   import flash.geom.ColorTransform;
   import flash.geom.Point;
   import flash.geom.Rectangle;
   import flash.utils.Dictionary;
   import mmo.common.CommonUtil;
   import spine.SkeletonData;
   import spine.animation.AnimationStateData;

   public class SkeletonMovieClip extends MovieClip
   {
      public function SkeletonMovieClip(param1:SkeletonData, param2:AnimationStateData = null, param3:int = 40, param4:Boolean = true)
      {
         super();
      }
      public function get skeleton() : *
      {
         return null;
      }
      public function setUseTwoColor(param1:Boolean) : void
      {
         
      }
      public function setAnimation(param1:String) : void
      {
         
      }
      override public function get isPlaying() : Boolean
      {
         return false;
      }
      override public function get currentFrame() : int
      {
         return 0;
      }
      override public function get totalFrames() : int
      {
         return 0;
      }
      override public function play() : void
      {
         
      }
      override public function stop() : void
      {
         
      }
      override public function nextFrame() : void
      {
         
      }
      override public function prevFrame() : void
      {
         
      }
      override public function gotoAndPlay(param1:Object, param2:String = null) : void
      {
         
      }
      override public function gotoAndStop(param1:Object, param2:String = null) : void
      {
         
      }
      override public function addFrameScript(... rest) : void
      {
         
      }
      override public function get currentLabel() : String
      {
         return null;
      }
      override public function get currentLabels() : Array
      {
         return null;
      }
      public function get animationNum() : int
      {
         return 0;
      }
      public function get animationName() : String
      {
         return null;
      }
      public function get animation() : *
      {
         return null;
      }
      public function dispose() : void
      {
         
      }
   }
}
