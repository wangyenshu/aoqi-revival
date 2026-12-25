// REBUILT: 1_1 in the 道具店's copy: 林林奇 and his 精灵球 counter, then the tip of 乐飞 (to the
// 精灵中心's copy).
package mmo.task1
{
   import mmo.revival.newbie2012.BallShop2012;
   import mmo.revival.newbie2012.Step2012;
   import mmo.revival.newbie2012.Tips2012;

   public class Task1Step1 extends Step2012
   {
      private var shop:BallShop2012;

      public function Task1Step1()
      {
         super();
         this.keys = ["1_1"];
         this.scenes = ["itemshopcopy"];
      }

      override protected function start() : void
      {
         this.action("showBallShop", this.showBallShop);
         this.action("tipsToPetCenter", this.tipsToPetCenter);
         this.talk("2#1_1#itemshopcopy");
      }

      private function showBallShop() : void
      {
         var self:Task1Step1 = this;
         this.shop = BallShop2012.show(function(id:int):void
         {
            self.shop = null;
            self.talk("2#1_1#bought");
         });
      }

      private function tipsToPetCenter() : void
      {
         var self:Task1Step1 = this;
         this.finish("1_1", null, "1_2", function():void
         {
            Tips2012.show("tasktips/tasktips1", "mmo.task1.TaskTips2", "petcentercopy");
         });
      }

      override protected function stop() : void
      {
         if(this.shop != null)
         {
            this.shop.closePanel();
            this.shop = null;
         }
      }
   }
}
