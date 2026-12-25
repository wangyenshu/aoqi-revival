// REBUILT: the choice of the first 精灵 in the 2012 newbie quest (the panel of the 2012 script is lost).
// After the walkthrough's picture (aoqi.100bt.com/gonglue/22580.html, May 2012): over the dimmed
// 精灵中心, "选择属于你的精灵吧!" and the three starting 精灵 of the pet dictionary ("初始精灵") in
// rings of their colours, 小酷 (green), 小爆 (orange, in the middle) and 小蓝 (blue); the one clicked
// gets a card below with its name and its dictionary text, and the card's 就选它啦 chooses it.
package mmo.revival.newbie2012
{
   import flash.display.GradientType;
   import flash.display.Shape;
   import flash.display.Sprite;
   import flash.display.Stage;
   import flash.events.MouseEvent;
   import flash.filters.GlowFilter;
   import flash.geom.Matrix;
   import mmo.loader.LoaderContainer;

   public class StarterPanel2012 extends Sprite
   {
      /** [race, name, ring colour, inner colour, dictionary text] */
      private static const STARTERS:Array = [
         [4, "小酷", 0x7ED321, 0xD8F7A8, "草原之子就是我。浑身都是青草的香气。甚至对陌生人都很热情。很小的时候就善于在战斗中运用技巧性。"],
         [1, "小爆", 0xFF8A1E, 0xFFE0A8, "烈火中诞生的龙宝宝，小小的身体却有大大的爆发力。坚定的眼神是它的标志，其实是个容易害羞的家伙。"],
         [7, "小蓝", 0x36B4F0, 0xC8EEFF, "最纯净的水之结晶，幻化出了可爱的小蓝。水的特性就是能随意的变化形状，调皮的小蓝就总是用各种变形来捣蛋。"]];

      private static const PLACES:Array = [[290, 215], [480, 180], [670, 215]];

      private var onChosen:Function;
      private var rings:Array = [];
      private var card:Sprite;
      private var picked:int = -1;
      private var pointer:Pointer2012;

      public function StarterPanel2012(onChosen:Function)
      {
         super();
         this.onChosen = onChosen;
         this.name = "revivalStarterPanel";
         var dim:Shape = new Shape();
         dim.graphics.beginFill(0x000000, 0.6);
         dim.graphics.drawRect(0, 0, 960, 560);
         dim.graphics.endFill();
         this.addChild(dim);
         var title:Sprite = new Sprite();
         var t:* = Draw2012.text("<b>选择属于你的<font color='#FFE600'>精灵</font>吧!</b>", 30, 0xFFFFFF, true, 0xE04A00);
         t.x = 480 - t.width / 2;
         t.y = 26;
         title.addChild(t);
         this.addChild(title);
         for(var i:int = 0; i < STARTERS.length; i++)
         {
            this.addChild(this.makeRing(i));
         }
         this.pointer = new Pointer2012("点击", "精灵", "选择伙伴", true);
      }

      public static function show(onChosen:Function) : StarterPanel2012
      {
         var p:StarterPanel2012 = new StarterPanel2012(onChosen);
         var stage:Stage = LoaderContainer.instance.stage;
         stage.addChild(p);
         p.pointer.pointAt(p.rings[1]);
         return p;
      }

      private function makeRing(i:int) : Sprite
      {
         var s:Array = STARTERS[i];
         var r:Sprite = new Sprite();
         var m:Matrix = new Matrix();
         m.createGradientBox(150, 150, Math.PI / 2, -75, -75);
         r.graphics.lineStyle(6, uint(s[2]));
         r.graphics.beginGradientFill(GradientType.RADIAL, [uint(s[3]), uint(s[2])], [1, 1], [60, 255], m);
         r.graphics.drawCircle(0, 0, 72);
         r.graphics.endFill();
         r.graphics.lineStyle(2, 0xFFFFFF, 0.9);
         r.graphics.drawCircle(0, 0, 62);
         r.x = PLACES[i][0];
         r.y = PLACES[i][1];
         Draw2012.pet(r, int(s[0]), 0, 4, 112, 112);
         r.buttonMode = true;
         r.mouseChildren = false;
         r.addEventListener(MouseEvent.CLICK, function(e:MouseEvent):void
         {
            pick(i);
         });
         r.addEventListener(MouseEvent.ROLL_OVER, function(e:MouseEvent):void
         {
            r.filters = [new GlowFilter(0xFFFFFF, 1, 16, 16, 3)];
         });
         r.addEventListener(MouseEvent.ROLL_OUT, function(e:MouseEvent):void
         {
            r.filters = i == picked ? [new GlowFilter(0xFFF35A, 1, 18, 18, 4)] : [];
         });
         this.rings.push(r);
         return r;
      }

      private function pick(i:int) : void
      {
         this.picked = i;
         for(var k:int = 0; k < this.rings.length; k++)
         {
            this.rings[k].filters = k == i ? [new GlowFilter(0xFFF35A, 1, 18, 18, 4)] : [];
            this.rings[k].scaleX = this.rings[k].scaleY = k == i ? 1.08 : 1;
         }
         if(this.card != null)
         {
            this.removeChild(this.card);
         }
         var s:Array = STARTERS[i];
         this.card = Draw2012.panel(360, 190);
         this.card.x = 300;
         this.card.y = 330;
         var face:Sprite = new Sprite();
         Draw2012.box(face.graphics, 0, 0, 104, 110, 18, 0xFFFFFF, uint(s[3]), uint(s[2]), 3);
         Draw2012.pet(face, int(s[0]), 52, 55, 90, 96);
         face.x = 20;
         face.y = 34;
         this.card.addChild(face);
         var nm:* = Draw2012.centered("<b>" + s[1] + "</b>", 22, uint(s[2]), 200, true, 0xFFFFFF);
         nm.x = 140;
         nm.y = 16;
         this.card.addChild(nm);
         var desc:* = Draw2012.text(String(s[4]), 13, 0x5A3A12, false, -1, 196, "left", 5);
         desc.x = 140;
         desc.y = 48;
         this.card.addChild(desc);
         var ok:Sprite = Draw2012.button("就选它啦", 108, 32);
         ok.name = "btnChooseStarter";
         ok.x = 200;
         ok.y = 146;
         ok.addEventListener(MouseEvent.CLICK, this.onOk);
         this.card.addChild(ok);
         this.addChild(this.card);
         this.pointer.remove();
         this.pointer = new Pointer2012("点击", "就选它啦");
         this.pointer.pointAt(ok);
      }

      private function onOk(e:MouseEvent) : void
      {
         if(this.picked < 0)
         {
            return;
         }
         var race:int = int(STARTERS[this.picked][0]);
         this.pointer.remove();
         if(this.parent != null)
         {
            this.parent.removeChild(this);
         }
         if(this.onChosen != null)
         {
            this.onChosen(race);
         }
      }

      public function close() : void
      {
         this.pointer.remove();
         if(this.parent != null)
         {
            this.parent.removeChild(this);
         }
      }
   }
}
