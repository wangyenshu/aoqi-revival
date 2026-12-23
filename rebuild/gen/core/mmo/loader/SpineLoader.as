// LATER: decompiled from the live loader (the 2014 copy is lost), taken by tools/gen_core.py, as a stub (its code needs what the 2014 client lacks).
package mmo.loader
{
   import com.fairygui.utils.ZipReader;
   import flash.display.Loader;
   import flash.events.Event;
   import flash.utils.ByteArray;
   import mmo.common.EventUtil;
   import mmo.loader.scheduler.ResScheduler;
   import mmo.loader.scheduler.ZipCache;
   import spine.SkeletonData;
   import spine.SkeletonJson;
   import spine.animation.AnimationStateData;
   import spine.atlas.Atlas;
   import spine.attachments.AtlasAttachmentLoader;
   import spine.flash.FlashTextureLoader;
   import spine.flash.SkeletonMovieClip;

   public class SpineLoader
   {
      public function SpineLoader()
      {
         
      }
      public static function checkHasSpineCache(param1:String) : Boolean
      {
         return false;
      }
      public static function load(param1:String) : *
      {
         return null;
      }
      public static function create(param1:String, param2:int = 40, param3:Boolean = true) : SkeletonMovieClip
      {
         return null;
      }
      public static function clear(param1:String) : void
      {
         
      }
   }
}
