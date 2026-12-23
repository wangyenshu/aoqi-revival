// LATER: decompiled from the live library_interfaces.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.interfaces.activity
{
   import mmo.interfaces.activity.fightbaobao.CompileBaoBao;
   import mmo.interfaces.activity.olympicpparade.CompileOlympicpParade;
   import mmo.interfaces.activity.treasurepet.CompileTreasurePet;
   
   public class CompileActivity
   {
      
      public function CompileActivity()
      {
         super();
      }
      
      public static function compileMe() : void
      {
         CompileBaoBao.compileMe();
         CompileOlympicpParade.compileMe();
         CompileTreasurePet.compileMe();
      }
   }
}

