// LATER: decompiled from the live library_common.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.common.words
{
   import com.adobe.utils.ArrayUtil;
   import com.adobe.utils.StringUtil;
   
   public class InputChecker
   {
      
      private static var instance:InputChecker;
      
      public static const RESULT_OK:int = 0;
      
      public static const RESULT_EMPTY:int = 1;
      
      public static const RESULT_BAN:int = 2;
      
      public static const RESULT_FLOOD:int = 3;
      
      public static const RESULT_BAD_WORD:int = 4;
      
      public static const RESULT_RUMOR:int = 5;
      
      private static var aobiUrl:* = "----------------------Url------------------";
      
      private var checkerChain:Array = new Array();
      
      public function InputChecker()
      {
         super();
         this.checkerChain.push(new BanChecker());
         this.checkerChain.push(new AntiFloodChecker());
         this.checkerChain.push(new WordsChecker());
         this.checkerChain.push(new RumorChecker());
      }
      
      public static function check(param1:String, param2:Array = null) : int
      {
         var _loc3_:String = StringUtil.trim(param1);
         if(_loc3_ == "")
         {
            return RESULT_EMPTY;
         }
         if(instance == null)
         {
            instance = new InputChecker();
         }
         return instance.doCheck(param1,param2);
      }
      
      public static function compileMe() : void
      {
      }
      
      private function doCheck(param1:String, param2:Array) : int
      {
         var _loc3_:IChecker = null;
         for each(_loc3_ in this.checkerChain)
         {
            if(!(param2 != null && !ArrayUtil.arrayContainsValue(param2,_loc3_.getFailResult())))
            {
               if(!_loc3_.check(param1))
               {
                  return _loc3_.getFailResult();
               }
            }
         }
         return RESULT_OK;
      }
   }
}

