// REBUILT: the pointer of the 2012 newbie quest, as its walkthrough's pictures show it
// (aoqi.100bt.com/gonglue/22580.html: "购买一个 精灵球" over the shop's 购买, "点击进行 补血" over the
// 魔术之泉): a dark bubble with a few words, the word to act on in yellow, above a ring of changing
// colours and a mouse over the thing to press. It follows its target (found by name, or given) while it
// is shown, and stays above the game's panels (it is on the stage itself). It takes no clicks.
package mmo.revival.newbie2012
{
   import flash.display.DisplayObject;
   import flash.display.GradientType;
   import flash.display.Shape;
   import flash.display.Sprite;
   import flash.display.Stage;
   import flash.events.Event;
   import flash.filters.GlowFilter;
   import flash.geom.Matrix;
   import flash.geom.Rectangle;
   import flash.text.TextField;
   import mmo.loader.LoaderContainer;

   public class Pointer2012 extends Sprite
   {
      private var target:DisplayObject;
      private var targetName:String;
      private var fixedX:Number = NaN;
      private var fixedY:Number = NaN;
      private var ring:Shape;
      private var mouse:Shape;
      private var bubble:Sprite;
      private var t:int = 0;
      private var below:Boolean;
      private var side:String = "";
      private var tip:Shape;
      private var bubbleW:Number = 0;

      /** `before` + yellow `word` + `after` (e.g. "点击", "战术", "按钮"); the bubble above the ring, or
       *  below it when `below`. */
      public function Pointer2012(before:String, word:String, after:String = "", below:Boolean = false)
      {
         super();
         this.mouseEnabled = false;
         this.mouseChildren = false;
         this.name = "revivalNewbiePointer";
         this.below = below;
         this.ring = new Shape();
         var m:Matrix = new Matrix();
         m.createGradientBox(64, 64, 0, -32, -32);
         this.ring.graphics.lineStyle(6);
         this.ring.graphics.lineGradientStyle(GradientType.LINEAR, [0xFF3B3B, 0xFFD23B, 0x4BE04B, 0x3BC8FF, 0xB45BFF], [1, 1, 1, 1, 1], [0, 64, 128, 192, 255], m);
         this.ring.graphics.drawCircle(0, 0, 28);
         this.ring.filters = [new GlowFilter(0xFFFFFF, 0.9, 6, 6, 2)];
         this.addChild(this.ring);
         this.mouse = new Shape();
         this.mouse.graphics.lineStyle(2, 0x6A6A6A);
         this.mouse.graphics.beginFill(0xFFFFFF);
         this.mouse.graphics.drawEllipse(-11, -16, 22, 32);
         this.mouse.graphics.endFill();
         this.mouse.graphics.moveTo(-11, -3);
         this.mouse.graphics.lineTo(11, -3);
         this.mouse.graphics.moveTo(0, -16);
         this.mouse.graphics.lineTo(0, -3);
         this.mouse.rotation = -30;
         this.mouse.x = 22;
         this.mouse.y = 20;
         this.addChild(this.mouse);
         this.bubble = new Sprite();
         var words:TextField = Draw2012.text("<b>" + before + " <font color='#FFE24A' size='20'><u>" + word + "</u></font> " + after + "</b>", 17, 0xFFFFFF, true);
         var w:Number = words.width + 34;
         var h:Number = 40;
         this.bubble.graphics.lineStyle(3, 0xFFC21E);
         this.bubble.graphics.beginFill(0x13213A, 0.92);
         this.bubble.graphics.drawRoundRect(-w / 2, -h / 2, w, h, 36, 36);
         this.bubble.graphics.endFill();
         this.bubble.graphics.lineStyle();
         this.bubbleW = w;
         this.tip = new Shape();
         this.drawTip(below ? "below" : "above");
         this.bubble.addChild(this.tip);
         words.x = -words.width / 2;
         words.y = -words.height / 2;
         this.bubble.addChild(words);
         this.bubble.y = below ? 70 : -70;
         this.addChild(this.bubble);
      }

      /** The bubble to the right of the ring (its tip pointing left), where above or below it
       *  would cover what the player has to read. */
      public function toRight() : Pointer2012
      {
         this.side = "right";
         this.drawTip("right");
         return this;
      }

      private function drawTip(where:String) : void
      {
         var g:* = this.tip.graphics;
         var h:Number = 40;
         g.clear();
         g.beginFill(0xFFC21E);
         if(where == "right")
         {
            g.moveTo(-this.bubbleW / 2, -9);
            g.lineTo(-this.bubbleW / 2, 9);
            g.lineTo(-this.bubbleW / 2 - 12, 0);
         }
         else
         {
            var tipDir:int = where == "below" ? -1 : 1;
            g.moveTo(-9, tipDir * (h / 2));
            g.lineTo(9, tipDir * (h / 2));
            g.lineTo(0, tipDir * (h / 2 + 12));
         }
         g.endFill();
      }

      /** Shows the pointer over `target`, followed while it moves. */
      public function pointAt(target:DisplayObject) : Pointer2012
      {
         this.target = target;
         this.targetName = null;
         return this.show();
      }

      /** Shows the pointer over the topmost shown display object of that name (looked up again
       *  while it is missing). */
      public function pointAtName(name:String) : Pointer2012
      {
         this.target = null;
         this.targetName = name;
         return this.show();
      }

      /** Shows the pointer at a place of the stage. */
      public function pointAtXY(x:Number, y:Number) : Pointer2012
      {
         this.target = null;
         this.targetName = null;
         this.fixedX = x;
         this.fixedY = y;
         return this.show();
      }

      private function show() : Pointer2012
      {
         var stage:Stage = LoaderContainer.instance.stage;
         stage.addChild(this);
         this.removeEventListener(Event.ENTER_FRAME, this.onFrame);
         this.addEventListener(Event.ENTER_FRAME, this.onFrame);
         this.onFrame(null);
         return this;
      }

      public function remove() : void
      {
         this.removeEventListener(Event.ENTER_FRAME, this.onFrame);
         if(this.parent != null)
         {
            this.parent.removeChild(this);
         }
         this.target = null;
      }

      private function onFrame(e:Event) : void
      {
         var stage:Stage = LoaderContainer.instance.stage;
         if(this.parent != null && this.parent.getChildIndex(this) != this.parent.numChildren - 1)
         {
            this.parent.setChildIndex(this, this.parent.numChildren - 1);
         }
         this.t++;
         this.ring.rotation += 6;
         var pulse:Number = 1 + 0.08 * Math.sin(this.t / 4);
         this.ring.scaleX = this.ring.scaleY = pulse;
         this.mouse.y = 20 + 3 * Math.sin(this.t / 3);
         if(this.targetName != null && (this.target == null || this.target.stage == null) && this.t % 8 == 1)
         {
            this.target = Draw2012.find(stage, this.targetName);
         }
         if(this.target != null)
         {
            if(this.target.stage == null || !this.target.visible)
            {
               this.visible = false;
               return;
            }
            var b:Rectangle = this.target.getBounds(stage);
            this.x = b.x + b.width / 2;
            this.y = b.y + b.height / 2;
            this.visible = true;
         }
         else if(!isNaN(this.fixedX))
         {
            this.x = this.fixedX;
            this.y = this.fixedY;
            this.visible = true;
         }
         else
         {
            this.visible = false;
         }
         if(this.side == "right")
         {
            this.bubble.x = 44 + this.bubbleW / 2;
            this.bubble.y = 0;
            return;
         }
         // keep the bubble on the screen
         var half:Number = this.bubble.width / 2;
         this.bubble.x = Math.max(half + 4 - this.x, Math.min(960 - half - 4 - this.x, 0));
         this.bubble.y = this.below || this.y < 90 ? 70 : -70;
      }
   }
}
