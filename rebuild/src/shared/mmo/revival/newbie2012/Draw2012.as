// REBUILT: drawing helpers of the 2012 newbie quest's panels (taskext/task0, task1 of this game; the
// 2012–2014 scripts are lost). Their look follows the pictures of the 2012 walkthrough
// (aoqi.100bt.com/gonglue/22580.html) and the quest's own tip panels that survive (tasktips/tasktips0,
// tasktips1): cream panels with a golden frame, dark words, orange buttons.
package mmo.revival.newbie2012
{
   import flash.display.DisplayObject;
   import flash.display.DisplayObjectContainer;
   import flash.display.GradientType;
   import flash.display.Graphics;
   import flash.display.Sprite;
   import flash.display.Stage;
   import flash.events.Event;
   import flash.filters.DropShadowFilter;
   import flash.filters.GlowFilter;
   import flash.geom.Matrix;
   import flash.geom.Rectangle;
   import flash.text.TextField;
   import flash.text.TextFieldAutoSize;
   import flash.text.TextFormat;
   import flash.text.TextFormatAlign;
   import mmo.interfaces.ServiceContainer;
   import mmo.interfaces.pet.peticon.IPetIcon;

   public class Draw2012
   {
      public static const FONT:String = "SimSun,宋体,Microsoft YaHei,sans-serif";

      public function Draw2012()
      {
         super();
      }

      public static function format(size:int, color:uint, bold:Boolean = false, align:String = "left") : TextFormat
      {
         var f:TextFormat = new TextFormat(FONT, size, color, bold);
         f.align = align;
         return f;
      }

      /** A line (or, with w and lines, a block) of text; `outline` draws an edge around the letters. */
      public static function text(s:String, size:int, color:uint, bold:Boolean = false, outline:int = -1, w:int = 0, align:String = "left", lines:int = 1) : TextField
      {
         var t:TextField = new TextField();
         t.defaultTextFormat = format(size, color, bold, align);
         t.selectable = false;
         t.mouseEnabled = false;
         if(w > 0)
         {
            t.width = w;
            t.wordWrap = lines > 1;
            t.multiline = lines > 1;
            t.height = (size + 6) * lines;
         }
         else
         {
            t.autoSize = TextFieldAutoSize.LEFT;
         }
         t.htmlText = s;
         if(outline >= 0)
         {
            t.filters = [new GlowFilter(uint(outline), 1, 4, 4, 10)];
         }
         return t;
      }

      public static function centered(s:String, size:int, color:uint, w:int, bold:Boolean = false, outline:int = -1) : TextField
      {
         return text(s, size, color, bold, outline, w, TextFormatAlign.CENTER);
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

      /** The quest's panel: a golden frame around a cream face, as the tip panels of tasktips0/1. */
      public static function panel(w:int, h:int) : Sprite
      {
         var p:Sprite = new Sprite();
         box(p.graphics, 0, 0, w, h, 40, 0xFFE27A, 0xF2B32A, 0x8A5A12, 3);
         box(p.graphics, 9, 9, w - 18, h - 18, 30, 0xFFFBEA, 0xFFF1C8, 0xE9C46A, 2);
         p.filters = [new DropShadowFilter(4, 90, 0, 0.35, 8, 8)];
         return p;
      }

      /** An orange button with white words (the tip panels' GO, the walkthrough's 购买 and 就选它啦). */
      public static function button(label:String, w:int = 90, h:int = 30, size:int = 15) : Sprite
      {
         var b:Sprite = new Sprite();
         box(b.graphics, 0, 0, w, h, h, 0xFFB347, 0xE8540A, 0xFFFFFF, 2);
         var t:TextField = centered("<b>" + label + "</b>", size, 0xFFFFFF, w, true, 0x9A3A00);
         t.y = (h - size - 6) / 2;
         b.addChild(t);
         b.buttonMode = true;
         b.mouseChildren = false;
         b.filters = [new GlowFilter(0x7A3A00, 0.6, 2, 2, 2)];
         return b;
      }

      /** A red ball with a white cross, the panels' close button. */
      public static function closeButton() : Sprite
      {
         var c:Sprite = new Sprite();
         var m:Matrix = new Matrix();
         m.createGradientBox(30, 30, Math.PI / 2, -15, -15);
         c.graphics.lineStyle(3, 0xFFFFFF);
         c.graphics.beginGradientFill(GradientType.LINEAR, [0xFF7A4A, 0xD8280A], [1, 1], [0, 255], m);
         c.graphics.drawCircle(0, 0, 14);
         c.graphics.endFill();
         c.graphics.lineStyle(4, 0xFFFFFF);
         c.graphics.moveTo(-5, -5);
         c.graphics.lineTo(5, 5);
         c.graphics.moveTo(5, -5);
         c.graphics.lineTo(-5, 5);
         c.buttonMode = true;
         return c;
      }

      /** The figure of a 精灵 (the 精灵 icon service's large picture), fitted into a box of `w`×`h`
       *  centred on (x, y) once its picture has come (the icons load by themselves); with `standing`,
       *  y is where its feet are (the bottom of the box). */
      public static function pet(into:Sprite, raceId:int, x:Number, y:Number, w:Number = 120, h:Number = 120, standing:Boolean = false) : void
      {
         ServiceContainer.tryGetService(IPetIcon, function(svc:*, ... rest):void
         {
            try
            {
               var icon:DisplayObject = (svc as IPetIcon).getPetIcon(raceId, 1, 0, 0, true, true);
               if(icon == null)
               {
                  return;
               }
               icon.visible = false;
               into.addChild(icon);
               var tries:int = 0;
               var fit:Function = function(e:Event):void
               {
                  tries++;
                  var b:Rectangle = icon.getBounds(icon);
                  if(b.width < 4 || b.height < 4)
                  {
                     if(tries > 250)
                     {
                        icon.removeEventListener(Event.ENTER_FRAME, fit);
                     }
                     return;
                  }
                  icon.removeEventListener(Event.ENTER_FRAME, fit);
                  var k:Number = Math.min(w / b.width, h / b.height);
                  icon.scaleX = icon.scaleY = k;
                  icon.x = x - (b.x + b.width / 2) * k;
                  icon.y = standing ? y - (b.y + b.height) * k : y - (b.y + b.height / 2) * k;
                  icon.visible = true;
               };
               icon.addEventListener(Event.ENTER_FRAME, fit);
            }
            catch(e:Error)
            {
            }
         });
      }

      /** The topmost shown display object of that name under the stage, or null. */
      public static function find(stage:Stage, name:String) : DisplayObject
      {
         return stage == null ? null : findIn(stage, name);
      }

      private static function findIn(c:DisplayObjectContainer, name:String) : DisplayObject
      {
         for(var i:int = c.numChildren - 1; i >= 0; i--)
         {
            var d:DisplayObject;
            try
            {
               d = c.getChildAt(i);
            }
            catch(e:Error)
            {
               continue;
            }
            if(d == null || !d.visible)
            {
               continue;
            }
            if(d.name == name)
            {
               return d;
            }
            if(d is DisplayObjectContainer)
            {
               var f:DisplayObject = findIn(d as DisplayObjectContainer, name);
               if(f != null)
               {
                  return f;
               }
            }
         }
         return null;
      }
   }
}
