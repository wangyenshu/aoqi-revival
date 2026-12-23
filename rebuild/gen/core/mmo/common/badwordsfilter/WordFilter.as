// LATER: decompiled from the live library_common.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.common.badwordsfilter
{
   import mmo.common.badwordsfilter.spliter.WordSplitItem;
   import mmo.common.badwordsfilter.spliter.WordSpliter;
   
   public class WordFilter
   {
      
      private static var DEFAULT_KEY_WORD_REPLACER:String = "*";
      
      public var dictionaryWords:Object;
      
      public var wordSpliter:WordSpliter;
      
      public var sensiveDict:Class = WordFilter_sensiveDict;
      
      public function WordFilter(param1:Array, param2:Array)
      {
         super();
         var _loc3_:Array = WordHelper.readTxtToList(this.sensiveDict);
         _loc3_ = _loc3_.concat(param1);
         this.dictionaryWords = this.getDictionaryWords(_loc3_);
         var _loc4_:Array = this.getNewDictArray(_loc3_);
         _loc4_ = _loc4_.concat(param2);
         this.wordSpliter = new WordSpliter(_loc4_);
      }
      
      private function getNewDictArray(param1:Array) : Array
      {
         var _loc3_:String = null;
         var _loc2_:Array = new Array();
         for each(_loc3_ in param1)
         {
            _loc2_.push(_loc3_);
         }
         return _loc2_;
      }
      
      private function getDictionaryWords(param1:Array) : Object
      {
         var _loc3_:String = null;
         var _loc2_:Object = {};
         for each(_loc3_ in param1)
         {
            if(!WordHelper.isBlankString(_loc3_))
            {
               _loc2_[_loc3_] = 1;
            }
         }
         return _loc2_;
      }
      
      public function isIllegalText(param1:String) : Boolean
      {
         if(WordHelper.isBlankString(param1))
         {
            return false;
         }
         if(this.matchWithAnalysisResult(param1))
         {
            return true;
         }
         if(this.matchWithAnalysisResult(this.preHandleText(param1,true)))
         {
            return true;
         }
         return this.matchWithAnalysisResult(this.preHandleText(param1,false));
      }
      
      private function matchWithAnalysisResult(param1:String) : Boolean
      {
         var _loc3_:WordSplitItem = null;
         var _loc2_:Array = this.wordSpliter.splitWord(param1);
         for each(_loc3_ in _loc2_)
         {
            if(this.dictionaryWords[_loc3_.word] != null)
            {
               return true;
            }
         }
         return false;
      }
      
      private function preHandleText(param1:String, param2:Boolean) : String
      {
         return WordHelper.transferToNormalChar(param1,param2);
      }
      
      public function filterIllegalText(param1:String) : String
      {
         var _loc5_:String = null;
         if(WordHelper.isBlankString(param1))
         {
            return param1;
         }
         var _loc2_:String = new String(param1);
         var _loc3_:String = new String();
         param1 = this.replaceKeywordWithPrehandleText(param1,false);
         var _loc4_:int = 0;
         while(_loc4_ < param1.length)
         {
            _loc5_ = param1.charAt(_loc4_);
            if(_loc5_ == "*")
            {
               _loc3_ += _loc5_;
            }
            else
            {
               _loc3_ += _loc2_.charAt(_loc4_);
            }
            _loc4_++;
         }
         return _loc3_;
      }
      
      private function replaceKeywordWithPrehandleText(param1:String, param2:Boolean) : String
      {
         var _loc5_:int = 0;
         var _loc6_:String = null;
         var _loc3_:NormalCharTranferResult = WordHelper.transferToNormalCharAndRecordIgnoreCharIndex(param1,param2);
         var _loc4_:String = this.replacekeywordByText(_loc3_.filteredText);
         for each(_loc5_ in _loc3_.ignoreCharIndexs)
         {
            _loc6_ = param1.charAt(_loc5_);
            _loc4_ = WordHelper.insertChar(_loc4_,_loc5_,_loc6_);
         }
         return _loc4_.toString();
      }
      
      private function replacekeywordByText(param1:String) : String
      {
         var _loc4_:WordSplitItem = null;
         var _loc5_:int = 0;
         var _loc2_:String = param1;
         var _loc3_:Array = this.wordSpliter.splitWord(_loc2_);
         for each(_loc4_ in _loc3_)
         {
            if(this.dictionaryWords[_loc4_.word] != null)
            {
               _loc5_ = _loc4_.offset;
               while(_loc5_ < _loc4_.toOffset)
               {
                  _loc2_ = WordHelper.setCharAt(_loc2_,_loc5_,DEFAULT_KEY_WORD_REPLACER);
                  _loc5_++;
               }
            }
         }
         return _loc2_;
      }
   }
}

