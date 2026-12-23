// LATER: decompiled from the live library_common.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.common.words
{
   import mmo.common.Text;
   
   public class RumorChecker implements IChecker
   {
      
      public static var substitueWords:String = "文明言行，共同关爱大家的奥奇传说！";
      
      private static var patterns:Array = null;
      
      public function RumorChecker()
      {
         super();
      }
      
      private static function loadPatterns() : void
      {
         patterns = WordsData.getRumorPatternList();
      }
      
      public function check(param1:String) : Boolean
      {
         var _loc3_:String = null;
         var _loc4_:RegExp = null;
         var _loc5_:Array = null;
         param1 = Text.SBCtoDBC(param1);
         var _loc2_:RegExp = /( |\r)/gi;
         param1 = param1.replace(_loc2_,"");
         if(patterns == null)
         {
            loadPatterns();
         }
         for each(_loc3_ in patterns)
         {
            _loc4_ = new RegExp(_loc3_,"gi");
            _loc5_ = param1.match(_loc4_);
            if(_loc5_.length > 0)
            {
               return false;
            }
         }
         return true;
      }
      
      public function getFailResult() : int
      {
         return InputChecker.RESULT_RUMOR;
      }
   }
}

