// REBUILT: the choice of the first 精灵 in the 2012 newbie quest (the panel of the 2012 script is lost).
// After the walkthrough's picture (aoqi.100bt.com/gonglue/22580.html, May 2012): over the 精灵中心,
// not darkened, "选择属于你的精灵吧!" at the top (warm letters, 精灵 in blue), and the three starting
// 精灵 of the pet dictionary ("初始精灵") standing on magic circles of their colours, 小酷 on the green
// one (left), 小爆 on the orange one (in the middle, higher) and 小蓝 on the blue one (right); below
// them the room's light-blue capsule with its glowing ring (the 2012 room had it where the later room
// has a walkway). The one clicked gets the card on the capsule: an orange band with a flame and its
// name, its figure on a faint magic circle, its dictionary text and the orange 就选它啦, which chooses it.
package mmo.revival.newbie2012
{
   import flash.display.GradientType;
   import flash.display.Graphics;
   import flash.display.Shape;
   import flash.display.Sprite;
   import flash.display.Stage;
   import flash.events.Event;
   import flash.events.MouseEvent;
   import flash.filters.BlurFilter;
   import flash.filters.DropShadowFilter;
   import flash.filters.GlowFilter;
   import flash.geom.Matrix;
   import flash.geom.Rectangle;
   import flash.text.TextField;
   import flash.text.TextFormat;
   import mmo.loader.LoaderContainer;

   public class StarterPanel2012 extends Sprite
   {
      /** [race, name, rim, band, rune band, inner disc, pattern, dictionary text] */
      private static const STARTERS:Array = [
         [4, "小酷", 0xC8F51E, 0x45B414, 0x23700A, 0x4CB816, 0xDDFF70, "草原之子就是我。浑身都是青草的香气。甚至对陌生人都很热情。很小的时候就善于在战斗中运用技巧性。"],
         [1, "小爆", 0xFFD420, 0xF2620C, 0x9A2A08, 0xEC5E0E, 0xFFD448, "烈火中诞生的龙宝宝，小小的身体却有大大的爆发力。坚定的眼神是他的标志，其实是个容易害羞的家伙。"],
         [7, "小蓝", 0x96F2FF, 0x1EA8F0, 0x0C64A8, 0x36BAF4, 0xD2FAFF, "最纯净的水之结晶，幻化出了可爱的小蓝。水的特性就是能随意的变化形状，调皮的小蓝就总是用各种变形来捣蛋。"]];

      /** The circles' centres (the picture's: the middle one higher, as on the room's stage). */
      private static const PLACES:Array = [[283, 282], [477, 181], [652, 262]];

      private static const R:Number = 68;

      private var onChosen:Function;
      private var rings:Array = [];
      private var runes:Array = [];
      private var card:Sprite;
      private var picked:int = -1;
      private var pointer:Pointer2012;

      public function StarterPanel2012(onChosen:Function)
      {
         super();
         this.onChosen = onChosen;
         this.name = "revivalStarterPanel";
         // The room stays as it is, but takes no clicks while the choice is open.
         var cover:Shape = new Shape();
         cover.graphics.beginFill(0x000000, 0);
         cover.graphics.drawRect(0, 0, 960, 560);
         cover.graphics.endFill();
         this.addChild(cover);
         this.addChild(capsule());
         this.addChild(title());
         for(var i:int = 0; i < STARTERS.length; i++)
         {
            this.addChild(this.makeRing(i));
         }
         this.addEventListener(Event.ENTER_FRAME, this.turn);
         this.pointer = new Pointer2012("点击", "精灵", "选择伙伴", true);
      }

      public static function show(onChosen:Function) : StarterPanel2012
      {
         var p:StarterPanel2012 = new StarterPanel2012(onChosen);
         var stage:Stage = LoaderContainer.instance.stage;
         stage.addChild(p);
         // at the middle circle's lower rim, the words below it on the capsule (not over 小爆)
         p.pointer.pointAtXY(PLACES[1][0], PLACES[1][1] + R - 8);
         return p;
      }

      /** "选择属于你的精灵吧!": yellow-to-orange letters with a dark red edge, 精灵 white-to-blue. */
      private static function title() : Sprite
      {
         var t:Sprite = new Sprite();
         var warm:Array = [0xFFF57E, 0xFFD43C, 0xFFA420, 0xFF6C10];
         var cool:Array = [0xFFFFFF, 0xC4F6FF, 0x62D2FF, 0x1E8CE8];
         var parts:Array = [banded("选择属于你的", 28, warm, 0x8A1C00), banded("精灵", 28, cool, 0x0C3A82), banded("吧!", 28, warm, 0x8A1C00)];
         var x:Number = 0;
         for each(var p:Sprite in parts)
         {
            p.x = x;
            t.addChild(p);
            x += p.width + 4;
         }
         t.x = 512 - x / 2;
         t.y = 10;
         t.mouseEnabled = t.mouseChildren = false;
         return t;
      }

      /** Bold letters coloured from `colors[0]` at the top to the last at the bottom, in bands. */
      private static function banded(s:String, size:int, colors:Array, edge:uint) : Sprite
      {
         var b:Sprite = new Sprite();
         var n:int = colors.length;
         var base:TextField = Draw2012.text("<b>" + s + "</b>", size, uint(colors[n - 1]), true);
         b.addChild(base);
         var top:Number = 2 + size * 0.14;
         var bottom:Number = 2 + size * 1.04;
         for(var k:int = n - 2; k >= 0; k--)
         {
            var holder:Sprite = new Sprite();
            holder.addChild(Draw2012.text("<b>" + s + "</b>", size, uint(colors[k]), true));
            holder.scrollRect = new Rectangle(0, 0, base.width + 2, top + (bottom - top) * (k + 1) / n);
            b.addChild(holder);
         }
         b.filters = [new GlowFilter(edge, 1, 4, 4, 12), new DropShadowFilter(2, 90, 0x000000, 0.45, 3, 3)];
         return b;
      }

      /** The capsule below the circles: a round light-blue pad seen from the front, its top lit,
       *  its side a deeper blue, a glowing ring at the back of its top. */
      private static function capsule() : Sprite
      {
         var c:Sprite = new Sprite();
         var g:Graphics = c.graphics;
         var m:Matrix = new Matrix();
         // the side, down to the bottom of the screen
         m.createGradientBox(530, 200, Math.PI / 2, 216, 400);
         g.lineStyle(2, 0x2A6FAE);
         g.beginGradientFill(GradientType.LINEAR, [0x67B8EA, 0x2C7CC0, 0x1E5E9E], [1, 1, 1], [0, 150, 255], m);
         g.moveTo(218, 402);
         g.lineTo(218, 562);
         g.lineTo(744, 562);
         g.lineTo(744, 402);
         g.curveTo(744, 474, 481, 474);
         g.curveTo(218, 474, 218, 402);
         g.endFill();
         // panels along the side and its light seam
         g.lineStyle(2, 0xBFE8FF, 0.8);
         g.moveTo(222, 418);
         g.curveTo(230, 488, 481, 490);
         g.curveTo(732, 488, 740, 418);
         g.lineStyle(1.5, 0x1C5A96, 0.7);
         for each(var px:Number in [300, 390, 572, 662])
         {
            var py:Number = 466 + (Math.abs(481 - px) > 150 ? -6 : 4);
            g.moveTo(px, py + 18);
            g.lineTo(px, 562);
         }
         // the top
         m.createGradientBox(526, 144, Math.PI / 2, 218, 330);
         g.lineStyle(2, 0x3A88C4);
         g.beginGradientFill(GradientType.LINEAR, [0xFFFFFF, 0xDDF3FF, 0x9CD6F6], [1, 1, 1], [0, 110, 255], m);
         g.drawEllipse(218, 330, 526, 144);
         g.endFill();
         g.lineStyle(2, 0x8CCBF0, 0.8);
         g.drawEllipse(252, 346, 458, 112);
         g.lineStyle();
         // the light rising from the ring
         var glow:Shape = new Shape();
         m.createGradientBox(300, 90, 0, 331, 300);
         glow.graphics.beginGradientFill(GradientType.RADIAL, [0x9FF4FF, 0x9FF4FF], [0.6, 0], [0, 255], m);
         glow.graphics.drawEllipse(331, 300, 300, 90);
         glow.graphics.endFill();
         c.addChild(glow);
         var ring:Shape = new Shape();
         ring.graphics.lineStyle(5, 0xA8F6FF);
         ring.graphics.drawEllipse(361, 340, 240, 46);
         ring.graphics.lineStyle(2, 0xFFFFFF, 0.9);
         ring.graphics.drawEllipse(373, 346, 216, 34);
         ring.filters = [new GlowFilter(0x3CE0FF, 1, 18, 18, 3)];
         c.addChild(ring);
         c.mouseEnabled = c.mouseChildren = false;
         return c;
      }

      /** A magic circle: a bright rim, a thick band, a dark ring of runes and a patterned disc. */
      private static function platform(s:Array) : Sprite
      {
         var p:Sprite = new Sprite();
         var g:Graphics = p.graphics;
         var m:Matrix = new Matrix();
         var rim:uint = uint(s[2]);
         g.beginFill(rim);
         g.drawCircle(0, 0, R);
         g.endFill();
         m.createGradientBox(2 * (R - 4), 2 * (R - 4), 0, -(R - 4), -(R - 4));
         g.beginGradientFill(GradientType.RADIAL, [uint(s[3]), mix(uint(s[3]), 0xFFFFFF, 0.25), uint(s[3])], [1, 1, 1], [175, 225, 255], m);
         g.drawCircle(0, 0, R - 4);
         g.endFill();
         g.beginFill(rim);
         g.drawCircle(0, 0, R - 14);
         g.endFill();
         g.beginFill(uint(s[4]));
         g.drawCircle(0, 0, R - 16);
         g.endFill();
         g.beginFill(rim);
         g.drawCircle(0, 0, R - 27);
         g.endFill();
         m.createGradientBox(2 * (R - 29), 2 * (R - 29), 0, -(R - 29), -(R - 29));
         g.beginGradientFill(GradientType.RADIAL, [mix(uint(s[5]), 0xFFFFFF, 0.2), uint(s[5])], [1, 1], [0, 255], m);
         g.drawCircle(0, 0, R - 29);
         g.endFill();
         p.filters = [new GlowFilter(rim, 0.9, 16, 16, 2)];
         return p;
      }

      /** The runes and the pattern of a circle, on their own so that the chosen one turns. */
      private static function runeLayer(s:Array) : Sprite
      {
         var r:Sprite = new Sprite();
         var g:Graphics = r.graphics;
         var line:uint = uint(s[6]);
         var mid:Number = R - 21.5;
         for(var k:int = 0; k < 16; k++)
         {
            var a:Number = k * Math.PI / 8;
            var cx:Number = Math.cos(a) * mid;
            var cy:Number = Math.sin(a) * mid;
            g.lineStyle(1.6, line, 0.95);
            if(k % 2 == 0)
            {
               // a little glyph: a stroke across the band and a dot
               g.moveTo(Math.cos(a) * (mid - 3.5), Math.sin(a) * (mid - 3.5));
               g.lineTo(Math.cos(a) * (mid + 3.5), Math.sin(a) * (mid + 3.5));
               g.drawCircle(Math.cos(a + 0.12) * mid, Math.sin(a + 0.12) * mid, 1.2);
            }
            else
            {
               g.drawCircle(cx, cy, 2.4);
            }
         }
         g.lineStyle(1.5, line, 0.85);
         var inner:Number = R - 33;
         g.drawCircle(0, 0, inner);
         // a six-pointed star in the disc and a small ring at its heart
         for(var t:int = 0; t < 2; t++)
         {
            var a0:Number = -Math.PI / 2 + t * Math.PI / 3;
            g.moveTo(Math.cos(a0) * inner, Math.sin(a0) * inner);
            for(var v:int = 1; v <= 3; v++)
            {
               var av:Number = a0 + v * 2 * Math.PI / 3;
               g.lineTo(Math.cos(av) * inner, Math.sin(av) * inner);
            }
         }
         g.drawCircle(0, 0, 11);
         g.lineStyle(1, line, 0.6);
         g.drawCircle(0, 0, inner - 6);
         g.lineStyle();
         return r;
      }

      private static function mix(a:uint, b:uint, k:Number) : uint
      {
         var r:uint = ((a >> 16) & 0xFF) * (1 - k) + ((b >> 16) & 0xFF) * k;
         var g:uint = ((a >> 8) & 0xFF) * (1 - k) + ((b >> 8) & 0xFF) * k;
         var bl:uint = (a & 0xFF) * (1 - k) + (b & 0xFF) * k;
         return r << 16 | g << 8 | bl;
      }

      private function makeRing(i:int) : Sprite
      {
         var s:Array = STARTERS[i];
         var r:Sprite = new Sprite();
         var disc:Sprite = platform(s);
         r.addChild(disc);
         var rn:Sprite = runeLayer(s);
         r.addChild(rn);
         this.runes.push(rn);
         r.x = PLACES[i][0];
         r.y = PLACES[i][1];
         // the figure stands on the circle, its feet a little below the centre
         Draw2012.pet(r, int(s[0]), 0, 40, 168, 172, true);
         r.buttonMode = true;
         r.mouseChildren = false;
         r.addEventListener(MouseEvent.CLICK, function(e:MouseEvent):void
         {
            pick(i);
         });
         r.addEventListener(MouseEvent.ROLL_OVER, function(e:MouseEvent):void
         {
            disc.filters = [new GlowFilter(0xFFFFFF, 1, 20, 20, 3)];
         });
         r.addEventListener(MouseEvent.ROLL_OUT, function(e:MouseEvent):void
         {
            disc.filters = [new GlowFilter(i == picked ? 0xFFFFFF : uint(s[2]), 0.9, 16, 16, i == picked ? 3 : 2)];
         });
         this.rings.push(r);
         return r;
      }

      /** The chosen circle's runes turn slowly. */
      private function turn(e:Event) : void
      {
         if(this.picked >= 0)
         {
            this.runes[this.picked].rotation += 0.8;
         }
      }

      private function pick(i:int) : void
      {
         this.picked = i;
         for(var k:int = 0; k < this.rings.length; k++)
         {
            var disc:Sprite = this.rings[k].getChildAt(0) as Sprite;
            disc.filters = [new GlowFilter(k == i ? 0xFFFFFF : uint(STARTERS[k][2]), 0.9, 16, 16, k == i ? 3 : 2)];
            if(k != i)
            {
               this.runes[k].rotation = 0;
            }
         }
         if(this.card != null)
         {
            this.removeChild(this.card);
         }
         var s:Array = STARTERS[i];
         this.card = makeCard(s);
         var ok:Sprite = this.card.getChildByName("btnChooseStarter") as Sprite;
         ok.addEventListener(MouseEvent.CLICK, this.onOk);
         this.addChild(this.card);
         this.pointer.remove();
         this.pointer = new Pointer2012("点击", "就选它啦");
         this.pointer.toRight().pointAt(ok);
      }

      /** The card on the capsule (the picture's: 359×215 at 298, 338). */
      private static function makeCard(s:Array) : Sprite
      {
         var W:int = 360;
         var H:int = 214;
         var HB:int = 36;
         var c:Sprite = new Sprite();
         c.x = 298;
         c.y = 338;
         var g:Graphics = c.graphics;
         var m:Matrix = new Matrix();
         m.createGradientBox(W, H, Math.PI / 2, 0, 0);
         g.beginGradientFill(GradientType.LINEAR, [0xFDEAC4, 0xF8D49A], [1, 1], [0, 255], m);
         g.drawRoundRect(0, 0, W, H, 18, 18);
         g.endFill();
         // the orange band along the top
         m.createGradientBox(W, HB, Math.PI / 2, 0, 0);
         g.beginGradientFill(GradientType.LINEAR, [0xFFBD4A, 0xF8941E, 0xEE740A], [1, 1, 1], [0, 140, 255], m);
         g.moveTo(9, 0);
         g.lineTo(W - 9, 0);
         g.curveTo(W, 0, W, 9);
         g.lineTo(W, HB);
         g.lineTo(0, HB);
         g.lineTo(0, 9);
         g.curveTo(0, 0, 9, 0);
         g.endFill();
         g.lineStyle(1.5, 0xC25A06);
         g.moveTo(1, HB);
         g.lineTo(W - 1, HB);
         g.lineStyle(1, 0xFFE2A8, 0.8);
         g.moveTo(10, 2);
         g.lineTo(W - 10, 2);
         g.lineStyle(2.5, 0xD06A0C);
         g.drawRoundRect(0, 0, W, H, 18, 18);
         g.lineStyle();
         c.addChild(flame());
         var nm:TextField = Draw2012.text("<i><b>" + s[1] + "</b></i>", 24, 0xFFF6B8, true, 0xA0280A, 150, "right");
         nm.x = W - 162;
         nm.y = 2;
         c.addChild(nm);
         // its figure in a light frame, on a faint magic circle
         var face:Sprite = new Sprite();
         Draw2012.box(face.graphics, 0, 0, 160, 162, 20, 0xFFF9EA, 0xFFEFD0, 0xF0C988, 1.5);
         var fg:Graphics = face.graphics;
         fg.lineStyle(1.5, 0xF0CE8E, 0.8);
         fg.drawCircle(80, 86, 64);
         fg.drawCircle(80, 86, 54);
         fg.lineStyle(1, 0xF0CE8E, 0.6);
         for(var t:int = 0; t < 2; t++)
         {
            var a0:Number = -Math.PI / 2 + t * Math.PI / 3;
            fg.moveTo(80 + Math.cos(a0) * 54, 86 + Math.sin(a0) * 54);
            for(var v:int = 1; v <= 3; v++)
            {
               var av:Number = a0 + v * 2 * Math.PI / 3;
               fg.lineTo(80 + Math.cos(av) * 54, 86 + Math.sin(av) * 54);
            }
         }
         fg.lineStyle();
         Draw2012.pet(face, int(s[0]), 80, 152, 132, 138, true);
         face.x = 10;
         face.y = HB + 7;
         c.addChild(face);
         var desc:TextField = Draw2012.text(String(s[7]), 14, 0x6A3A0E, false, -1, 164, "left", 5);
         var lf:TextFormat = desc.getTextFormat();
         lf.leading = 3;
         desc.setTextFormat(lf);
         desc.height = 112;
         desc.x = 180;
         desc.y = HB + 8;
         c.addChild(desc);
         var ok:Sprite = chooseButton();
         ok.name = "btnChooseStarter";
         ok.x = 207;
         ok.y = H - 54;
         c.addChild(ok);
         c.filters = [new DropShadowFilter(3, 90, 0x000000, 0.35, 8, 8)];
         return c;
      }

      /** The light flame curling to the right at the band's left end. */
      private static function flame() : Shape
      {
         var f:Shape = new Shape();
         var g:Graphics = f.graphics;
         g.beginFill(0xFFF4BE);
         g.moveTo(14, 20);
         g.curveTo(13, 9, 26, 9);
         g.curveTo(44, 9, 70, 15);
         g.curveTo(50, 13, 38, 16);
         g.curveTo(52, 18, 64, 24);
         g.curveTo(46, 22, 34, 23);
         g.curveTo(42, 26, 52, 30);
         g.curveTo(34, 30, 26, 27);
         g.curveTo(14, 28, 14, 20);
         g.endFill();
         g.beginFill(0xF8941E);
         g.drawCircle(22, 18, 3.5);
         g.endFill();
         f.filters = [new GlowFilter(0xFFE08A, 0.8, 4, 4, 2), new BlurFilter(0.6, 0.6)];
         return f;
      }

      /** 就选它啦: an orange rounded button with an edge and white words. */
      private static function chooseButton() : Sprite
      {
         var b:Sprite = new Sprite();
         var w:int = 112;
         var h:int = 40;
         var g:Graphics = b.graphics;
         var m:Matrix = new Matrix();
         m.createGradientBox(w, h, Math.PI / 2, 0, 0);
         g.lineStyle(2, 0xB24C00);
         g.beginGradientFill(GradientType.LINEAR, [0xFFD070, 0xF8961E, 0xE86C04], [1, 1, 1], [0, 130, 255], m);
         g.drawRoundRect(0, 0, w, h, 16, 16);
         g.endFill();
         g.lineStyle(1, 0xFFE6A8, 0.9);
         g.drawRoundRect(3, 3, w - 6, h - 6, 12, 12);
         g.lineStyle();
         var t:TextField = Draw2012.centered("<b>就选它啦</b>", 18, 0xFFFFFF, w, true, 0x8A3200);
         t.y = (h - 24) / 2;
         b.addChild(t);
         b.buttonMode = true;
         b.mouseChildren = false;
         b.addEventListener(MouseEvent.ROLL_OVER, function(e:MouseEvent):void
         {
            b.filters = [new GlowFilter(0xFFF6A0, 1, 8, 8, 2)];
         });
         b.addEventListener(MouseEvent.ROLL_OUT, function(e:MouseEvent):void
         {
            b.filters = [];
         });
         return b;
      }

      private function onOk(e:MouseEvent) : void
      {
         if(this.picked < 0)
         {
            return;
         }
         var race:int = int(STARTERS[this.picked][0]);
         this.close();
         if(this.onChosen != null)
         {
            this.onChosen(race);
         }
      }

      public function close() : void
      {
         this.removeEventListener(Event.ENTER_FRAME, this.turn);
         this.pointer.remove();
         if(this.parent != null)
         {
            this.parent.removeChild(this);
         }
      }
   }
}
