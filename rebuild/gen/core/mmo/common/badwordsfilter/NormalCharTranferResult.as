// LATER: decompiled from the live library_common.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.common.badwordsfilter
{
   public class NormalCharTranferResult
   {
      
      public var filteredText:String;
      
      public var ignoreCharIndexs:Array;
      
      public function NormalCharTranferResult(param1:String, param2:Array)
      {
         super();
         param2.sort(Array.NUMERIC);
         this.filteredText = param1;
         this.ignoreCharIndexs = param2;
      }
   }
}

