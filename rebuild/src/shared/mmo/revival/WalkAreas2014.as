// REVIVAL: where the player can walk in a scene whose 2014 picture was put back
// (tools/restore_scene_art.py). The scene file is a later copy: its walk mask ("obstruction") is
// that of the later picture, so on the 2014 picture the player could not walk on the plaza and
// could not reach the exits. For such a scene the walk grid is made from these areas instead
// (RECONSTRUCTED, traced on the 2014 picture): polygons of stage points, the rest is blocked.
// AbstractScene's grid asks apply() (tools/data/core-patches.json).
package mmo.revival
{
   import flash.display.BitmapData;
   import flash.display.Shape;
   import flash.utils.getQualifiedClassName;

   public class WalkAreas2014
   {
      // scene class (lower case) → polygons [x0, y0, x1, y1 …]
      private static const AREAS:Object = {
         // 奥奇广场 of January 2014: the round plaza, the stepping stones and the boat (where a
         // player comes in, and the exit to 商业街), the plaza's right end (the exit to 奥奇学院)
         "square":[
            [270, 330, 300, 290, 330, 262, 420, 262, 520, 255, 580, 240, 640, 215, 700, 198, 745, 205, 760, 262, 860, 276, 905, 282, 940, 300, 940, 345, 905, 358, 870, 378, 800, 386, 720, 396, 600, 405, 500, 412, 430, 422, 380, 410, 330, 386, 285, 356],
            [700, 380, 840, 370, 890, 395, 915, 440, 905, 500, 800, 505, 700, 492, 688, 450, 705, 410]]};

      public function WalkAreas2014()
      {
         super();
      }

      // Called with the bitmap the scene's walk mask was drawn into (a pixel not 0: blocked):
      // for a scene listed here, everything is blocked but the areas.
      public static function apply(scene:Object, bmp:BitmapData) : Boolean
      {
         try
         {
            var name:String = getQualifiedClassName(scene).split("::").pop().toLowerCase();
            var polys:Array = AREAS[name] as Array;
            if(polys == null)
            {
               return false;
            }
            bmp.fillRect(bmp.rect, 0xFF800080);
            var s:Shape = new Shape();
            for each(var p:Array in polys)
            {
               s.graphics.beginFill(0x000000, 1);
               s.graphics.moveTo(p[0], p[1]);
               for(var i:int = 2; i < p.length; i += 2)
               {
                  s.graphics.lineTo(p[i], p[i + 1]);
               }
               s.graphics.endFill();
            }
            bmp.draw(s); // black: getPixel 0, walkable
            Trace.log("scene: walk areas of the 2014 picture used for " + name);
            return true;
         }
         catch(e:Error)
         {
         }
         return false;
      }
   }
}
