// LATER: decompiled from the live library_common.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.common.badwordsfilter.spliter
{
   public class WordTrieTreeNode
   {
      
      public static var ROOT_HEIGHT:int = 0;
      
      public var character:String;
      
      public var childrenNodes:Object = {};
      
      public var fail:WordTrieTreeNode;
      
      public var height:int;
      
      public var isEnd:Boolean;
      
      public var parentNodes:WordTrieTreeNode;
      
      public function WordTrieTreeNode(param1:String, param2:int, param3:Boolean)
      {
         super();
         this.character = param1;
         this.height = param2;
         this.isEnd = param3;
      }
      
      public static function intiAcTrieTreeRootNode(param1:Object) : WordTrieTreeNode
      {
         var _loc4_:String = null;
         var _loc2_:WordTrieTreeNode = new WordTrieTreeNode(null,WordTrieTreeNode.ROOT_HEIGHT,false);
         var _loc3_:Date = new Date();
         for(_loc4_ in param1)
         {
            addWord(_loc2_,_loc4_);
         }
         addFailNode(_loc2_);
         return _loc2_;
      }
      
      private static function addWord(param1:WordTrieTreeNode, param2:String) : void
      {
         var _loc5_:String = null;
         var _loc6_:WordTrieTreeNode = null;
         var _loc3_:WordTrieTreeNode = param1;
         var _loc4_:int = 0;
         while(_loc4_ < param2.length)
         {
            _loc5_ = param2.charAt(_loc4_);
            _loc6_ = _loc3_.getChildNode(_loc5_);
            if(_loc6_ == null)
            {
               _loc6_ = new WordTrieTreeNode(_loc5_,_loc3_.height + 1,false);
               _loc3_.addNode(_loc5_,_loc6_);
            }
            _loc3_ = _loc6_;
            _loc4_++;
         }
         _loc3_.isEnd = true;
      }
      
      private static function addFailNode(param1:WordTrieTreeNode) : void
      {
         var _loc4_:WordTrieTreeNode = null;
         var _loc5_:WordTrieTreeNode = null;
         var _loc6_:WordTrieTreeNode = null;
         var _loc7_:WordTrieTreeNode = null;
         var _loc2_:Array = [param1];
         param1.fail = param1;
         var _loc3_:int = 0;
         while(_loc2_.length > _loc3_)
         {
            _loc4_ = _loc2_[_loc3_++];
            for each(_loc5_ in _loc4_.childrenNodes)
            {
               _loc6_ = _loc4_;
               while(_loc6_ != param1)
               {
                  _loc7_ = _loc6_.fail.getChildNode(_loc5_.character);
                  if(_loc5_.characterEquals(_loc7_))
                  {
                     _loc5_.fail = _loc7_;
                     break;
                  }
                  _loc6_ = _loc6_.fail;
               }
               if(_loc6_ == param1)
               {
                  _loc5_.fail = param1;
               }
               _loc2_.push(_loc5_);
            }
         }
      }
      
      public function getChildNode(param1:String) : WordTrieTreeNode
      {
         return this.childrenNodes[param1];
      }
      
      public function addNode(param1:String, param2:WordTrieTreeNode) : void
      {
         this.childrenNodes[param1] = param2;
         param2.parentNodes = this;
      }
      
      public function characterEquals(param1:WordTrieTreeNode) : Boolean
      {
         return param1 == null ? false : this.character == param1.character;
      }
      
      public function isRoot() : Boolean
      {
         return ROOT_HEIGHT == this.height;
      }
   }
}

