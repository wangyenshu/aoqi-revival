// REBUILT: the art of the 2014 interface. The 2014 control bar and its art are lost
// (controlbar/controlbar.swf and controlbar_res.swf of 2014); one picture of the 2014 game screen
// survives: image 98 of interactext/spshieldfrog/frogcollectchipgame_res.swf (uploaded
// 2014-01-09), a 958×569 screenshot with the bar at the bottom, the place plate at the top, the
// 奥奇周刊 book at the top right and the 奥奇指引 star at the right. build-swf.sh exports it from
// game/ (art/hud2014.png); tools/gen_hud_mask.py cut the mask that keeps those parts
// (art/hud2014-mask.png, RECONSTRUCTED). This puts the two together and gives each part.
//
// Picture coordinates: the stage is at x + 1, y − 6 (the screenshot has a dark border above and
// below the stage and lacks one column at each side); the parts are placed by PICTURE_TO_STAGE.
package mmo.controlbar
{
   import flash.text.TextFieldType;
   import flash.text.TextField;
   import flash.display.Shape;
   import flash.display.Sprite;
   import flash.display.DisplayObjectContainer;
   import flash.display.DisplayObject;
   import flash.display.Bitmap;
   import flash.display.BitmapData;
   import flash.display.BitmapDataChannel;
   import flash.geom.Point;
   import flash.geom.Rectangle;

   public class Hud2014
   {
      [Embed(source="/hud2014.png", compression="true", quality="90")]
      private static const Picture:Class;

      [Embed(source="/art/hud2014-mask.png")]
      private static const Mask:Class;

      /** Where a picture pixel is on the stage. */
      public static const PICTURE_TO_STAGE:Point = new Point(1, -6);

      /** The parts' rectangles in the picture (the mask's rectangles in tools/gen_hud_mask.py). */
      public static const BAR:Rectangle = new Rectangle(0, 425, 958, 141);
      public static const PLATE:Rectangle = new Rectangle(384, 8, 180, 34);
      public static const BOOK:Rectangle = new Rectangle(884, 12, 68, 58);
      public static const STAR:Rectangle = new Rectangle(898, 310, 60, 70);

      private static var whole:BitmapData;

      private static function build() : void
      {
         if(whole != null)
         {
            return;
         }
         var pic:BitmapData = Bitmap(new Picture()).bitmapData;
         var mask:BitmapData = Bitmap(new Mask()).bitmapData;
         whole = new BitmapData(pic.width, pic.height, true, 0);
         whole.copyPixels(pic, pic.rect, new Point(0, 0));
         // The mask is grey: its red channel is the parts' alpha.
         whole.copyChannel(mask, mask.rect, new Point(0, 0), BitmapDataChannel.RED, BitmapDataChannel.ALPHA);
      }

      /** One part, cut out: a bitmap placed at the part's place on the stage. */
      public static function part(r:Rectangle) : Bitmap
      {
         build();
         var bd:BitmapData = new BitmapData(r.width, r.height, true, 0);
         bd.copyPixels(whole, r, new Point(0, 0));
         var b:Bitmap = new Bitmap(bd);
         b.smoothing = true;
         b.x = r.x + PICTURE_TO_STAGE.x;
         b.y = r.y + PICTURE_TO_STAGE.y;
         return b;
      }

      /** A rectangle of the picture's parts (picture coordinates), for a button's lit copy. */
      public static function piece(r:Rectangle) : BitmapData
      {
         build();
         var bd:BitmapData = new BitmapData(r.width, r.height, true, 0);
         bd.copyPixels(whole, r, new Point(0, 0));
         return bd;
      }

      /** The colour of a picture pixel (for patches drawn over the picture's own numbers). */
      public static function colorAt(x:int, y:int) : uint
      {
         build();
         return whole.getPixel(x, y);
      }

      /** Moves a container's pictures (bitmaps, shapes, text that is not typed into) into one child
       *  that takes no clicks at all (mouseEnabled and mouseChildren false): a click on a
       *  transparent part of the bar's picture then reaches the scene under it (walking, exits);
       *  otherwise the nearest mouse-enabled parent (the control layer) would take it. */
      public static function clickThrough(c:DisplayObjectContainer) : void
      {
         var art:Sprite = new Sprite();
         art.mouseEnabled = false;
         art.mouseChildren = false;
         var moving:Array = [];
         for(var i:int = 0; i < c.numChildren; i++)
         {
            var o:DisplayObject = c.getChildAt(i);
            var tf:TextField = o as TextField;
            if(o is Bitmap || o is Shape || (tf != null && tf.type != TextFieldType.INPUT))
            {
               moving.push(o);
            }
         }
         for each(var m:DisplayObject in moving)
         {
            art.addChild(m);
         }
         c.addChildAt(art, 0);
      }
   }
}
