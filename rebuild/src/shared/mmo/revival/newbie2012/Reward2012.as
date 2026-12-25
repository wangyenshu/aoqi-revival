// REBUILT: the end of the 2012 newbie quest, after the walkthrough's last picture
// (aoqi.100bt.com/gonglue/22580.html): the screen dims, 小迈 stands on a glowing circle and says
// "我们一起去冒险吧！". A click (or a few seconds) ends it.
package mmo.revival.newbie2012
{
   import flash.display.GradientType;
   import flash.display.Shape;
   import flash.display.Sprite;
   import flash.display.Stage;
   import flash.events.Event;
   import flash.events.MouseEvent;
   import flash.filters.GlowFilter;
   import flash.geom.Matrix;
   import flash.utils.clearTimeout;
   import flash.utils.setTimeout;
   import mmo.loader.LoaderContainer;

   public class Reward2012 extends Sprite
   {
      private var then:Function;
      private var circle:Shape;
      private var timer:uint;
      private var t:int = 0;

      public function Reward2012(raceId:int, words:String, then:Function)
      {
         super();
         this.then = then;
         this.name = "revivalNewbieReward";
         this.graphics.beginFill(0x0A1430, 0.6);
         this.graphics.drawRect(0, 0, 960, 560);
         this.graphics.endFill();
         this.circle = new Shape();
         var m:Matrix = new Matrix();
         m.createGradientBox(300, 110, 0, -150, -55);
         this.circle.graphics.beginGradientFill(GradientType.RADIAL, [0x9FF6FF, 0x2FA8E0, 0x2FA8E0], [0.9, 0.5, 0], [0, 150, 255], m);
         this.circle.graphics.drawEllipse(-150, -55, 300, 110);
         this.circle.graphics.endFill();
         this.circle.graphics.lineStyle(3, 0xBFFBFF, 0.9);
         this.circle.graphics.drawEllipse(-110, -38, 220, 76);
         this.circle.graphics.lineStyle(2, 0xBFFBFF, 0.6);
         this.circle.graphics.drawEllipse(-80, -27, 160, 54);
         this.circle.x = 480;
         this.circle.y = 420;
         this.circle.filters = [new GlowFilter(0x6FE8FF, 1, 20, 20, 2)];
         this.addChild(this.circle);
         var figure:Sprite = new Sprite();
         figure.filters = [new GlowFilter(0xBFFBFF, 0.8, 24, 24, 2)];
         Draw2012.pet(figure, raceId, 480, 320, 220, 220);
         this.addChild(figure);
         var w:* = Draw2012.text("<b>" + words + "</b>", 34, 0xFFFFFF, true, 0xE04A00);
         w.x = 480 - w.width / 2;
         w.y = 120;
         this.addChild(w);
         this.buttonMode = true;
         this.addEventListener(MouseEvent.CLICK, this.finish);
         this.addEventListener(Event.ENTER_FRAME, this.onFrame);
         this.timer = setTimeout(this.finish, 4500);
      }

      public static function show(raceId:int, words:String, then:Function) : void
      {
         var stage:Stage = LoaderContainer.instance.stage;
         stage.addChild(new Reward2012(raceId, words, then));
      }

      private function onFrame(e:Event) : void
      {
         this.t++;
         this.circle.scaleX = this.circle.scaleY = 1 + 0.04 * Math.sin(this.t / 5);
      }

      private function finish(e:* = null) : void
      {
         clearTimeout(this.timer);
         this.removeEventListener(MouseEvent.CLICK, this.finish);
         this.removeEventListener(Event.ENTER_FRAME, this.onFrame);
         if(this.parent != null)
         {
            this.parent.removeChild(this);
         }
         var f:Function = this.then;
         this.then = null;
         if(f != null)
         {
            f();
         }
      }
   }
}
