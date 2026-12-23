// REVIVAL: the base class the compiler gives an embedded picture ([Embed] of a PNG), which the
// Flex framework would supply; a plain Bitmap is all the rebuilt modules need.
package mx.core
{
   import flash.display.Bitmap;
   import flash.display.BitmapData;

   public class BitmapAsset extends Bitmap
   {
      public function BitmapAsset(bitmapData:BitmapData = null, pixelSnapping:String = "auto", smoothing:Boolean = false)
      {
         super(bitmapData, pixelSnapping, smoothing);
      }
   }
}
