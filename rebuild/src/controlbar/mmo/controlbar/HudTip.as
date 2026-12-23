// REBUILT: the name of an interface button under the mouse, in the bar's colours (the 2014 tips
// are lost).
package mmo.controlbar
{
   import flash.display.DisplayObject;
   import flash.display.Sprite;
   import flash.geom.Point;
   import flash.text.TextField;
   import flash.text.TextFieldAutoSize;
   import flash.text.TextFormat;
   import flash.utils.clearTimeout;
   import flash.utils.setTimeout;
   import mmo.loader.layer.LayerManager;

   public class HudTip
   {
      private static var tip:Sprite;
      private static var text:TextField;

      public static function show(s:String, over:DisplayObject) : void
      {
         if(tip == null)
         {
            tip = new Sprite();
            tip.mouseEnabled = false;
            tip.mouseChildren = false;
            text = new TextField();
            text.defaultTextFormat = new TextFormat("宋体", 12, 0x5A2E00, true);
            text.autoSize = TextFieldAutoSize.LEFT;
            text.selectable = false;
            text.x = 6;
            text.y = 2;
            tip.addChild(text);
         }
         text.text = s;
         tip.graphics.clear();
         tip.graphics.lineStyle(1.5, 0x7A4A10);
         tip.graphics.beginFill(0xFFF8DC);
         tip.graphics.drawRoundRect(0, 0, text.width + 12, text.height + 4, 8, 8);
         tip.graphics.endFill();
         var p:Point = over.localToGlobal(new Point(over.width / 2, 0));
         tip.x = Math.max(2, Math.min(958 - tip.width, p.x - tip.width / 2));
         tip.y = Math.max(2, p.y - tip.height - 4);
         LayerManager.getBaseTips().addChild(tip);
      }

      private static var noteTimer:uint;

      /** A tip that stays a few seconds (a word about a button that does nothing yet). */
      public static function note(s:String, over:DisplayObject) : void
      {
         show(s, over);
         clearTimeout(noteTimer);
         noteTimer = setTimeout(hide, 3500);
      }

      public static function hide() : void
      {
         if(tip != null && tip.parent != null)
         {
            tip.parent.removeChild(tip);
         }
      }
   }
}
