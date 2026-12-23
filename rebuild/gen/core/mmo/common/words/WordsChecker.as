// LATER: decompiled from the live library_common.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.common.words
{
   import mmo.common.Text;
   
   public class WordsChecker implements IChecker
   {
      
      private static var inputFilterPattern:RegExp = null;
      
      public static var aobiUrl:* = "----------------------Url------------------";
      
      public static var aolaUrl:* = "######################Url##################";
      
      public function WordsChecker()
      {
         super();
      }
      
      private static function loadPatterns() : void
      {
         var _loc2_:String = null;
         var _loc1_:String = "";
         for each(_loc2_ in WordsData.getInputFilterPatternList())
         {
            if(_loc1_ == "")
            {
               _loc1_ = _loc2_;
            }
            else
            {
               _loc1_ += "|" + _loc2_;
            }
         }
         inputFilterPattern = new RegExp(_loc1_,"gi");
      }
      
      public function check(param1:String) : Boolean
      {
         param1 = param1.replace("www.9aola.com",aolaUrl);
         param1 = param1.replace("www.aobi.com",aobiUrl);
         param1 = Text.SBCtoDBC(param1);
         if(inputFilterPattern == null)
         {
            WordsChecker.loadPatterns();
         }
         var _loc2_:Array = param1.match(inputFilterPattern);
         if(_loc2_.length > 0)
         {
            return false;
         }
         return true;
      }
      
      public function getFailResult() : int
      {
         return InputChecker.RESULT_BAD_WORD;
      }
   }
}

