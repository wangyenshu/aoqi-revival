// REVIVAL: a default skin of the Flash components, drawn by tools/gen_fl_skins.py (the 2014 library/uiskin is lost).
package
{
   import flash.display.Graphics;
   import flash.display.GradientType;
   import flash.display.MovieClip;
   import flash.geom.Matrix;
   import flash.geom.Rectangle;

   public class ComboBox_downSkin extends MovieClip
   {
      private static const TOP:uint = 0xF8D88A;
      private static const BOTTOM:uint = 0xF1C25E;
      private static const LINE:uint = 0xC97A18;

      public function ComboBox_downSkin()
      {
         super();
         var g:Graphics = this.graphics;
         g.lineStyle(1, LINE);
         gradient(g, 0, 0, 60, 22, 6);
         g.lineStyle();
         g.beginFill(LINE);
         g.moveTo(44, 9); g.lineTo(54, 9); g.lineTo(49, 15); g.lineTo(44, 9);
         g.endFill();
         this.scale9Grid = new Rectangle(6, 5, 30, 12);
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
