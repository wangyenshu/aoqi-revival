// REVIVAL: a click on a wild 精灵 that is walking. The wild 精灵 wander all the time, and a click
// (the press and the release on the same thing) often ends on the scene behind it, so the player only
// walked to the spot; most fights could not be started. The wild 精灵's own handler (ScenePetBase
// .addClick: the player walks to it and the fight begins when they meet) is called on the press.
// Also, the later scene files' bits of later years that stand on 2014 things are taken off
// (星辉圣殿's 13年费回顾 plate on its 黄金圣龙), and the house interface's right column (精灵手册,
// 精灵, 仓库, 访客: the later art is laid out for a wider stage, its edge on the stage's) is moved in,
// and the 龙城六灵 stones open their panel (sixLingStele).
package mmo.revival
{
   import flash.display.DisplayObject;
   import flash.display.DisplayObjectContainer;
   import flash.display.Sprite;
   import flash.events.MouseEvent;
   import flash.utils.Dictionary;
   import flash.utils.getQualifiedClassName;
   import flash.utils.setTimeout;
   import mmo.common.eventdispatcher.CommonEventDispatcher;
   import mmo.common.utils.tips.TipsManager;
   import mmo.interfaces.interact.InteractEvent;
   import mmo.loader.layer.LayerManager;
   import mmo.play.scene.SceneManager;
   import mmo.play.scene.SceneManagerEvent;

   public class WildPetClicks2014
   {
      private static var installed:Boolean = false;

      // the house interfaces already moved in
      private static var moved:Dictionary = new Dictionary(true);

      public function WildPetClicks2014()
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
         try
         {
            LayerManager.getBaseApp().stage.addEventListener(MouseEvent.MOUSE_DOWN, onDown, true, 100);
         }
         catch(e:Error)
         {
         }
         SceneManager.getInstance().addEventListener(SceneManagerEvent.SCENE_INITED, onScene);
      }

      private static function onDown(e:MouseEvent) : void
      {
         var o:DisplayObject = e.target as DisplayObject;
         for(var i:int = 0; o != null && i < 8; i++)
         {
            if(getQualifiedClassName(o).indexOf("WildPetAvatar") != -1)
            {
               try
               {
                  Object(o).addClick(e);
               }
               catch(err:Error)
               {
               }
               return;
            }
            o = o.parent;
         }
      }

      private static function onScene(e:SceneManagerEvent) : void
      {
         try
         {
            var sceneName:String = SceneManager.getInstance().loadedSceneInfo.sceneName;
            if(SIX_LING_SCENES.indexOf(sceneName) != -1)
            {
               sixLingStele();
            }
            if(SceneManager.getInstance().loadedSceneInfo.sceneName == "home")
            {
               houseColumn(0);
            }
            if(SceneManager.getInstance().loadedSceneInfo.sceneName == "xinghuitemple")
            {
               // the 13年费回顾 plate: the second shape of the 黄金圣龙's picture (DragonClick_res1)
               var dragon:DisplayObjectContainer = find(LayerManager.getBaseApp().stage, "DragonClick_res1", 0);
               if(dragon != null && dragon.numChildren > 1)
               {
                  dragon.getChildAt(dragon.numChildren - 1).visible = false;
               }
            }
         }
         catch(err:Error)
         {
         }
      }

      // The 龙城六灵 stones of 龙城 (btnDragonCityMap of the scene's background): the scene classes of
      // the later scene service that made them open the 龙城六灵 panel (CommonEvent
      // "show_six_ling_mainpanel", which the global script sixlinghud answers) are not used by the
      // 2014 scenes, so the stone did nothing.
      private static const SIX_LING_SCENES:Array = ["julingshen", "dragoncitydoor", "zuihuamigu", "firecloudmountain", "taoyuanyabi", "taoyuanyabifb"];

      private static function sixLingStele() : void
      {
         var bg:DisplayObjectContainer = SceneManager.getInstance().loadedSceneInfo.scene.backGround as DisplayObjectContainer;
         var stone:Sprite = bg == null ? null : bg.getChildByName("btnDragonCityMap") as Sprite;
         if(stone == null || stone.hasEventListener(MouseEvent.CLICK))
         {
            return;
         }
         stone.buttonMode = true;
         TipsManager.getInstance().addTips(stone, "龙城六灵");
         stone.addEventListener(MouseEvent.CLICK, function(e:MouseEvent):void
         {
            e.stopImmediatePropagation();
            // sixlinghud's listener takes an InteractEvent (a CommonEvent stops it with #1034)
            CommonEventDispatcher.instance.dispatchEvent(new InteractEvent("show_six_ling_mainpanel", null));
         });
      }

      // the house interface comes a moment after the scene: looked for a few times
      private static function houseColumn(tries:int) : void
      {
         var ui:DisplayObjectContainer = find(LayerManager.getBaseApp().stage, "MainInterface_res", 0);
         if(ui == null)
         {
            if(tries < 20)
            {
               setTimeout(houseColumn, 300, tries + 1);
            }
            return;
         }
         if(ui.getChildByName("btnPetStorage") == null || moved[ui])
         {
            return;
         }
         moved[ui] = true;
         for each(var n:String in ["btnPetCatalog", "btnPetStorage", "btnVisitInfo", "btnPet", "mcVisitNum"])
         {
            var d:DisplayObject = ui.getChildByName(n);
            if(d != null)
            {
               d.x -= 26;
            }
         }
         // the other parts of that column (the 精灵 button, the visitors' count) by where they stand
         for(var i:int = 0; i < ui.numChildren; i++)
         {
            var o:DisplayObject = ui.getChildAt(i);
            if(o.x > 880 && o.y < 300 && ["btnPetCatalog", "btnPetStorage", "btnVisitInfo", "btnPet", "mcVisitNum"].indexOf(o.name) == -1)
            {
               o.x -= 26;
            }
         }
      }

      private static function find(c:DisplayObjectContainer, cls:String, depth:int) : DisplayObjectContainer
      {
         if(c == null || depth > 10)
         {
            return null;
         }
         for(var i:int = 0; i < c.numChildren; i++)
         {
            var d:DisplayObject = c.getChildAt(i);
            if(getQualifiedClassName(d).indexOf(cls) != -1 && d is DisplayObjectContainer)
            {
               return d as DisplayObjectContainer;
            }
            var r:DisplayObjectContainer = d is DisplayObjectContainer ? find(d as DisplayObjectContainer, cls, depth + 1) : null;
            if(r != null)
            {
               return r;
            }
         }
         return null;
      }
   }
}
