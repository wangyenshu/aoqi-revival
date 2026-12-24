// The pieces of the 2014 精灵背包 that survive in pictures: its buttons, cut at build time from the
// 2014 奥奇指引 book (catalog/aoqiguide/aoqiguide2.swf, images 309 and 93) by tools/cut_bag2014.py,
// and small drawing helpers in its colours (sampled from the same pictures).
package mmo.petpackage2014
{
   import flash.display.Bitmap;
   import flash.display.DisplayObject;
   import flash.display.GradientType;
   import flash.display.Graphics;
   import flash.display.Sprite;
   import flash.filters.GlowFilter;
   import flash.geom.Matrix;
   import flash.text.TextField;
   import flash.text.TextFieldAutoSize;
   import flash.text.TextFormat;
   import flash.text.TextFormatAlign;
   import mmo.interfaces.ServiceContainer;
   import mmo.revival.Trace;
   import mmo.interfaces.pet.peticon.IPetIcon;

   public class Art
   {
      [Embed(source="/bag2014_duanlian.png")]
      public static const Duanlian:Class;

      [Embed(source="/bag2014_ruku.png")]
      public static const Ruku:Class;

      [Embed(source="/bag2014_gensui.png")]
      public static const Gensui:Class;

      [Embed(source="/bag2014_zuoqi.png")]
      public static const Zuoqi:Class;

      [Embed(source="/bag2014_daoju.png")]
      public static const Daoju:Class;

      [Embed(source="/bag2014_heal.png")]
      public static const Heal:Class;

      // the colours of the 2014 bag (catalog/aoqiguide/aoqiguide2.swf images 320, 309, 316)
      public static const BLUE_LIGHT:uint = 0x2DADEC;
      public static const BLUE:uint = 0x0B8DE1;
      public static const BLUE_DARK:uint = 0x0573B2;
      public static const NAVY:uint = 0x063C5E;
      public static const GRID:uint = 0x175DA3;
      public static const GRID_DARK:uint = 0x134C79;
      public static const PARCHMENT:uint = 0xFBEABC;
      public static const PARCHMENT_DARK:uint = 0xF4D180;
      public static const GOLD:uint = 0xD89A13;
      public static const GOLD_DARK:uint = 0xC19532;
      public static const BALL_LIGHT:uint = 0xFED86A;
      public static const BALL:uint = 0xF5A623;
      public static const BALL_DARK:uint = 0xD5741E;
      public static const RING:uint = 0xF6D75A;
      public static const HP_RED:uint = 0xC10900;

      /** Puts the picture of a 精灵 (PetIconType: LARGE the figure, FIGHT the head) into `into`, once the
       *  pet icon service is loaded (it is fetched the first time). */
      public static function petIcon(into:Sprite, faceId:int, type:int, x:Number, y:Number, scale:Number) : void
      {
         ServiceContainer.tryGetService(IPetIcon, function(svc:*, ... rest):void
         {
            try
            {
               var icon:DisplayObject = (svc as IPetIcon).getPetIcon(faceId, type, 0, 0, true, true);
               if(icon != null)
               {
                  icon.x = x;
                  icon.y = y;
                  icon.scaleX = icon.scaleY = scale;
                  into.addChild(icon);
               }
            }
            catch(e:Error)
            {
               Trace.log("bag2014: pet icon " + faceId + ": " + e.message);
            }
         });
      }

      public static function bitmap(c:Class) : DisplayObject
      {
         var b:Bitmap = new c() as Bitmap;
         b.smoothing = true;
         return b;
      }

      public static function format(size:int, color:uint, bold:Boolean = false, align:String = "left") : TextFormat
      {
         var f:TextFormat = new TextFormat("SimSun,宋体,Microsoft YaHei,sans-serif", size, color, bold);
         f.align = align;
         return f;
      }

      /** A line of text; `outline` draws the dark edge the 2014 bag's white words have. */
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

      /** A rounded box with a vertical gradient and an edge. */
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

      /** A small button in the 2014 bag's style (yellow, brown words). */
      public static function button(label:String, w:int = 64, h:int = 22) : Sprite
      {
         var b:Sprite = new Sprite();
         box(b.graphics, 0, 0, w, h, 12, 0xFFE98A, 0xF2B32A, 0x9A5A0A, 2);
         var t:TextField = centered(label, 12, 0x6B3A0A, w, true);
         t.y = (h - 18) / 2;
         b.addChild(t);
         b.buttonMode = true;
         b.mouseChildren = false;
         return b;
      }

      /** The close button of the bag (a red ball with a white cross). */
      public static function closeButton() : Sprite
      {
         var c:Sprite = new Sprite();
         var m:Matrix = new Matrix();
         m.createGradientBox(26, 26, Math.PI / 2, -13, -13);
         c.graphics.lineStyle(2, 0xFFFFFF);
         c.graphics.beginGradientFill(GradientType.LINEAR, [0xFF7A4A, 0xD8280A], [1, 1], [0, 255], m);
         c.graphics.drawCircle(0, 0, 12);
         c.graphics.endFill();
         c.graphics.lineStyle(3, 0xFFFFFF);
         c.graphics.moveTo(-5, -5);
         c.graphics.lineTo(5, 5);
         c.graphics.moveTo(5, -5);
         c.graphics.lineTo(-5, 5);
         c.buttonMode = true;
         return c;
      }
   }
}
