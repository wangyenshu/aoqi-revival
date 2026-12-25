// REVIVAL: the world map's bar of common places as it was in 2013 (RECONSTRUCTED).
// The live bar (map/common_icon.swf, a later copy) has seven places of later years (召唤圣地,
// 精灵医院, 商业街, 奥奇广场, 战神圣殿, 星光大道, 星神馆, and the later hot and weekly icons). The 2014
// map is lost; the nearest surviving picture of its bar is a screenshot of the world map of January
// 2013 on the official site (aoqi.100bt.com/xinde/1358233228967_.jpg, Wayback Machine 2013-03-07,
// a capture in game/): nine bubbles on two rows. tools/make_map_bar2013.py cuts that bar out at
// build time (map2013-bar.png; the "you are here" head that covered VIP殿堂 painted out, its name
// plate cleared and written again here); it is shown in place of the live bar, with a hit area on
// each bubble that goes to its place.
package mmo.revival
{
   import flash.display.Bitmap;
   import flash.display.DisplayObject;
   import flash.display.MovieClip;
   import flash.display.Sprite;
   import flash.events.MouseEvent;
   import flash.filters.GlowFilter;
   import flash.text.TextField;
   import flash.text.TextFieldAutoSize;
   import flash.text.TextFormat;

   public class MapPlaces2014
   {
      [Embed(source="/map2013-bar.png")]
      private static const Bar2013:Class;

      // where the bar's picture (x 150–800, y 418–558 of the screenshot) goes on the stage
      private static const AT_X:Number = 150 + 12;
      private static const AT_Y:Number = 418 + 8;

      // each bubble: its place and its centre in the screenshot
      private static const PLACES:Array = [
         ["vipsquare", 302, 462], ["square", 417, 453], ["academy", 530, 453], ["xingshen", 642, 457],
         ["xinghuitemple", 240, 497], ["business", 355, 497], ["bazaar", 470, 503], ["center", 584, 505], ["familycity", 697, 500]];

      private static var spots:Object = {};

      public function MapPlaces2014()
      {
         super();
      }

      // Hides the live bar (liveBar) and puts the 2013 one in holder; jump(scene) goes to a place.
      public static function bar2013(holder:Sprite, liveBar:DisplayObject, jump:Function) : void
      {
         try
         {
            var pic:Bitmap = new Bar2013() as Bitmap;
            pic.smoothing = true;
            pic.x = AT_X;
            pic.y = AT_Y;
            holder.addChild(pic);
            liveBar.visible = false;
            // VIP殿堂's name plate (cleared under the head) written again
            var tf:TextField = new TextField();
            tf.selectable = false;
            tf.mouseEnabled = false;
            tf.autoSize = TextFieldAutoSize.LEFT;
            tf.defaultTextFormat = new TextFormat("_sans", 12, 0x4A2200, true);
            tf.text = "VIP殿堂";
            tf.x = AT_X + (314 - 150) - tf.width / 2;
            tf.y = AT_Y + (475 - 418) - tf.height / 2;
            tf.filters = [new GlowFilter(0xFFF2B0, 0.9, 3, 3, 3)];
            holder.addChild(tf);
            spots = {};
            for each(var p:Array in PLACES)
            {
               holder.addChild(spot(String(p[0]), AT_X + p[1] - 150, AT_Y + p[2] - 418, jump));
            }
         }
         catch(e:Error)
         {
            liveBar.visible = true;
         }
      }

      private static function spot(scene:String, cx:Number, cy:Number, jump:Function) : Sprite
      {
         var s:Sprite = new Sprite();
         s.name = "map2013_" + scene;
         s.x = cx;
         s.y = cy;
         s.graphics.beginFill(0xFFFFFF, 0.01);
         s.graphics.drawCircle(0, -4, 30);
         s.graphics.drawRoundRect(-36, 10, 72, 22, 14, 14);
         s.graphics.endFill();
         s.buttonMode = true;
         s.useHandCursor = true;
         var lit:Sprite = new Sprite();
         lit.graphics.beginFill(0xFFFFFF, 0.22);
         lit.graphics.drawCircle(0, -4, 30);
         lit.graphics.endFill();
         lit.visible = false;
         lit.mouseEnabled = false;
         s.addChild(lit);
         s.addEventListener(MouseEvent.ROLL_OVER, function(e:MouseEvent):void
         {
            lit.visible = true;
         });
         s.addEventListener(MouseEvent.ROLL_OUT, function(e:MouseEvent):void
         {
            lit.visible = false;
         });
         s.addEventListener(MouseEvent.CLICK, function(e:MouseEvent):void
         {
            try
            {
               jump(scene);
            }
            catch(err:Error)
            {
            }
         });
         spots[scene] = s;
         return s;
      }

      // The game's "you are here" head on the bubble of the place the player is in.
      public static function markHere(tx:MovieClip, scene:String) : void
      {
         var s:Sprite = spots[scene] as Sprite;
         if(tx == null || s == null)
         {
            return;
         }
         tx.x = 0;
         tx.y = -8;
         s.addChild(tx);
      }
   }
}
