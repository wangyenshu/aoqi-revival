// LATER: decompiled from the live library_fairygui.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package com.fairygui
{
   public class GTreeNode
   {
      
      private var _data:Object;
      
      private var _parent:GTreeNode;
      
      private var _children:Vector.<GTreeNode>;
      
      private var _expanded:Boolean;
      
      private var _level:int;
      
      private var _tree:GTree;
      
      internal var _cell:GComponent;
      
      internal var _resURL:String;
      
      public function GTreeNode(param1:Boolean, param2:String = null)
      {
         super();
         this._resURL = param2;
         if(param1)
         {
            this._children = new Vector.<GTreeNode>();
         }
      }
      
      final public function set expanded(param1:Boolean) : void
      {
         if(this._children == null)
         {
            return;
         }
         if(this._expanded != param1)
         {
            this._expanded = param1;
            if(this._tree != null)
            {
               if(this._expanded)
               {
                  this._tree.afterExpanded(this);
               }
               else
               {
                  this._tree.afterCollapsed(this);
               }
            }
         }
      }
      
      final public function get expanded() : Boolean
      {
         return this._expanded;
      }
      
      final public function get isFolder() : Boolean
      {
         return this._children != null;
      }
      
      final public function get parent() : GTreeNode
      {
         return this._parent;
      }
      
      final public function set data(param1:Object) : void
      {
         this._data = param1;
      }
      
      final public function get data() : Object
      {
         return this._data;
      }
      
      final public function get text() : String
      {
         if(this._cell != null)
         {
            return this._cell.text;
         }
         return null;
      }
      
      final public function set text(param1:String) : void
      {
         if(this._cell != null)
         {
            this._cell.text = param1;
         }
      }
      
      final public function get icon() : String
      {
         if(this._cell != null)
         {
            return this._cell.icon;
         }
         return null;
      }
      
      final public function set icon(param1:String) : void
      {
         if(this._cell != null)
         {
            this._cell.icon = param1;
         }
      }
      
      final public function get cell() : GComponent
      {
         return this._cell;
      }
      
      final public function get level() : int
      {
         return this._level;
      }
      
      internal function setLevel(param1:int) : void
      {
         this._level = param1;
      }
      
      public function addChild(param1:GTreeNode) : GTreeNode
      {
         this.addChildAt(param1,this._children.length);
         return param1;
      }
      
      public function addChildAt(param1:GTreeNode, param2:int) : GTreeNode
      {
         var _loc4_:int = 0;
         if(!param1)
         {
            throw new Error("child is null");
         }
         var _loc3_:int = int(this._children.length);
         if(param2 >= 0 && param2 <= _loc3_)
         {
            if(param1._parent == this)
            {
               this.setChildIndex(param1,param2);
            }
            else
            {
               if(Boolean(param1._parent))
               {
                  param1._parent.removeChild(param1);
               }
               _loc4_ = int(this._children.length);
               if(param2 == _loc4_)
               {
                  this._children.push(param1);
               }
               else
               {
                  this._children.splice(param2,0,param1);
               }
               param1._parent = this;
               param1._level = this._level + 1;
               param1.setTree(this._tree);
               if(this._tree != null && this == this._tree.rootNode || this._cell != null && this._cell.parent != null && this._expanded)
               {
                  this._tree.afterInserted(param1);
               }
            }
            return param1;
         }
         throw new RangeError("Invalid child index");
      }
      
      public function removeChild(param1:GTreeNode) : GTreeNode
      {
         var _loc2_:int = this._children.indexOf(param1);
         if(_loc2_ != -1)
         {
            this.removeChildAt(_loc2_);
         }
         return param1;
      }
      
      public function removeChildAt(param1:int) : GTreeNode
      {
         var _loc2_:GTreeNode = null;
         if(param1 >= 0 && param1 < this.numChildren)
         {
            _loc2_ = this._children[param1];
            this._children.splice(param1,1);
            _loc2_._parent = null;
            if(this._tree != null)
            {
               _loc2_.setTree(null);
               this._tree.afterRemoved(_loc2_);
            }
            return _loc2_;
         }
         throw new RangeError("Invalid child index");
      }
      
      public function removeChildren(param1:int = 0, param2:int = -1) : void
      {
         if(param2 < 0 || param2 >= this.numChildren)
         {
            param2 = this.numChildren - 1;
         }
         var _loc3_:int = param1;
         while(_loc3_ <= param2)
         {
            this.removeChildAt(param1);
            _loc3_++;
         }
      }
      
      public function getChildAt(param1:int) : GTreeNode
      {
         if(param1 >= 0 && param1 < this.numChildren)
         {
            return this._children[param1];
         }
         throw new RangeError("Invalid child index");
      }
      
      public function getChildIndex(param1:GTreeNode) : int
      {
         return this._children.indexOf(param1);
      }
      
      public function getPrevSibling() : GTreeNode
      {
         if(this._parent == null)
         {
            return null;
         }
         var _loc1_:int = this._parent._children.indexOf(this);
         if(_loc1_ <= 0)
         {
            return null;
         }
         return this._parent._children[_loc1_ - 1];
      }
      
      public function getNextSibling() : GTreeNode
      {
         if(this._parent == null)
         {
            return null;
         }
         var _loc1_:int = this._parent._children.indexOf(this);
         if(_loc1_ < 0 || _loc1_ >= this._parent._children.length - 1)
         {
            return null;
         }
         return this._parent._children[_loc1_ + 1];
      }
      
      public function setChildIndex(param1:GTreeNode, param2:int) : void
      {
         var _loc3_:int = this._children.indexOf(param1);
         if(_loc3_ == -1)
         {
            throw new ArgumentError("Not a child of this container");
         }
         var _loc4_:int = int(this._children.length);
         if(param2 < 0)
         {
            param2 = 0;
         }
         else if(param2 > _loc4_)
         {
            param2 = _loc4_;
         }
         if(_loc3_ == param2)
         {
            return;
         }
         this._children.splice(_loc3_,1);
         this._children.splice(param2,0,param1);
         if(this._tree != null && this == this._tree.rootNode || this._cell != null && this._cell.parent != null && this._expanded)
         {
            this._tree.afterMoved(param1);
         }
      }
      
      public function swapChildren(param1:GTreeNode, param2:GTreeNode) : void
      {
         var _loc3_:int = this._children.indexOf(param1);
         var _loc4_:int = this._children.indexOf(param2);
         if(_loc3_ == -1 || _loc4_ == -1)
         {
            throw new ArgumentError("Not a child of this container");
         }
         this.swapChildrenAt(_loc3_,_loc4_);
      }
      
      public function swapChildrenAt(param1:int, param2:int) : void
      {
         var _loc3_:GTreeNode = this._children[param1];
         var _loc4_:GTreeNode = this._children[param2];
         this.setChildIndex(_loc3_,param2);
         this.setChildIndex(_loc4_,param1);
      }
      
      final public function get numChildren() : int
      {
         return this._children.length;
      }
      
      public function expandToRoot() : void
      {
         var _loc1_:GTreeNode = this;
         while(Boolean(_loc1_))
         {
            _loc1_.expanded = true;
            _loc1_ = _loc1_.parent;
         }
      }
      
      final public function get tree() : GTree
      {
         return this._tree;
      }
      
      internal function setTree(param1:GTree) : void
      {
         var _loc2_:int = 0;
         var _loc3_:int = 0;
         var _loc4_:GTreeNode = null;
         this._tree = param1;
         if(this._tree != null && this._tree.treeNodeWillExpand != null && this._expanded)
         {
            this._tree.treeNodeWillExpand(this,true);
         }
         if(this._children != null)
         {
            _loc2_ = int(this._children.length);
            _loc3_ = 0;
            while(_loc3_ < _loc2_)
            {
               _loc4_ = this._children[_loc3_];
               _loc4_._level = this._level + 1;
               _loc4_.setTree(param1);
               _loc3_++;
            }
         }
      }
   }
}

