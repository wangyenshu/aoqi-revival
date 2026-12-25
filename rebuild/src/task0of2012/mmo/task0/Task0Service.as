// REBUILT: the script of the newbie quest's first part, 新手任务（前）, as it was in 2012 (taskext/task0:
// the scripts of 2012–2014 are lost, the CDN keeps only the rewrite of 2016). Its flow and the first
// lines of its talks are those of the 2012 walkthrough (aoqi.100bt.com/gonglue/22580.html, May 2012):
// in the 精灵中心, 乐飞 ("奥奇城的冒险家，欢迎你！我是精灵训练师乐飞。" — "你好！我是…") lets the player
// choose a first 精灵 (小酷, 小爆, 小蓝: mmo.revival.newbie2012.StarterPanel2012), then sends them to
// buy 精灵球; the quest's end shows its own tip of 2014 (tasktips/tasktips0: 林林奇, GO to the 道具店's
// copy). The rest of the talks are written for this game.
package mmo.task0
{
   import mmo.interfaces.task.ext.TaskExtServiceBase;

   public class Task0Service extends TaskExtServiceBase
   {
      public static var talkXml:XML = XML(
         "<config><starter></starter><talk>" +
         "<s key=\"4#0_1#petcentercopy\"><dialog>" +
            "<context str=\"奥奇城的冒险家，欢迎你！我是精灵训练师乐飞。\">" +
               "<choice str=\"你好！我是#username#。\">" +
                  "<context str=\"在奥奇世界，精灵是我们最好的伙伴。每一位冒险家，都会有一只属于自己的精灵。\">" +
                     "<context str=\"这里有三只精灵宝宝，它们正在等待自己的主人呢！去挑一只吧！\">" +
                        "<choice str=\"哇！我可以挑一只吗？\" action=\"chooseStarter\"></choice>" +
                     "</context>" +
                  "</context>" +
               "</choice>" +
            "</context>" +
         "</dialog></s>" +
         "<s key=\"4#0_2#petcentercopy\"><dialog>" +
            "<context str=\"好眼光！从今天起，它就是你的伙伴了，要好好照顾它哦！\">" +
               "<choice str=\"嗯！我们会一起变强的！\">" +
                  "<context str=\"奥奇世界里还有很多野生精灵。想让更多精灵成为你的伙伴，就要用精灵球捕捉它们。\">" +
                     "<context str=\"精灵球可以在道具店买到，去找道具店的林林奇吧！\">" +
                        "<choice str=\"好的，我这就去！\" taskKey=\"0_2\"></choice>" +
                     "</context>" +
                  "</context>" +
               "</choice>" +
            "</context>" +
         "</dialog></s>" +
         "</talk></config>");

      public function Task0Service()
      {
         super();
         this.resInitiallerDefines = [Task0Step1];
      }
   }
}
