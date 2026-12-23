// LATER: decompiled from the live library_common.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.common.badwordsfilter.spliter
{
   import mmo.common.badwordsfilter.WordHelper;
   
   public class WordSpliter
   {
      
      private static var _cachedDictWords:Object;
      
      private static var _cachedBaseRootNode:WordTrieTreeNode;
      
      private static var _dictClass:Class;
      
      private static var UN_MATCH_INDEX:int = -1;
      
      public var wordspliterDict:Class = WordSpliter_wordspliterDict;
      
      private var rootNode:WordTrieTreeNode;
      
      public function WordSpliter(param1:Array)
      {
         var _loc2_:Object = null;
         var _loc3_:String = null;
         var _loc4_:String = null;
         super();
         if(_cachedDictWords == null || _dictClass != this.wordspliterDict)
         {
            _cachedDictWords = WordHelper.listToMap(WordHelper.readTxtToList(this.wordspliterDict));
            _cachedBaseRootNode = null;
            _dictClass = this.wordspliterDict;
         }
         if(param1 == null || param1.length == 0)
         {
            if(_cachedBaseRootNode == null)
            {
               _cachedBaseRootNode = WordTrieTreeNode.intiAcTrieTreeRootNode(_cachedDictWords);
            }
            this.rootNode = _cachedBaseRootNode;
         }
         else
         {
            _loc2_ = new Object();
            for(_loc3_ in _cachedDictWords)
            {
               _loc2_[_loc3_] = 1;
            }
            for each(_loc4_ in param1)
            {
               _loc2_[_loc4_] = 1;
            }
            this.rootNode = WordTrieTreeNode.intiAcTrieTreeRootNode(_loc2_);
         }
      }
      
      public function splitWord(param1:String) : Array
      {
         var _loc8_:String = null;
         var _loc9_:WordTrieTreeNode = null;
         if(WordHelper.isBlankString(param1))
         {
            return [];
         }
         var _loc2_:Array = [];
         var _loc3_:WordTrieTreeNode = this.rootNode;
         var _loc4_:int = 0;
         var _loc5_:int = -1;
         var _loc6_:int = param1.length;
         var _loc7_:int = UN_MATCH_INDEX;
         while(_loc4_ < _loc6_)
         {
            _loc8_ = WordHelper.transferToNormalSimpleChar(param1.charAt(_loc4_));
            while(true)
            {
               _loc9_ = _loc3_.getChildNode(_loc8_);
               if(_loc9_ != null)
               {
                  if(_loc7_ == UN_MATCH_INDEX)
                  {
                     _loc7_ = _loc4_;
                  }
                  _loc3_ = _loc9_;
                  if(_loc3_.isEnd)
                  {
                     _loc5_ = this.appendMatchWord(param1,_loc7_,_loc4_,_loc2_);
                  }
                  break;
               }
               if(_loc3_.isRoot())
               {
                  _loc5_ = this.appendSimpleWord(param1,_loc5_,_loc4_,_loc2_);
                  _loc7_ = UN_MATCH_INDEX;
                  break;
               }
               _loc3_ = _loc3_.fail;
               _loc7_ = _loc4_ - _loc3_.height;
               if(_loc3_.isEnd)
               {
                  _loc4_--;
                  _loc5_ = this.appendMatchWord(param1,_loc7_,_loc4_,_loc2_);
                  break;
               }
            }
            _loc4_++;
         }
         _loc5_ = this.appendSimpleWord(param1,_loc5_,_loc6_ - 1,_loc2_);
         return _loc2_;
      }
      
      private function appendMatchWord(param1:String, param2:int, param3:int, param4:Array) : int
      {
         var _loc7_:WordSplitItem = null;
         var _loc5_:int = param3 + 1;
         if(param4.length != 0)
         {
            _loc7_ = param4[param4.length - 1];
            if(_loc7_.offset == param2)
            {
               param4.pop();
            }
            if(_loc7_.offset < param2)
            {
               if(_loc7_.toOffset == _loc5_ || _loc7_.toOffset > param2)
               {
                  return param3;
               }
            }
         }
         var _loc6_:WordSplitItem = new WordSplitItem(param1.substring(param2,_loc5_),param2,_loc5_);
         param4.push(_loc6_);
         return param3;
      }
      
      private function appendSimpleWord(param1:String, param2:int, param3:int, param4:Array) : int
      {
         var _loc6_:String = null;
         var _loc5_:int = param2 + 1;
         while(_loc5_ <= param3)
         {
            _loc6_ = param1.charAt(_loc5_);
            if(!WordHelper.isIgnoreChar(WordHelper.transferToNormalSimpleChar(_loc6_),false))
            {
               param4.push(new WordSplitItem(_loc6_,_loc5_,_loc5_ + 1));
            }
            _loc5_++;
         }
         return param3;
      }
   }
}

