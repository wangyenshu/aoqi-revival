// REVIVAL: a default skin of the Flash components, drawn by tools/gen_fl_skins.py (the 2014 library/uiskin is lost).
package
{
   import flash.display.Graphics;
   import flash.display.GradientType;
   import flash.display.MovieClip;
   import flash.geom.Matrix;
   import flash.geom.Rectangle;

   public class ScrollPane_upSkin extends MovieClip
   {
      private static const TOP:uint = 0xFFFDF2;
      private static const BOTTOM:uint = 0xFFF6DA;
      private static const LINE:uint = 0xE5A33C;

      public function ScrollPane_upSkin()
      {
         super();
         var g:Graphics = this.graphics;
         g.lineStyle(1, LINE);
         gradient(g, 0, 0, 40, 40, 4);
         this.scale9Grid = new Rectangle(4, 4, 32, 32);
      }

      private static function gradient(g:Graphics, x:Number, y:Number, w:Number, h:Number, r:Number) : void
      {
         var m:Matrix = new Matrix();
         m.createGradientBox(w, h, Math.PI / 2, x, y);
         g.beginGradientFill(GradientType.LINEAR, [TOP, BOTTOM], [1, 1], [0, 255], m);
         g.drawRoundRect(x, y, w, h, r, r);
         g.endFill();
      }
   }
}
