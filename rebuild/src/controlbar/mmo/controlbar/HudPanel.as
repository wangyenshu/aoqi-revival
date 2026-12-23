// REBUILT: a small panel in the bar's colours (cream, a brown edge) for the parts of the 2014
// interface no picture shows: the chat record and the faces. RECONSTRUCTED look.
package mmo.controlbar
{
   import flash.display.Sprite;
   import flash.events.MouseEvent;
   import flash.text.TextField;
   import flash.text.TextFormat;

   public class HudPanel extends Sprite
   {
      protected var w:int;
      protected var h:int;

      public function HudPanel(w:int, h:int, title:String)
      {
         super();
         this.w = w;
         this.h = h;
         graphics.lineStyle(3, 0x6B3A0A);
         graphics.beginFill(0xFDE9A6);
         graphics.drawRoundRect(0, 0, w, h, 16, 16);
         graphics.endFill();
         graphics.lineStyle(1, 0xFFFFFF, 0.8);
         graphics.beginFill(0xFFFBEA);
         graphics.drawRoundRect(6, 22, w - 12, h - 28, 10, 10);
         graphics.endFill();
         var t:TextField = new TextField();
         t.defaultTextFormat = new TextFormat("宋体", 12, 0x6B3A0A, true);
         t.selectable = false;
         t.mouseEnabled = false;
         t.width = w - 40;
         t.height = 18;
         t.x = 10;
         t.y = 3;
         t.text = title;
         addChild(t);
         var close:Sprite = new Sprite();
         close.graphics.lineStyle(2, 0x6B3A0A);
         close.graphics.beginFill(0xF4B93A);
         close.graphics.drawCircle(0, 0, 8);
         close.graphics.endFill();
         close.graphics.lineStyle(2, 0xFFFFFF);
         close.graphics.moveTo(-3, -3);
         close.graphics.lineTo(3, 3);
         close.graphics.moveTo(3, -3);
         close.graphics.lineTo(-3, 3);
         close.x = w - 13;
         close.y = 12;
         close.buttonMode = true;
         close.addEventListener(MouseEvent.CLICK, function(e:MouseEvent):void
         {
            hide();
         });
         addChild(close);
      }

      public function hide() : void
      {
         if(parent != null)
         {
            parent.removeChild(this);
         }
      }
   }
}
