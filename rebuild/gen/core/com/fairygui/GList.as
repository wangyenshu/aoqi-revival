// LATER: decompiled from the live library_fairygui.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package com.fairygui
{
   import com.fairygui.event.GTouchEvent;
   import com.fairygui.event.ItemEvent;
   import com.fairygui.utils.GTimers;
   import flash.display.DisplayObject;
   import flash.display.Sprite;
   import flash.display.Stage;
   import flash.events.Event;
   import flash.events.MouseEvent;
   import flash.geom.Point;
   import flash.geom.Rectangle;
   
   [Event(name="itemClick",type="com.fairygui.event.ItemEvent")]
   public class GList extends GComponent
   {
      
      private static var pos_param:Number;
      
      public var itemRenderer:Function;
      
      public var itemProvider:Function;
      
      public var scrollItemToViewOnClick:Boolean;
      
      public var foldInvisibleItems:Boolean;
      
      private var _layout:int;
      
      private var _lineCount:int;
      
      private var _columnCount:int;
      
      private var _lineGap:int;
      
      private var _columnGap:int;
      
      private var _defaultItem:String;
      
      private var _autoResizeItem:Boolean;
      
      private var _selectionMode:int;
      
      private var _align:int;
      
      private var _verticalAlign:int;
      
      private var _selectionController:Controller;
      
      private var _lastSelectedIndex:int;
      
      private var _pool:GObjectPool;
      
      private var _virtual:Boolean;
      
      private var _loop:Boolean;
      
      private var _numItems:int;
      
      private var _realNumItems:int;
      
      private var _firstIndex:int;
      
      private var _curLineItemCount:int;
      
      private var _curLineItemCount2:int;
      
      private var _itemSize:Point;
      
      private var _virtualListChanged:int;
      
      private var _eventLocked:Boolean;
      
      private var _virtualItems:Vector.<ItemInfo>;
      
      private var itemInfoVer:uint = 0;
      
      public function GList()
      {
         super();
         _trackBounds = true;
         this._pool = new GObjectPool();
         this._layout = ListLayoutType.SingleColumn;
         this._autoResizeItem = true;
         this._lastSelectedIndex = -1;
         this.opaque = true;
         this.scrollItemToViewOnClick = true;
         this._align = AlignType.Left;
         this._verticalAlign = VertAlignType.Top;
         _container = new Sprite();
         _rootContainer.addChild(_container);
      }
      
      override public function dispose() : void
      {
         this._pool.clear();
         this.scrollItemToViewOnClick = false;
         super.dispose();
      }
      
      final public function get layout() : int
      {
         return this._layout;
      }
      
      final public function set layout(param1:int) : void
      {
         if(this._layout != param1)
         {
            this._layout = param1;
            setBoundsChangedFlag();
            if(this._virtual)
            {
               this.setVirtualListChangedFlag(true);
            }
         }
      }
      
      final public function get lineCount() : int
      {
         return this._lineCount;
      }
      
      final public function set lineCount(param1:int) : void
      {
         if(this._lineCount != param1)
         {
            this._lineCount = param1;
            if(this._layout == ListLayoutType.FlowVertical || this._layout == ListLayoutType.Pagination)
            {
               setBoundsChangedFlag();
               if(this._virtual)
               {
                  this.setVirtualListChangedFlag(true);
               }
            }
         }
      }
      
      final public function get columnCount() : int
      {
         return this._columnCount;
      }
      
      final public function set columnCount(param1:int) : void
      {
         if(this._columnCount != param1)
         {
            this._columnCount = param1;
            if(this._layout == ListLayoutType.FlowHorizontal || this._layout == ListLayoutType.Pagination)
            {
               setBoundsChangedFlag();
               if(this._virtual)
               {
                  this.setVirtualListChangedFlag(true);
               }
            }
         }
      }
      
      final public function get lineGap() : int
      {
         return this._lineGap;
      }
      
      final public function set lineGap(param1:int) : void
      {
         if(this._lineGap != param1)
         {
            this._lineGap = param1;
            setBoundsChangedFlag();
            if(this._virtual)
            {
               this.setVirtualListChangedFlag(true);
            }
         }
      }
      
      final public function get columnGap() : int
      {
         return this._columnGap;
      }
      
      final public function set columnGap(param1:int) : void
      {
         if(this._columnGap != param1)
         {
            this._columnGap = param1;
            setBoundsChangedFlag();
            if(this._virtual)
            {
               this.setVirtualListChangedFlag(true);
            }
         }
      }
      
      public function get align() : int
      {
         return this._align;
      }
      
      public function set align(param1:int) : void
      {
         if(this._align != param1)
         {
            this._align = param1;
            setBoundsChangedFlag();
            if(this._virtual)
            {
               this.setVirtualListChangedFlag(true);
            }
         }
      }
      
      final public function get verticalAlign() : int
      {
         return this._verticalAlign;
      }
      
      public function set verticalAlign(param1:int) : void
      {
         if(this._verticalAlign != param1)
         {
            this._verticalAlign = param1;
            setBoundsChangedFlag();
            if(this._virtual)
            {
               this.setVirtualListChangedFlag(true);
            }
         }
      }
      
      final public function get virtualItemSize() : Point
      {
         return this._itemSize;
      }
      
      final public function set virtualItemSize(param1:Point) : void
      {
         if(this._virtual)
         {
            if(this._itemSize == null)
            {
               this._itemSize = new Point();
            }
            this._itemSize.copyFrom(param1);
            this.setVirtualListChangedFlag(true);
         }
      }
      
      final public function get defaultItem() : String
      {
         return this._defaultItem;
      }
      
      final public function set defaultItem(param1:String) : void
      {
         this._defaultItem = param1;
      }
      
      final public function get autoResizeItem() : Boolean
      {
         return this._autoResizeItem;
      }
      
      final public function set autoResizeItem(param1:Boolean) : void
      {
         if(this._autoResizeItem != param1)
         {
            this._autoResizeItem = param1;
            setBoundsChangedFlag();
            if(this._virtual)
            {
               this.setVirtualListChangedFlag(true);
            }
         }
      }
      
      final public function get selectionMode() : int
      {
         return this._selectionMode;
      }
      
      final public function set selectionMode(param1:int) : void
      {
         this._selectionMode = param1;
      }
      
      final public function get selectionController() : Controller
      {
         return this._selectionController;
      }
      
      final public function set selectionController(param1:Controller) : void
      {
         this._selectionController = param1;
      }
      
      public function get itemPool() : GObjectPool
      {
         return this._pool;
      }
      
      public function getFromPool(param1:String = null) : GObject
      {
         if(!param1)
         {
            param1 = this._defaultItem;
         }
         var _loc2_:GObject = this._pool.getObject(param1);
         if(_loc2_ != null)
         {
            _loc2_.visible = true;
         }
         return _loc2_;
      }
      
      public function returnToPool(param1:GObject) : void
      {
         this._pool.returnObject(param1);
      }
      
      override public function addChildAt(param1:GObject, param2:int) : GObject
      {
         var _loc3_:GButton = null;
         super.addChildAt(param1,param2);
         if(param1 is GButton && this._selectionMode != ListSelectionMode.None)
         {
            _loc3_ = GButton(param1);
            _loc3_.selected = false;
            _loc3_.changeStateOnClick = false;
            _loc3_.useHandCursor = false;
         }
         param1.addEventListener(GTouchEvent.CLICK,this.__clickItem);
         param1.addEventListener("rightClick",this.__rightClickItem);
         return param1;
      }
      
      public function addItem(param1:String = null) : GObject
      {
         if(!param1)
         {
            param1 = this._defaultItem;
         }
         return addChild(UIPackage.createObjectFromURL(param1));
      }
      
      public function addItemFromPool(param1:String = null) : GObject
      {
         return addChild(this.getFromPool(param1));
      }
      
      override public function removeChildAt(param1:int, param2:Boolean = false) : GObject
      {
         var _loc3_:GObject = super.removeChildAt(param1,param2);
         _loc3_.removeEventListener(GTouchEvent.CLICK,this.__clickItem);
         _loc3_.removeEventListener("rightClick",this.__rightClickItem);
         return _loc3_;
      }
      
      public function removeChildToPoolAt(param1:int) : void
      {
         var _loc2_:GObject = super.removeChildAt(param1);
         this.returnToPool(_loc2_);
      }
      
      public function removeChildToPool(param1:GObject) : void
      {
         super.removeChild(param1);
         this.returnToPool(param1);
      }
      
      public function removeChildrenToPool(param1:int = 0, param2:int = -1) : void
      {
         if(param2 < 0 || param2 >= _children.length)
         {
            param2 = _children.length - 1;
         }
         var _loc3_:int = param1;
         while(_loc3_ <= param2)
         {
            this.removeChildToPoolAt(param1);
            _loc3_++;
         }
      }
      
      override public function get selectedIndex() : int
      {
         var _loc1_:int = 0;
         var _loc2_:ItemInfo = null;
         var _loc3_:int = 0;
         var _loc4_:GButton = null;
         if(this._virtual)
         {
            _loc1_ = 0;
            while(_loc1_ < this._realNumItems)
            {
               _loc2_ = this._virtualItems[_loc1_];
               if(_loc2_.obj is GButton && GButton(_loc2_.obj).selected || _loc2_.obj == null && _loc2_.selected)
               {
                  if(this._loop)
                  {
                     return _loc1_ % this._numItems;
                  }
                  return _loc1_;
               }
               _loc1_++;
            }
         }
         else
         {
            _loc3_ = int(_children.length);
            _loc1_ = 0;
            while(_loc1_ < _loc3_)
            {
               _loc4_ = _children[_loc1_].asButton;
               if(_loc4_ != null && _loc4_.selected)
               {
                  return _loc1_;
               }
               _loc1_++;
            }
         }
         return -1;
      }
      
      override public function set selectedIndex(param1:int) : void
      {
         if(param1 >= 0 && param1 < this.numItems)
         {
            if(this._selectionMode != ListSelectionMode.Single)
            {
               this.clearSelection();
            }
            this.addSelection(param1);
         }
         else
         {
            this.clearSelection();
         }
      }
      
      public function getSelection(param1:Vector.<int> = null) : Vector.<int>
      {
         var _loc2_:int = 0;
         var _loc3_:ItemInfo = null;
         var _loc4_:int = 0;
         var _loc5_:int = 0;
         var _loc6_:GButton = null;
         if(param1 == null)
         {
            param1 = new Vector.<int>();
         }
         if(this._virtual)
         {
            _loc2_ = 0;
            for(; _loc2_ < this._realNumItems; _loc2_++)
            {
               _loc3_ = this._virtualItems[_loc2_];
               if(_loc3_.obj is GButton && GButton(_loc3_.obj).selected || _loc3_.obj == null && _loc3_.selected)
               {
                  if(this._loop)
                  {
                     _loc4_ = _loc2_ % this._numItems;
                     if(param1.indexOf(_loc4_) != -1)
                     {
                        continue;
                     }
                  }
                  param1.push(_loc2_);
               }
            }
         }
         else
         {
            _loc5_ = int(_children.length);
            _loc2_ = 0;
            while(_loc2_ < _loc5_)
            {
               _loc6_ = _children[_loc2_].asButton;
               if(_loc6_ != null && _loc6_.selected)
               {
                  param1.push(_loc2_);
               }
               _loc2_++;
            }
         }
         return param1;
      }
      
      public function addSelection(param1:int, param2:Boolean = false) : void
      {
         var _loc4_:ItemInfo = null;
         if(this._selectionMode == ListSelectionMode.None)
         {
            return;
         }
         this.checkVirtualList();
         if(this._selectionMode == ListSelectionMode.Single)
         {
            this.clearSelection();
         }
         if(param2)
         {
            this.scrollToView(param1);
         }
         this._lastSelectedIndex = param1;
         var _loc3_:GButton = null;
         if(this._virtual)
         {
            _loc4_ = this._virtualItems[param1];
            if(_loc4_.obj != null)
            {
               _loc3_ = _loc4_.obj.asButton;
            }
            _loc4_.selected = true;
         }
         else
         {
            _loc3_ = getChildAt(param1).asButton;
         }
         if(_loc3_ != null && !_loc3_.selected)
         {
            _loc3_.selected = true;
            this.updateSelectionController(param1);
         }
      }
      
      public function removeSelection(param1:int) : void
      {
         var _loc3_:ItemInfo = null;
         if(this._selectionMode == ListSelectionMode.None)
         {
            return;
         }
         var _loc2_:GButton = null;
         if(this._virtual)
         {
            _loc3_ = this._virtualItems[param1];
            if(_loc3_.obj != null)
            {
               _loc2_ = _loc3_.obj.asButton;
            }
            _loc3_.selected = false;
         }
         else
         {
            _loc2_ = getChildAt(param1).asButton;
         }
         if(_loc2_ != null)
         {
            _loc2_.selected = false;
         }
      }
      
      public function clearSelection() : void
      {
         var _loc1_:int = 0;
         var _loc2_:ItemInfo = null;
         var _loc3_:int = 0;
         var _loc4_:GButton = null;
         if(this._virtual)
         {
            _loc1_ = 0;
            while(_loc1_ < this._realNumItems)
            {
               _loc2_ = this._virtualItems[_loc1_];
               if(_loc2_.obj is GButton)
               {
                  GButton(_loc2_.obj).selected = false;
               }
               _loc2_.selected = false;
               _loc1_++;
            }
         }
         else
         {
            _loc3_ = int(_children.length);
            _loc1_ = 0;
            while(_loc1_ < _loc3_)
            {
               _loc4_ = _children[_loc1_].asButton;
               if(_loc4_ != null)
               {
                  _loc4_.selected = false;
               }
               _loc1_++;
            }
         }
      }
      
      private function clearSelectionExcept(param1:GObject) : void
      {
         var _loc2_:int = 0;
         var _loc3_:ItemInfo = null;
         var _loc4_:int = 0;
         var _loc5_:GButton = null;
         if(this._virtual)
         {
            _loc2_ = 0;
            while(_loc2_ < this._realNumItems)
            {
               _loc3_ = this._virtualItems[_loc2_];
               if(_loc3_.obj != param1)
               {
                  if(_loc3_.obj is GButton)
                  {
                     GButton(_loc3_.obj).selected = false;
                  }
                  _loc3_.selected = false;
               }
               _loc2_++;
            }
         }
         else
         {
            _loc4_ = int(_children.length);
            _loc2_ = 0;
            while(_loc2_ < _loc4_)
            {
               _loc5_ = _children[_loc2_].asButton;
               if(_loc5_ != null && _loc5_ != param1)
               {
                  _loc5_.selected = false;
               }
               _loc2_++;
            }
         }
      }
      
      public function selectAll() : void
      {
         var _loc2_:int = 0;
         var _loc3_:ItemInfo = null;
         var _loc4_:int = 0;
         var _loc5_:GButton = null;
         this.checkVirtualList();
         var _loc1_:int = -1;
         if(this._virtual)
         {
            _loc2_ = 0;
            while(_loc2_ < this._realNumItems)
            {
               _loc3_ = this._virtualItems[_loc2_];
               if(_loc3_.obj is GButton && !GButton(_loc3_.obj).selected)
               {
                  GButton(_loc3_.obj).selected = true;
                  _loc1_ = _loc2_;
               }
               _loc3_.selected = true;
               _loc2_++;
            }
         }
         else
         {
            _loc4_ = int(_children.length);
            _loc2_ = 0;
            while(_loc2_ < _loc4_)
            {
               _loc5_ = _children[_loc2_].asButton;
               if(_loc5_ != null && !_loc5_.selected)
               {
                  _loc5_.selected = true;
                  _loc1_ = _loc2_;
               }
               _loc2_++;
            }
         }
         if(_loc1_ != -1)
         {
            this.updateSelectionController(_loc1_);
         }
      }
      
      public function selectNone() : void
      {
         this.clearSelection();
      }
      
      public function selectReverse() : void
      {
         var _loc2_:int = 0;
         var _loc3_:ItemInfo = null;
         var _loc4_:int = 0;
         var _loc5_:GButton = null;
         this.checkVirtualList();
         var _loc1_:int = -1;
         if(this._virtual)
         {
            _loc2_ = 0;
            while(_loc2_ < this._realNumItems)
            {
               _loc3_ = this._virtualItems[_loc2_];
               if(_loc3_.obj is GButton)
               {
                  GButton(_loc3_.obj).selected = !GButton(_loc3_.obj).selected;
                  if(GButton(_loc3_.obj).selected)
                  {
                     _loc1_ = _loc2_;
                  }
               }
               _loc3_.selected = !_loc3_.selected;
               _loc2_++;
            }
         }
         else
         {
            _loc4_ = int(_children.length);
            _loc2_ = 0;
            while(_loc2_ < _loc4_)
            {
               _loc5_ = _children[_loc2_].asButton;
               if(_loc5_ != null)
               {
                  _loc5_.selected = !_loc5_.selected;
                  if(_loc5_.selected)
                  {
                     _loc1_ = _loc2_;
                  }
               }
               _loc2_++;
            }
         }
         if(_loc1_ != -1)
         {
            this.updateSelectionController(_loc1_);
         }
      }
      
      public function handleArrowKey(param1:int) : void
      {
         var _loc3_:GObject = null;
         var _loc4_:int = 0;
         var _loc5_:int = 0;
         var _loc6_:GObject = null;
         var _loc7_:int = 0;
         var _loc2_:int = this.selectedIndex;
         if(_loc2_ == -1)
         {
            return;
         }
         switch(param1)
         {
            case 1:
               if(this._layout == ListLayoutType.SingleColumn || this._layout == ListLayoutType.FlowVertical)
               {
                  _loc2_--;
                  if(_loc2_ >= 0)
                  {
                     this.clearSelection();
                     this.addSelection(_loc2_,true);
                  }
               }
               else if(this._layout == ListLayoutType.FlowHorizontal || this._layout == ListLayoutType.Pagination)
               {
                  _loc3_ = _children[_loc2_];
                  _loc4_ = 0;
                  _loc5_ = _loc2_ - 1;
                  while(_loc5_ >= 0)
                  {
                     _loc6_ = _children[_loc5_];
                     if(_loc6_.y != _loc3_.y)
                     {
                        _loc3_ = _loc6_;
                        break;
                     }
                     _loc4_++;
                     _loc5_--;
                  }
                  while(_loc5_ >= 0)
                  {
                     _loc6_ = _children[_loc5_];
                     if(_loc6_.y != _loc3_.y)
                     {
                        this.clearSelection();
                        this.addSelection(_loc5_ + _loc4_ + 1,true);
                        break;
                     }
                     _loc5_--;
                  }
               }
               break;
            case 3:
               if(this._layout == ListLayoutType.SingleRow || this._layout == ListLayoutType.FlowHorizontal || this._layout == ListLayoutType.Pagination)
               {
                  _loc2_++;
                  if(_loc2_ < this.numItems)
                  {
                     this.clearSelection();
                     this.addSelection(_loc2_,true);
                  }
               }
               else if(this._layout == ListLayoutType.FlowVertical)
               {
                  _loc3_ = _children[_loc2_];
                  _loc4_ = 0;
                  _loc7_ = int(_children.length);
                  _loc5_ = _loc2_ + 1;
                  while(_loc5_ < _loc7_)
                  {
                     _loc6_ = _children[_loc5_];
                     if(_loc6_.x != _loc3_.x)
                     {
                        _loc3_ = _loc6_;
                        break;
                     }
                     _loc4_++;
                     _loc5_++;
                  }
                  while(_loc5_ < _loc7_)
                  {
                     _loc6_ = _children[_loc5_];
                     if(_loc6_.x != _loc3_.x)
                     {
                        this.clearSelection();
                        this.addSelection(_loc5_ - _loc4_ - 1,true);
                        break;
                     }
                     _loc5_++;
                  }
               }
               break;
            case 5:
               if(this._layout == ListLayoutType.SingleColumn || this._layout == ListLayoutType.FlowVertical)
               {
                  _loc2_++;
                  if(_loc2_ < this.numItems)
                  {
                     this.clearSelection();
                     this.addSelection(_loc2_,true);
                  }
               }
               else if(this._layout == ListLayoutType.FlowHorizontal || this._layout == ListLayoutType.Pagination)
               {
                  _loc3_ = _children[_loc2_];
                  _loc4_ = 0;
                  _loc7_ = int(_children.length);
                  _loc5_ = _loc2_ + 1;
                  while(_loc5_ < _loc7_)
                  {
                     _loc6_ = _children[_loc5_];
                     if(_loc6_.y != _loc3_.y)
                     {
                        _loc3_ = _loc6_;
                        break;
                     }
                     _loc4_++;
                     _loc5_++;
                  }
                  while(_loc5_ < _loc7_)
                  {
                     _loc6_ = _children[_loc5_];
                     if(_loc6_.y != _loc3_.y)
                     {
                        this.clearSelection();
                        this.addSelection(_loc5_ - _loc4_ - 1,true);
                        break;
                     }
                     _loc5_++;
                  }
               }
               break;
            case 7:
               if(this._layout == ListLayoutType.SingleRow || this._layout == ListLayoutType.FlowHorizontal || this._layout == ListLayoutType.Pagination)
               {
                  _loc2_--;
                  if(_loc2_ >= 0)
                  {
                     this.clearSelection();
                     this.addSelection(_loc2_,true);
                  }
               }
               else if(this._layout == ListLayoutType.FlowVertical)
               {
                  _loc3_ = _children[_loc2_];
                  _loc4_ = 0;
                  _loc5_ = _loc2_ - 1;
                  while(_loc5_ >= 0)
                  {
                     _loc6_ = _children[_loc5_];
                     if(_loc6_.x != _loc3_.x)
                     {
                        _loc3_ = _loc6_;
                        break;
                     }
                     _loc4_++;
                     _loc5_--;
                  }
                  while(_loc5_ >= 0)
                  {
                     _loc6_ = _children[_loc5_];
                     if(_loc6_.x != _loc3_.x)
                     {
                        this.clearSelection();
                        this.addSelection(_loc5_ + _loc4_ + 1,true);
                        break;
                     }
                     _loc5_--;
                  }
               }
         }
      }
      
      public function getItemNear(param1:Number, param2:Number) : GObject
      {
         var _loc4_:DisplayObject = null;
         var _loc5_:GObject = null;
         ensureBoundsCorrect();
         var _loc3_:Array = root.nativeStage.getObjectsUnderPoint(new Point(param1,param2));
         if(!_loc3_ || _loc3_.length == 0)
         {
            return null;
         }
         for each(_loc4_ in _loc3_)
         {
            while(_loc4_ != null && !(_loc4_ is Stage))
            {
               _loc5_ = GObject.cast(_loc4_);
               while(_loc5_ != null && _loc5_.parent != this)
               {
                  _loc5_ = _loc5_.parent;
               }
               if(_loc5_ != null)
               {
                  return _loc5_;
               }
               _loc4_ = _loc4_.parent;
            }
         }
         return null;
      }
      
      private function __clickItem(param1:GTouchEvent) : void
      {
         if(this._scrollPane != null && this._scrollPane.isDragged)
         {
            return;
         }
         var _loc2_:GObject = GObject(param1.currentTarget);
         this.setSelectionOnEvent(_loc2_);
         if(_scrollPane != null && this.scrollItemToViewOnClick)
         {
            _scrollPane.scrollToView(_loc2_,true);
         }
         var _loc3_:ItemEvent = new ItemEvent(ItemEvent.CLICK,_loc2_);
         _loc3_.stageX = param1.stageX;
         _loc3_.stageY = param1.stageY;
         _loc3_.clickCount = param1.clickCount;
         this.dispatchItemEvent(_loc3_);
      }
      
      protected function dispatchItemEvent(param1:ItemEvent) : void
      {
         this.dispatchEvent(param1);
      }
      
      private function __rightClickItem(param1:MouseEvent) : void
      {
         var _loc2_:GObject = GObject(param1.currentTarget);
         if(_loc2_ is GButton && !GButton(_loc2_).selected)
         {
            this.setSelectionOnEvent(_loc2_);
         }
         if(_scrollPane != null && this.scrollItemToViewOnClick)
         {
            _scrollPane.scrollToView(_loc2_,true);
         }
         var _loc3_:ItemEvent = new ItemEvent(ItemEvent.CLICK,_loc2_);
         _loc3_.stageX = param1.stageX;
         _loc3_.stageY = param1.stageY;
         _loc3_.rightButton = true;
         this.dispatchItemEvent(_loc3_);
      }
      
      private function setSelectionOnEvent(param1:GObject) : void
      {
         var _loc5_:GRoot = null;
         var _loc6_:int = 0;
         var _loc7_:int = 0;
         var _loc8_:int = 0;
         var _loc9_:ItemInfo = null;
         var _loc10_:GButton = null;
         if(!(param1 is GButton) || this._selectionMode == ListSelectionMode.None)
         {
            return;
         }
         var _loc2_:Boolean = false;
         var _loc3_:GButton = GButton(param1);
         var _loc4_:int = this.childIndexToItemIndex(getChildIndex(param1));
         if(this._selectionMode == ListSelectionMode.Single)
         {
            if(!_loc3_.selected)
            {
               this.clearSelectionExcept(_loc3_);
               _loc3_.selected = true;
            }
         }
         else
         {
            _loc5_ = this.root;
            if(_loc5_.shiftKeyDown)
            {
               if(!_loc3_.selected)
               {
                  if(this._lastSelectedIndex != -1)
                  {
                     _loc6_ = Math.min(this._lastSelectedIndex,_loc4_);
                     _loc7_ = Math.max(this._lastSelectedIndex,_loc4_);
                     _loc7_ = Math.min(_loc7_,this.numItems - 1);
                     if(this._virtual)
                     {
                        _loc8_ = _loc6_;
                        while(_loc8_ <= _loc7_)
                        {
                           _loc9_ = this._virtualItems[_loc8_];
                           if(_loc9_.obj is GButton)
                           {
                              GButton(_loc9_.obj).selected = true;
                           }
                           _loc9_.selected = true;
                           _loc8_++;
                        }
                     }
                     else
                     {
                        _loc8_ = _loc6_;
                        while(_loc8_ <= _loc7_)
                        {
                           _loc10_ = getChildAt(_loc8_).asButton;
                           if(_loc10_ != null)
                           {
                              _loc10_.selected = true;
                           }
                           _loc8_++;
                        }
                     }
                     _loc2_ = true;
                  }
                  else
                  {
                     _loc3_.selected = true;
                  }
               }
            }
            else if(_loc5_.ctrlKeyDown || this._selectionMode == ListSelectionMode.Multiple_SingleClick)
            {
               _loc3_.selected = !_loc3_.selected;
            }
            else if(!_loc3_.selected)
            {
               this.clearSelectionExcept(_loc3_);
               _loc3_.selected = true;
            }
            else
            {
               this.clearSelectionExcept(_loc3_);
            }
         }
         if(!_loc2_)
         {
            this._lastSelectedIndex = _loc4_;
         }
         if(_loc3_.selected)
         {
            this.updateSelectionController(_loc4_);
         }
      }
      
      public function resizeToFit(param1:int = 2147483647, param2:int = 0) : void
      {
         var _loc4_:int = 0;
         var _loc5_:int = 0;
         var _loc6_:GObject = null;
         var _loc7_:int = 0;
         ensureBoundsCorrect();
         var _loc3_:int = this.numItems;
         if(param1 > _loc3_)
         {
            param1 = _loc3_;
         }
         if(this._virtual)
         {
            _loc4_ = Math.ceil(param1 / this._curLineItemCount);
            if(this._layout == ListLayoutType.SingleColumn || this._layout == ListLayoutType.FlowHorizontal)
            {
               this.viewHeight = _loc4_ * this._itemSize.y + Math.max(0,_loc4_ - 1) * this._lineGap;
            }
            else
            {
               this.viewWidth = _loc4_ * this._itemSize.x + Math.max(0,_loc4_ - 1) * this._columnGap;
            }
         }
         else if(param1 == 0)
         {
            if(this._layout == ListLayoutType.SingleColumn || this._layout == ListLayoutType.FlowHorizontal)
            {
               this.viewHeight = param2;
            }
            else
            {
               this.viewWidth = param2;
            }
         }
         else
         {
            _loc5_ = param1 - 1;
            _loc6_ = null;
            while(_loc5_ >= 0)
            {
               _loc6_ = this.getChildAt(_loc5_);
               if(!this.foldInvisibleItems || _loc6_.visible)
               {
                  break;
               }
               _loc5_--;
            }
            if(_loc5_ < 0)
            {
               if(this._layout == ListLayoutType.SingleColumn || this._layout == ListLayoutType.FlowHorizontal)
               {
                  this.viewHeight = param2;
               }
               else
               {
                  this.viewWidth = param2;
               }
            }
            else if(this._layout == ListLayoutType.SingleColumn || this._layout == ListLayoutType.FlowHorizontal)
            {
               _loc7_ = _loc6_.y + _loc6_.height;
               if(_loc7_ < param2)
               {
                  _loc7_ = param2;
               }
               this.viewHeight = _loc7_;
            }
            else
            {
               _loc7_ = _loc6_.x + _loc6_.width;
               if(_loc7_ < param2)
               {
                  _loc7_ = param2;
               }
               this.viewWidth = _loc7_;
            }
         }
      }
      
      public function getMaxItemWidth() : int
      {
         var _loc4_:GObject = null;
         var _loc1_:int = int(_children.length);
         var _loc2_:int = 0;
         var _loc3_:int = 0;
         while(_loc3_ < _loc1_)
         {
            _loc4_ = getChildAt(_loc3_);
            if(_loc4_.width > _loc2_)
            {
               _loc2_ = _loc4_.width;
            }
            _loc3_++;
         }
         return _loc2_;
      }
      
      override protected function handleSizeChanged() : void
      {
         super.handleSizeChanged();
         setBoundsChangedFlag();
         if(this._virtual)
         {
            this.setVirtualListChangedFlag(true);
         }
      }
      
      override public function handleControllerChanged(param1:Controller) : void
      {
         super.handleControllerChanged(param1);
         if(this._selectionController == param1)
         {
            this.selectedIndex = param1.selectedIndex;
         }
      }
      
      private function updateSelectionController(param1:int) : void
      {
         var _loc2_:Controller = null;
         if(this._selectionController != null && !this._selectionController.changing && param1 < this._selectionController.pageCount)
         {
            _loc2_ = this._selectionController;
            this._selectionController = null;
            _loc2_.selectedIndex = param1;
            this._selectionController = _loc2_;
         }
      }
      
      override public function getSnappingPosition(param1:Number, param2:Number, param3:Point = null) : Point
      {
         var _loc4_:Number = NaN;
         var _loc5_:int = 0;
         if(this._virtual)
         {
            if(!param3)
            {
               param3 = new Point();
            }
            if(this._layout == ListLayoutType.SingleColumn || this._layout == ListLayoutType.FlowHorizontal)
            {
               _loc4_ = param2;
               GList.pos_param = param2;
               _loc5_ = this.getIndexOnPos1(false);
               param2 = GList.pos_param;
               if(_loc5_ < this._virtualItems.length && _loc4_ - param2 > this._virtualItems[_loc5_].height / 2 && _loc5_ < this._realNumItems)
               {
                  param2 += this._virtualItems[_loc5_].height + this._lineGap;
               }
            }
            else if(this._layout == ListLayoutType.SingleRow || this._layout == ListLayoutType.FlowVertical)
            {
               _loc4_ = param1;
               GList.pos_param = param1;
               _loc5_ = this.getIndexOnPos2(false);
               param1 = GList.pos_param;
               if(_loc5_ < this._virtualItems.length && _loc4_ - param1 > this._virtualItems[_loc5_].width / 2 && _loc5_ < this._realNumItems)
               {
                  param1 += this._virtualItems[_loc5_].width + this._columnGap;
               }
            }
            else
            {
               _loc4_ = param1;
               GList.pos_param = param1;
               _loc5_ = this.getIndexOnPos3(false);
               param1 = GList.pos_param;
               if(_loc5_ < this._virtualItems.length && _loc4_ - param1 > this._virtualItems[_loc5_].width / 2 && _loc5_ < this._realNumItems)
               {
                  param1 += this._virtualItems[_loc5_].width + this._columnGap;
               }
            }
            param3.x = param1;
            param3.y = param2;
            return param3;
         }
         return super.getSnappingPosition(param1,param2,param3);
      }
      
      public function scrollToView(param1:int, param2:Boolean = false, param3:Boolean = false) : void
      {
         var _loc4_:Rectangle = null;
         var _loc5_:ItemInfo = null;
         var _loc6_:Number = NaN;
         var _loc7_:int = 0;
         var _loc8_:int = 0;
         var _loc9_:GObject = null;
         if(this._virtual)
         {
            if(this._numItems == 0)
            {
               return;
            }
            this.checkVirtualList();
            if(param1 >= this._virtualItems.length)
            {
               throw new Error("Invalid child index: " + param1 + ">" + this._virtualItems.length);
            }
            if(this._loop)
            {
               param1 = Math.floor(this._firstIndex / this._numItems) * this._numItems + param1;
            }
            _loc5_ = this._virtualItems[param1];
            _loc6_ = 0;
            if(this._layout == ListLayoutType.SingleColumn || this._layout == ListLayoutType.FlowHorizontal)
            {
               _loc7_ = this._curLineItemCount - 1;
               while(_loc7_ < param1)
               {
                  _loc6_ += this._virtualItems[_loc7_].height + this._lineGap;
                  _loc7_ += this._curLineItemCount;
               }
               _loc4_ = new Rectangle(0,_loc6_,this._itemSize.x,_loc5_.height);
            }
            else if(this._layout == ListLayoutType.SingleRow || this._layout == ListLayoutType.FlowVertical)
            {
               _loc7_ = this._curLineItemCount - 1;
               while(_loc7_ < param1)
               {
                  _loc6_ += this._virtualItems[_loc7_].width + this._columnGap;
                  _loc7_ += this._curLineItemCount;
               }
               _loc4_ = new Rectangle(_loc6_,0,_loc5_.width,this._itemSize.y);
            }
            else
            {
               _loc8_ = param1 / (this._curLineItemCount * this._curLineItemCount2);
               _loc4_ = new Rectangle(_loc8_ * viewWidth + param1 % this._curLineItemCount * (_loc5_.width + this._columnGap),param1 / this._curLineItemCount % this._curLineItemCount2 * (_loc5_.height + this._lineGap),_loc5_.width,_loc5_.height);
            }
            if(this.itemProvider != null)
            {
               param3 = true;
            }
            if(_scrollPane != null)
            {
               _scrollPane.scrollToView(_loc4_,param2,param3);
            }
         }
         else
         {
            _loc9_ = getChildAt(param1);
            if(_scrollPane != null)
            {
               _scrollPane.scrollToView(_loc9_,param2,param3);
            }
            else if(parent != null && parent.scrollPane != null)
            {
               parent.scrollPane.scrollToView(_loc9_,param2,param3);
            }
         }
      }
      
      override public function getFirstChildInView() : int
      {
         return this.childIndexToItemIndex(super.getFirstChildInView());
      }
      
      public function childIndexToItemIndex(param1:int) : int
      {
         var _loc2_:int = 0;
         if(!this._virtual)
         {
            return param1;
         }
         if(this._layout == ListLayoutType.Pagination)
         {
            _loc2_ = this._firstIndex;
            while(_loc2_ < this._realNumItems)
            {
               if(this._virtualItems[_loc2_].obj != null)
               {
                  param1--;
                  if(param1 < 0)
                  {
                     return _loc2_;
                  }
               }
               _loc2_++;
            }
            return param1;
         }
         param1 += this._firstIndex;
         if(this._loop && this._numItems > 0)
         {
            param1 %= this._numItems;
         }
         return param1;
      }
      
      public function itemIndexToChildIndex(param1:int) : int
      {
         var _loc2_:int = 0;
         if(!this._virtual)
         {
            return param1;
         }
         if(this._layout == ListLayoutType.Pagination)
         {
            return getChildIndex(this._virtualItems[param1].obj);
         }
         if(this._loop && this._numItems > 0)
         {
            _loc2_ = this._firstIndex % this._numItems;
            if(param1 >= _loc2_)
            {
               param1 -= _loc2_;
            }
            else
            {
               param1 = this._numItems - _loc2_ + param1;
            }
         }
         else
         {
            param1 -= this._firstIndex;
         }
         return param1;
      }
      
      public function setVirtual() : void
      {
         this._setVirtual(false);
      }
      
      public function setVirtualAndLoop() : void
      {
         this._setVirtual(true);
      }
      
      private function _setVirtual(param1:Boolean) : void
      {
         var _loc2_:GObject = null;
         if(!this._virtual)
         {
            if(_scrollPane == null)
            {
               throw new Error("FairyGUI: Virtual list must be scrollable!");
            }
            if(param1)
            {
               if(this._layout == ListLayoutType.FlowHorizontal || this._layout == ListLayoutType.FlowVertical)
               {
                  throw new Error("FairyGUI: Loop list is not supported for FlowHorizontal or FlowVertical layout!");
               }
               _scrollPane.bouncebackEffect = false;
            }
            this._virtual = true;
            this._loop = param1;
            this._virtualItems = new Vector.<ItemInfo>();
            this.removeChildrenToPool();
            if(this._itemSize == null)
            {
               this._itemSize = new Point();
               _loc2_ = this.getFromPool(null);
               if(_loc2_ == null)
               {
                  throw new Error("FairyGUI: Virtual List must have a default list item resource.");
               }
               this._itemSize.x = _loc2_.width;
               this._itemSize.y = _loc2_.height;
               this.returnToPool(_loc2_);
            }
            if(this._layout == ListLayoutType.SingleColumn || this._layout == ListLayoutType.FlowHorizontal)
            {
               _scrollPane.scrollStep = this._itemSize.y;
               if(this._loop)
               {
                  this._scrollPane._loop = 2;
               }
            }
            else
            {
               _scrollPane.scrollStep = this._itemSize.x;
               if(this._loop)
               {
                  this._scrollPane._loop = 1;
               }
            }
            _scrollPane.addEventListener(Event.SCROLL,this.__scrolled);
            this.setVirtualListChangedFlag(true);
         }
      }
      
      public function get numItems() : int
      {
         if(this._virtual)
         {
            return this._numItems;
         }
         return _children.length;
      }
      
      public function set numItems(param1:int) : void
      {
         var _loc2_:int = 0;
         var _loc3_:int = 0;
         var _loc4_:ItemInfo = null;
         var _loc5_:int = 0;
         if(this._virtual)
         {
            if(this.itemRenderer == null)
            {
               throw new Error("FairyGUI: Set itemRenderer first!");
            }
            this._numItems = param1;
            if(this._loop)
            {
               this._realNumItems = this._numItems * 6;
            }
            else
            {
               this._realNumItems = this._numItems;
            }
            _loc3_ = int(this._virtualItems.length);
            if(this._realNumItems > _loc3_)
            {
               _loc2_ = _loc3_;
               while(_loc2_ < this._realNumItems)
               {
                  _loc4_ = new ItemInfo();
                  _loc4_.width = this._itemSize.x;
                  _loc4_.height = this._itemSize.y;
                  this._virtualItems.push(_loc4_);
                  _loc2_++;
               }
            }
            else
            {
               _loc2_ = this._realNumItems;
               while(_loc2_ < _loc3_)
               {
                  this._virtualItems[_loc2_].selected = false;
                  _loc2_++;
               }
            }
            if(this._virtualListChanged != 0)
            {
               GTimers.inst.remove(this._refreshVirtualList);
            }
            this._refreshVirtualList();
         }
         else
         {
            _loc5_ = int(_children.length);
            if(param1 > _loc5_)
            {
               _loc2_ = _loc5_;
               while(_loc2_ < param1)
               {
                  if(this.itemProvider == null)
                  {
                     this.addItemFromPool();
                  }
                  else
                  {
                     this.addItemFromPool(this.itemProvider(_loc2_));
                  }
                  _loc2_++;
               }
            }
            else
            {
               this.removeChildrenToPool(param1,_loc5_);
            }
            if(this.itemRenderer != null)
            {
               _loc2_ = 0;
               while(_loc2_ < param1)
               {
                  this.itemRenderer(_loc2_,getChildAt(_loc2_));
                  _loc2_++;
               }
            }
         }
      }
      
      public function refreshVirtualList() : void
      {
         this.setVirtualListChangedFlag(false);
      }
      
      private function checkVirtualList() : void
      {
         if(this._virtualListChanged != 0)
         {
            this._refreshVirtualList();
            GTimers.inst.remove(this._refreshVirtualList);
         }
      }
      
      private function setVirtualListChangedFlag(param1:Boolean = false) : void
      {
         if(param1)
         {
            this._virtualListChanged = 2;
         }
         else if(this._virtualListChanged == 0)
         {
            this._virtualListChanged = 1;
         }
         GTimers.inst.callLater(this._refreshVirtualList);
      }
      
      private function _refreshVirtualList() : void
      {
         var _loc4_:int = 0;
         var _loc5_:int = 0;
         var _loc6_:int = 0;
         var _loc7_:int = 0;
         var _loc1_:Boolean = this._virtualListChanged == 2;
         this._virtualListChanged = 0;
         this._eventLocked = true;
         if(_loc1_)
         {
            if(this._layout == ListLayoutType.SingleColumn || this._layout == ListLayoutType.SingleRow)
            {
               this._curLineItemCount = 1;
            }
            else if(this._layout == ListLayoutType.FlowHorizontal)
            {
               if(this._columnCount > 0)
               {
                  this._curLineItemCount = this._columnCount;
               }
               else
               {
                  this._curLineItemCount = Math.floor((_scrollPane.viewWidth + this._columnGap) / (this._itemSize.x + this._columnGap));
                  if(this._curLineItemCount <= 0)
                  {
                     this._curLineItemCount = 1;
                  }
               }
            }
            else if(this._layout == ListLayoutType.FlowVertical)
            {
               if(this._lineCount > 0)
               {
                  this._curLineItemCount = this._lineCount;
               }
               else
               {
                  this._curLineItemCount = Math.floor((_scrollPane.viewHeight + this._lineGap) / (this._itemSize.y + this._lineGap));
                  if(this._curLineItemCount <= 0)
                  {
                     this._curLineItemCount = 1;
                  }
               }
            }
            else
            {
               if(this._columnCount > 0)
               {
                  this._curLineItemCount = this._columnCount;
               }
               else
               {
                  this._curLineItemCount = Math.floor((_scrollPane.viewWidth + this._columnGap) / (this._itemSize.x + this._columnGap));
                  if(this._curLineItemCount <= 0)
                  {
                     this._curLineItemCount = 1;
                  }
               }
               if(this._lineCount > 0)
               {
                  this._curLineItemCount2 = this._lineCount;
               }
               else
               {
                  this._curLineItemCount2 = Math.floor((_scrollPane.viewHeight + this._lineGap) / (this._itemSize.y + this._lineGap));
                  if(this._curLineItemCount2 <= 0)
                  {
                     this._curLineItemCount2 = 1;
                  }
               }
            }
         }
         var _loc2_:Number = 0;
         var _loc3_:Number = 0;
         if(this._realNumItems > 0)
         {
            _loc5_ = Math.ceil(this._realNumItems / this._curLineItemCount) * this._curLineItemCount;
            _loc6_ = Math.min(this._curLineItemCount,this._realNumItems);
            if(this._layout == ListLayoutType.SingleColumn || this._layout == ListLayoutType.FlowHorizontal)
            {
               _loc4_ = 0;
               while(_loc4_ < _loc5_)
               {
                  _loc2_ += this._virtualItems[_loc4_].height + this._lineGap;
                  _loc4_ += this._curLineItemCount;
               }
               if(_loc2_ > 0)
               {
                  _loc2_ -= this._lineGap;
               }
               if(this._autoResizeItem)
               {
                  _loc3_ = _scrollPane.viewWidth;
               }
               else
               {
                  _loc4_ = 0;
                  while(_loc4_ < _loc6_)
                  {
                     _loc3_ += this._virtualItems[_loc4_].width + this._columnGap;
                     _loc4_++;
                  }
                  if(_loc3_ > 0)
                  {
                     _loc3_ -= this._columnGap;
                  }
               }
            }
            else if(this._layout == ListLayoutType.SingleRow || this._layout == ListLayoutType.FlowVertical)
            {
               _loc4_ = 0;
               while(_loc4_ < _loc5_)
               {
                  _loc3_ += this._virtualItems[_loc4_].width + this._columnGap;
                  _loc4_ += this._curLineItemCount;
               }
               if(_loc3_ > 0)
               {
                  _loc3_ -= this._columnGap;
               }
               if(this._autoResizeItem)
               {
                  _loc2_ = _scrollPane.viewHeight;
               }
               else
               {
                  _loc4_ = 0;
                  while(_loc4_ < _loc6_)
                  {
                     _loc2_ += this._virtualItems[_loc4_].height + this._lineGap;
                     _loc4_++;
                  }
                  if(_loc2_ > 0)
                  {
                     _loc2_ -= this._lineGap;
                  }
               }
            }
            else
            {
               _loc7_ = Math.ceil(_loc5_ / (this._curLineItemCount * this._curLineItemCount2));
               _loc3_ = _loc7_ * viewWidth;
               _loc2_ = viewHeight;
            }
         }
         this.handleAlign(_loc3_,_loc2_);
         _scrollPane.setContentSize(_loc3_,_loc2_);
         this._eventLocked = false;
         this.handleScroll(true);
      }
      
      private function __scrolled(param1:Event) : void
      {
         this.handleScroll(false);
      }
      
      private function getIndexOnPos1(param1:Boolean) : int
      {
         var _loc2_:int = 0;
         var _loc3_:Number = NaN;
         var _loc4_:Number = NaN;
         if(this._realNumItems < this._curLineItemCount)
         {
            pos_param = 0;
            return 0;
         }
         if(numChildren > 0 && !param1)
         {
            _loc3_ = this.getChildAt(0).y;
            if(_loc3_ > pos_param)
            {
               _loc2_ = this._firstIndex - this._curLineItemCount;
               while(_loc2_ >= 0)
               {
                  _loc3_ -= this._virtualItems[_loc2_].height + this._lineGap;
                  if(_loc3_ <= pos_param)
                  {
                     pos_param = _loc3_;
                     return _loc2_;
                  }
                  _loc2_ -= this._curLineItemCount;
               }
               pos_param = 0;
               return 0;
            }
            _loc2_ = this._firstIndex;
            while(_loc2_ < this._realNumItems)
            {
               _loc4_ = _loc3_ + this._virtualItems[_loc2_].height + this._lineGap;
               if(_loc4_ > pos_param)
               {
                  pos_param = _loc3_;
                  return _loc2_;
               }
               _loc3_ = _loc4_;
               _loc2_ += this._curLineItemCount;
            }
            pos_param = _loc3_;
            return this._realNumItems - this._curLineItemCount;
         }
         _loc3_ = 0;
         _loc2_ = 0;
         while(_loc2_ < this._realNumItems)
         {
            _loc4_ = _loc3_ + this._virtualItems[_loc2_].height + this._lineGap;
            if(_loc4_ > pos_param)
            {
               pos_param = _loc3_;
               return _loc2_;
            }
            _loc3_ = _loc4_;
            _loc2_ += this._curLineItemCount;
         }
         pos_param = _loc3_;
         return this._realNumItems - this._curLineItemCount;
      }
      
      private function getIndexOnPos2(param1:Boolean) : int
      {
         var _loc2_:int = 0;
         var _loc3_:Number = NaN;
         var _loc4_:Number = NaN;
         if(this._realNumItems < this._curLineItemCount)
         {
            pos_param = 0;
            return 0;
         }
         if(numChildren > 0 && !param1)
         {
            _loc3_ = this.getChildAt(0).x;
            if(_loc3_ > pos_param)
            {
               _loc2_ = this._firstIndex - this._curLineItemCount;
               while(_loc2_ >= 0)
               {
                  _loc3_ -= this._virtualItems[_loc2_].width + this._columnGap;
                  if(_loc3_ <= pos_param)
                  {
                     pos_param = _loc3_;
                     return _loc2_;
                  }
                  _loc2_ -= this._curLineItemCount;
               }
               pos_param = 0;
               return 0;
            }
            _loc2_ = this._firstIndex;
            while(_loc2_ < this._realNumItems)
            {
               _loc4_ = _loc3_ + this._virtualItems[_loc2_].width + this._columnGap;
               if(_loc4_ > pos_param)
               {
                  pos_param = _loc3_;
                  return _loc2_;
               }
               _loc3_ = _loc4_;
               _loc2_ += this._curLineItemCount;
            }
            pos_param = _loc3_;
            return this._realNumItems - this._curLineItemCount;
         }
         _loc3_ = 0;
         _loc2_ = 0;
         while(_loc2_ < this._realNumItems)
         {
            _loc4_ = _loc3_ + this._virtualItems[_loc2_].width + this._columnGap;
            if(_loc4_ > pos_param)
            {
               pos_param = _loc3_;
               return _loc2_;
            }
            _loc3_ = _loc4_;
            _loc2_ += this._curLineItemCount;
         }
         pos_param = _loc3_;
         return this._realNumItems - this._curLineItemCount;
      }
      
      private function getIndexOnPos3(param1:Boolean) : int
      {
         var _loc6_:int = 0;
         var _loc7_:Number = NaN;
         if(this._realNumItems < this._curLineItemCount)
         {
            pos_param = 0;
            return 0;
         }
         var _loc2_:Number = this.viewWidth;
         var _loc3_:int = Math.floor(pos_param / _loc2_);
         var _loc4_:int = _loc3_ * (this._curLineItemCount * this._curLineItemCount2);
         var _loc5_:Number = _loc3_ * _loc2_;
         _loc6_ = 0;
         while(_loc6_ < this._curLineItemCount)
         {
            _loc7_ = _loc5_ + this._virtualItems[_loc4_ + _loc6_].width + this._columnGap;
            if(_loc7_ > pos_param)
            {
               pos_param = _loc5_;
               return _loc4_ + _loc6_;
            }
            _loc5_ = _loc7_;
            _loc6_++;
         }
         pos_param = _loc5_;
         return _loc4_ + this._curLineItemCount - 1;
      }
      
      private function handleScroll(param1:Boolean) : void
      {
         var _loc2_:int = 0;
         if(this._eventLocked)
         {
            return;
         }
         if(this._layout == ListLayoutType.SingleColumn || this._layout == ListLayoutType.FlowHorizontal)
         {
            _loc2_ = 0;
            while(this.handleScroll1(param1))
            {
               _loc2_++;
               param1 = false;
               if(_loc2_ > 20)
               {
                  break;
               }
            }
            this.handleArchOrder1();
         }
         else if(this._layout == ListLayoutType.SingleRow || this._layout == ListLayoutType.FlowVertical)
         {
            _loc2_ = 0;
            while(this.handleScroll2(param1))
            {
               _loc2_++;
               param1 = false;
               if(_loc2_ > 20)
               {
                  break;
               }
            }
            this.handleArchOrder2();
         }
         else
         {
            this.handleScroll3(param1);
         }
         _boundsChanged = false;
      }
      
      private function handleScroll1(param1:Boolean) : Boolean
      {
         var _loc14_:Boolean = false;
         var _loc18_:ItemInfo = null;
         var _loc19_:ItemInfo = null;
         var _loc20_:int = 0;
         var _loc21_:int = 0;
         var _loc23_:GObject = null;
         var _loc2_:Number = _scrollPane.scrollingPosY;
         var _loc3_:Number = _loc2_ + _scrollPane.viewHeight;
         var _loc4_:Boolean = _loc3_ == _scrollPane.contentHeight;
         GList.pos_param = _loc2_;
         var _loc5_:int = this.getIndexOnPos1(param1);
         _loc2_ = GList.pos_param;
         if(_loc5_ == this._firstIndex && !param1)
         {
            return false;
         }
         var _loc6_:int = this._firstIndex;
         this._firstIndex = _loc5_;
         var _loc7_:int = _loc5_;
         var _loc8_:Boolean = _loc6_ > _loc5_;
         var _loc9_:int = this.numChildren;
         var _loc10_:int = _loc6_ + _loc9_ - 1;
         var _loc11_:int = _loc8_ ? _loc10_ : _loc6_;
         var _loc12_:Number = 0;
         var _loc13_:Number = _loc2_;
         var _loc15_:Number = 0;
         var _loc16_:Number = 0;
         var _loc17_:String = this.defaultItem;
         var _loc22_:int = (_scrollPane.viewWidth - this._columnGap * (this._curLineItemCount - 1)) / this._curLineItemCount;
         ++this.itemInfoVer;
         while(_loc7_ < this._realNumItems && (_loc4_ || _loc13_ < _loc3_))
         {
            _loc18_ = this._virtualItems[_loc7_];
            if(_loc18_.obj == null || param1)
            {
               if(this.itemProvider != null)
               {
                  _loc17_ = this.itemProvider(_loc7_ % this._numItems);
                  if(_loc17_ == null)
                  {
                     _loc17_ = this._defaultItem;
                  }
                  _loc17_ = UIPackage.normalizeURL(_loc17_);
               }
               if(_loc18_.obj != null && _loc18_.obj.resourceURL != _loc17_)
               {
                  if(_loc18_.obj is GButton)
                  {
                     _loc18_.selected = GButton(_loc18_.obj).selected;
                  }
                  this.removeChildToPool(_loc18_.obj);
                  _loc18_.obj = null;
               }
            }
            if(_loc18_.obj == null)
            {
               if(_loc8_)
               {
                  _loc21_ = _loc11_;
                  while(_loc21_ >= _loc6_)
                  {
                     _loc19_ = this._virtualItems[_loc21_];
                     if(_loc19_.obj != null && _loc19_.updateFlag != this.itemInfoVer && _loc19_.obj.resourceURL == _loc17_)
                     {
                        if(_loc19_.obj is GButton)
                        {
                           _loc19_.selected = GButton(_loc19_.obj).selected;
                        }
                        _loc18_.obj = _loc19_.obj;
                        _loc19_.obj = null;
                        if(_loc21_ == _loc11_)
                        {
                           _loc11_--;
                        }
                        break;
                     }
                     _loc21_--;
                  }
               }
               else
               {
                  _loc21_ = _loc11_;
                  while(_loc21_ <= _loc10_)
                  {
                     _loc19_ = this._virtualItems[_loc21_];
                     if(_loc19_.obj != null && _loc19_.updateFlag != this.itemInfoVer && _loc19_.obj.resourceURL == _loc17_)
                     {
                        if(_loc19_.obj is GButton)
                        {
                           _loc19_.selected = GButton(_loc19_.obj).selected;
                        }
                        _loc18_.obj = _loc19_.obj;
                        _loc19_.obj = null;
                        if(_loc21_ == _loc11_)
                        {
                           _loc11_++;
                        }
                        break;
                     }
                     _loc21_++;
                  }
               }
               if(_loc18_.obj != null)
               {
                  setChildIndex(_loc18_.obj,_loc8_ ? int(_loc7_ - _loc5_) : numChildren);
               }
               else
               {
                  _loc18_.obj = this._pool.getObject(_loc17_);
                  if(_loc8_)
                  {
                     this.addChildAt(_loc18_.obj,_loc7_ - _loc5_);
                  }
                  else
                  {
                     this.addChild(_loc18_.obj);
                  }
               }
               if(_loc18_.obj is GButton)
               {
                  GButton(_loc18_.obj).selected = _loc18_.selected;
               }
               _loc14_ = true;
            }
            else
            {
               _loc14_ = param1;
            }
            if(_loc14_)
            {
               if(this._autoResizeItem && (this._layout == ListLayoutType.SingleColumn || this._columnCount > 0))
               {
                  _loc18_.obj.setSize(_loc22_,_loc18_.obj.height,true);
               }
               this.itemRenderer(_loc7_ % this._numItems,_loc18_.obj);
               if(_loc7_ % this._curLineItemCount == 0)
               {
                  _loc15_ += Math.ceil(_loc18_.obj.height) - _loc18_.height;
                  if(_loc7_ == _loc5_ && _loc6_ > _loc5_)
                  {
                     _loc16_ = Math.ceil(_loc18_.obj.height) - _loc18_.height;
                  }
               }
               _loc18_.width = Math.ceil(_loc18_.obj.width);
               _loc18_.height = Math.ceil(_loc18_.obj.height);
            }
            _loc18_.updateFlag = this.itemInfoVer;
            _loc18_.obj.setXY(_loc12_,_loc13_);
            if(_loc7_ == _loc5_)
            {
               _loc3_ += _loc18_.height;
            }
            _loc12_ += _loc18_.width + this._columnGap;
            if(_loc7_ % this._curLineItemCount == this._curLineItemCount - 1)
            {
               _loc12_ = 0;
               _loc13_ += _loc18_.height + this._lineGap;
            }
            _loc7_++;
         }
         _loc20_ = 0;
         while(_loc20_ < _loc9_)
         {
            _loc18_ = this._virtualItems[_loc6_ + _loc20_];
            if(_loc18_.updateFlag != this.itemInfoVer && _loc18_.obj != null)
            {
               if(_loc18_.obj is GButton)
               {
                  _loc18_.selected = GButton(_loc18_.obj).selected;
               }
               this.removeChildToPool(_loc18_.obj);
               _loc18_.obj = null;
            }
            _loc20_++;
         }
         _loc9_ = int(_children.length);
         _loc20_ = 0;
         while(_loc20_ < _loc9_)
         {
            _loc23_ = this._virtualItems[_loc5_ + _loc20_].obj;
            if(_children[_loc20_] != _loc23_)
            {
               setChildIndex(_loc23_,_loc20_);
            }
            _loc20_++;
         }
         if(_loc15_ != 0 || _loc16_ != 0)
         {
            _scrollPane.changeContentSizeOnScrolling(0,_loc15_,0,_loc16_);
         }
         if(_loc7_ > 0 && this.numChildren > 0 && _container.y <= 0 && getChildAt(0).y > -_container.y)
         {
            return true;
         }
         return false;
      }
      
      private function handleScroll2(param1:Boolean) : Boolean
      {
         var _loc14_:Boolean = false;
         var _loc18_:ItemInfo = null;
         var _loc19_:ItemInfo = null;
         var _loc20_:int = 0;
         var _loc21_:int = 0;
         var _loc23_:GObject = null;
         var _loc2_:Number = _scrollPane.scrollingPosX;
         var _loc3_:Number = _loc2_ + _scrollPane.viewWidth;
         var _loc4_:Boolean = _loc2_ == _scrollPane.contentWidth;
         GList.pos_param = _loc2_;
         var _loc5_:int = this.getIndexOnPos2(param1);
         _loc2_ = GList.pos_param;
         if(_loc5_ == this._firstIndex && !param1)
         {
            return false;
         }
         var _loc6_:int = this._firstIndex;
         this._firstIndex = _loc5_;
         var _loc7_:int = _loc5_;
         var _loc8_:Boolean = _loc6_ > _loc5_;
         var _loc9_:int = this.numChildren;
         var _loc10_:int = _loc6_ + _loc9_ - 1;
         var _loc11_:int = _loc8_ ? _loc10_ : _loc6_;
         var _loc12_:Number = _loc2_;
         var _loc13_:Number = 0;
         var _loc15_:Number = 0;
         var _loc16_:Number = 0;
         var _loc17_:String = this.defaultItem;
         var _loc22_:int = (_scrollPane.viewHeight - this._lineGap * (this._curLineItemCount - 1)) / this._curLineItemCount;
         ++this.itemInfoVer;
         while(_loc7_ < this._realNumItems && (_loc4_ || _loc12_ < _loc3_))
         {
            _loc18_ = this._virtualItems[_loc7_];
            if(_loc18_.obj == null || param1)
            {
               if(this.itemProvider != null)
               {
                  _loc17_ = this.itemProvider(_loc7_ % this._numItems);
                  if(_loc17_ == null)
                  {
                     _loc17_ = this._defaultItem;
                  }
                  _loc17_ = UIPackage.normalizeURL(_loc17_);
               }
               if(_loc18_.obj != null && _loc18_.obj.resourceURL != _loc17_)
               {
                  if(_loc18_.obj is GButton)
                  {
                     _loc18_.selected = GButton(_loc18_.obj).selected;
                  }
                  this.removeChildToPool(_loc18_.obj);
                  _loc18_.obj = null;
               }
            }
            if(_loc18_.obj == null)
            {
               if(_loc8_)
               {
                  _loc21_ = _loc11_;
                  while(_loc21_ >= _loc6_)
                  {
                     _loc19_ = this._virtualItems[_loc21_];
                     if(_loc19_.obj != null && _loc19_.updateFlag != this.itemInfoVer && _loc19_.obj.resourceURL == _loc17_)
                     {
                        if(_loc19_.obj is GButton)
                        {
                           _loc19_.selected = GButton(_loc19_.obj).selected;
                        }
                        _loc18_.obj = _loc19_.obj;
                        _loc19_.obj = null;
                        if(_loc21_ == _loc11_)
                        {
                           _loc11_--;
                        }
                        break;
                     }
                     _loc21_--;
                  }
               }
               else
               {
                  _loc21_ = _loc11_;
                  while(_loc21_ <= _loc10_)
                  {
                     _loc19_ = this._virtualItems[_loc21_];
                     if(_loc19_.obj != null && _loc19_.updateFlag != this.itemInfoVer && _loc19_.obj.resourceURL == _loc17_)
                     {
                        if(_loc19_.obj is GButton)
                        {
                           _loc19_.selected = GButton(_loc19_.obj).selected;
                        }
                        _loc18_.obj = _loc19_.obj;
                        _loc19_.obj = null;
                        if(_loc21_ == _loc11_)
                        {
                           _loc11_++;
                        }
                        break;
                     }
                     _loc21_++;
                  }
               }
               if(_loc18_.obj != null)
               {
                  setChildIndex(_loc18_.obj,_loc8_ ? int(_loc7_ - _loc5_) : numChildren);
               }
               else
               {
                  _loc18_.obj = this._pool.getObject(_loc17_);
                  if(_loc8_)
                  {
                     this.addChildAt(_loc18_.obj,_loc7_ - _loc5_);
                  }
                  else
                  {
                     this.addChild(_loc18_.obj);
                  }
               }
               if(_loc18_.obj is GButton)
               {
                  GButton(_loc18_.obj).selected = _loc18_.selected;
               }
               _loc14_ = true;
            }
            else
            {
               _loc14_ = param1;
            }
            if(_loc14_)
            {
               if(this._autoResizeItem && (this._layout == ListLayoutType.SingleRow || this._lineCount > 0))
               {
                  _loc18_.obj.setSize(_loc18_.obj.width,_loc22_,true);
               }
               this.itemRenderer(_loc7_ % this._numItems,_loc18_.obj);
               if(_loc7_ % this._curLineItemCount == 0)
               {
                  _loc15_ += Math.ceil(_loc18_.obj.width) - _loc18_.width;
                  if(_loc7_ == _loc5_ && _loc6_ > _loc5_)
                  {
                     _loc16_ = Math.ceil(_loc18_.obj.width) - _loc18_.width;
                  }
               }
               _loc18_.width = Math.ceil(_loc18_.obj.width);
               _loc18_.height = Math.ceil(_loc18_.obj.height);
            }
            _loc18_.updateFlag = this.itemInfoVer;
            _loc18_.obj.setXY(_loc12_,_loc13_);
            if(_loc7_ == _loc5_)
            {
               _loc3_ += _loc18_.width;
            }
            _loc13_ += _loc18_.height + this._lineGap;
            if(_loc7_ % this._curLineItemCount == this._curLineItemCount - 1)
            {
               _loc13_ = 0;
               _loc12_ += _loc18_.width + this._columnGap;
            }
            _loc7_++;
         }
         _loc20_ = 0;
         while(_loc20_ < _loc9_)
         {
            _loc18_ = this._virtualItems[_loc6_ + _loc20_];
            if(_loc18_.updateFlag != this.itemInfoVer && _loc18_.obj != null)
            {
               if(_loc18_.obj is GButton)
               {
                  _loc18_.selected = GButton(_loc18_.obj).selected;
               }
               this.removeChildToPool(_loc18_.obj);
               _loc18_.obj = null;
            }
            _loc20_++;
         }
         _loc9_ = int(_children.length);
         _loc20_ = 0;
         while(_loc20_ < _loc9_)
         {
            _loc23_ = this._virtualItems[_loc5_ + _loc20_].obj;
            if(_children[_loc20_] != _loc23_)
            {
               setChildIndex(_loc23_,_loc20_);
            }
            _loc20_++;
         }
         if(_loc15_ != 0 || _loc16_ != 0)
         {
            _scrollPane.changeContentSizeOnScrolling(_loc15_,0,_loc16_,0);
         }
         if(_loc7_ > 0 && this.numChildren > 0 && _container.x <= 0 && getChildAt(0).x > -_container.x)
         {
            return true;
         }
         return false;
      }
      
      private function handleScroll3(param1:Boolean) : void
      {
         var _loc13_:Boolean = false;
         var _loc14_:int = 0;
         var _loc15_:ItemInfo = null;
         var _loc16_:ItemInfo = null;
         var _loc17_:int = 0;
         var _loc2_:Number = _scrollPane.scrollingPosX;
         GList.pos_param = _loc2_;
         var _loc3_:int = this.getIndexOnPos3(param1);
         _loc2_ = GList.pos_param;
         if(_loc3_ == this._firstIndex && !param1)
         {
            return;
         }
         var _loc4_:int = this._firstIndex;
         this._firstIndex = _loc3_;
         var _loc5_:int = _loc4_;
         var _loc6_:int = int(this._virtualItems.length);
         var _loc7_:int = this._curLineItemCount * this._curLineItemCount2;
         var _loc8_:int = _loc3_ % this._curLineItemCount;
         var _loc9_:Number = this.viewWidth;
         var _loc10_:int = int(_loc3_ / _loc7_);
         var _loc11_:int = _loc10_ * _loc7_;
         var _loc12_:int = _loc11_ + _loc7_ * 2;
         var _loc18_:String = this._defaultItem;
         var _loc19_:int = (_scrollPane.viewWidth - this._columnGap * (this._curLineItemCount - 1)) / this._curLineItemCount;
         var _loc20_:int = (_scrollPane.viewHeight - this._lineGap * (this._curLineItemCount2 - 1)) / this._curLineItemCount2;
         ++this.itemInfoVer;
         _loc14_ = _loc11_;
         for(; _loc14_ < _loc12_; _loc14_++)
         {
            if(_loc14_ < this._realNumItems)
            {
               _loc17_ = _loc14_ % this._curLineItemCount;
               if(_loc14_ - _loc11_ < _loc7_)
               {
                  if(_loc17_ < _loc8_)
                  {
                     continue;
                  }
               }
               else if(_loc17_ > _loc8_)
               {
                  continue;
               }
               _loc15_ = this._virtualItems[_loc14_];
               _loc15_.updateFlag = this.itemInfoVer;
            }
         }
         var _loc21_:GObject = null;
         var _loc22_:int = 0;
         _loc14_ = _loc11_;
         while(_loc14_ < _loc12_)
         {
            if(_loc14_ < this._realNumItems)
            {
               _loc15_ = this._virtualItems[_loc14_];
               if(_loc15_.updateFlag == this.itemInfoVer)
               {
                  if(_loc15_.obj == null)
                  {
                     while(_loc5_ < _loc6_)
                     {
                        _loc16_ = this._virtualItems[_loc5_];
                        if(_loc16_.obj != null && _loc16_.updateFlag != this.itemInfoVer)
                        {
                           if(_loc16_.obj is GButton)
                           {
                              _loc16_.selected = GButton(_loc16_.obj).selected;
                           }
                           _loc15_.obj = _loc16_.obj;
                           _loc16_.obj = null;
                           break;
                        }
                        _loc5_++;
                     }
                     if(_loc22_ == -1)
                     {
                        _loc22_ = getChildIndex(_loc21_) + 1;
                     }
                     if(_loc15_.obj == null)
                     {
                        if(this.itemProvider != null)
                        {
                           _loc18_ = this.itemProvider(_loc14_ % this._numItems);
                           if(_loc18_ == null)
                           {
                              _loc18_ = this._defaultItem;
                           }
                           _loc18_ = UIPackage.normalizeURL(_loc18_);
                        }
                        _loc15_.obj = this._pool.getObject(_loc18_);
                        this.addChildAt(_loc15_.obj,_loc22_);
                     }
                     else
                     {
                        _loc22_ = setChildIndexBefore(_loc15_.obj,_loc22_);
                     }
                     _loc22_++;
                     if(_loc15_.obj is GButton)
                     {
                        GButton(_loc15_.obj).selected = _loc15_.selected;
                     }
                     _loc13_ = true;
                  }
                  else
                  {
                     _loc13_ = param1;
                     _loc22_ = -1;
                     _loc21_ = _loc15_.obj;
                  }
                  if(_loc13_)
                  {
                     if(this._autoResizeItem)
                     {
                        if(this._curLineItemCount == this._columnCount && this._curLineItemCount2 == this._lineCount)
                        {
                           _loc15_.obj.setSize(_loc19_,_loc20_,true);
                        }
                        else if(this._curLineItemCount == this._columnCount)
                        {
                           _loc15_.obj.setSize(_loc19_,_loc15_.obj.height,true);
                        }
                        else if(this._curLineItemCount2 == this._lineCount)
                        {
                           _loc15_.obj.setSize(_loc15_.obj.width,_loc20_,true);
                        }
                     }
                     this.itemRenderer(_loc14_ % this._numItems,_loc15_.obj);
                     _loc15_.width = Math.ceil(_loc15_.obj.width);
                     _loc15_.height = Math.ceil(_loc15_.obj.height);
                  }
               }
            }
            _loc14_++;
         }
         var _loc23_:int = _loc11_ / _loc7_ * _loc9_;
         var _loc24_:int = _loc23_;
         var _loc25_:int = 0;
         var _loc26_:int = 0;
         _loc14_ = _loc11_;
         while(_loc14_ < _loc12_)
         {
            if(_loc14_ < this._realNumItems)
            {
               _loc15_ = this._virtualItems[_loc14_];
               if(_loc15_.updateFlag == this.itemInfoVer)
               {
                  _loc15_.obj.setXY(_loc24_,_loc25_);
               }
               if(_loc15_.height > _loc26_)
               {
                  _loc26_ = _loc15_.height;
               }
               if(_loc14_ % this._curLineItemCount == this._curLineItemCount - 1)
               {
                  _loc24_ = _loc23_;
                  _loc25_ += _loc26_ + this._lineGap;
                  _loc26_ = 0;
                  if(_loc14_ == _loc11_ + _loc7_ - 1)
                  {
                     _loc23_ += _loc9_;
                     _loc24_ = _loc23_;
                     _loc25_ = 0;
                  }
               }
               else
               {
                  _loc24_ += _loc15_.width + this._columnGap;
               }
            }
            _loc14_++;
         }
         _loc14_ = _loc5_;
         while(_loc14_ < _loc6_)
         {
            _loc15_ = this._virtualItems[_loc14_];
            if(_loc15_.updateFlag != this.itemInfoVer && _loc15_.obj != null)
            {
               if(_loc15_.obj is GButton)
               {
                  _loc15_.selected = GButton(_loc15_.obj).selected;
               }
               this.removeChildToPool(_loc15_.obj);
               _loc15_.obj = null;
            }
            _loc14_++;
         }
      }
      
      private function handleArchOrder1() : void
      {
         var _loc1_:Number = NaN;
         var _loc2_:Number = NaN;
         var _loc3_:Number = NaN;
         var _loc4_:int = 0;
         var _loc5_:int = 0;
         var _loc6_:int = 0;
         var _loc7_:GObject = null;
         if(this.childrenRenderOrder == ChildrenRenderOrder.Arch)
         {
            _loc1_ = _scrollPane.posY + this.viewHeight / 2;
            _loc2_ = int.MAX_VALUE;
            _loc4_ = 0;
            _loc5_ = this.numChildren;
            _loc6_ = 0;
            while(_loc6_ < _loc5_)
            {
               _loc7_ = getChildAt(_loc6_);
               if(!this.foldInvisibleItems || _loc7_.visible)
               {
                  _loc3_ = Math.abs(_loc1_ - _loc7_.y - _loc7_.height / 2);
                  if(_loc3_ < _loc2_)
                  {
                     _loc2_ = _loc3_;
                     _loc4_ = _loc6_;
                  }
               }
               _loc6_++;
            }
            this.apexIndex = _loc4_;
         }
      }
      
      private function handleArchOrder2() : void
      {
         var _loc1_:Number = NaN;
         var _loc2_:Number = NaN;
         var _loc3_:Number = NaN;
         var _loc4_:int = 0;
         var _loc5_:int = 0;
         var _loc6_:int = 0;
         var _loc7_:GObject = null;
         if(this.childrenRenderOrder == ChildrenRenderOrder.Arch)
         {
            _loc1_ = _scrollPane.posX + this.viewWidth / 2;
            _loc2_ = int.MAX_VALUE;
            _loc4_ = 0;
            _loc5_ = this.numChildren;
            _loc6_ = 0;
            while(_loc6_ < _loc5_)
            {
               _loc7_ = getChildAt(_loc6_);
               if(!this.foldInvisibleItems || _loc7_.visible)
               {
                  _loc3_ = Math.abs(_loc1_ - _loc7_.x - _loc7_.width / 2);
                  if(_loc3_ < _loc2_)
                  {
                     _loc2_ = _loc3_;
                     _loc4_ = _loc6_;
                  }
               }
               _loc6_++;
            }
            this.apexIndex = _loc4_;
         }
      }
      
      private function handleAlign(param1:Number, param2:Number) : void
      {
         var _loc3_:Number = 0;
         var _loc4_:Number = 0;
         if(param2 < viewHeight)
         {
            if(this._verticalAlign == VertAlignType.Middle)
            {
               _loc4_ = int((viewHeight - param2) / 2);
            }
            else if(this._verticalAlign == VertAlignType.Bottom)
            {
               _loc4_ = viewHeight - param2;
            }
         }
         if(param1 < this.viewWidth)
         {
            if(this._align == AlignType.Center)
            {
               _loc3_ = int((viewWidth - param1) / 2);
            }
            else if(this._align == AlignType.Right)
            {
               _loc3_ = viewWidth - param1;
            }
         }
         if(_loc3_ != _alignOffset.x || _loc4_ != _alignOffset.y)
         {
            _alignOffset.setTo(_loc3_,_loc4_);
            if(_scrollPane != null)
            {
               _scrollPane.adjustMaskContainer();
            }
            else
            {
               _container.x = _margin.left + _alignOffset.x;
               _container.y = _margin.top + _alignOffset.y;
            }
         }
      }
      
      override protected function updateBounds() : void
      {
         var _loc1_:int = 0;
         var _loc2_:GObject = null;
         var _loc3_:int = 0;
         var _loc4_:int = 0;
         var _loc5_:int = 0;
         var _loc6_:int = 0;
         var _loc7_:int = 0;
         var _loc8_:int = 0;
         var _loc17_:Number = NaN;
         var _loc18_:int = 0;
         if(this._virtual)
         {
            return;
         }
         var _loc9_:int = 0;
         var _loc10_:int = 0;
         var _loc11_:int = 0;
         var _loc12_:int = int(_children.length);
         var _loc13_:Number = this.viewWidth;
         var _loc14_:Number = this.viewHeight;
         var _loc15_:Number = 0;
         var _loc16_:int = 0;
         if(this._layout == ListLayoutType.SingleColumn)
         {
            _loc1_ = 0;
            while(_loc1_ < _loc12_)
            {
               _loc2_ = getChildAt(_loc1_);
               if(!(this.foldInvisibleItems && !_loc2_.visible))
               {
                  if(_loc4_ != 0)
                  {
                     _loc4_ += this._lineGap;
                  }
                  _loc2_.y = _loc4_;
                  if(this._autoResizeItem)
                  {
                     _loc2_.setSize(_loc13_,_loc2_.height,true);
                  }
                  _loc4_ += Math.ceil(_loc2_.height);
                  if(_loc2_.width > _loc5_)
                  {
                     _loc5_ = _loc2_.width;
                  }
               }
               _loc1_++;
            }
            _loc8_ = _loc4_;
            if(Boolean(_loc8_ <= _loc14_ && this._autoResizeItem && _scrollPane) && Boolean(_scrollPane._displayInDemand) && Boolean(_scrollPane.vtScrollBar))
            {
               _loc13_ += _scrollPane.vtScrollBar.width;
               _loc1_ = 0;
               while(_loc1_ < _loc12_)
               {
                  _loc2_ = getChildAt(_loc1_);
                  if(!(this.foldInvisibleItems && !_loc2_.visible))
                  {
                     _loc2_.setSize(_loc13_,_loc2_.height,true);
                     if(_loc2_.width > _loc5_)
                     {
                        _loc5_ = _loc2_.width;
                     }
                  }
                  _loc1_++;
               }
            }
            _loc7_ = Math.ceil(_loc5_);
         }
         else if(this._layout == ListLayoutType.SingleRow)
         {
            _loc1_ = 0;
            while(_loc1_ < _loc12_)
            {
               _loc2_ = getChildAt(_loc1_);
               if(!(this.foldInvisibleItems && !_loc2_.visible))
               {
                  if(_loc3_ != 0)
                  {
                     _loc3_ += this._columnGap;
                  }
                  _loc2_.x = _loc3_;
                  if(this._autoResizeItem)
                  {
                     _loc2_.setSize(_loc2_.width,_loc14_,true);
                  }
                  _loc3_ += Math.ceil(_loc2_.width);
                  if(_loc2_.height > _loc6_)
                  {
                     _loc6_ = _loc2_.height;
                  }
               }
               _loc1_++;
            }
            _loc7_ = _loc3_;
            if(Boolean(_loc7_ <= _loc13_ && this._autoResizeItem && _scrollPane) && Boolean(_scrollPane._displayInDemand) && Boolean(_scrollPane.hzScrollBar))
            {
               _loc14_ += _scrollPane.hzScrollBar.height;
               _loc1_ = 0;
               while(_loc1_ < _loc12_)
               {
                  _loc2_ = getChildAt(_loc1_);
                  if(!(this.foldInvisibleItems && !_loc2_.visible))
                  {
                     _loc2_.setSize(_loc2_.width,_loc14_,true);
                     if(_loc2_.height > _loc6_)
                     {
                        _loc6_ = _loc2_.height;
                     }
                  }
                  _loc1_++;
               }
            }
            _loc8_ = Math.ceil(_loc6_);
         }
         else if(this._layout == ListLayoutType.FlowHorizontal)
         {
            if(this._autoResizeItem && this._columnCount > 0)
            {
               _loc1_ = 0;
               while(_loc1_ < _loc12_)
               {
                  _loc2_ = getChildAt(_loc1_);
                  if(!(this.foldInvisibleItems && !_loc2_.visible))
                  {
                     _loc15_ += _loc2_.sourceWidth;
                     _loc9_++;
                     if(_loc9_ == this._columnCount || _loc1_ == _loc12_ - 1)
                     {
                        _loc17_ = (_loc13_ - _loc15_ - (_loc9_ - 1) * this._columnGap) / _loc15_;
                        _loc3_ = 0;
                        _loc9_ = _loc16_;
                        while(_loc9_ <= _loc1_)
                        {
                           _loc2_ = getChildAt(_loc9_);
                           if(!(this.foldInvisibleItems && !_loc2_.visible))
                           {
                              _loc2_.setXY(_loc3_,_loc4_);
                              if(_loc9_ < _loc1_)
                              {
                                 _loc2_.setSize(_loc2_.sourceWidth + Math.round(_loc2_.sourceWidth * _loc17_),_loc2_.height,true);
                                 _loc3_ += Math.ceil(_loc2_.width) + this._columnGap;
                              }
                              else
                              {
                                 _loc2_.setSize(_loc13_ - _loc3_,_loc2_.height,true);
                              }
                              if(_loc2_.height > _loc6_)
                              {
                                 _loc6_ = _loc2_.height;
                              }
                           }
                           _loc9_++;
                        }
                        _loc4_ += Math.ceil(_loc6_) + this._lineGap;
                        _loc6_ = 0;
                        _loc9_ = 0;
                        _loc16_ = _loc1_ + 1;
                        _loc15_ = 0;
                     }
                  }
                  _loc1_++;
               }
               _loc8_ = _loc4_ + Math.ceil(_loc6_);
               _loc7_ = _loc13_;
            }
            else
            {
               _loc1_ = 0;
               while(_loc1_ < _loc12_)
               {
                  _loc2_ = getChildAt(_loc1_);
                  if(!(this.foldInvisibleItems && !_loc2_.visible))
                  {
                     if(_loc3_ != 0)
                     {
                        _loc3_ += this._columnGap;
                     }
                     if(this._columnCount != 0 && _loc9_ >= this._columnCount || this._columnCount == 0 && _loc3_ + _loc2_.width > _loc13_ && _loc6_ != 0)
                     {
                        _loc3_ = 0;
                        _loc4_ += Math.ceil(_loc6_) + this._lineGap;
                        _loc6_ = 0;
                        _loc9_ = 0;
                     }
                     _loc2_.setXY(_loc3_,_loc4_);
                     _loc3_ += Math.ceil(_loc2_.width);
                     if(_loc3_ > _loc5_)
                     {
                        _loc5_ = _loc3_;
                     }
                     if(_loc2_.height > _loc6_)
                     {
                        _loc6_ = _loc2_.height;
                     }
                     _loc9_++;
                  }
                  _loc1_++;
               }
               _loc8_ = _loc4_ + Math.ceil(_loc6_);
               _loc7_ = Math.ceil(_loc5_);
            }
         }
         else if(this._layout == ListLayoutType.FlowVertical)
         {
            if(this._autoResizeItem && this._lineCount > 0)
            {
               _loc1_ = 0;
               while(_loc1_ < _loc12_)
               {
                  _loc2_ = getChildAt(_loc1_);
                  if(!(this.foldInvisibleItems && !_loc2_.visible))
                  {
                     _loc15_ += _loc2_.sourceHeight;
                     _loc9_++;
                     if(_loc9_ == this._lineCount || _loc1_ == _loc12_ - 1)
                     {
                        _loc17_ = (_loc14_ - _loc15_ - (_loc9_ - 1) * this._lineGap) / _loc15_;
                        _loc4_ = 0;
                        _loc9_ = _loc16_;
                        while(_loc9_ <= _loc1_)
                        {
                           _loc2_ = getChildAt(_loc9_);
                           if(!(this.foldInvisibleItems && !_loc2_.visible))
                           {
                              _loc2_.setXY(_loc3_,_loc4_);
                              if(_loc9_ < _loc1_)
                              {
                                 _loc2_.setSize(_loc2_.width,_loc2_.sourceHeight + Math.round(_loc2_.sourceHeight * _loc17_),true);
                                 _loc4_ += Math.ceil(_loc2_.height) + this._lineGap;
                              }
                              else
                              {
                                 _loc2_.setSize(_loc2_.width,_loc14_ - _loc4_,true);
                              }
                              if(_loc2_.width > _loc5_)
                              {
                                 _loc5_ = _loc2_.width;
                              }
                           }
                           _loc9_++;
                        }
                        _loc3_ += Math.ceil(_loc5_) + this._columnGap;
                        _loc5_ = 0;
                        _loc9_ = 0;
                        _loc16_ = _loc1_ + 1;
                        _loc15_ = 0;
                     }
                  }
                  _loc1_++;
               }
               _loc7_ = _loc3_ + Math.ceil(_loc5_);
               _loc8_ = _loc14_;
            }
            else
            {
               _loc1_ = 0;
               while(_loc1_ < _loc12_)
               {
                  _loc2_ = getChildAt(_loc1_);
                  if(!(this.foldInvisibleItems && !_loc2_.visible))
                  {
                     if(_loc4_ != 0)
                     {
                        _loc4_ += this._lineGap;
                     }
                     if(this._lineCount != 0 && _loc9_ >= this._lineCount || this._lineCount == 0 && _loc4_ + _loc2_.height > _loc14_ && _loc5_ != 0)
                     {
                        _loc4_ = 0;
                        _loc3_ += Math.ceil(_loc5_) + this._columnGap;
                        _loc5_ = 0;
                        _loc9_ = 0;
                     }
                     _loc2_.setXY(_loc3_,_loc4_);
                     _loc4_ += Math.ceil(_loc2_.height);
                     if(_loc4_ > _loc6_)
                     {
                        _loc6_ = _loc4_;
                     }
                     if(_loc2_.width > _loc5_)
                     {
                        _loc5_ = _loc2_.width;
                     }
                     _loc9_++;
                  }
                  _loc1_++;
               }
               _loc7_ = _loc3_ + Math.ceil(_loc5_);
               _loc8_ = Math.ceil(_loc6_);
            }
         }
         else
         {
            if(this._autoResizeItem && this._lineCount > 0)
            {
               _loc18_ = Math.floor((_loc14_ - (this._lineCount - 1) * this._lineGap) / this._lineCount);
            }
            if(this._autoResizeItem && this._columnCount > 0)
            {
               _loc1_ = 0;
               while(_loc1_ < _loc12_)
               {
                  _loc2_ = getChildAt(_loc1_);
                  if(!(this.foldInvisibleItems && !_loc2_.visible))
                  {
                     if(_loc9_ == 0 && (this._lineCount != 0 && _loc11_ >= this._lineCount || this._lineCount == 0 && _loc4_ + _loc2_.height > _loc14_))
                     {
                        _loc10_++;
                        _loc4_ = 0;
                        _loc11_ = 0;
                     }
                     _loc15_ += _loc2_.sourceWidth;
                     _loc9_++;
                     if(_loc9_ == this._columnCount || _loc1_ == _loc12_ - 1)
                     {
                        _loc17_ = (_loc13_ - _loc15_ - (_loc9_ - 1) * this._columnGap) / _loc15_;
                        _loc3_ = 0;
                        _loc9_ = _loc16_;
                        while(_loc9_ <= _loc1_)
                        {
                           _loc2_ = getChildAt(_loc9_);
                           if(!(this.foldInvisibleItems && !_loc2_.visible))
                           {
                              _loc2_.setXY(_loc10_ * _loc13_ + _loc3_,_loc4_);
                              if(_loc9_ < _loc1_)
                              {
                                 _loc2_.setSize(_loc2_.sourceWidth + Math.round(_loc2_.sourceWidth * _loc17_),this._lineCount > 0 ? _loc18_ : _loc2_.height,true);
                                 _loc3_ += Math.ceil(_loc2_.width) + this._columnGap;
                              }
                              else
                              {
                                 _loc2_.setSize(_loc13_ - _loc3_,this._lineCount > 0 ? _loc18_ : _loc2_.height,true);
                              }
                              if(_loc2_.height > _loc6_)
                              {
                                 _loc6_ = _loc2_.height;
                              }
                           }
                           _loc9_++;
                        }
                        _loc4_ += Math.ceil(_loc6_) + this._lineGap;
                        _loc6_ = 0;
                        _loc9_ = 0;
                        _loc16_ = _loc1_ + 1;
                        _loc15_ = 0;
                        _loc11_++;
                     }
                  }
                  _loc1_++;
               }
            }
            else
            {
               _loc1_ = 0;
               while(_loc1_ < _loc12_)
               {
                  _loc2_ = getChildAt(_loc1_);
                  if(!(this.foldInvisibleItems && !_loc2_.visible))
                  {
                     if(_loc3_ != 0)
                     {
                        _loc3_ += this._columnGap;
                     }
                     if(this._autoResizeItem && this._lineCount > 0)
                     {
                        _loc2_.setSize(_loc2_.width,_loc18_,true);
                     }
                     if(this._columnCount != 0 && _loc9_ >= this._columnCount || this._columnCount == 0 && _loc3_ + _loc2_.width > _loc13_ && _loc6_ != 0)
                     {
                        _loc3_ = 0;
                        _loc4_ += Math.ceil(_loc6_) + this._lineGap;
                        _loc6_ = 0;
                        _loc9_ = 0;
                        _loc11_++;
                        if(this._lineCount != 0 && _loc11_ >= this._lineCount || this._lineCount == 0 && _loc4_ + _loc2_.height > _loc14_ && _loc5_ != 0)
                        {
                           _loc10_++;
                           _loc4_ = 0;
                           _loc11_ = 0;
                        }
                     }
                     _loc2_.setXY(_loc10_ * _loc13_ + _loc3_,_loc4_);
                     _loc3_ += Math.ceil(_loc2_.width);
                     if(_loc3_ > _loc5_)
                     {
                        _loc5_ = _loc3_;
                     }
                     if(_loc2_.height > _loc6_)
                     {
                        _loc6_ = _loc2_.height;
                     }
                     _loc9_++;
                  }
                  _loc1_++;
               }
            }
            _loc8_ = _loc10_ > 0 ? int(_loc14_) : int(_loc4_ + Math.ceil(_loc6_));
            _loc7_ = (_loc10_ + 1) * _loc13_;
         }
         this.handleAlign(_loc7_,_loc8_);
         setBounds(0,0,_loc7_,_loc8_);
      }
      
      override public function setup_beforeAdd(param1:XML, param2:String) : void
      {
         var _loc3_:String = null;
         var _loc4_:int = 0;
         var _loc5_:int = 0;
         var _loc6_:int = 0;
         var _loc7_:int = 0;
         var _loc8_:Margin = null;
         var _loc9_:String = null;
         var _loc10_:String = null;
         var _loc11_:String = null;
         var _loc12_:String = null;
         var _loc13_:Array = null;
         super.setup_beforeAdd(param1,param2);
         _loc3_ = param1.@layout;
         if(Boolean(_loc3_))
         {
            this._layout = ListLayoutType.parse(_loc3_);
         }
         _loc3_ = param1.@overflow;
         if(Boolean(_loc3_))
         {
            _loc4_ = OverflowType.parse(_loc3_);
         }
         else
         {
            _loc4_ = OverflowType.Visible;
         }
         _loc3_ = param1.@margin;
         if(Boolean(_loc3_))
         {
            _margin.parse(_loc3_);
         }
         _loc3_ = param1.@align;
         if(Boolean(_loc3_))
         {
            this._align = AlignType.parse(_loc3_);
         }
         _loc3_ = param1.@vAlign;
         if(Boolean(_loc3_))
         {
            this._verticalAlign = VertAlignType.parse(_loc3_);
         }
         if(_loc4_ == OverflowType.Scroll)
         {
            _loc3_ = param1.@scroll;
            if(Boolean(_loc3_))
            {
               _loc5_ = ScrollType.parse(_loc3_);
            }
            else
            {
               _loc5_ = ScrollType.Vertical;
            }
            _loc3_ = param1.@scrollBar;
            if(Boolean(_loc3_))
            {
               _loc6_ = ScrollBarDisplayType.parse(_loc3_);
            }
            else
            {
               _loc6_ = ScrollBarDisplayType.Default;
            }
            _loc7_ = parseInt(param1.@scrollBarFlags);
            _loc8_ = new Margin();
            _loc3_ = param1.@scrollBarMargin;
            if(Boolean(_loc3_))
            {
               _loc8_.parse(_loc3_);
            }
            _loc3_ = param1.@scrollBarRes;
            if(Boolean(_loc3_))
            {
               _loc13_ = _loc3_.split(",");
               _loc9_ = this.transformUrl(_loc13_[0],param2);
               _loc10_ = this.transformUrl(_loc13_[1],param2);
            }
            _loc3_ = param1.@ptrRes;
            if(Boolean(_loc3_))
            {
               _loc13_ = _loc3_.split(",");
               _loc11_ = _loc13_[0];
               _loc12_ = _loc13_[1];
            }
            setupScroll(_loc8_,_loc5_,_loc6_,_loc7_,_loc9_,_loc10_,_loc11_,_loc12_);
         }
         else
         {
            setupOverflow(_loc4_);
         }
         _loc3_ = param1.@lineGap;
         if(Boolean(_loc3_))
         {
            this._lineGap = parseInt(_loc3_);
         }
         _loc3_ = param1.@colGap;
         if(Boolean(_loc3_))
         {
            this._columnGap = parseInt(_loc3_);
         }
         _loc3_ = param1.@lineItemCount;
         if(Boolean(_loc3_))
         {
            if(this._layout == ListLayoutType.FlowHorizontal || this._layout == ListLayoutType.Pagination)
            {
               this._columnCount = parseInt(_loc3_);
            }
            else if(this._layout == ListLayoutType.FlowVertical)
            {
               this._lineCount = parseInt(_loc3_);
            }
         }
         _loc3_ = param1.@lineItemCount2;
         if(Boolean(_loc3_))
         {
            this._lineCount = parseInt(_loc3_);
         }
         _loc3_ = param1.@selectionMode;
         if(Boolean(_loc3_))
         {
            this._selectionMode = ListSelectionMode.parse(_loc3_);
         }
         _loc3_ = param1.@defaultItem;
         if(Boolean(_loc3_))
         {
            this._defaultItem = transformUrl(_loc3_,param2);
         }
         _loc3_ = param1.@autoItemSize;
         if(this._layout == ListLayoutType.SingleRow || this._layout == ListLayoutType.SingleColumn)
         {
            this._autoResizeItem = _loc3_ != "false";
         }
         else
         {
            this._autoResizeItem = _loc3_ == "true";
         }
         _loc3_ = param1.@renderOrder;
         if(Boolean(_loc3_))
         {
            _childrenRenderOrder = ChildrenRenderOrder.parse(_loc3_);
            if(_childrenRenderOrder == ChildrenRenderOrder.Arch)
            {
               _loc3_ = param1.@apex;
               if(Boolean(_loc3_))
               {
                  _apexIndex = parseInt(_loc3_);
               }
            }
         }
         _loc3_ = param1.@scrollItemToViewOnClick;
         if(Boolean(_loc3_))
         {
            this.scrollItemToViewOnClick = _loc3_ == "true";
         }
         _loc3_ = param1.@foldInvisibleItems;
         if(Boolean(_loc3_))
         {
            this.foldInvisibleItems = _loc3_ == "true";
         }
         this.readItems(param1,param2);
      }
      
      protected function readItems(param1:XML, param2:String) : void
      {
         var _loc3_:String = null;
         var _loc5_:XML = null;
         var _loc6_:String = null;
         var _loc7_:GObject = null;
         var _loc4_:XMLList = param1.item;
         for each(_loc5_ in _loc4_)
         {
            _loc6_ = this.transformUrl(_loc5_.@url,param2);
            if(!_loc6_)
            {
               _loc6_ = this._defaultItem;
            }
            if(_loc6_)
            {
               _loc7_ = this.getFromPool(_loc6_);
               if(_loc7_ != null)
               {
                  addChild(_loc7_);
                  this.setupItem(_loc5_,_loc7_,param2);
               }
            }
         }
      }
      
      protected function setupItem(param1:XML, param2:GObject, param3:String) : void
      {
         var _loc4_:String = null;
         var _loc5_:XMLList = null;
         var _loc6_:XML = null;
         var _loc7_:Array = null;
         var _loc8_:int = 0;
         var _loc9_:Controller = null;
         var _loc10_:String = null;
         var _loc11_:int = 0;
         var _loc12_:String = null;
         var _loc13_:GObject = null;
         _loc4_ = param1.@title;
         if(Boolean(_loc4_))
         {
            param2.text = _loc4_;
         }
         _loc4_ = param1.@icon;
         if(Boolean(_loc4_))
         {
            param2.icon = this.transformUrl(_loc4_,param3);
         }
         _loc4_ = param1.@name;
         if(Boolean(_loc4_))
         {
            param2.name = _loc4_;
         }
         _loc4_ = param1.@selectedIcon;
         if(Boolean(_loc4_) && param2 is GButton)
         {
            GButton(param2).selectedIcon = this.transformUrl(_loc4_,param3);
         }
         _loc4_ = param1.@selectedTitle;
         if(Boolean(_loc4_) && param2 is GButton)
         {
            GButton(param2).selectedTitle = _loc4_;
         }
         if(param2 is GComponent)
         {
            _loc4_ = param1.@controllers;
            if(Boolean(_loc4_))
            {
               _loc7_ = _loc4_.split(",");
               _loc8_ = 0;
               while(_loc8_ < _loc7_.length)
               {
                  _loc9_ = GComponent(param2).getController(_loc7_[_loc8_]);
                  if(_loc9_ != null)
                  {
                     _loc9_.selectedPageId = _loc7_[_loc8_ + 1];
                  }
                  _loc8_ += 2;
               }
            }
            _loc5_ = param1.property;
            for each(_loc6_ in _loc5_)
            {
               _loc10_ = _loc6_.@target;
               _loc11_ = parseInt(_loc6_.@propertyId);
               _loc12_ = _loc6_.@value;
               _loc13_ = GComponent(param2).getChildByPath(_loc10_);
               if(Boolean(_loc13_))
               {
                  _loc13_.setProp(_loc11_,_loc12_);
               }
            }
         }
      }
      
      override public function setup_afterAdd(param1:XML, param2:String) : void
      {
         var _loc3_:String = null;
         super.setup_afterAdd(param1,param2);
         _loc3_ = param1.@selectionController;
         if(Boolean(_loc3_))
         {
            this._selectionController = parent.getController(_loc3_);
         }
      }
   }
}

import com.fairygui.GObject;

class ItemInfo
{
   
   public var width:Number = 0;
   
   public var height:Number = 0;
   
   public var obj:GObject;
   
   public var updateFlag:uint;
   
   public var selected:Boolean;
   
   public function ItemInfo()
   {
      super();
   }
}
