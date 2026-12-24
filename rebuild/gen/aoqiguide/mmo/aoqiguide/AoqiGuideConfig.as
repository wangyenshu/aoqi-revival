// LATER: decompiled from the live aoqiguide/aoqiguideservice.swf (the 2014 copy is lost), written by tools/gen_module.py.
package mmo.aoqiguide
{
   import flash.geom.Point;
   import mmo.aoqiguide.achievetarget.AchieveTarget_Normal;
   import mmo.aoqiguide.guide.AoqiGuideNormalPanelType;
   import mmo.aoqiguide.guide.AoqiGuide_Normal;
   import mmo.aoqiguide.ui.component.StepMovie;
   
   public class AoqiGuideConfig
   {
      
      public static const msgArray:Array = ["集中训练几只精灵可以让战斗力提升更快！","成为VIP与加入家族都可以在战斗时候获得经验加成，升级更快！","提升阵型等级也可以让战斗力提升！","学习不同的阵型可以应对不同的对手！","在商城可以购买双倍经验道具加快升级速度！","在林林奇道具店可以购买精灵球捕捉精灵！","在商城可以购买精灵蛋哦！","每天都有一次金币自动挑战勇者之塔与15分钟免费游泳时间哦！","周五、六、日，下午1点-2点、7点-8点战斗经验翻倍哦！","做任务可以同时获得金币与经验果哦！"];
      
      public static const stepMovieList:Array = [new StepMovie("aoqiguide/panelmvres/aoqiguidepanel_mv0","mmo.aoqiguide.panelmv.Mv0",new Point(0,0)),new StepMovie("aoqiguide/panelmvres/aoqiguidepanel_mv1","mmo.aoqiguide.panelmv.Mv1",new Point(0,0)),new StepMovie("aoqiguide/panelmvres/aoqiguidepanel_mv2","mmo.aoqiguide.panelmv.Mv2",new Point(0,0)),new StepMovie("aoqiguide/panelmvres/aoqiguidepanel_mv3","mmo.aoqiguide.panelmv.Mv3",new Point(0,0)),new StepMovie("aoqiguide/panelmvres/aoqiguidepanel_mv4","mmo.aoqiguide.panelmv.Mv4",new Point(0,0)),new StepMovie("aoqiguide/panelmvres/aoqiguidepanel_mv5","mmo.aoqiguide.panelmv.Mv5",new Point(0,0))];
      
      public const guideDefineList:Array = [new AoqiGuideDefine(0,3000,260,false,new AchieveTarget_Normal(),new AoqiGuide_Normal("aoqiguideres/aoqiguideres4","mmo.aoqiguideres4.Movie_res","","",-1,"",-1,"arena")),new AoqiGuideDefine(1,6000,302,false,new AchieveTarget_Normal(),new AoqiGuide_Normal("","","","",-1,"",AoqiGuideNormalPanelType.KINGROADPANEL,"")),new AoqiGuideDefine(2,9000,507,false,new AchieveTarget_Normal(),new AoqiGuide_Normal("","","","",-1,"",-1,"")),new AoqiGuideDefine(3,12000,513,false,new AchieveTarget_Normal(),new AoqiGuide_Normal("","","","",-1,"",-1,"")),new AoqiGuideDefine(4,14000,515,false,new AchieveTarget_Normal(),new AoqiGuide_Normal("","","","",-1,"",-1,"")),new AoqiGuideDefine(5,16000,517,false,new AchieveTarget_Normal(),new AoqiGuide_Normal("","","","",-1,"",-1,"")),new AoqiGuideDefine(6,18000,519,false,new AchieveTarget_Normal(),new AoqiGuide_Normal("","","","",-1,"",-1,"")),new AoqiGuideDefine(7,20000,521,false,new AchieveTarget_Normal(),new AoqiGuide_Normal(""
      ,"","","",-1,"",-1,"")),new AoqiGuideDefine(8,22000,613,false,new AchieveTarget_Normal(),new AoqiGuide_Normal("","","","",-1,"",-1,"")),new AoqiGuideDefine(9,24000,614,false,new AchieveTarget_Normal(),new AoqiGuide_Normal("","","","",-1,"",-1,""))];
      
      public function AoqiGuideConfig()
      {
         super();
      }
   }
}

