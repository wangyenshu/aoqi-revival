// REVIVAL: a default skin of the Flash components, drawn by tools/gen_fl_skins.py (the 2014 library/uiskin is lost).
package
{
   import flash.display.Graphics;
   import flash.display.GradientType;
   import flash.display.MovieClip;
   import flash.geom.Matrix;
   import flash.geom.Rectangle;

   public class Tp_ScrollTrack_skin extends MovieClip
   {
      private static const TOP:uint = 0xF7E9C4;
      private static const BOTTOM:uint = 0xF7E9C4;
      private static const LINE:uint = 0xE3B56A;

      public function Tp_ScrollTrack_skin()
      {
         super();
         var g:Graphics = this.graphics;
         g.lineStyle(1, LINE);
         gradient(g, 0, 0, 15, 40, 6);
         this.scale9Grid = new Rectangle(3, 6, 9, 28);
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
