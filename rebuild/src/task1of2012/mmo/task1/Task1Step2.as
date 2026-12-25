// REBUILT: 1_2 in the 精灵中心's copy: 乐飞 teaches catching. The fight is a quest opponent of the
// server (fightTaskMonster 101: a 小土猪 there, caught when beaten, for one 初级精灵球); the battle's
// catch panel keeps it. Then the tip of 格兰特 (to the 战术教室's copy).
package mmo.task1
{
   import mmo.common.ProgressFullSprite;
   import mmo.interfaces.ServiceContainer;
   import mmo.interfaces.battle.entity.IBattle;
   import mmo.interfaces.battle.events.BattleEvent;
   import mmo.interfaces.battle.service.BattleServiceEvent;
   import mmo.interfaces.battle.service.IBattleService;
   import mmo.interfaces.pet.data.IPetDataService;
   import mmo.interfaces.pet.data.PetBriefInfo;
   import mmo.revival.newbie2012.Formation2012;
   import mmo.revival.newbie2012.Step2012;
   import mmo.revival.newbie2012.Tips2012;

   public class Task1Step2 extends Step2012
   {
      /** The server's number of the catching lesson's 小土猪. */
      public static const CATCH_FIGHT:int = 101;
      private static const XIAO_TU_ZHU:int = 28;

      public function Task1Step2()
      {
         super();
         this.keys = ["1_2"];
         this.scenes = ["petcentercopy"];
      }

      override protected function start() : void
      {
         this.action("catchPet", this.catchPet);
         this.action("tipsToFormationCenter", this.tipsToFormationCenter);
         if(this.hasXiaoTuZhu())
         {
            this.talk("4#1_2#afterCatch");
         }
         else
         {
            this.talk("4#1_2#petcentercopy");
         }
      }

      private function hasXiaoTuZhu() : Boolean
      {
         try
         {
            var pets:Array = (ServiceContainer.getService(IPetDataService) as IPetDataService).getMyPets();
            for each(var p:PetBriefInfo in pets)
            {
               if(p.raceId == XIAO_TU_ZHU)
               {
                  return true;
               }
            }
         }
         catch(e:Error)
         {
         }
         return false;
      }

      private function catchPet() : void
      {
         var self:Task1Step2 = this;
         Formation2012.ensureFirstPet(function():void
         {
            self.fight();
         });
      }

      private function fight() : void
      {
         var battle:IBattleService = ServiceContainer.getService(IBattleService) as IBattleService;
         if(battle == null || !battle.checkCanFight(true))
         {
            return;
         }
         battle.addEventListener(BattleServiceEvent.ON_FIGHT_WITH_TASKPET, this.onFight);
         battle.fightTaskMonster(CATCH_FIGHT, null);
         ProgressFullSprite.show();
      }

      private function onFight(e:BattleServiceEvent) : void
      {
         ProgressFullSprite.close();
         var service:IBattleService = e.currentTarget as IBattleService;
         service.removeEventListener(BattleServiceEvent.ON_FIGHT_WITH_TASKPET, this.onFight);
         if(e.params.res == false)
         {
            this.talk("4#1_2#notCaught");
            return;
         }
         var self:Task1Step2 = this;
         var b:IBattle = service.playBattleResult(e.params.br);
         b.addEventListener(BattleEvent.ON_BATTLE_DISPOSE, function onEnd(ev:BattleEvent):void
         {
            IBattle(ev.currentTarget).removeEventListener(BattleEvent.ON_BATTLE_DISPOSE, onEnd);
            self.talk(self.hasXiaoTuZhu() ? "4#1_2#afterCatch" : "4#1_2#notCaught");
         });
      }

      private function tipsToFormationCenter() : void
      {
         this.finish("1_2", null, "1_3", function():void
         {
            Tips2012.show("tasktips/tasktips1", "mmo.task1.TaskTips1", "formationcentercopy");
         });
      }
   }
}
