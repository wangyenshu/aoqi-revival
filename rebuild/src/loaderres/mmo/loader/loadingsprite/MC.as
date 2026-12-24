// REBUILT: the picture in the frame of the 2014 loading screen (FullScreenLoadingSprite's holder;
// LoadingImageLoader asks loader_res for mmo.loader.loadingsprite.MC). The 2014 loader_res.swf?140929
// is lost (the CDN's copy shows the promotions of 2026); this shows the promotion of the week the
// 2014 client is of: 天空霸王圣光飞龙震撼登场, the official site's banner of 28 September 2014
// (img2.a0bi.com/upload/articleResource/20140928/1411906287179.jpg, Wayback Machine), fitted to the
// frame (art/loading2014.jpg).
package mmo.loader.loadingsprite
{
   import flash.display.Bitmap;
   import flash.display.MovieClip;

   public dynamic class MC extends MovieClip
   {
      [Embed(source="../../../art/loading2014.jpg")]
      private static const Picture:Class;

      public function MC()
      {
         super();
         addChild(new Picture() as Bitmap);
      }
   }
}
