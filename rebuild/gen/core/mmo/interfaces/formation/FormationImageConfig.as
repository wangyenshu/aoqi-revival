// LATER: decompiled from the live library_interfaces.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.interfaces.formation
{
   public class FormationImageConfig
   {
      
      private static const DEFINES:Object = {
         "1":new FormationDefine(1,"格挡阵",[1,3,4,5,7],"格挡率+20%"),
         "2":new FormationDefine(2,"物攻阵",[0,3,4,7,8],"超物攻+20%"),
         "3":new FormationDefine(3,"物防阵",[0,2,3,5,7],"超物防+20%"),
         "4":new FormationDefine(4,"超攻阵",[0,1,2,4,7],"超物攻超魔攻+10%"),
         "5":new FormationDefine(5,"暴击阵",[1,2,3,5,6],"暴击率+20%"),
         "6":new FormationDefine(6,"闪避阵",[1,3,5,6,8],"闪避率+15%"),
         "7":new FormationDefine(7,"命中阵",[0,2,4,6,8],"命中率+20%"),
         "8":new FormationDefine(8,"魔攻阵",[0,3,4,5,8],"超魔攻+20%"),
         "9":new FormationDefine(9,"超级阵",[0,1,2,3,4,5,6,7,8],""),
         "10":new FormationDefine(10,"智慧阵",[2,3,4,6,8],"暴击率闪避率+10%"),
         "11":new FormationDefine(11,"奇迹阵",[2,3,5,6,7],"全属性和血量+5%"),
         "12":new FormationDefine(12,"百变阵",[0,1,2,3,4,5,6,7,8],"",1,true),
         "13":new FormationDefine(13,"百变阵",[0,1,2,3,4,5,6,7,8],"",2,true),
         "14":new FormationDefine(14,"百变阵",[0,1,2,3,4,5,6,7,8],"",3,true),
         "15":new FormationDefine(15,"百变阵",[0,1,2,3,4,5,6,7,8],"",4,true),
         "16":new FormationDefine(16,"百变阵",[0,1,2,3,4,5,6,7,8],"",5,true),
         "17":new FormationDefine(17,"百变阵",[0,1,2,3,4,5,6,7,8],"",6,true),
         "18":new FormationDefine(18,"百变阵",[0,1,2,3,4,5,6,7,8],"",7,true),
         "19":new FormationDefine(19,"百变阵",[0,1,2,3,4,5,6,7,8],"",8,true),
         "20":new FormationDefine(20,"百变阵",[0,1,2,3,4,5,6,7,8],"",9,true),
         "21":new FormationDefine(21,"百变阵",[3,4,5,6,7,8],"")
      };
      
      public static const OPEN_ADVANCED_IDS:Array = [1,2,3,4,5,6,7,8];
      
      public static const ONLINE_FORMATION_IDS:Array = [1,2,3,4,5,6,7,8,10,11];
      
      public static const NEW_VER_FORMATIONS:Array = [12,13,14,15,16,17,18,19,20];
      
      public static const FORMATION_IMAGE_NUM:int = 9;
      
      public function FormationImageConfig()
      {
         super();
      }
      
      public static function getDefine(param1:int) : FormationDefine
      {
         return DEFINES[param1.toString()];
      }
      
      public static function get TOTAL_FORMATION_IDS() : Array
      {
         return [1,2,3,4,5,6,7,8,9,10,11];
      }
   }
}

