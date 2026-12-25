// REVIVAL: the newbie quest's guides over the 2014 interface. The newbie quests are the copies of 2016
// (taskext/task0, task1: the 2014 ones are lost). Their guides (mmo.task1.Task1UseMaterialMask,
// Task1UseMapMask, Task6PackageHealMask; Task4Movie only rings it) dim the screen but for a hole,
// with a ring, an arrow and a few words, over the part of the 2016 interface to press: a button of the bar of 2015, a part of the
// bag of 2016, a place on the map of 2016. The 2014 interface has these parts elsewhere. For each
// frame of a guide this finds the part it points at, by the name the 2014 interface gives it (the
// bar's buttons keep the live bar's names; the bag names its parts, see petpackage2014/BagPanel; a
// dialog's OK button is btnOK; the map's places are scene_<scene>, the 2013 bar's map2013_<scene>; of
// names written "a|b" the first found counts: the 2014 configuration puts 精灵医院 on the map under
// 中心大道, its map scene, ms="center"), and moves the guide so that its
// hole lies over that part. Where the moved guide no longer covers the screen, the screen is dimmed
// and blocked in the guide's own colour (black at 50%), so that only the hole lets a click through;
// the guide's dimming shape has a thin red outline at the edges of the screen, which a moved guide
// would show, so a moved guide is clipped a few pixels inside its edges (and the fill meets it there).
// The holes' places are the centres of the guides' rings, read from task1.swf.
// The quest also lays its "forbidden" marks (mmo.task1.ForbidSignal, on the control layer) over the
// buttons of the bar of 2015 that are not to be pressed: frame 1 leaves 精灵 free, frame 2 战术, frame 3
// none. Its marks are laid over the 2014 bar's buttons the same way, one on each but the free one,
// and kept above the bar.
// play/BootLoader installs it.
package mmo.revival
{
   import flash.display.DisplayObject;
   import flash.display.DisplayObjectContainer;
   import flash.display.MovieClip;
   import flash.display.Sprite;
   import flash.display.Stage;
   import flash.events.Event;
   import flash.geom.Point;
   import flash.geom.Rectangle;
   import flash.utils.Dictionary;
   import flash.utils.getQualifiedClassName;
   import mmo.loader.LoaderContainer;

   public class NewbieGuide2014
   {
      /**
       * Per guide: "dim" — the size of its dimming shape per frame (none for a guide that does not dim);
       * per frame: [hole x, hole y (in the guide), the name of the part it points at].
       */
      private static const GUIDES:Object = {
         "mmo.task1::Task1UseMaterialMask": {
            "dim": {"1": [960, 575], "other": [960, 560]},
            "1": [652.4, 535.6, "petpackage"],
            "2": [285.4, 426.5, "bagBall_1284"],
            "3": [481.8, 353.65, "bagItems"],
            "4": [627.9, 110.65, "bagItem_453"],
            "5": [412, 335.65, "btnOK"],
            "6": [412, 335.65, "btnOK"]
         },
         "mmo.task1::Task1UseMapMask": {
            "dim": {"other": [960, 560]},
            "1": [499.6, 520.1, "btnMap"],
            "2": [336.35, 497, "scene_hospital|map2013_center"]
         },
         "mmo.task1::Task6PackageHealMask": {
            "1": [583.45, 372.75, "bagHeal"]
         },
         "mmo.task1::Task4Movie": {
            "1": [715.6, 534.45, "btnFormation"]
         },
         "mmo.task1::ForbidSignal": {
            "marks": true,
            "1": "petpackage",
            "2": "btnFormation",
            "3": ""
         }
      };

      /** The 2014 bar's buttons (controlbar/ControlBar2014), left to right. */
      private static const BAR:Array = ["vip", "faces", "quick", "send", "btnAction", "btnMap", "btnUsercard", "petpackage", "btnFormation", "btnFriend", "btnHouse", "btnShop"];

      private static const FILL_NAME:String = "revivalGuideFill";

      /** How far inside its edges a moved guide is clipped. */
      private static const INSET:int = 3;

      private static var installed:Boolean = false;

      /** guide → {frame, part, fill, wait} */
      private static var watched:Dictionary = new Dictionary(true);

      public function NewbieGuide2014()
      {
         super();
      }

      public static function install() : void
      {
         if(installed)
         {
            return;
         }
         var stage:Stage = LoaderContainer.instance.stage;
         if(stage == null)
         {
            return;
         }
         installed = true;
         stage.addEventListener(Event.ADDED, onAdded, true);
      }

      private static function onAdded(e:Event) : void
      {
         var t:DisplayObject = e.target as DisplayObject;
         if(t == null)
         {
            return;
         }
         var cls:String = getQualifiedClassName(t);
         if(cls.indexOf("ModalDialogContainer") != -1 && t is DisplayObjectContainer)
         {
            // a window of the dialog manager is put together before it goes on the stage (the guide
            // over the bag's 全体恢复 is one): its content is looked at as it comes
            // (ModalDialogContainer: its layers, the window in the last)
            var box:DisplayObjectContainer = t as DisplayObjectContainer;
            for(var i:int = 0; i < box.numChildren; i++)
            {
               var layer:DisplayObjectContainer = box.getChildAt(i) as DisplayObjectContainer;
               for(var j:int = 0; layer != null && j < layer.numChildren; j++)
               {
                  watch(layer.getChildAt(j));
               }
            }
            return;
         }
         watch(t);
      }

      private static function watch(t:DisplayObject) : void
      {
         if(t == null || watched[t] != null)
         {
            return;
         }
         var cls:String = getQualifiedClassName(t);
         if(cls.indexOf("mmo.task1::") != 0 || GUIDES[cls] == null)
         {
            return;
         }
         watched[t] = {"cls": cls, "frame": -1, "part": null, "fill": null, "wait": 0, "marked": -1, "moved": false};
         t.addEventListener(Event.ENTER_FRAME, onFrame);
         t.addEventListener(Event.REMOVED_FROM_STAGE, onGone);
         place(t);
      }

      private static function onGone(e:Event) : void
      {
         var g:DisplayObject = e.currentTarget as DisplayObject;
         g.removeEventListener(Event.ENTER_FRAME, onFrame);
         g.removeEventListener(Event.REMOVED_FROM_STAGE, onGone);
         var w:Object = watched[g];
         if(w != null)
         {
            removeFill(w);
         }
         delete watched[g];
      }

      private static function onFrame(e:Event) : void
      {
         place(e.currentTarget as DisplayObject);
      }

      private static function place(g:DisplayObject) : void
      {
         var w:Object = watched[g];
         if(w == null || g.stage == null || g.parent == null)
         {
            return;
         }
         var def:Object = GUIDES[w.cls];
         var frame:int = g is MovieClip ? MovieClip(g).currentFrame : 1;
         if(def["marks"])
         {
            placeMarks(g as MovieClip, w, def, frame);
            return;
         }
         var hole:Array = def[String(frame)] as Array;
         if(frame != w.frame)
         {
            w.frame = frame;
            w.part = null;
            w.wait = 0;
         }
         if(hole == null)
         {
            // a frame without a hole (the guide's last words): the guide as it was drawn
            g.scrollRect = null;
            g.x = 0;
            g.y = 0;
            w.moved = false;
            removeFill(w);
            return;
         }
         var part:DisplayObject = w.part as DisplayObject;
         if(part == null || part.stage == null || !shown(part))
         {
            part = null;
            if(--w.wait <= 0)
            {
               for each(var name:String in String(hole[2]).split("|"))
               {
                  part = find(g.stage, name, g);
                  if(part != null)
                  {
                     break;
                  }
               }
               w.wait = 8;
            }
            w.part = part;
         }
         if(part != null)
         {
            var b:Rectangle = part.getBounds(g.stage);
            var at:Point = g.localToGlobal(new Point(hole[0], hole[1]));
            var dx:Number = b.x + b.width / 2 - at.x;
            var dy:Number = b.y + b.height / 2 - at.y;
            if(Math.abs(dx) >= 0.5 || Math.abs(dy) >= 0.5)
            {
               g.x += dx;
               g.y += dy;
               w.moved = true;
            }
         }
         var dims:Object = def["dim"];
         if(dims != null)
         {
            fill(g, w, (dims[String(frame)] || dims["other"]) as Array);
         }
      }

      /** Lays the marks of the frame over the 2014 bar's buttons, but the one left free. */
      private static function placeMarks(mc:MovieClip, w:Object, def:Object, frame:int) : void
      {
         if(mc == null)
         {
            return;
         }
         // the marks lie over the bar (and block its buttons), also when the bar is put on its
         // layer again after them
         var holder:DisplayObject = w.holder as DisplayObject;
         if(holder != null && holder.parent == mc.parent && mc.parent.getChildIndex(mc) < mc.parent.getChildIndex(holder))
         {
            mc.parent.setChildIndex(mc, mc.parent.getChildIndex(holder));
         }
         if(w.marked == frame && (mc.x != w.mx || mc.y != w.my))
         {
            // placed before the quest put the marks where it wants them (Task1SignalManager sets x
            // and y after adding them): placed again
            w.marked = -1;
            w.wait = 0;
         }
         if(w.marked == frame || --w.wait > 0)
         {
            return;
         }
         w.wait = 8;
         var free:String = String(def[String(frame)] || "");
         var stage:Stage = mc.stage;
         var targets:Array = [];
         for each(var n:String in BAR)
         {
            var t:DisplayObject = n == free ? null : find(mc.parent, n, mc);
            if(t != null)
            {
               targets.push(t);
            }
         }
         if(targets.length == 0)
         {
            return;
         }
         for(holder = targets[0] as DisplayObject; holder != null && holder.parent != mc.parent; holder = holder.parent)
         {
         }
         w.holder = holder;
         var marks:Array = [];
         for(var i:int = 0; i < mc.numChildren; i++)
         {
            marks.push(mc.getChildAt(i));
         }
         var byX:Function = function(a:DisplayObject, b:DisplayObject):Number
         {
            return a.getBounds(stage).x - b.getBounds(stage).x;
         };
         targets.sort(byX);
         marks.sort(byX);
         for(i = 0; i < marks.length; i++)
         {
            var m:DisplayObject = marks[i] as DisplayObject;
            if(i >= targets.length)
            {
               m.visible = false;
               continue;
            }
            var tb:Rectangle = (targets[i] as DisplayObject).getBounds(stage);
            var to:Point = mc.globalToLocal(new Point(tb.x + tb.width / 2, tb.y + tb.height / 2));
            var mb:Rectangle = m.getBounds(mc);
            m.x += to.x - (mb.x + mb.width / 2);
            m.y += to.y - (mb.y + mb.height / 2);
            m.visible = true;
         }
         w.marked = frame;
         w.mx = mc.x;
         w.my = mc.y;
      }

      /** Dims and blocks the screen outside the guide's own dimming shape (moved with it). */
      private static function fill(g:DisplayObject, w:Object, dim:Array) : void
      {
         var f:Sprite = w.fill as Sprite;
         if(!w.moved)
         {
            removeFill(w);
            return;
         }
         if(w.dim != dim || g.scrollRect == null)
         {
            // clipped inside its edges; the hole's place follows by itself on the next frame
            g.scrollRect = new Rectangle(INSET, INSET, dim[0] - 2 * INSET, dim[1] - 2 * INSET);
         }
         if(f == null)
         {
            f = new Sprite();
            f.name = FILL_NAME;
            w.fill = f;
         }
         var parent:DisplayObjectContainer = g.parent;
         if(f.parent != parent)
         {
            parent.addChildAt(f, parent.getChildIndex(g));
         }
         else if(parent.getChildIndex(f) != parent.getChildIndex(g) - 1)
         {
            parent.setChildIndex(f, Math.max(0, parent.getChildIndex(g) - 1));
         }
         if(f.x != g.x || f.y != g.y || w.dim != dim)
         {
            f.graphics.clear();
            f.graphics.beginFill(0, 0.5);
            f.graphics.drawRect(-g.x - 400, -g.y - 400, dim[0] + 800 + Math.abs(g.x) * 2, dim[1] + 800 + Math.abs(g.y) * 2);
            f.graphics.drawRect(0, 0, dim[0] - 2 * INSET, dim[1] - 2 * INSET);
            f.graphics.endFill();
            f.x = g.x;
            f.y = g.y;
            w.dim = dim;
         }
      }

      private static function removeFill(w:Object) : void
      {
         var f:Sprite = w.fill as Sprite;
         if(f != null && f.parent != null)
         {
            f.parent.removeChild(f);
         }
         w.fill = null;
         w.dim = null;
      }

      /** Whether a display object and all that hold it are visible. */
      private static function shown(d:DisplayObject) : Boolean
      {
         for(var o:DisplayObject = d; o != null; o = o.parent)
         {
            if(!o.visible || o.alpha <= 0)
            {
               return false;
            }
         }
         return true;
      }

      /** The topmost shown display object named `name` (the guide itself is passed over). */
      private static function find(c:DisplayObjectContainer, name:String, skip:DisplayObject) : DisplayObject
      {
         for(var i:int = c.numChildren - 1; i >= 0; i--)
         {
            var d:DisplayObject = null;
            try
            {
               d = c.getChildAt(i);
            }
            catch(e:Error)
            {
               continue;
            }
            if(d == null || d == skip || !d.visible || d.name == FILL_NAME)
            {
               continue;
            }
            if(d.name == name && shown(d))
            {
               return d;
            }
            var inner:DisplayObjectContainer = d as DisplayObjectContainer;
            if(inner != null)
            {
               var got:DisplayObject = null;
               try
               {
                  got = find(inner, name, skip);
               }
               catch(e2:Error)
               {
               }
               if(got != null)
               {
                  return got;
               }
            }
         }
         return null;
      }
   }
}
