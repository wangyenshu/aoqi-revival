// LATER: decompiled from the live library_fairygui.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package com.fairygui
{
   import com.fairygui.event.GTouchEvent;
   import com.fairygui.event.ItemEvent;
   import com.fairygui.event.StateChangeEvent;
   import flash.events.Event;
   
   public class GTree extends GList
   {
      
      private static var helperIntList:Vector.<int> = new Vector.<int>();
      
      public var treeNodeRender:Function;
      
      public var treeNodeWillExpand:Function;
      
      private var _indent:int;
      
      private var _clickToExpand:int;
      
      private var _rootNode:GTreeNode;
      
      private var _expandedStatusInEvt:Boolean;
      
      public function GTree()
      {
         super();
         this._indent = 15;
         this._rootNode = new GTreeNode(true);
         this._rootNode.setTree(this);
         this._rootNode.expanded = true;
      }
      
      public function get rootNode() : GTreeNode
      {
         return this._rootNode;
      }
      
      final public function get indent() : int
      {
         return this._indent;
      }
      
      final public function set indent(param1:int) : void
      {
         this._indent = param1;
      }
      
      final public function get clickToExpand() : int
      {
         return this._clickToExpand;
      }
      
      final public function set clickToExpand(param1:int) : void
      {
         this._clickToExpand = param1;
      }
      
      public function getSelectedNode() : GTreeNode
      {
         if(this.selectedIndex != -1)
         {
            return this.getChildAt(this.selectedIndex)._treeNode;
         }
         return null;
      }
      
      public function getSelectedNodes(param1:Vector.<GTreeNode> = null) : Vector.<GTreeNode>
      {
         var _loc5_:GTreeNode = null;
         if(param1 == null)
         {
            param1 = new Vector.<GTreeNode>();
         }
         helperIntList.length = 0;
         super.getSelection(helperIntList);
         var _loc2_:int = int(helperIntList.length);
         var _loc3_:Vector.<GTreeNode> = new Vector.<GTreeNode>();
         var _loc4_:int = 0;
         while(_loc4_ < _loc2_)
         {
            _loc5_ = this.getChildAt(helperIntList[_loc4_])._treeNode;
            _loc3_.push(_loc5_);
            _loc4_++;
         }
         return _loc3_;
      }
      
      public function selectNode(param1:GTreeNode, param2:Boolean = false) : void
      {
         var _loc3_:GTreeNode = param1.parent;
         while(_loc3_ != null && _loc3_ != this._rootNode)
         {
            _loc3_.expanded = true;
            _loc3_ = _loc3_.parent;
         }
         if(!param1._cell)
         {
            return;
         }
         this.addSelection(this.getChildIndex(param1._cell),param2);
      }
      
      public function unselectNode(param1:GTreeNode) : void
      {
         if(!param1._cell)
         {
            return;
         }
         this.removeSelection(this.getChildIndex(param1._cell));
      }
      
      public function expandAll(param1:GTreeNode = null) : void
      {
         var _loc4_:GTreeNode = null;
         if(param1 == null)
         {
            param1 = this._rootNode;
         }
         param1.expanded = true;
         var _loc2_:int = param1.numChildren;
         var _loc3_:int = 0;
         while(_loc3_ < _loc2_)
         {
            _loc4_ = param1.getChildAt(_loc3_);
            if(_loc4_.isFolder)
            {
               this.expandAll(_loc4_);
            }
            _loc3_++;
         }
      }
      
      public function collapseAll(param1:GTreeNode = null) : void
      {
         var _loc4_:GTreeNode = null;
         if(param1 == null)
         {
            param1 = this._rootNode;
         }
         if(param1 != this._rootNode)
         {
            param1.expanded = false;
         }
         var _loc2_:int = param1.numChildren;
         var _loc3_:int = 0;
         while(_loc3_ < _loc2_)
         {
            _loc4_ = param1.getChildAt(_loc3_);
            if(_loc4_.isFolder)
            {
               this.collapseAll(_loc4_);
            }
            _loc3_++;
         }
      }
      
      private function createCell(param1:GTreeNode) : void
      {
         var _loc4_:Controller = null;
         var _loc2_:GComponent = getFromPool(param1._resURL) as GComponent;
         if(!_loc2_)
         {
            throw new Error("cannot create tree node object.");
         }
         _loc2_._treeNode = param1;
         param1._cell = _loc2_;
         var _loc3_:GObject = _loc2_.getChild("indent");
         if(_loc3_ != null)
         {
            _loc3_.width = (param1.level - 1) * this._indent;
         }
         _loc4_ = _loc2_.getController("expanded");
         if(Boolean(_loc4_))
         {
            _loc4_.addEventListener(StateChangeEvent.CHANGED,this.__expandedStateChanged);
            _loc4_.selectedIndex = param1.expanded ? 1 : 0;
         }
         if(param1.isFolder)
         {
            _loc2_.addEventListener(GTouchEvent.BEGIN,this.__cellMouseDown);
         }
         _loc4_ = _loc2_.getController("leaf");
         if(Boolean(_loc4_))
         {
            _loc4_.selectedIndex = param1.isFolder ? 0 : 1;
         }
         if(this.treeNodeRender != null)
         {
            this.treeNodeRender(param1,_loc2_);
         }
      }
      
      internal function afterInserted(param1:GTreeNode) : void
      {
         if(!param1._cell)
         {
            this.createCell(param1);
         }
         var _loc2_:int = this.getInsertIndexForNode(param1);
         this.addChildAt(param1._cell,_loc2_);
         if(this.treeNodeRender != null)
         {
            this.treeNodeRender(param1,param1._cell);
         }
         if(param1.isFolder && param1.expanded)
         {
            this.checkChildren(param1,_loc2_);
         }
      }
      
      private function getInsertIndexForNode(param1:GTreeNode) : int
      {
         var _loc7_:GTreeNode = null;
         var _loc2_:GTreeNode = param1.getPrevSibling();
         if(_loc2_ == null)
         {
            _loc2_ = param1.parent;
         }
         var _loc3_:int = this.getChildIndex(_loc2_._cell) + 1;
         var _loc4_:int = param1.level;
         var _loc5_:int = this.numChildren;
         var _loc6_:int = _loc3_;
         while(_loc6_ < _loc5_)
         {
            _loc7_ = this.getChildAt(_loc6_)._treeNode;
            if(_loc7_.level <= _loc4_)
            {
               break;
            }
            _loc3_++;
            _loc6_++;
         }
         return _loc3_;
      }
      
      internal function afterRemoved(param1:GTreeNode) : void
      {
         this.removeNode(param1);
      }
      
      internal function afterExpanded(param1:GTreeNode) : void
      {
         if(param1 == this._rootNode)
         {
            this.checkChildren(this._rootNode,0);
            return;
         }
         if(this.treeNodeWillExpand != null)
         {
            this.treeNodeWillExpand(param1,true);
         }
         if(param1._cell == null)
         {
            return;
         }
         if(this.treeNodeRender != null)
         {
            this.treeNodeRender(param1,param1._cell);
         }
         var _loc2_:Controller = param1._cell.getController("expanded");
         if(Boolean(_loc2_))
         {
            _loc2_.selectedIndex = 1;
         }
         if(param1._cell.parent != null)
         {
            this.checkChildren(param1,this.getChildIndex(param1._cell));
         }
      }
      
      internal function afterCollapsed(param1:GTreeNode) : void
      {
         if(param1 == this._rootNode)
         {
            this.checkChildren(this._rootNode,0);
            return;
         }
         if(this.treeNodeWillExpand != null)
         {
            this.treeNodeWillExpand(param1,false);
         }
         if(param1._cell == null)
         {
            return;
         }
         if(this.treeNodeRender != null)
         {
            this.treeNodeRender(param1,param1._cell);
         }
         var _loc2_:Controller = param1._cell.getController("expanded");
         if(Boolean(_loc2_))
         {
            _loc2_.selectedIndex = 0;
         }
         if(param1._cell.parent != null)
         {
            this.hideFolderNode(param1);
         }
      }
      
      internal function afterMoved(param1:GTreeNode) : void
      {
         var _loc3_:int = 0;
         var _loc5_:int = 0;
         var _loc7_:GObject = null;
         var _loc2_:int = this.getChildIndex(param1._cell);
         if(param1.isFolder)
         {
            _loc3_ = this.getFolderEndIndex(_loc2_,param1.level);
         }
         else
         {
            _loc3_ = _loc2_ + 1;
         }
         var _loc4_:int = this.getInsertIndexForNode(param1);
         var _loc6_:int = _loc3_ - _loc2_;
         if(_loc4_ < _loc2_)
         {
            _loc5_ = 0;
            while(_loc5_ < _loc6_)
            {
               _loc7_ = this.getChildAt(_loc2_ + _loc5_);
               this.setChildIndex(_loc7_,_loc4_ + _loc5_);
               _loc5_++;
            }
         }
         else
         {
            _loc5_ = 0;
            while(_loc5_ < _loc6_)
            {
               _loc7_ = this.getChildAt(_loc2_);
               this.setChildIndex(_loc7_,_loc4_);
               _loc5_++;
            }
         }
      }
      
      private function getFolderEndIndex(param1:int, param2:int) : int
      {
         var _loc5_:GTreeNode = null;
         var _loc3_:int = this.numChildren;
         var _loc4_:int = param1 + 1;
         while(_loc4_ < _loc3_)
         {
            _loc5_ = this.getChildAt(_loc4_)._treeNode;
            if(_loc5_.level <= param2)
            {
               return _loc4_;
            }
            _loc4_++;
         }
         return _loc3_;
      }
      
      private function checkChildren(param1:GTreeNode, param2:int) : int
      {
         var _loc5_:GTreeNode = null;
         var _loc3_:int = param1.numChildren;
         var _loc4_:int = 0;
         while(_loc4_ < _loc3_)
         {
            param2++;
            _loc5_ = param1.getChildAt(_loc4_);
            if(_loc5_._cell == null)
            {
               this.createCell(_loc5_);
            }
            if(!_loc5_._cell.parent)
            {
               this.addChildAt(_loc5_._cell,param2);
            }
            if(_loc5_.isFolder && _loc5_.expanded)
            {
               param2 = this.checkChildren(_loc5_,param2);
            }
            _loc4_++;
         }
         return param2;
      }
      
      private function hideFolderNode(param1:GTreeNode) : void
      {
         var _loc4_:GTreeNode = null;
         var _loc2_:int = param1.numChildren;
         var _loc3_:int = 0;
         while(_loc3_ < _loc2_)
         {
            _loc4_ = param1.getChildAt(_loc3_);
            if(Boolean(_loc4_._cell) && _loc4_._cell.parent != null)
            {
               this.removeChild(_loc4_._cell);
            }
            if(_loc4_.isFolder && _loc4_.expanded)
            {
               this.hideFolderNode(_loc4_);
            }
            _loc3_++;
         }
      }
      
      private function removeNode(param1:GTreeNode) : void
      {
         var _loc2_:int = 0;
         var _loc3_:int = 0;
         var _loc4_:GTreeNode = null;
         if(param1._cell != null)
         {
            if(param1._cell.parent != null)
            {
               this.removeChild(param1._cell);
            }
            this.returnToPool(param1._cell);
            param1._cell._treeNode = null;
            param1._cell = null;
         }
         if(param1.isFolder)
         {
            _loc2_ = param1.numChildren;
            _loc3_ = 0;
            while(_loc3_ < _loc2_)
            {
               _loc4_ = param1.getChildAt(_loc3_);
               this.removeNode(_loc4_);
               _loc3_++;
            }
         }
      }
      
      private function __cellMouseDown(param1:Event) : void
      {
         var _loc2_:GTreeNode = param1.currentTarget._treeNode;
         this._expandedStatusInEvt = _loc2_.expanded;
      }
      
      private function __expandedStateChanged(param1:Event) : void
      {
         var _loc2_:Controller = Controller(param1.currentTarget);
         var _loc3_:GTreeNode = _loc2_.parent._treeNode;
         _loc3_.expanded = _loc2_.selectedIndex == 1;
      }
      
      override protected function dispatchItemEvent(param1:ItemEvent) : void
      {
         var _loc2_:GTreeNode = null;
         if(this._clickToExpand != 0 && !param1.rightButton)
         {
            _loc2_ = param1.itemObject._treeNode;
            if(Boolean(_loc2_) && this._expandedStatusInEvt == _loc2_.expanded)
            {
               if(this._clickToExpand == 2)
               {
                  if(param1.clickCount == 2)
                  {
                     _loc2_.expanded = !_loc2_.expanded;
                  }
               }
               else
               {
                  _loc2_.expanded = !_loc2_.expanded;
               }
            }
         }
         super.dispatchItemEvent(param1);
      }
      
      override protected function readItems(param1:XML, param2:String) : void
      {
         var _loc6_:GTreeNode = null;
         var _loc7_:int = 0;
         var _loc8_:int = 0;
         var _loc9_:int = 0;
         var _loc11_:XML = null;
         var _loc12_:String = null;
         var _loc13_:GTreeNode = null;
         var _loc14_:int = 0;
         var _loc3_:String = param1.@indent;
         if(Boolean(_loc3_))
         {
            this._indent = parseInt(_loc3_);
         }
         _loc3_ = param1.@clickToExpand;
         if(Boolean(_loc3_))
         {
            this._clickToExpand = parseInt(_loc3_);
         }
         var _loc4_:XMLList = param1.item;
         var _loc5_:int = _loc4_.length();
         var _loc10_:int = 0;
         while(_loc10_ < _loc5_)
         {
            _loc11_ = _loc4_[_loc10_];
            _loc12_ = this.transformUrl(_loc11_.@url,param2);
            if(_loc10_ == 0)
            {
               _loc7_ = parseInt(_loc11_.@level);
            }
            else
            {
               _loc7_ = _loc8_;
            }
            if(_loc10_ < _loc5_ - 1)
            {
               _loc8_ = parseInt(_loc4_[_loc10_ + 1].@level);
            }
            else
            {
               _loc8_ = 0;
            }
            _loc13_ = new GTreeNode(_loc8_ > _loc7_,_loc12_);
            _loc13_.expanded = true;
            if(_loc10_ == 0)
            {
               this._rootNode.addChild(_loc13_);
            }
            else if(_loc7_ > _loc9_)
            {
               _loc6_.addChild(_loc13_);
            }
            else if(_loc7_ < _loc9_)
            {
               _loc14_ = _loc7_;
               while(_loc14_ <= _loc9_)
               {
                  _loc6_ = _loc6_.parent;
                  _loc14_++;
               }
               _loc6_.addChild(_loc13_);
            }
            else
            {
               _loc6_.parent.addChild(_loc13_);
            }
            _loc6_ = _loc13_;
            _loc9_ = _loc7_;
            setupItem(_loc11_,_loc13_.cell,param2);
            _loc10_++;
         }
      }
   }
}

