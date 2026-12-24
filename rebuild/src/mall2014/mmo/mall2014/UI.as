// Drawing helpers of the rebuilt 2014 商城, in the colours of its surviving 2014 pieces (the frame of
// the 2014 rolling ad, rmbshoppingmall/rmbshoppingrollingpanel6.swf: pale ice blue in a white edge
// with blue-grey corners; the yellow 购买 buttons of the 2014 item panels).
package mmo.mall2014
{
   import flash.display.GradientType;
   import flash.display.Graphics;
   import flash.display.Sprite;
   import flash.filters.GlowFilter;
   import flash.geom.Matrix;
   import flash.text.TextField;
   import flash.text.TextFieldAutoSize;
   import flash.text.TextFormat;
   import flash.text.TextFormatAlign;

   public class UI
   {
      public static const ICE:uint = 0xDDF4FF;
      public static const ICE_MID:uint = 0xA9DDF6;
      public static const ICE_DARK:uint = 0x5FA9D6;
      public static const EDGE:uint = 0x3D7FA8;
      public static const NAVY:uint = 0x1E4F79;

      public static function format(size:int, color:uint, bold:Boolean = false, align:String = "left") : TextFormat
      {
         var f:TextFormat = new TextFormat("SimSun,宋体,Microsoft YaHei,sans-serif", size, color, bold);
         f.align = align;
         return f;
      }

      public static function text(s:String, size:int, color:uint, bold:Boolean = false, outline:int = -1, align:String = "left", w:int = 0) : TextField
      {
         var t:TextField = new TextField();
         t.defaultTextFormat = format(size, color, bold, align);
         t.selectable = false;
         t.mouseEnabled = false;
         if(w > 0)
         {
            t.width = w;
            t.height = size + 6;
         }
         else
         {
            t.autoSize = TextFieldAutoSize.LEFT;
         }
         t.text = s;
         if(outline >= 0)
         {
            t.filters = [new GlowFilter(uint(outline), 1, 3, 3, 8)];
         }
         return t;
      }

      public static function centered(s:String, size:int, color:uint, w:int, bold:Boolean = false, outline:int = -1) : TextField
      {
         return text(s, size, color, bold, outline, TextFormatAlign.CENTER, w);
      }

      public static function box(g:Graphics, x:Number, y:Number, w:Number, h:Number, r:Number, top:uint, bottom:uint, edge:int = -1, edgeW:Number = 2) : void
      {
         var m:Matrix = new Matrix();
         m.createGradientBox(w, h, Math.PI / 2, x, y);
         if(edge >= 0)
         {
            g.lineStyle(edgeW, uint(edge));
         }
         else
         {
            g.lineStyle();
         }
         g.beginGradientFill(GradientType.LINEAR, [top, bottom], [1, 1], [0, 255], m);
         g.drawRoundRect(x, y, w, h, r, r);
         g.endFill();
         g.lineStyle();
      }

      /** A yellow button with brown words (the 购买 buttons of the 2014 item panels). */
      public static function button(label:String, w:int = 64, h:int = 22, size:int = 12) : Sprite
      {
         var b:Sprite = new Sprite();
         box(b.graphics, 0, 0, w, h, 12, 0xFFF08A, 0xF5B926, 0xA0600A, 2);
         var t:TextField = centered(label, size, 0x6B3A0A, w, true);
         t.y = (h - size - 6) / 2;
         b.addChild(t);
         b.buttonMode = true;
         b.mouseChildren = false;
         return b;
      }

      /** A tab of the mall: blue, yellow when chosen. */
      public static function tab(label:String, on:Boolean, w:int = 92) : Sprite
      {
         var b:Sprite = new Sprite();
         if(on)
         {
            box(b.graphics, 0, 0, w, 30, 14, 0xFFF4A0, 0xF8C23A, 0xA0600A, 2);
         }
         else
         {
            box(b.graphics, 0, 0, w, 30, 14, 0x7CC8F0, 0x3E95CF, 0x2A6A9A, 2);
         }
         var t:TextField = centered(label, 15, on ? 0x7A3A00 : 0xFFFFFF, w, true, on ? -1 : 0x1E4F79);
         t.y = 5;
         b.addChild(t);
         b.buttonMode = true;
         b.mouseChildren = false;
         return b;
      }

      public static function arrow(left:Boolean) : Sprite
      {
         var a:Sprite = new Sprite();
         var m:Matrix = new Matrix();
         m.createGradientBox(30, 30, Math.PI / 2, -15, -15);
         a.graphics.lineStyle(2, 0xFFFFFF);
         a.graphics.beginGradientFill(GradientType.LINEAR, [0x8ED8FF, 0x2E8BD0], [1, 1], [0, 255], m);
         a.graphics.drawCircle(0, 0, 14);
         a.graphics.endFill();
         a.graphics.lineStyle();
         a.graphics.beginFill(0xFFFFFF);
         if(left)
         {
            a.graphics.moveTo(4, -7);
            a.graphics.lineTo(-6, 0);
            a.graphics.lineTo(4, 7);
         }
         else
         {
            a.graphics.moveTo(-4, -7);
            a.graphics.lineTo(6, 0);
            a.graphics.lineTo(-4, 7);
         }
         a.graphics.endFill();
         a.buttonMode = true;
         return a;
      }

      public static function closeButton() : Sprite
      {
         var c:Sprite = new Sprite();
         var m:Matrix = new Matrix();
         m.createGradientBox(28, 28, Math.PI / 2, -14, -14);
         c.graphics.lineStyle(2, 0xFFFFFF);
         c.graphics.beginGradientFill(GradientType.LINEAR, [0xFF7A4A, 0xD8280A], [1, 1], [0, 255], m);
         c.graphics.drawCircle(0, 0, 13);
         c.graphics.endFill();
         c.graphics.lineStyle(3, 0xFFFFFF);
         c.graphics.moveTo(-5, -5);
         c.graphics.lineTo(5, 5);
         c.graphics.moveTo(5, -5);
         c.graphics.lineTo(-5, 5);
         c.buttonMode = true;
         return c;
      }

      /** The ice frame of the 2014 rolling ad, drawn large: pale blue glass in a white edge, a darker
       *  blue edge outside it, small crystals at the corners. */
      public static function iceFrame(g:Graphics, w:Number, h:Number) : void
      {
         box(g, 0, 0, w, h, 26, 0xBFE8FB, 0x7EC4EA, EDGE, 3);
         g.lineStyle(3, 0xFFFFFF, 0.9);
         g.drawRoundRect(6, 6, w - 12, h - 12, 20, 20);
         g.lineStyle();
         box(g, 12, 12, w - 24, h - 24, 16, ICE, 0xEAF8FF, 0x9FD3EE, 1.5);
         for each(var c:Array in [[10, 10], [w - 10, 10], [10, h - 10], [w - 10, h - 10]])
         {
            g.lineStyle(1.5, 0xFFFFFF);
            g.beginFill(0x9FC7E2);
            g.moveTo(c[0], c[1] - 10);
            g.lineTo(c[0] + 6, c[1]);
            g.lineTo(c[0], c[1] + 10);
            g.lineTo(c[0] - 6, c[1]);
            g.lineTo(c[0], c[1] - 10);
            g.endFill();
         }
         g.lineStyle();
      }
   }
}
