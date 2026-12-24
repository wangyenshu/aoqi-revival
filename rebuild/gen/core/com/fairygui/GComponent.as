// LATER: decompiled from the live library_fairygui.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package com.fairygui
{
   import com.fairygui.utils.GTimers;
   import com.fairygui.utils.PixelHitTest;
   import com.fairygui.utils.PixelHitTestData;
   import com.fairygui.utils.ToolSet;
   import flash.display.DisplayObject;
   import flash.display.DisplayObjectContainer;
   import flash.display.Graphics;
   import flash.display.Sprite;
   import flash.events.Event;
   import flash.geom.Point;
   import flash.geom.Rectangle;
   
   [Event(name="dropEvent",type="com.fairygui.event.DropEvent")]
   public class GComponent extends GObject
   {
      
      private var _sortingChildCount:int;
      
      private var _opaque:Boolean;
      
      private var _applyingController:Controller;
      
      protected var _margin:Margin;
      
      protected var _trackBounds:Boolean;
      
      protected var _boundsChanged:Boolean;
      
      protected var _childrenRenderOrder:int;
      
      protected var _apexIndex:int;
      
      internal var _buildingDisplayList:Boolean;
      
      internal var _children:Vector.<GObject>;
      
      internal var _controllers:Vector.<Controller>;
      
      internal var _transitions:Vector.<Transition>;
      
      internal var _rootContainer:Sprite;
      
      internal var _container:Sprite;
      
      internal var _scrollPane:ScrollPane;
      
      internal var _alignOffset:Point;
      
      public function GComponent(param1:DisplayObject = null)
      {
         super(param1);
         this._children = new Vector.<GObject>();
         this._controllers = new Vector.<Controller>();
         this._transitions = new Vector.<Transition>();
         this._margin = new Margin();
         this._alignOffset = new Point();
      }
      
      override protected function createDisplayObject(param1:DisplayObject = null) : void
      {
         super.createDisplayObject(param1 || new Sprite());
         this._rootContainer = _displayObject as Sprite;
         this._rootContainer.mouseEnabled = false;
         this._container = this._rootContainer;
      }
      
      override public function dispose() : void
      {
         var _loc1_:int = 0;
         var _loc2_:int = 0;
         var _loc3_:Transition = null;
         var _loc4_:GObject = null;
         _loc2_ = int(this._transitions.length);
         _loc1_ = 0;
         while(_loc1_ < _loc2_)
         {
            _loc3_ = this._transitions[_loc1_];
            _loc3_.dispose();
            _loc1_++;
         }
         if(Boolean(this._scrollPane))
         {
            this._scrollPane.dispose();
         }
         _loc2_ = int(this._children.length);
         _loc1_ = _loc2_ - 1;
         while(_loc1_ >= 0)
         {
            _loc4_ = this._children[_loc1_];
            _loc4_.parent = null;
            _loc4_.dispose();
            _loc1_--;
         }
         this._boundsChanged = false;
         super.dispose();
      }
      
      final public function get displayListContainer() : DisplayObjectContainer
      {
         return this._container;
      }
      
      public function addChild(param1:GObject) : GObject
      {
         this.addChildAt(param1,this._children.length);
         return param1;
      }
      
      public function addChildAt(param1:GObject, param2:int) : GObject
      {
         var _loc3_:int = 0;
         if(!param1)
         {
            throw new Error("child is null");
         }
         if(param2 >= 0 && param2 <= this._children.length)
         {
            if(param1.parent == this)
            {
               this.setChildIndex(param1,param2);
            }
            else
            {
               param1.removeFromParent();
               param1.parent = this;
               _loc3_ = int(this._children.length);
               if(param1.sortingOrder != 0)
               {
                  ++this._sortingChildCount;
                  param2 = this.getInsertPosForSortingChild(param1);
               }
               else if(this._sortingChildCount > 0)
               {
                  if(param2 > _loc3_ - this._sortingChildCount)
                  {
                     param2 = _loc3_ - this._sortingChildCount;
                  }
               }
               if(param2 == _loc3_)
               {
                  this._children.push(param1);
               }
               else
               {
                  this._children.splice(param2,0,param1);
               }
               this.childStateChanged(param1);
               if(Boolean(param1.group))
               {
                  param1.group.setBoundsChangedFlag();
               }
               this.setBoundsChangedFlag();
            }
            return param1;
         }
         throw new RangeError("Invalid child index");
      }
      
      private function getInsertPosForSortingChild(param1:GObject) : int
      {
         var _loc3_:int = 0;
         var _loc4_:GObject = null;
         var _loc2_:int = int(this._children.length);
         _loc3_ = 0;
         while(_loc3_ < _loc2_)
         {
            _loc4_ = this._children[_loc3_];
            if(_loc4_ != param1)
            {
               if(param1.sortingOrder < _loc4_.sortingOrder)
               {
                  break;
               }
            }
            _loc3_++;
         }
         return _loc3_;
      }
      
      public function removeChild(param1:GObject, param2:Boolean = false) : GObject
      {
         var _loc3_:int = this._children.indexOf(param1);
         if(_loc3_ != -1)
         {
            this.removeChildAt(_loc3_,param2);
         }
         return param1;
      }
      
      public function removeChildAt(param1:int, param2:Boolean = false) : GObject
      {
         var _loc3_:GObject = null;
         if(param1 >= 0 && param1 < this.numChildren)
         {
            _loc3_ = this._children[param1];
            _loc3_.parent = null;
            if(_loc3_.sortingOrder != 0)
            {
               --this._sortingChildCount;
            }
            this._children.splice(param1,1);
            if(_loc3_.inContainer)
            {
               this._container.removeChild(_loc3_.displayObject);
               if(this._childrenRenderOrder == ChildrenRenderOrder.Arch)
               {
                  GTimers.inst.callLater(this.buildNativeDisplayList);
               }
            }
            if(Boolean(_loc3_.group))
            {
               _loc3_.group.setBoundsChangedFlag();
               _loc3_.group = null;
            }
            if(param2)
            {
               _loc3_.dispose();
            }
            this.setBoundsChangedFlag();
            return _loc3_;
         }
         throw new RangeError("Invalid child index");
      }
      
      public function removeChildren(param1:int = 0, param2:int = -1, param3:Boolean = false) : void
      {
         if(param2 < 0 || param2 >= this.numChildren)
         {
            param2 = this.numChildren - 1;
         }
         var _loc4_:int = param1;
         while(_loc4_ <= param2)
         {
            this.removeChildAt(param1,param3);
            _loc4_++;
         }
      }
      
      public function getChildAt(param1:int) : GObject
      {
         if(param1 >= 0 && param1 < this.numChildren)
         {
            return this._children[param1];
         }
         throw new RangeError("Invalid child index");
      }
      
      public function getChild(param1:String) : GObject
      {
         var _loc2_:int = int(this._children.length);
         var _loc3_:int = 0;
         while(_loc3_ < _loc2_)
         {
            if(this._children[_loc3_].name == param1)
            {
               return this._children[_loc3_];
            }
            _loc3_++;
         }
         return null;
      }
      
      public function getChildByPath(param1:String) : GObject
      {
         var _loc5_:GObject = null;
         var _loc2_:Array = param1.split(".");
         var _loc3_:int = int(_loc2_.length);
         var _loc4_:GComponent = this;
         var _loc6_:int = 0;
         while(_loc6_ < _loc3_)
         {
            _loc5_ = _loc4_.getChild(_loc2_[_loc6_]);
            if(!_loc5_)
            {
               break;
            }
            if(_loc6_ != _loc3_ - 1)
            {
               _loc4_ = _loc5_ as GComponent;
               if(!_loc4_)
               {
                  _loc5_ = null;
                  break;
               }
            }
            _loc6_++;
         }
         return _loc5_;
      }
      
      public function getChildren() : Vector.<GObject>
      {
         return this._children.concat();
      }
      
      public function getVisibleChild(param1:String) : GObject
      {
         var _loc4_:GObject = null;
         var _loc2_:int = int(this._children.length);
         var _loc3_:int = 0;
         while(_loc3_ < _loc2_)
         {
            _loc4_ = this._children[_loc3_];
            if(_loc4_.internalVisible && _loc4_.internalVisible2 && _loc4_.name == param1)
            {
               return _loc4_;
            }
            _loc3_++;
         }
         return null;
      }
      
      public function getChildInGroup(param1:String, param2:GGroup) : GObject
      {
         var _loc5_:GObject = null;
         var _loc3_:int = int(this._children.length);
         var _loc4_:int = 0;
         while(_loc4_ < _loc3_)
         {
            _loc5_ = this._children[_loc4_];
            if(_loc5_.group == param2 && _loc5_.name == param1)
            {
               return _loc5_;
            }
            _loc4_++;
         }
         return null;
      }
      
      public function getChildById(param1:String) : GObject
      {
         var _loc2_:int = int(this._children.length);
         var _loc3_:int = 0;
         while(_loc3_ < _loc2_)
         {
            if(this._children[_loc3_]._id == param1)
            {
               return this._children[_loc3_];
            }
            _loc3_++;
         }
         return null;
      }
      
      public function getChildIndex(param1:GObject) : int
      {
         return this._children.indexOf(param1);
      }
      
      public function setChildIndex(param1:GObject, param2:int) : void
      {
         var _loc3_:int = this._children.indexOf(param1);
         if(_loc3_ == -1)
         {
            throw new ArgumentError("Not a child of this container");
         }
         if(param1.sortingOrder != 0)
         {
            return;
         }
         var _loc4_:int = int(this._children.length);
         if(this._sortingChildCount > 0)
         {
            if(param2 > _loc4_ - this._sortingChildCount - 1)
            {
               param2 = _loc4_ - this._sortingChildCount - 1;
            }
         }
         this._setChildIndex(param1,_loc3_,param2);
      }
      
      public function setChildIndexBefore(param1:GObject, param2:int) : int
      {
         var _loc3_:int = this._children.indexOf(param1);
         if(_loc3_ == -1)
         {
            throw new ArgumentError("Not a child of this container");
         }
         if(param1.sortingOrder != 0)
         {
            return _loc3_;
         }
         var _loc4_:int = int(this._children.length);
         if(this._sortingChildCount > 0)
         {
            if(param2 > _loc4_ - this._sortingChildCount - 1)
            {
               param2 = _loc4_ - this._sortingChildCount - 1;
            }
         }
         if(_loc3_ < param2)
         {
            return this._setChildIndex(param1,_loc3_,param2 - 1);
         }
         return this._setChildIndex(param1,_loc3_,param2);
      }
      
      private function _setChildIndex(param1:GObject, param2:int, param3:int) : int
      {
         var _loc5_:int = 0;
         var _loc6_:GObject = null;
         var _loc7_:int = 0;
         var _loc4_:int = int(this._children.length);
         if(param3 > _loc4_)
         {
            param3 = _loc4_;
         }
         if(param2 == param3)
         {
            return param3;
         }
         this._children.splice(param2,1);
         this._children.splice(param3,0,param1);
         if(param1.inContainer)
         {
            if(this._childrenRenderOrder == ChildrenRenderOrder.Ascent)
            {
               _loc7_ = 0;
               while(_loc7_ < param3)
               {
                  _loc6_ = this._children[_loc7_];
                  if(_loc6_.inContainer)
                  {
                     _loc5_++;
                  }
                  _loc7_++;
               }
               if(_loc5_ == this._container.numChildren)
               {
                  _loc5_--;
               }
               this._container.setChildIndex(param1.displayObject,_loc5_);
            }
            else if(this._childrenRenderOrder == ChildrenRenderOrder.Descent)
            {
               _loc7_ = _loc4_ - 1;
               while(_loc7_ > param3)
               {
                  _loc6_ = this._children[_loc7_];
                  if(_loc6_.inContainer)
                  {
                     _loc5_++;
                  }
                  _loc7_--;
               }
               if(_loc5_ == this._container.numChildren)
               {
                  _loc5_--;
               }
               this._container.setChildIndex(param1.displayObject,_loc5_);
            }
            else
            {
               GTimers.inst.callLater(this.buildNativeDisplayList);
            }
            this.setBoundsChangedFlag();
         }
         return param3;
      }
      
      public function swapChildren(param1:GObject, param2:GObject) : void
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
         var _loc3_:GObject = this._children[param1];
         var _loc4_:GObject = this._children[param2];
         this.setChildIndex(_loc3_,param2);
         this.setChildIndex(_loc4_,param1);
      }
      
      public function sortChildren(param1:Function) : void
      {
         this._children.sort(param1);
         this.buildNativeDisplayList();
         this.setBoundsChangedFlag();
      }
      
      final public function get numChildren() : int
      {
         return this._children.length;
      }
      
      public function isAncestorOf(param1:GObject) : Boolean
      {
         if(param1 == null)
         {
            return false;
         }
         var _loc2_:GComponent = param1.parent;
         while(Boolean(_loc2_))
         {
            if(_loc2_ == this)
            {
               return true;
            }
            _loc2_ = _loc2_.parent;
         }
         return false;
      }
      
      public function addController(param1:Controller) : void
      {
         this._controllers.push(param1);
         param1._parent = this;
         this.applyController(param1);
      }
      
      public function getControllerAt(param1:int) : Controller
      {
         return this._controllers[param1];
      }
      
      public function getController(param1:String) : Controller
      {
         var _loc4_:Controller = null;
         var _loc2_:int = int(this._controllers.length);
         var _loc3_:int = 0;
         while(_loc3_ < _loc2_)
         {
            _loc4_ = this._controllers[_loc3_];
            if(_loc4_.name == param1)
            {
               return _loc4_;
            }
            _loc3_++;
         }
         return null;
      }
      
      public function removeController(param1:Controller) : void
      {
         var _loc3_:GObject = null;
         var _loc2_:int = this._controllers.indexOf(param1);
         if(_loc2_ == -1)
         {
            throw new Error("controller not exists");
         }
         param1._parent = null;
         this._controllers.splice(_loc2_,1);
         for each(_loc3_ in this._children)
         {
            _loc3_.handleControllerChanged(param1);
         }
      }
      
      final public function get controllers() : Vector.<Controller>
      {
         return this._controllers;
      }
      
      internal function childStateChanged(param1:GObject) : void
      {
         var _loc3_:GObject = null;
         var _loc4_:int = 0;
         var _loc5_:int = 0;
         if(this._buildingDisplayList)
         {
            return;
         }
         var _loc2_:int = int(this._children.length);
         if(param1 is GGroup)
         {
            _loc4_ = 0;
            while(_loc4_ < _loc2_)
            {
               _loc3_ = this._children[_loc4_];
               if(_loc3_.group == param1)
               {
                  this.childStateChanged(_loc3_);
               }
               _loc4_++;
            }
            return;
         }
         if(!param1.displayObject)
         {
            return;
         }
         if(param1.internalVisible)
         {
            if(!param1.displayObject.parent)
            {
               if(this._childrenRenderOrder == ChildrenRenderOrder.Ascent)
               {
                  _loc4_ = 0;
                  while(_loc4_ < _loc2_)
                  {
                     _loc3_ = this._children[_loc4_];
                     if(_loc3_ == param1)
                     {
                        break;
                     }
                     if(_loc3_.displayObject != null && _loc3_.displayObject.parent != null)
                     {
                        _loc5_++;
                     }
                     _loc4_++;
                  }
                  this._container.addChildAt(param1.displayObject,_loc5_);
               }
               else if(this._childrenRenderOrder == ChildrenRenderOrder.Descent)
               {
                  _loc4_ = _loc2_ - 1;
                  while(_loc4_ >= 0)
                  {
                     _loc3_ = this._children[_loc4_];
                     if(_loc3_ == param1)
                     {
                        break;
                     }
                     if(_loc3_.displayObject != null && _loc3_.displayObject.parent != null)
                     {
                        _loc5_++;
                     }
                     _loc4_--;
                  }
                  this._container.addChildAt(param1.displayObject,_loc5_);
               }
               else
               {
                  this._container.addChild(param1.displayObject);
                  GTimers.inst.callLater(this.buildNativeDisplayList);
               }
            }
         }
         else if(Boolean(param1.displayObject.parent))
         {
            this._container.removeChild(param1.displayObject);
            if(this._childrenRenderOrder == ChildrenRenderOrder.Arch)
            {
               GTimers.inst.callLater(this.buildNativeDisplayList);
            }
         }
      }
      
      private function buildNativeDisplayList() : void
      {
         var _loc2_:int = 0;
         var _loc3_:GObject = null;
         var _loc4_:int = 0;
         var _loc1_:int = int(this._children.length);
         if(_loc1_ == 0)
         {
            return;
         }
         switch(this._childrenRenderOrder)
         {
            case ChildrenRenderOrder.Ascent:
               _loc2_ = 0;
               while(_loc2_ < _loc1_)
               {
                  _loc3_ = this._children[_loc2_];
                  if(_loc3_.displayObject != null && _loc3_.internalVisible)
                  {
                     this._container.addChild(_loc3_.displayObject);
                  }
                  _loc2_++;
               }
               break;
            case ChildrenRenderOrder.Descent:
               _loc2_ = _loc1_ - 1;
               while(_loc2_ >= 0)
               {
                  _loc3_ = this._children[_loc2_];
                  if(_loc3_.displayObject != null && _loc3_.internalVisible)
                  {
                     this._container.addChild(_loc3_.displayObject);
                  }
                  _loc2_--;
               }
               break;
            case ChildrenRenderOrder.Arch:
               _loc4_ = ToolSet.clamp(this._apexIndex,0,_loc1_);
               _loc2_ = 0;
               while(_loc2_ < _loc4_)
               {
                  _loc3_ = this._children[_loc2_];
                  if(_loc3_.displayObject != null && _loc3_.internalVisible)
                  {
                     this._container.addChild(_loc3_.displayObject);
                  }
                  _loc2_++;
               }
               _loc2_ = _loc1_ - 1;
               while(_loc2_ >= _loc4_)
               {
                  _loc3_ = this._children[_loc2_];
                  if(_loc3_.displayObject != null && _loc3_.internalVisible)
                  {
                     this._container.addChild(_loc3_.displayObject);
                  }
                  _loc2_--;
               }
         }
      }
      
      internal function applyController(param1:Controller) : void
      {
         var _loc2_:GObject = null;
         this._applyingController = param1;
         for each(_loc2_ in this._children)
         {
            _loc2_.handleControllerChanged(param1);
         }
         this._applyingController = null;
         param1.runActions();
      }
      
      internal function applyAllControllers() : void
      {
         var _loc1_:int = int(this._controllers.length);
         var _loc2_:int = 0;
         while(_loc2_ < _loc1_)
         {
            this.applyController(this._controllers[_loc2_]);
            _loc2_++;
         }
      }
      
      internal function adjustRadioGroupDepth(param1:GObject, param2:Controller) : void
      {
         var _loc4_:int = 0;
         var _loc5_:GObject = null;
         var _loc3_:int = int(this._children.length);
         var _loc6_:int = -1;
         var _loc7_:int = -1;
         _loc4_ = 0;
         while(_loc4_ < _loc3_)
         {
            _loc5_ = this._children[_loc4_];
            if(_loc5_ == param1)
            {
               _loc6_ = _loc4_;
            }
            else if(_loc5_ is GButton && GButton(_loc5_).relatedController == param2)
            {
               if(_loc4_ > _loc7_)
               {
                  _loc7_ = _loc4_;
               }
            }
            _loc4_++;
         }
         if(_loc6_ < _loc7_)
         {
            if(this._applyingController != null)
            {
               this._children[_loc7_].handleControllerChanged(this._applyingController);
            }
            this.swapChildrenAt(_loc6_,_loc7_);
         }
      }
      
      public function getTransitionAt(param1:int) : Transition
      {
         return this._transitions[param1];
      }
      
      public function getTransition(param1:String) : Transition
      {
         var _loc4_:Transition = null;
         var _loc2_:int = int(this._transitions.length);
         var _loc3_:int = 0;
         while(_loc3_ < _loc2_)
         {
            _loc4_ = this._transitions[_loc3_];
            if(_loc4_.name == param1)
            {
               return _loc4_;
            }
            _loc3_++;
         }
         return null;
      }
      
      final public function get scrollPane() : ScrollPane
      {
         return this._scrollPane;
      }
      
      public function isChildInView(param1:GObject) : Boolean
      {
         if(this._scrollPane != null)
         {
            return this._scrollPane.isChildInView(param1);
         }
         if(this._container.scrollRect != null)
         {
            return param1.x + param1.width >= 0 && param1.x <= this.width && param1.y + param1.height >= 0 && param1.y <= this.height;
         }
         return true;
      }
      
      public function getFirstChildInView() : int
      {
         var _loc3_:GObject = null;
         var _loc1_:int = int(this._children.length);
         var _loc2_:int = 0;
         while(_loc2_ < _loc1_)
         {
            _loc3_ = this._children[_loc2_];
            if(this.isChildInView(_loc3_))
            {
               return _loc2_;
            }
            _loc2_++;
         }
         return -1;
      }
      
      final public function get opaque() : Boolean
      {
         return this._opaque;
      }
      
      public function set opaque(param1:Boolean) : void
      {
         if(this._opaque != param1)
         {
            this._opaque = param1;
            if(this._opaque)
            {
               this.updateOpaque();
            }
            else
            {
               this._rootContainer.graphics.clear();
            }
            this._rootContainer.mouseEnabled = this.touchable && (this._opaque || this._rootContainer.hitArea != null);
         }
      }
      
      final public function get hitArea() : Sprite
      {
         return this._rootContainer.hitArea;
      }
      
      public function set hitArea(param1:Sprite) : void
      {
         if(this._rootContainer.hitArea != null)
         {
            this._rootContainer.removeChild(this._rootContainer.hitArea);
         }
         if(param1 != null)
         {
            this._rootContainer.hitArea = param1;
            this._rootContainer.addChild(this._rootContainer.hitArea);
            this._rootContainer.mouseChildren = false;
         }
         else
         {
            this._rootContainer.hitArea = null;
            this._rootContainer.mouseChildren = this.touchable;
         }
         this._rootContainer.mouseEnabled = this.touchable && (this._opaque || param1 != null);
      }
      
      internal function handleTouchable(param1:Boolean) : void
      {
         this._rootContainer.mouseEnabled = param1 && (this._opaque || this._rootContainer.hitArea != null);
         this._rootContainer.mouseChildren = param1 && this._rootContainer.hitArea == null;
      }
      
      public function get margin() : Margin
      {
         return this._margin;
      }
      
      public function set margin(param1:Margin) : void
      {
         this._margin.copy(param1);
         if(this._container.scrollRect != null)
         {
            this._container.x = this._margin.left + this._alignOffset.x;
            this._container.y = this._margin.top + this._alignOffset.y;
         }
         this.handleSizeChanged();
      }
      
      public function get childrenRenderOrder() : int
      {
         return this._childrenRenderOrder;
      }
      
      public function set childrenRenderOrder(param1:int) : void
      {
         if(this._childrenRenderOrder != param1)
         {
            this._childrenRenderOrder = param1;
            this.buildNativeDisplayList();
         }
      }
      
      public function get apexIndex() : int
      {
         return this._apexIndex;
      }
      
      public function set apexIndex(param1:int) : void
      {
         if(this._apexIndex != param1)
         {
            this._apexIndex = param1;
            if(this._childrenRenderOrder == ChildrenRenderOrder.Arch)
            {
               this.buildNativeDisplayList();
            }
         }
      }
      
      public function get mask() : DisplayObject
      {
         return this._container.mask;
      }
      
      public function set mask(param1:DisplayObject) : void
      {
         this._container.mask = param1;
      }
      
      public function get selectedIndex() : int
      {
         var _loc1_:Controller = this.getController(UIConfig.defaultController);
         if(Boolean(_loc1_))
         {
            return _loc1_.selectedIndex;
         }
         return -1;
      }
      
      public function set selectedIndex(param1:int) : void
      {
         var _loc2_:Controller = this.getController(UIConfig.defaultController);
         if(Boolean(_loc2_))
         {
            _loc2_.selectedIndex = param1;
         }
      }
      
      public function get selection() : GObject
      {
         var _loc1_:Controller = this.getController(UIConfig.defaultController);
         if(Boolean(_loc1_))
         {
            return this.getChild("item" + _loc1_.selectedIndex);
         }
         return null;
      }
      
      protected function updateOpaque() : void
      {
         var _loc1_:Number = this.width;
         var _loc2_:Number = this.height;
         if(_loc1_ == 0)
         {
            _loc1_ = 1;
         }
         if(_loc2_ == 0)
         {
            _loc2_ = 1;
         }
         var _loc3_:Graphics = this._rootContainer.graphics;
         _loc3_.clear();
         _loc3_.lineStyle(0,0,0);
         _loc3_.beginFill(0,0);
         _loc3_.drawRect(0,0,_loc1_,_loc2_);
         _loc3_.endFill();
      }
      
      protected function updateClipRect() : void
      {
         var _loc1_:Rectangle = this._container.scrollRect;
         var _loc2_:Number = this.width - (this._margin.left + this._margin.right);
         var _loc3_:Number = this.height - (this._margin.top + this._margin.bottom);
         if(_loc2_ <= 0)
         {
            _loc2_ = 0;
         }
         if(_loc3_ <= 0)
         {
            _loc3_ = 0;
         }
         _loc1_.width = _loc2_;
         _loc1_.height = _loc3_;
         this._container.scrollRect = _loc1_;
      }
      
      protected function setupScroll(param1:Margin, param2:int, param3:int, param4:int, param5:String, param6:String, param7:String, param8:String) : void
      {
         if(this._rootContainer == this._container)
         {
            this._container = new Sprite();
            this._rootContainer.addChild(this._container);
         }
         this._scrollPane = new ScrollPane(this,param2,param1,param3,param4,param5,param6,param7,param8);
      }
      
      protected function setupOverflow(param1:int) : void
      {
         if(param1 == OverflowType.Hidden)
         {
            if(this._rootContainer == this._container)
            {
               this._container = new Sprite();
               this._rootContainer.addChild(this._container);
            }
            this._container.scrollRect = new Rectangle();
            this.updateClipRect();
            this._container.x = this._margin.left;
            this._container.y = this._margin.top;
         }
         else if(this._margin.left != 0 || this._margin.top != 0)
         {
            if(this._rootContainer == this._container)
            {
               this._container = new Sprite();
               this._rootContainer.addChild(this._container);
            }
            this._container.x = this._margin.left;
            this._container.y = this._margin.top;
         }
      }
      
      override protected function handleSizeChanged() : void
      {
         if(Boolean(this._scrollPane))
         {
            this._scrollPane.onOwnerSizeChanged();
         }
         if(Boolean(this._container.scrollRect))
         {
            this.updateClipRect();
         }
         if(this._opaque)
         {
            this.updateOpaque();
         }
      }
      
      override protected function handleGrayedChanged() : void
      {
         var _loc1_:Controller = this.getController("grayed");
         if(_loc1_ != null)
         {
            _loc1_.selectedIndex = this.grayed ? 1 : 0;
            return;
         }
         var _loc2_:Boolean = this.grayed;
         var _loc3_:int = int(this._children.length);
         var _loc4_:int = 0;
         while(_loc4_ < _loc3_)
         {
            this._children[_loc4_].grayed = _loc2_;
            _loc4_++;
         }
         super.handleGrayedChanged();
      }
      
      override public function handleControllerChanged(param1:Controller) : void
      {
         super.handleControllerChanged(param1);
         if(this._scrollPane != null)
         {
            this._scrollPane.handleControllerChanged(param1);
         }
      }
      
      public function setBoundsChangedFlag() : void
      {
         if(!this._scrollPane && !this._trackBounds)
         {
            return;
         }
         if(!this._boundsChanged)
         {
            this._boundsChanged = true;
            GTimers.inst.add(0,1,this.__render);
         }
      }
      
      private function __render() : void
      {
         var _loc1_:GObject = null;
         if(this._boundsChanged)
         {
            for each(_loc1_ in this._children)
            {
               _loc1_.ensureSizeCorrect();
            }
            this.updateBounds();
         }
      }
      
      public function ensureBoundsCorrect() : void
      {
         var _loc1_:GObject = null;
         for each(_loc1_ in this._children)
         {
            _loc1_.ensureSizeCorrect();
         }
         if(this._boundsChanged)
         {
            this.updateBounds();
         }
      }
      
      protected function updateBounds() : void
      {
         var _loc1_:int = 0;
         var _loc2_:int = 0;
         var _loc3_:int = 0;
         var _loc4_:int = 0;
         var _loc5_:int = 0;
         var _loc6_:int = 0;
         var _loc7_:int = 0;
         var _loc8_:GObject = null;
         if(this._children.length > 0)
         {
            _loc1_ = int.MAX_VALUE;
            _loc2_ = int.MAX_VALUE;
            _loc5_ = int.MIN_VALUE;
            _loc6_ = int.MIN_VALUE;
            for each(_loc8_ in this._children)
            {
               _loc7_ = _loc8_.x;
               if(_loc7_ < _loc1_)
               {
                  _loc1_ = _loc7_;
               }
               _loc7_ = _loc8_.y;
               if(_loc7_ < _loc2_)
               {
                  _loc2_ = _loc7_;
               }
               _loc7_ = _loc8_.x + _loc8_.actualWidth;
               if(_loc7_ > _loc5_)
               {
                  _loc5_ = _loc7_;
               }
               _loc7_ = _loc8_.y + _loc8_.actualHeight;
               if(_loc7_ > _loc6_)
               {
                  _loc6_ = _loc7_;
               }
            }
            _loc3_ = _loc5_ - _loc1_;
            _loc4_ = _loc6_ - _loc2_;
         }
         else
         {
            _loc1_ = 0;
            _loc2_ = 0;
            _loc3_ = 0;
            _loc4_ = 0;
         }
         this.setBounds(_loc1_,_loc2_,_loc3_,_loc4_);
      }
      
      protected function setBounds(param1:int, param2:int, param3:int, param4:int) : void
      {
         this._boundsChanged = false;
         if(Boolean(this._scrollPane))
         {
            this._scrollPane.setContentSize(Math.round(param1 + param3),Math.round(param2 + param4));
         }
      }
      
      public function get viewWidth() : int
      {
         if(this._scrollPane != null)
         {
            return this._scrollPane.viewWidth;
         }
         return this.width - this._margin.left - this._margin.right;
      }
      
      public function set viewWidth(param1:int) : void
      {
         if(this._scrollPane != null)
         {
            this._scrollPane.viewWidth = param1;
         }
         else
         {
            this.width = param1 + this._margin.left + this._margin.right;
         }
      }
      
      public function get viewHeight() : int
      {
         if(this._scrollPane != null)
         {
            return this._scrollPane.viewHeight;
         }
         return this.height - this._margin.top - this._margin.bottom;
      }
      
      public function set viewHeight(param1:int) : void
      {
         if(this._scrollPane != null)
         {
            this._scrollPane.viewHeight = param1;
         }
         else
         {
            this.height = param1 + this._margin.top + this._margin.bottom;
         }
      }
      
      public function getSnappingPosition(param1:Number, param2:Number, param3:Point = null) : Point
      {
         var _loc6_:GObject = null;
         if(!param3)
         {
            param3 = new Point();
         }
         var _loc4_:int = int(this._children.length);
         if(_loc4_ == 0)
         {
            param3.x = param1;
            param3.y = param2;
            return param3;
         }
         this.ensureBoundsCorrect();
         var _loc5_:GObject = null;
         var _loc7_:int = 0;
         if(param2 != 0)
         {
            while(_loc7_ < _loc4_)
            {
               _loc5_ = this._children[_loc7_];
               if(param2 < _loc5_.y)
               {
                  if(_loc7_ == 0)
                  {
                     param2 = 0;
                     break;
                  }
                  _loc6_ = this._children[_loc7_ - 1];
                  if(param2 < _loc6_.y + _loc6_.height / 2)
                  {
                     param2 = _loc6_.y;
                  }
                  else
                  {
                     param2 = _loc5_.y;
                  }
                  break;
               }
               _loc7_++;
            }
            if(_loc7_ == _loc4_)
            {
               param2 = _loc5_.y;
            }
         }
         if(param1 != 0)
         {
            if(_loc7_ > 0)
            {
               _loc7_--;
            }
            while(_loc7_ < _loc4_)
            {
               _loc5_ = this._children[_loc7_];
               if(param1 < _loc5_.x)
               {
                  if(_loc7_ == 0)
                  {
                     param1 = 0;
                     break;
                  }
                  _loc6_ = this._children[_loc7_ - 1];
                  if(param1 < _loc6_.x + _loc6_.width / 2)
                  {
                     param1 = _loc6_.x;
                  }
                  else
                  {
                     param1 = _loc5_.x;
                  }
                  break;
               }
               _loc7_++;
            }
            if(_loc7_ == _loc4_)
            {
               param1 = _loc5_.x;
            }
         }
         param3.x = param1;
         param3.y = param2;
         return param3;
      }
      
      internal function childSortingOrderChanged(param1:GObject, param2:int, param3:int) : void
      {
         var _loc4_:int = 0;
         var _loc5_:int = 0;
         if(param3 == 0)
         {
            --this._sortingChildCount;
            this.setChildIndex(param1,this._children.length);
         }
         else
         {
            if(param2 == 0)
            {
               ++this._sortingChildCount;
            }
            _loc4_ = this._children.indexOf(param1);
            _loc5_ = this.getInsertPosForSortingChild(param1);
            if(_loc4_ < _loc5_)
            {
               this._setChildIndex(param1,_loc4_,_loc5_ - 1);
            }
            else
            {
               this._setChildIndex(param1,_loc4_,_loc5_);
            }
         }
      }
      
      override public function constructFromResource() : void
      {
         this.constructFromResource2(null,0);
      }
      
      internal function constructFromResource2(param1:Vector.<GObject>, param2:int) : void
      {
         var _loc5_:String = null;
         var _loc6_:Array = null;
         var _loc7_:int = 0;
         var _loc9_:Controller = null;
         var _loc10_:XML = null;
         var _loc11_:GObject = null;
         var _loc12_:Vector.<DisplayListItem> = null;
         var _loc13_:int = 0;
         var _loc14_:int = 0;
         var _loc15_:PackageItem = null;
         var _loc16_:Transition = null;
         var _loc17_:int = 0;
         var _loc18_:int = 0;
         var _loc19_:int = 0;
         var _loc20_:Margin = null;
         var _loc21_:String = null;
         var _loc22_:String = null;
         var _loc23_:String = null;
         var _loc24_:String = null;
         var _loc25_:DisplayListItem = null;
         var _loc26_:PixelHitTestData = null;
         var _loc3_:PackageItem = packageItem.getBranch();
         var _loc4_:XML = _loc3_.owner.getComponentData(_loc3_);
         _underConstruct = true;
         _loc5_ = _loc4_.@size;
         _loc6_ = _loc5_.split(",");
         sourceWidth = int(_loc6_[0]);
         sourceHeight = int(_loc6_[1]);
         initWidth = sourceWidth;
         initHeight = sourceHeight;
         setSize(sourceWidth,sourceHeight);
         _loc5_ = _loc4_.@pivot;
         if(Boolean(_loc5_))
         {
            _loc6_ = _loc5_.split(",");
            _loc5_ = _loc4_.@anchor;
            internalSetPivot(parseFloat(_loc6_[0]),parseFloat(_loc6_[1]),_loc5_ == "true");
         }
         _loc5_ = _loc4_.@restrictSize;
         if(Boolean(_loc5_))
         {
            _loc6_ = _loc5_.split(",");
            minWidth = parseInt(_loc6_[0]);
            maxWidth = parseInt(_loc6_[1]);
            minHeight = parseInt(_loc6_[2]);
            maxHeight = parseInt(_loc6_[3]);
         }
         _loc5_ = _loc4_.@opaque;
         if(_loc5_ != "false")
         {
            this.opaque = true;
         }
         _loc5_ = _loc4_.@overflow;
         if(Boolean(_loc5_))
         {
            _loc7_ = OverflowType.parse(_loc5_);
         }
         else
         {
            _loc7_ = OverflowType.Visible;
         }
         _loc5_ = _loc4_.@margin;
         if(Boolean(_loc5_))
         {
            this._margin.parse(_loc5_);
         }
         if(_loc7_ == OverflowType.Scroll)
         {
            _loc5_ = _loc4_.@scroll;
            if(Boolean(_loc5_))
            {
               _loc17_ = ScrollType.parse(_loc5_);
            }
            else
            {
               _loc17_ = ScrollType.Vertical;
            }
            _loc5_ = _loc4_.@scrollBar;
            if(Boolean(_loc5_))
            {
               _loc18_ = ScrollBarDisplayType.parse(_loc5_);
            }
            else
            {
               _loc18_ = ScrollBarDisplayType.Default;
            }
            _loc19_ = parseInt(_loc4_.@scrollBarFlags);
            _loc20_ = new Margin();
            _loc5_ = _loc4_.@scrollBarMargin;
            if(Boolean(_loc5_))
            {
               _loc20_.parse(_loc5_);
            }
            _loc5_ = _loc4_.@scrollBarRes;
            if(Boolean(_loc5_))
            {
               _loc6_ = _loc5_.split(",");
               _loc21_ = this.transformUrl(_loc6_[0],_loc3_.owner.id);
               _loc22_ = this.transformUrl(_loc6_[1],_loc3_.owner.id);
            }
            _loc5_ = _loc4_.@ptrRes;
            if(Boolean(_loc5_))
            {
               _loc6_ = _loc5_.split(",");
               _loc23_ = this.transformUrl(_loc6_[0],_loc3_.owner.id);
               _loc24_ = this.transformUrl(_loc6_[1],_loc3_.owner.id);
            }
            this.setupScroll(_loc20_,_loc17_,_loc18_,_loc19_,_loc21_,_loc22_,_loc23_,_loc24_);
         }
         else
         {
            this.setupOverflow(_loc7_);
         }
         this._buildingDisplayList = true;
         var _loc8_:XMLList = _loc4_.controller;
         for each(_loc10_ in _loc8_)
         {
            _loc9_ = new Controller();
            this._controllers.push(_loc9_);
            _loc9_._parent = this;
            _loc9_.setup(_loc10_);
         }
         _loc12_ = _loc3_.displayList;
         _loc13_ = int(_loc12_.length);
         _loc14_ = 0;
         while(_loc14_ < _loc13_)
         {
            _loc25_ = _loc12_[_loc14_];
            if(param1 != null)
            {
               _loc11_ = param1[param2 + _loc14_];
            }
            else if(Boolean(_loc25_.packageItem))
            {
               _loc11_ = UIObjectFactory.newObject(_loc25_.packageItem);
               _loc11_.packageItem = _loc25_.packageItem;
               _loc11_.constructFromResource();
            }
            else if(Boolean(_loc25_.desc.@pkg) && _loc25_.desc.@pkg.toString() != "")
            {
               _loc15_ = UIPackage.getItemByURL("ui://" + _loc25_.desc.@pkg.toString() + _loc25_.desc.@src.toString(),_loc3_.owner.name);
               if(_loc15_ == null)
               {
                  _loc11_ = UIObjectFactory.newObject2(_loc25_.type);
               }
               else
               {
                  _loc11_ = UIObjectFactory.newObject(_loc15_);
                  _loc11_.packageItem = _loc15_;
                  _loc11_.constructFromResource();
               }
            }
            else
            {
               _loc11_ = UIObjectFactory.newObject2(_loc25_.type);
            }
            _loc11_._underConstruct = true;
            _loc11_.setup_beforeAdd(_loc25_.desc,_loc3_.owner.id);
            _loc11_.parent = this;
            this._children.push(_loc11_);
            _loc14_++;
         }
         this.relations.setup(_loc4_);
         _loc14_ = 0;
         while(_loc14_ < _loc13_)
         {
            this._children[_loc14_].relations.setup(_loc12_[_loc14_].desc);
            _loc14_++;
         }
         _loc14_ = 0;
         while(_loc14_ < _loc13_)
         {
            _loc11_ = this._children[_loc14_];
            _loc11_.setup_afterAdd(_loc12_[_loc14_].desc,_loc3_.owner.id);
            _loc11_._underConstruct = false;
            _loc14_++;
         }
         _loc5_ = _loc4_.@mask;
         if(Boolean(_loc5_))
         {
            this.mask = this.getChildById(_loc5_).displayObject;
         }
         _loc5_ = _loc4_.@hitTest;
         if(Boolean(_loc5_))
         {
            _loc6_ = _loc5_.split(",");
            if(_loc6_.length == 1)
            {
               _loc11_ = this.getChildById(_loc5_);
               if(Boolean(_loc11_))
               {
                  this.hitArea = Sprite(_loc11_.displayObject);
               }
            }
            else
            {
               _loc26_ = _loc3_.owner.getPixelHitTestData(_loc6_[0]);
               if(_loc26_ != null)
               {
                  this.hitArea = new PixelHitTest(_loc26_,parseInt(_loc6_[1]),parseInt(_loc6_[2])).createHitAreaSprite();
               }
            }
         }
         _loc8_ = _loc4_.transition;
         for each(_loc10_ in _loc8_)
         {
            _loc16_ = new Transition(this);
            this._transitions.push(_loc16_);
            _loc16_.setup(_loc10_);
         }
         if(this._transitions.length > 0)
         {
            this.addEventListener(Event.ADDED_TO_STAGE,this.__addedToStage);
            this.addEventListener(Event.REMOVED_FROM_STAGE,this.__removedFromStage);
         }
         this.applyAllControllers();
         this._buildingDisplayList = false;
         _underConstruct = false;
         this.buildNativeDisplayList();
         this.setBoundsChangedFlag();
         this.constructFromXML(_loc4_,_loc3_.owner.id);
      }
      
      protected function constructFromXML(param1:XML, param2:String) : void
      {
      }
      
      override public function setup_afterAdd(param1:XML, param2:String) : void
      {
         var _loc3_:String = null;
         var _loc5_:XML = null;
         var _loc6_:Array = null;
         var _loc7_:int = 0;
         var _loc8_:Controller = null;
         var _loc9_:String = null;
         var _loc10_:int = 0;
         var _loc11_:String = null;
         var _loc12_:GObject = null;
         super.setup_afterAdd(param1,param2);
         if(Boolean(this.scrollPane))
         {
            _loc3_ = param1.@pageController;
            if(Boolean(_loc3_))
            {
               this.scrollPane.pageController = parent.getController(_loc3_);
            }
         }
         _loc3_ = param1.@controller;
         if(Boolean(_loc3_))
         {
            _loc6_ = _loc3_.split(",");
            _loc7_ = 0;
            while(_loc7_ < _loc6_.length)
            {
               _loc8_ = this.getController(_loc6_[_loc7_]);
               if(Boolean(_loc8_))
               {
                  _loc8_.selectedPageId = _loc6_[_loc7_ + 1];
               }
               _loc7_ += 2;
            }
         }
         var _loc4_:XMLList = param1.property;
         for each(_loc5_ in _loc4_)
         {
            _loc9_ = _loc5_.@target;
            _loc10_ = parseInt(_loc5_.@propertyId);
            _loc11_ = this.transformUrl(_loc5_.@value,param2);
            _loc12_ = this.getChildByPath(_loc9_);
            if(Boolean(_loc12_))
            {
               _loc12_.setProp(_loc10_,_loc11_);
            }
         }
      }
      
      private function __addedToStage(param1:Event) : void
      {
         var _loc2_:int = int(this._transitions.length);
         var _loc3_:int = 0;
         while(_loc3_ < _loc2_)
         {
            this._transitions[_loc3_].onOwnerAddedToStage();
            _loc3_++;
         }
      }
      
      private function __removedFromStage(param1:Event) : void
      {
         var _loc2_:int = int(this._transitions.length);
         var _loc3_:int = 0;
         while(_loc3_ < _loc2_)
         {
            this._transitions[_loc3_].onOwnerRemovedFromStage();
            _loc3_++;
         }
      }
   }
}

