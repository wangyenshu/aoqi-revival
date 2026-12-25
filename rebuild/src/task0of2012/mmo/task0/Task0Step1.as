// REBUILT: 新手任务（前） in the 精灵中心's copy: 乐飞's welcome and the choice of the first 精灵 (0_1;
// the server gives the one chosen, the step's data; it is set in the player's 战术, the fights ask it),
// then his talk that sends the player to buy
// 精灵球 (0_2, which ends the quest: the quest service then shows the quest's tip, tasktips0).
package mmo.task0
{
   import mmo.revival.newbie2012.Formation2012;
   import mmo.revival.newbie2012.StarterPanel2012;
   import mmo.revival.newbie2012.Step2012;

   public class Task0Step1 extends Step2012
   {
      private var panel:StarterPanel2012;

      public function Task0Step1()
      {
         super();
         this.keys = ["0_1", "0_2"];
         this.scenes = ["petcentercopy"];
      }

      override protected function start() : void
      {
         this.action("chooseStarter", this.chooseStarter);
         if(this.doing("0_1"))
         {
            this.talk("4#0_1#petcentercopy");
         }
         else
         {
            this.talk("4#0_2#petcentercopy");
         }
      }

      private function chooseStarter() : void
      {
         if(this.panel != null)
         {
            return;
         }
         var self:Task0Step1 = this;
         this.panel = StarterPanel2012.show(function(race:int):void
         {
            self.panel = null;
            self.finish("0_1", [race], "0_2", function():void
            {
               Formation2012.ensureFirstPet(function():void
               {
                  self.talk("4#0_2#petcentercopy");
               });
            });
         });
      }

      override protected function stop() : void
      {
         if(this.panel != null)
         {
            this.panel.close();
            this.panel = null;
         }
      }
   }
}
