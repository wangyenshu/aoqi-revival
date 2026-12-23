// LATER: decompiled from the live library_interfaces.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.interfaces.kingteam
{
   public class KingTeamData
   {
      
      public static const NO_TEAM:int = 0;
      
      public static const LONG_CHENG_LIU_LING_TEAM:int = 1;
      
      public static const XING_HUI_SHOU_HU_TEAM:int = 2;
      
      public static const CHUANG_SHI_TEAM:int = 3;
      
      public static const AO_YI_DREAM_TEAM:int = 4;
      
      public static const WEI_ZHEN_TIAN_XIA_TEAM:int = 5;
      
      public static const SHOU_HU_XING_TEAM:int = 6;
      
      public static const KE_SI_TEAM:int = 7;
      
      public static const TOTAL_TEAM_QUANTITY:int = 7;
      
      private static const TEAM_NAME_CONFIG:Object = {
         "1":"龙城六灵",
         "2":"星辉守护者",
         "3":"创世团队",
         "4":"奥义梦之队",
         "5":"威震天下",
         "6":"守护星之队",
         "7":"克斯军团"
      };
      
      public function KingTeamData()
      {
         super();
      }
      
      public static function getTeamName(param1:int) : String
      {
         return TEAM_NAME_CONFIG[param1];
      }
   }
}

