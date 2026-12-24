// REVIVAL: a default skin of the Flash components, drawn by tools/gen_fl_skins.py (the 2014 library/uiskin is lost).
package
{
   import flash.display.Graphics;
   import flash.display.GradientType;
   import flash.display.MovieClip;
   import flash.geom.Matrix;
   import flash.geom.Rectangle;

   public class ScrollArrowDown_disabledSkin extends MovieClip
   {
      private static const TOP:uint = 0xEEEEEE;
      private static const BOTTOM:uint = 0xDDDDDD;
      private static const LINE:uint = 0xAAAAAA;

      public function ScrollArrowDown_disabledSkin()
      {
         super();
         var g:Graphics = this.graphics;
         g.lineStyle(1, LINE);
         gradient(g, 0, 0, 15, 15, 5);
         g.lineStyle();
         g.beginFill(LINE);
         g.moveTo(3.5, 5); g.lineTo(11.5, 5); g.lineTo(7.5, 11); g.lineTo(3.5, 5);
         g.endFill();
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
