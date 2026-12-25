// REBUILT: the script of the newbie quest, 新手任务, as it was in 2012 (taskext/task1: the scripts of
// 2012–2014 are lost, the CDN keeps only the rewrite of 2016). Its flow and the first lines of its
// talks are those of the 2012 walkthrough (aoqi.100bt.com/gonglue/22580.html, May 2012):
//   1_1 道具店 (its copy): 林林奇 ("欢迎光临道具店，我是林林奇，你想要买点什么？" — "我想，我想要买精灵
//       球。") and his 精灵球 counter (初级 200 金币, 高级 500); then the tip of 乐飞 (tasktips1 TaskTips2);
//   1_2 精灵中心 (its copy): 乐飞 teaches catching: a fight with a 小土猪 there (the walkthrough's
//       picture shows the ball thrown in the 精灵中心), which is caught; then the tip of 格兰特
//       (TaskTips1);
//   1_3 战术教室 (its copy): 格兰特 ("你好：我是战术训练师格兰特，学习战术，让更多的精灵与你一起冒险，
//       变得更加强大吧！" — "教给我如何学习战术吧！"): the two 精灵 set in the 战术 panel;
//   1_4 a fight with 格兰特's 精灵, then the tip of 乐乐 (TaskTips3);
//   1_5 to the 精灵医院 (its copy, where the 2014 configuration puts 乐乐 and the 魔术之泉);
//   1_6 the 魔术之泉 ("点击进行 补血");
//   1_7 乐乐 gives 小迈 ("我们一起去冒险吧！", the walkthrough's reward).
// The other lines of the talks are written for this game. The tips are the quest's own panels that
// survive (tasktips/tasktips1, a copy of May 2015 of its tips of before 2016).
package mmo.task1
{
   import mmo.interfaces.task.ext.TaskExtServiceBase;

   public class Task1Service extends TaskExtServiceBase
   {
      public static var talkXml:XML = XML(
         "<config><starter></starter><talk>" +
         // 1_1 林林奇
         "<s key=\"2#1_1#itemshopcopy\"><dialog>" +
            "<context str=\"欢迎光临道具店，我是林林奇，你想要买点什么？\">" +
               "<choice str=\"我想，我想要买精灵球。\" action=\"showBallShop\"></choice>" +
            "</context>" +
         "</dialog></s>" +
         "<s key=\"2#1_1#bought\"><dialog>" +
            "<context str=\"这是你的精灵球，拿好哦！有了它，就可以捕捉野生精灵啦。\">" +
               "<context str=\"不过怎么捕捉精灵，还是让乐飞来教你吧，他可是精灵训练师！\">" +
                  "<choice str=\"谢谢林林奇！\" action=\"tipsToPetCenter\"></choice>" +
               "</context>" +
            "</context>" +
         "</dialog></s>" +
         // 1_2 乐飞
         "<s key=\"4#1_2#petcentercopy\"><dialog>" +
            "<context str=\"买到精灵球啦？那我来教你怎么捕捉精灵！\">" +
               "<choice str=\"好呀好呀！\">" +
                  "<context str=\"看，那边跑来了一只小土猪！先和它战斗，打赢了，就能用精灵球把它收服啦。\">" +
                     "<choice str=\"看我的！\" action=\"catchPet\"></choice>" +
                  "</context>" +
               "</choice>" +
            "</context>" +
         "</dialog></s>" +
         "<s key=\"4#1_2#afterCatch\"><dialog>" +
            "<context str=\"太棒了！小土猪也成为你的伙伴啦！\">" +
               "<context str=\"伙伴多了，战斗的时候就要讲究战术。去战术教室找格兰特吧，他会教你战斗的战术！\">" +
                  "<choice str=\"嗯！我这就去！\" action=\"tipsToFormationCenter\"></choice>" +
               "</context>" +
            "</context>" +
         "</dialog></s>" +
         "<s key=\"4#1_2#notCaught\"><dialog>" +
            "<context str=\"哎呀，小土猪没有被收服。别灰心，再试一次吧！\">" +
               "<choice str=\"好，再来！\" action=\"catchPet\"></choice>" +
            "</context>" +
         "</dialog></s>" +
         // 1_3, 1_4 格兰特
         "<s key=\"5#1_3#formationcentercopy\"><dialog>" +
            "<context str=\"你好：我是战术训练师格兰特，学习战术，让更多的精灵与你一起冒险，变得更加强大吧！\">" +
               "<choice str=\"教给我如何学习战术吧！\">" +
                  "<context str=\"战术就是阵型。放进阵型的精灵，会一起上场战斗。\">" +
                     "<context str=\"你现在有两只精灵了。点击下面的战术按钮，把它们都放进格挡阵吧！\">" +
                        "<choice str=\"好的！\" action=\"learnFormation\"></choice>" +
                     "</context>" +
                  "</context>" +
               "</choice>" +
            "</context>" +
         "</dialog></s>" +
         "<s key=\"5#1_3#needTwo\"><dialog>" +
            "<context str=\"阵型里要放进两只精灵哦！再打开战术面板试试吧。\">" +
               "<choice str=\"好的！\" action=\"learnFormation\"></choice>" +
            "</context>" +
         "</dialog></s>" +
         "<s key=\"5#1_4#formationcentercopy\"><dialog>" +
            "<context str=\"很好！现在两只精灵都会上场了。来，和我的精灵练习一下吧！\">" +
               "<choice str=\"放马过来吧！\" action=\"startFight\"></choice>" +
            "</context>" +
         "</dialog></s>" +
         "<s key=\"5#1_4#win\"><dialog>" +
            "<context str=\"不错嘛！有了战术，你的精灵配合得很默契。\">" +
               "<context str=\"不过战斗之后，精灵们都累了。去精灵医院找乐乐吧，她会帮你的精灵恢复健康。\">" +
                  "<choice str=\"谢谢格兰特！\" action=\"tipsToHospital\"></choice>" +
               "</context>" +
            "</context>" +
         "</dialog></s>" +
         "<s key=\"5#1_4#lose\"><dialog>" +
            "<context str=\"没关系，胜败乃兵家常事！多和精灵一起练习，就会越来越强。\">" +
               "<context str=\"你的精灵都受伤了，快去精灵医院找乐乐吧，她会帮你的精灵恢复健康。\">" +
                  "<choice str=\"好的，谢谢格兰特！\" action=\"tipsToHospital\"></choice>" +
               "</context>" +
            "</context>" +
         "</dialog></s>" +
         // 1_6, 1_7 乐乐
         "<s key=\"3#1_6#hospitalcopy\"><dialog>" +
            "<context str=\"欢迎来到精灵医院！我是乐乐。\">" +
               "<context str=\"精灵受伤了，就来点一点魔术之泉吧，它可以免费帮精灵恢复健康哦！\">" +
                  "<choice str=\"我来试试！\" action=\"showSpring\"></choice>" +
               "</context>" +
            "</context>" +
         "</dialog></s>" +
         "<s key=\"3#1_7#hospitalcopy\"><dialog>" +
            "<context str=\"你的精灵都恢复健康啦！\">" +
               "<context str=\"你已经学会了精灵训练师的本领：捕捉精灵、布置战术、照顾精灵。这只小迈送给你，愿它陪你一起去冒险！\">" +
                  "<choice str=\"谢谢乐乐！\" action=\"getXiaoMai\"></choice>" +
               "</context>" +
            "</context>" +
         "</dialog></s>" +
         "</talk></config>");

      public function Task1Service()
      {
         super();
         this.resInitiallerDefines = [Task1Step1, Task1Step2, Task1Step3, Task1Step5];
      }
   }
}
