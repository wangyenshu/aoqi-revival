// LATER: decompiled from the live library_interfaces.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.interfaces.crystaltower
{
   public class BattleInfoType
   {
      
      public static const PVP_AttackerWin:int = 1;
      
      public static const PVP_DefenderWin:int = 2;
      
      public static const PVP_Tie:int = 3;
      
      public static const PVB_AttackerWin:int = 4;
      
      public static const PVB_AttackerLose:int = 5;
      
      public static const PVB_Tie:int = 6;
      
      public static const PVB_UseBomb:int = 7;
      
      public static const PVP_TYPE:Array = [PVP_AttackerWin,PVP_AttackerWin,PVP_Tie];
      
      public static const PVB_TYPE:Array = [PVB_AttackerWin,PVB_AttackerLose,PVB_Tie,PVB_UseBomb];
      
      public function BattleInfoType()
      {
         super();
      }
   }
}

