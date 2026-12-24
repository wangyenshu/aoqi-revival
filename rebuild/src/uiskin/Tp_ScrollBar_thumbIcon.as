// REVIVAL: a default skin of the Flash components, drawn by tools/gen_fl_skins.py (the 2014 library/uiskin is lost).
package
{
   import flash.display.Graphics;
   import flash.display.GradientType;
   import flash.display.MovieClip;
   import flash.geom.Matrix;
   import flash.geom.Rectangle;

   public class Tp_ScrollBar_thumbIcon extends MovieClip
   {
      private static const TOP:uint = 0xF0A930;
      private static const BOTTOM:uint = 0xD9800F;
      private static const LINE:uint = 0xA85A06;

      public function Tp_ScrollBar_thumbIcon()
      {
         super();
         var g:Graphics = this.graphics;
         g.lineStyle(1, LINE);
         g.moveTo(4, 0); g.lineTo(11, 0);
         g.moveTo(4, 3); g.lineTo(11, 3);
         g.moveTo(4, 6); g.lineTo(11, 6);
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
