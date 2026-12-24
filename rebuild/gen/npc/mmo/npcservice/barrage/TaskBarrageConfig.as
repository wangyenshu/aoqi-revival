// LATER: decompiled from the live npc/npcservice.swf (the 2014 copy is lost), written by tools/gen_module.py.
package mmo.npcservice.barrage
{
   import mmo.loader.common.datastructures.HashMap;
   import mmo.npcservice.barrage.module.BarrageModuleInitParams;
   import mmo.region.Translator;
   
   public class TaskBarrageConfig
   {
      
      public static const AREA_WIDTH_END:Number = 960;
      
      public static const AREA_HEIGHT_END:Number = 447.85;
      
      public static const INPUT_X_END:Number = 119.3;
      
      public static const INPUT_Y_END:Number = 490.05;
      
      public static const AREA_WIDTH_NORMAL:Number = 960;
      
      public static const AREA_HEIGHT_NORMAL:Number = 317.15;
      
      public static const INPUT_X_NORMAL:Number = 218.45;
      
      public static const INPUT_Y_NORMAL:Number = 317.15;
      
      public static const EndComicPrefix:String = "endComic_";
      
      public static const LimitTasks:Array = [0,1,13,14,46,53,120,189,480,601,623,148];
      
      private static const Normal:int = 1;
      
      private static const EndComic:int = 2;
      
      private static const InitParamsConfig:HashMap = new HashMap();
      
      public static const NormalRecommend:Array = Translator.translateArray(["剧情真是太精彩了！","我要给作者君点个赞！","前方高能！请注意安全！"]);
      
      public static const ExtRecommend:Array = Translator.translateArray(["顶起！后方注意保持队形~~~","我轩辕龙傲天表示不服！","我只是路人甲，来打个酱油！","我早已看透了结局……","这剧情简直6得飞起。。。","我感觉我的智商受到了侮辱~~~","你们这样让我情何以堪~~","居然没有彩蛋，这不科学！！！","终于等到你，还好我没放弃！","我表示受到了1万点伤害！"]);
      
      InitParamsConfig.add(Normal,new BarrageModuleInitParams(INPUT_X_NORMAL,INPUT_Y_NORMAL,AREA_WIDTH_NORMAL,AREA_HEIGHT_NORMAL,0,0));
      InitParamsConfig.add(EndComic,new BarrageModuleInitParams(INPUT_X_END,INPUT_Y_END,AREA_WIDTH_END,AREA_HEIGHT_END,0,37.45));
      
      public function TaskBarrageConfig()
      {
         super();
      }
      
      public static function getInitParams(param1:String) : BarrageModuleInitParams
      {
         if(param1.indexOf(TaskBarrageConfig.EndComicPrefix) != -1)
         {
            return BarrageModuleInitParams(InitParamsConfig.getValue(EndComic)).clone();
         }
         return BarrageModuleInitParams(InitParamsConfig.getValue(Normal)).clone();
      }
   }
}

