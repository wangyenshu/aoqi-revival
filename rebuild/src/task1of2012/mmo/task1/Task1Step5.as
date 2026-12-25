// REBUILT: 1_5 to 1_7 in the 精灵医院's copy: arriving ends 1_5; 乐乐 shows the 魔术之泉 (its own
// script, interactext/magicspring, which the 2014 configuration runs in this scene: it heals the bag's
// 精灵 for free, and during step 1_6 even when none is hurt; it tells NewbieEvent CLICK_MAGICSPRING and
// AFTER_HEAL), the pointer "点击进行 补血" over it; after the healing (1_6) 乐乐 gives 小迈 (1_7, the
// quest's end: the server gives it, "我们一起去冒险吧！"). Then the player goes on in the 精灵医院.
package mmo.task1
{
   import flash.display.DisplayObject;
   import flash.display.DisplayObjectContainer;
   import flash.utils.getQualifiedClassName;
   import mmo.interfaces.newbie.NewbieEvent;
   import mmo.interfaces.newbie.NewbieEventDispatcher;
   import mmo.interfaces.task.TaskEvent;
   import mmo.interfaces.task.TaskEventDispatcher;
   import mmo.play.scene.SceneManager;
   import mmo.revival.newbie2012.Pointer2012;
   import mmo.revival.newbie2012.Reward2012;
   import mmo.revival.newbie2012.Step2012;

   public class Task1Step5 extends Step2012
   {
      private static const XIAO_MAI:int = 22;
      private var pointer:Pointer2012;

      public function Task1Step5()
      {
         super();
         this.keys = ["1_5", "1_6", "1_7"];
         this.scenes = ["hospitalcopy"];
      }

      override protected function start() : void
      {
         this.action("showSpring", this.showSpring);
         this.action("getXiaoMai", this.getXiaoMai);
         var self:Task1Step5 = this;
         if(this.doing("1_5"))
         {
            this.finish("1_5", null, "1_6", function():void
            {
               self.talk("3#1_6#hospitalcopy");
            });
         }
         else if(this.doing("1_6"))
         {
            this.talk("3#1_6#hospitalcopy");
         }
         else
         {
            this.talk("3#1_7#hospitalcopy");
         }
      }

      /** The 魔术之泉's button (the magic spring script's ClickObject, in the scene's foreground). */
      private function spring() : DisplayObject
      {
         try
         {
            var fg:DisplayObjectContainer = SceneManager.getInstance().loadedSceneInfo.scene.foreGround as DisplayObjectContainer;
            for(var i:int = fg.numChildren - 1; i >= 0; i--)
            {
               var c:DisplayObject = fg.getChildAt(i);
               if(getQualifiedClassName(c).indexOf("magicspring") != -1)
               {
                  return c;
               }
            }
         }
         catch(e:Error)
         {
         }
         return null;
      }

      private function showSpring() : void
      {
         var s:DisplayObject = this.spring();
         this.pointer = new Pointer2012("点击进行", "补血");
         if(s != null)
         {
            this.pointer.pointAt(s);
         }
         else
         {
            this.pointer.pointAtXY(480, 300);
         }
         NewbieEventDispatcher.getInstance().addEventListener(NewbieEvent.CLICK_MAGICSPRING, this.onClickSpring);
         NewbieEventDispatcher.getInstance().addEventListener(NewbieEvent.AFTER_HEAL, this.onHealed);
      }

      private function onClickSpring(e:NewbieEvent) : void
      {
         if(this.pointer != null)
         {
            this.pointer.remove();
            this.pointer = null;
         }
      }

      private function onHealed(e:NewbieEvent) : void
      {
         NewbieEventDispatcher.getInstance().removeEventListener(NewbieEvent.CLICK_MAGICSPRING, this.onClickSpring);
         NewbieEventDispatcher.getInstance().removeEventListener(NewbieEvent.AFTER_HEAL, this.onHealed);
         var self:Task1Step5 = this;
         this.finish("1_6", null, "1_7", function():void
         {
            self.talk("3#1_7#hospitalcopy");
         });
      }

      private function getXiaoMai() : void
      {
         Reward2012.show(XIAO_MAI, "我们一起去冒险吧！", function():void
         {
            TaskEventDispatcher.instance.addEventListener(TaskEvent.ON_BONUS_PANEL_CLOSE, onBonusClosed);
            taskService.finishTask("1_7");
         });
      }

      private function onBonusClosed(e:TaskEvent) : void
      {
         TaskEventDispatcher.instance.removeEventListener(TaskEvent.ON_BONUS_PANEL_CLOSE, onBonusClosed);
         SceneManager.getInstance().loadScene("hospital");
      }

      override protected function stop() : void
      {
         NewbieEventDispatcher.getInstance().removeEventListener(NewbieEvent.CLICK_MAGICSPRING, this.onClickSpring);
         NewbieEventDispatcher.getInstance().removeEventListener(NewbieEvent.AFTER_HEAL, this.onHealed);
         if(this.pointer != null)
         {
            this.pointer.remove();
            this.pointer = null;
         }
      }
   }
}
