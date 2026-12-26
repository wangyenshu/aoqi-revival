// REVIVAL: a click on a wild 精灵 that is walking. The wild 精灵 wander all the time, and a click
// (the press and the release on the same thing) often ends on the scene behind it, so the player only
// walked to the spot; most fights could not be started. The wild 精灵's own handler (ScenePetBase
// .addClick: the player walks to it and the fight begins when they meet) is called on the press. The
// click that ends that press is then kept from the scene: the chase (CatchPetStrategy) gives up on any
// click on the stage (its own capture listener), and the scene walks to the clicked spot instead, so
// the player stopped where the 精灵 had been while it walked on. And the chase itself ends when the
// player reaches the spot it walked to (CatchPetStrategy follows the 精灵 only when it stops), so a
// 精灵 that wandered on was never met: for a few seconds after the press the 精灵 is held where it
// stands and the player walks on to it until they meet (the fight then begins as before).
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
   import flash.events.TimerEvent;
   import flash.utils.Dictionary;
   import flash.utils.Timer;
   import flash.utils.getTimer;
   import mmo.play.player.PlayerManager;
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
            LayerManager.getBaseApp().stage.addEventListener(MouseEvent.CLICK, onClick, true, int.MAX_VALUE);
         }
         catch(e:Error)
         {
         }
         SceneManager.getInstance().addEventListener(SceneManagerEvent.SCENE_INITED, onScene);
      }

      // the press was on a wild 精灵: the click that ends it is not the scene's
      private static var pressOnPet:Boolean = false;

      private static function onClick(e:MouseEvent) : void
      {
         if(pressOnPet)
         {
            pressOnPet = false;
            e.stopImmediatePropagation();
         }
      }

      // the 精灵 being chased, until when, and the player's place at the last look
      private static var chasePet:Object;
      private static var chaseEnd:int;
      private static var chaseTimer:Timer;
      private static var lastX:Number = NaN;
      private static var lastY:Number = NaN;

      private static function startChase(pet:Object) : void
      {
         chasePet = pet;
         chaseEnd = getTimer() + 8000;
         lastX = lastY = NaN;
         if(chaseTimer == null)
         {
            chaseTimer = new Timer(250);
            chaseTimer.addEventListener(TimerEvent.TIMER, onChase);
         }
         chaseTimer.start();
      }

      private static function stopChase() : void
      {
         chasePet = null;
         if(chaseTimer != null)
         {
            chaseTimer.stop();
         }
      }

      private static function onChase(e:TimerEvent) : void
      {
         try
         {
            if(chasePet == null || chasePet.stage == null || getTimer() > chaseEnd)
            {
               stopChase();
               return;
            }
            chasePet.stop();
            var me:Object = PlayerManager.getInstance().myPlayer;
            if(me == null)
            {
               return;
            }
            var near:Boolean = Math.abs(me.x - chasePet.x) < 18 && Math.abs(me.y - chasePet.y) < 14;
            if(!near && me.x == lastX && me.y == lastY)
            {
               me.walkTo(int(chasePet.x), int(chasePet.y));
            }
            lastX = me.x;
            lastY = me.y;
         }
         catch(err:Error)
         {
            stopChase();
         }
      }

      private static function onDown(e:MouseEvent) : void
      {
         pressOnPet = false;
         stopChase();
         var o:DisplayObject = e.target as DisplayObject;
         for(var i:int = 0; o != null && i < 8; i++)
         {
            if(getQualifiedClassName(o).indexOf("WildPetAvatar") != -1)
            {
               try
               {
                  Object(o).addClick(e);
                  pressOnPet = true;
                  startChase(o);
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
