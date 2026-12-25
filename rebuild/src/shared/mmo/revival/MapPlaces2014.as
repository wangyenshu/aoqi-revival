// REVIVAL: the world map's bar of common places as it was in 2013 (RECONSTRUCTED).
// The live bar (map/common_icon.swf, a later copy) has seven places of later years (召唤圣地,
// 精灵医院, 商业街, 奥奇广场, 战神圣殿, 星光大道, 星神馆, and the later hot and weekly icons). The 2014
// map is lost; the nearest surviving picture of its bar is a screenshot of the world map of January
// 2013 on the official site (aoqi.100bt.com/xinde/1358233228967_.jpg, Wayback Machine 2013-03-07,
// a capture in game/): nine bubbles on two rows. tools/make_map_bar2013.py cuts that bar out at
// build time (map2013-bar.png; the "you are here" head that covered VIP殿堂 painted out, its name
// plate cleared and written again here); it is shown in place of the live bar, with a hit area on
// each bubble that goes to its place.
// hideNamesOf: the live map's places of later years are hidden (the 2014 configuration does not know
// them), and so are their names, which the map's pictures hold apart from the places' buttons.
package mmo.revival
{
   import flash.display.Bitmap;
   import flash.display.DisplayObject;
   import flash.display.DisplayObjectContainer;
   import flash.display.MovieClip;
   import flash.display.SimpleButton;
   import flash.display.Sprite;
   import flash.events.MouseEvent;
   import flash.filters.GlowFilter;
   import flash.geom.Matrix;
   import flash.geom.Point;
   import flash.geom.Rectangle;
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

      // each bubble: its place and where its hit area goes in the screenshot (the picture's centre
      // is 4 px above that point, the name plate 10–32 px below it), measured on the bar's picture
      private static const PLACES:Array = [
         ["vipsquare", 320, 452], ["square", 418, 452], ["academy", 528, 452], ["xingshen", 634, 454],
         ["xinghuitemple", 270, 508], ["business", 370, 506], ["bazaar", 472, 506], ["center", 578, 506], ["familycity", 692, 508]];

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
            // The picture takes no clicks (a picture's box would take them all, its clear corners
            // too, and the areas of the map under them, 竞技空间, could not be clicked there); the
            // platform under the bubbles takes them, as the bar of the game did.
            var picLayer:Sprite = new Sprite();
            picLayer.mouseEnabled = false;
            picLayer.mouseChildren = false;
            picLayer.addChild(pic);
            holder.addChild(picLayer);
            var platform:Sprite = new Sprite();
            var cx:Number = AT_X + (475 - 150);
            var cy:Number = AT_Y + (548 - 418);
            platform.graphics.beginFill(0xFFFFFF, 0);
            platform.graphics.moveTo(cx - 300, cy + 10);
            for(var k:int = 0; k <= 24; k++)
            {
               var t:Number = Math.PI + Math.PI * k / 24;
               platform.graphics.lineTo(cx + 300 * Math.cos(t), cy + 85 * Math.sin(t));
            }
            platform.graphics.lineTo(cx + 300, cy + 10);
            platform.graphics.endFill();
            holder.addChild(platform);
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

      // Hides each name among the children of names that belongs to a hidden one of buttons (the
      // places, or the areas, of later years): a name belongs to the smallest button whose box holds
      // its centre, else to the nearest button (within 160 pixels). Boxes are taken in space.
      public static function hideNamesOf(buttons:*, names:DisplayObjectContainer, space:DisplayObject) : void
      {
         try
         {
            var list:Array = [];
            var boxes:Array = [];
            var anyHidden:Boolean = false;
            for each(var b:DisplayObject in buttons)
            {
               if(b == null)
               {
                  continue;
               }
               list.push(b);
               boxes.push(boxOf(b,space));
               if(!b.visible)
               {
                  anyHidden = true;
               }
            }
            if(!anyHidden || names == null)
            {
               return;
            }
            for(var i:int = 0; i < names.numChildren; i++)
            {
               var c:DisplayObject = names.getChildAt(i);
               if(c == null || list.indexOf(c) >= 0 || c.name.indexOf("scene_") == 0 || c.name.indexOf("area_") == 0)
               {
                  continue;
               }
               var r:Rectangle = c.getBounds(space);
               if(r.width <= 0 || r.width > 260 || r.height > 120)
               {
                  continue;
               }
               var px:Number = r.x + r.width / 2;
               var py:Number = r.y + r.height / 2;
               var at:int = -1;
               var best:Number = Number.MAX_VALUE;
               var j:int;
               var q:Rectangle;
               for(j = 0; j < list.length; j++)
               {
                  q = boxes[j];
                  if(q.contains(px,py) && q.width * q.height < best)
                  {
                     best = q.width * q.height;
                     at = j;
                  }
               }
               if(at < 0)
               {
                  best = 160;
                  for(j = 0; j < list.length; j++)
                  {
                     q = boxes[j];
                     var d:Number = Math.sqrt(Math.pow(q.x + q.width / 2 - px,2) + Math.pow(q.y + q.height / 2 - py,2));
                     if(d < best)
                     {
                        best = d;
                        at = j;
                     }
                  }
               }
               if(at >= 0 && !DisplayObject(list[at]).visible)
               {
                  c.visible = false;
               }
            }
         }
         catch(e:Error)
         {
         }
      }

      // A place's box in space. The areas of the world map are buttons with nothing in their up
      // state (the island is the map's picture; the button lights it on the mouse): their box is
      // their hit area's.
      private static function boxOf(o:DisplayObject, space:DisplayObject) : Rectangle
      {
         var r:Rectangle = o.getBounds(space);
         var btn:SimpleButton = o as SimpleButton;
         if(btn == null || r.width > 0 && r.height > 0)
         {
            return r;
         }
         var h:DisplayObject = btn.hitTestState != null ? btn.hitTestState : btn.overState;
         if(h == null)
         {
            return r;
         }
         var m:Matrix = h.transform.matrix.clone();
         var p:DisplayObject = o;
         while(p != null && p != space)
         {
            m.concat(p.transform.matrix);
            p = p.parent;
         }
         if(p != space)
         {
            return r;
         }
         var lr:Rectangle = h.getBounds(h);
         var x0:Number = Number.MAX_VALUE;
         var y0:Number = Number.MAX_VALUE;
         var x1:Number = -Number.MAX_VALUE;
         var y1:Number = -Number.MAX_VALUE;
         for each(var c:Point in [lr.topLeft, new Point(lr.right,lr.top), lr.bottomRight, new Point(lr.left,lr.bottom)])
         {
            var t:Point = m.transformPoint(c);
            x0 = Math.min(x0,t.x);
            y0 = Math.min(y0,t.y);
            x1 = Math.max(x1,t.x);
            y1 = Math.max(y1,t.y);
         }
         return new Rectangle(x0,y0,x1 - x0,y1 - y0);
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
