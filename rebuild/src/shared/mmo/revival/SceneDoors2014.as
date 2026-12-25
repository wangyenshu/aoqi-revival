// REVIVAL: the doors of the 精灵副本 (pet dungeons) in their scenes. The scene files and classes are
// later copies, from after the dungeons were closed: the doors are still drawn, but no click opens
// them. The 2014 configuration still says where each one was (bconfig's guide arrows: the key
// <zone>petfb, its scene and the point the arrow shows): 童年幻境 on 风铃路口, 蓝龙神庙 on 蓝龙湾, 草原迷宫
// on 流星草原, 炽焰溶洞 on 末日山, 闪电遗迹 on 落泪崖, 镜花水月 on 天地一半. Each gets a round place to click
// there (RECONSTRUCTED: its size), which opens the dungeon's panel (IPetFbService.showFBMainPanel)
// as the doors did. play/BootLoader installs it.
package mmo.revival
{
   import flash.display.DisplayObjectContainer;
   import flash.display.Sprite;
   import flash.events.MouseEvent;
   import mmo.common.utils.tips.TipsManager;
   import mmo.interfaces.ServiceContainer;
   import mmo.interfaces.petfb.IPetFbService;
   import mmo.play.scene.SceneManager;
   import mmo.play.scene.SceneManagerEvent;

   public class SceneDoors2014
   {
      // scene → [the dungeon's name in the panel, x, y (the 2014 arrow's point), its tip]
      private static const DOORS:Object = {
         "windbellcrossing": ["fbchildhood", 458, 100, "童年幻境副本"],
         "bluedragonbay": ["fbbluedragonbay", 730, 270, "蓝龙神庙副本"],
         "fallingstargrass": ["fbgrassmaze", 151, 137, "草原迷宫副本"],
         "doomsdaymountain": ["chiyanrongdong", 227, 375, "炽焰溶洞副本"],
         "cryingcliff": ["shandianyiji", 529, 184, "闪电遗迹副本"],
         "halfheavenandearth": ["jinghuashuiyue", 166, 271, "镜花水月副本"]
      };

      private static const RADIUS:int = 55;

      private static var installed:Boolean = false;

      public function SceneDoors2014()
      {
         super();
      }

      public static function install() : void
      {
         if(installed)
         {
            return;
         }
         installed = true;
         SceneManager.getInstance().addEventListener(SceneManagerEvent.SCENE_INITED, onScene);
      }

      private static function onScene(e:SceneManagerEvent) : void
      {
         try
         {
            var name:String = SceneManager.getInstance().loadedSceneInfo.sceneName;
            var door:Array = DOORS[name] as Array;
            if(door == null)
            {
               return;
            }
            var scene:Object = SceneManager.getInstance().loadedSceneInfo.scene;
            var layer:DisplayObjectContainer = scene == null ? null : scene.foreGround as DisplayObjectContainer;
            if(layer == null || layer.getChildByName("revivalFbDoor") != null)
            {
               return;
            }
            var spot:Sprite = new Sprite();
            spot.name = "revivalFbDoor";
            spot.graphics.beginFill(0xFFFFFF, 0);
            spot.graphics.drawCircle(0, 0, RADIUS);
            spot.graphics.endFill();
            spot.x = door[1];
            spot.y = door[2];
            spot.buttonMode = true;
            spot.useHandCursor = true;
            var fb:String = door[0];
            spot.addEventListener(MouseEvent.CLICK, function(ev:MouseEvent):void
            {
               ev.stopImmediatePropagation();
               ServiceContainer.tryGetService(IPetFbService, function(s:IPetFbService, p:Object):void
               {
                  s.showFBMainPanel(fb);
               });
            });
            layer.addChild(spot);
            TipsManager.getInstance().addTips(spot, door[3]);
            Trace.log("the door of " + door[3] + " on " + name);
         }
         catch(err:Error)
         {
            Trace.log("the dungeon door of " + name + ": " + err.message);
         }
      }
   }
}
