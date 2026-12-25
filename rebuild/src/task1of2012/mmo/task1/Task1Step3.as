// REBUILT: 1_3 and 1_4 in the 战术教室's copy: 格兰特's lesson. The pointer shows the bar's 战术 button,
// then, in the 战术 panel, the caught 小土猪 and a free cell, until two 精灵 are set in its grid (the grid reports each change
// of the line-up, NewbieEvent FORMATION_CHANGE), then the panel's close button; with two set when the
// panel closes, the step is done. 1_4 is a fight with 格兰特's 精灵 (the server's quest opponent 102),
// then the tip of 乐乐 (to the 精灵医院's copy).
package mmo.task1
{
   import flash.display.DisplayObject;
   import flash.geom.Rectangle;
   import mmo.common.ProgressFullSprite;
   import mmo.interfaces.ServiceContainer;
   import mmo.interfaces.battle.entity.IBattle;
   import mmo.interfaces.battle.events.BattleEvent;
   import mmo.interfaces.battle.service.BattleServiceEvent;
   import mmo.interfaces.battle.service.IBattleService;
   import mmo.interfaces.formation.IFormationService;
   import mmo.interfaces.newbie.NewbieEvent;
   import mmo.interfaces.newbie.NewbieEventDispatcher;
   import mmo.loader.LoaderContainer;
   import mmo.revival.newbie2012.Draw2012;
   import mmo.revival.newbie2012.Pointer2012;
   import mmo.revival.newbie2012.Step2012;
   import mmo.revival.newbie2012.Tips2012;

   public class Task1Step3 extends Step2012
   {
      /** The server's number of 格兰特's practice fight. */
      public static const PRACTICE_FIGHT:int = 102;

      private var pointer:Pointer2012;
      private var panel:Object;
      private var setCount:int = 0;
      private var teaching:Boolean;

      public function Task1Step3()
      {
         super();
         this.keys = ["1_3", "1_4"];
         this.scenes = ["formationcentercopy"];
      }

      override protected function start() : void
      {
         this.action("learnFormation", this.learnFormation);
         this.action("startFight", this.startFight);
         this.action("tipsToHospital", this.tipsToHospital);
         if(this.doing("1_3"))
         {
            this.talk("5#1_3#formationcentercopy");
         }
         else
         {
            this.talk("5#1_4#formationcentercopy");
         }
      }

      private function point(p:Pointer2012) : void
      {
         if(this.pointer != null)
         {
            this.pointer.remove();
         }
         this.pointer = p;
      }

      private function learnFormation() : void
      {
         this.teaching = true;
         this.point(new Pointer2012("点击", "战术", "按钮").pointAtName("btnFormation"));
         var d:NewbieEventDispatcher = NewbieEventDispatcher.getInstance();
         d.addEventListener(NewbieEvent.OPEN_FORMATION_PANEL, this.onOpen);
         d.addEventListener(NewbieEvent.CLOSE_FORMATION_PANEL, this.onClose);
         d.addEventListener(NewbieEvent.FORMATION_CHANGE, this.onChange);
         d.addEventListener(NewbieEvent.ON_CLICK_PETICON, this.onPetClicked);
      }

      private function placed() : int
      {
         try
         {
            return (ServiceContainer.getService(IFormationService) as IFormationService).getCurrentFormationPet().length;
         }
         catch(e:Error)
         {
         }
         return this.setCount;
      }

      private function onOpen(e:NewbieEvent) : void
      {
         this.panel = e.params != null ? e.params.formationPanel : null;
         this.setCount = this.placed();
         this.showPanelPointer();
      }

      private function showPanelPointer() : void
      {
         if(this.setCount >= 2)
         {
            var close:DisplayObject = this.panel != null ? this.panel["btnClose"] as DisplayObject : null;
            var p:Pointer2012 = new Pointer2012("点击", "关闭", "按钮", true);
            this.point(close != null ? p.pointAt(close) : p.pointAtXY(882, 66));
         }
         else
         {
            // the bag's second 精灵 in the grid's list (the panel's 精灵 icons are named icon<n>)
            this.point(new Pointer2012("点击", "小土猪", "", true).pointAtName("icon1"));
         }
      }

      /** After a 精灵 of the list is clicked: the free cell right of the middle one (the panel's
       *  layout: 124 px left of the list's second icon, as the 2016 guide's frame 3 points). */
      private function onPetClicked(e:NewbieEvent) : void
      {
         if(this.panel == null || this.setCount >= 2)
         {
            return;
         }
         var icon:DisplayObject = Draw2012.find(LoaderContainer.instance.stage, "icon1");
         if(icon == null)
         {
            return;
         }
         var b:Rectangle = icon.getBounds(LoaderContainer.instance.stage);
         this.point(new Pointer2012("点击", "阵型位置", "", true).pointAtXY(b.x + b.width / 2 - 124, b.y + b.height / 2 + 9));
      }

      private function onChange(e:NewbieEvent) : void
      {
         if(this.panel == null || e.params == null || !(e.params.psArr is Array))
         {
            return;
         }
         var n:int = 0;
         for each(var id:* in e.params.psArr)
         {
            if(String(id) != "-1" && String(id) != "0")
            {
               n++;
            }
         }
         this.setCount = n;
         this.showPanelPointer();
      }

      private function onClose(e:NewbieEvent) : void
      {
         this.panel = null;
         if(!this.teaching)
         {
            return;
         }
         if(Math.max(this.setCount, this.placed()) >= 2)
         {
            this.teaching = false;
            this.stopTeaching();
            var self:Task1Step3 = this;
            this.finish("1_3", null, "1_4", function():void
            {
               self.talk("5#1_4#formationcentercopy");
            });
         }
         else
         {
            this.point(new Pointer2012("点击", "战术", "按钮").pointAtName("btnFormation"));
         }
      }

      private function stopTeaching() : void
      {
         var d:NewbieEventDispatcher = NewbieEventDispatcher.getInstance();
         d.removeEventListener(NewbieEvent.OPEN_FORMATION_PANEL, this.onOpen);
         d.removeEventListener(NewbieEvent.CLOSE_FORMATION_PANEL, this.onClose);
         d.removeEventListener(NewbieEvent.FORMATION_CHANGE, this.onChange);
         d.removeEventListener(NewbieEvent.ON_CLICK_PETICON, this.onPetClicked);
         this.point(null);
      }

      private function startFight() : void
      {
         var battle:IBattleService = ServiceContainer.getService(IBattleService) as IBattleService;
         if(battle == null || !battle.checkCanFight(true))
         {
            return;
         }
         battle.addEventListener(BattleServiceEvent.ON_FIGHT_WITH_TASKPET, this.onFight);
         battle.fightTaskMonster(PRACTICE_FIGHT, null);
         ProgressFullSprite.show();
      }

      private function onFight(e:BattleServiceEvent) : void
      {
         ProgressFullSprite.close();
         var service:IBattleService = e.currentTarget as IBattleService;
         service.removeEventListener(BattleServiceEvent.ON_FIGHT_WITH_TASKPET, this.onFight);
         if(e.params.res == false)
         {
            this.talk("5#1_4#lose");
            return;
         }
         var self:Task1Step3 = this;
         var b:IBattle = service.playBattleResult(e.params.br);
         b.addEventListener(BattleEvent.ON_BATTLE_DISPOSE, function onEnd(ev:BattleEvent):void
         {
            IBattle(ev.currentTarget).removeEventListener(BattleEvent.ON_BATTLE_DISPOSE, onEnd);
            self.talk(ev.params != null && ev.params.isCurUserWiner ? "5#1_4#win" : "5#1_4#lose");
         });
      }

      private function tipsToHospital() : void
      {
         this.finish("1_4", null, "1_5", function():void
         {
            Tips2012.show("tasktips/tasktips1", "mmo.task1.TaskTips3", "hospitalcopy");
         });
      }

      override protected function stop() : void
      {
         this.stopTeaching();
      }
   }
}
