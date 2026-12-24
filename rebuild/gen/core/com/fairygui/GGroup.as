// LATER: decompiled from the live library_fairygui.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package com.fairygui
{
   import com.fairygui.utils.GTimers;
   
   public class GGroup extends GObject
   {
      
      private var _layout:int;
      
      private var _lineGap:int;
      
      private var _columnGap:int;
      
      private var _excludeInvisibles:Boolean;
      
      private var _autoSizeDisabled:Boolean;
      
      private var _mainGridIndex:int;
      
      private var _mainGridMinSize:Number;
      
      private var _boundsChanged:Boolean;
      
      private var _percentReady:Boolean;
      
      private var _mainChildIndex:int;
      
      private var _totalSize:Number;
      
      private var _numChildren:int;
      
      internal var _updating:int;
      
      public function GGroup()
      {
         super();
         this._mainGridIndex = -1;
         this._mainGridMinSize = 50;
         this._totalSize = 0;
         this._numChildren = 0;
      }
      
      override public function dispose() : void
      {
         this._boundsChanged = false;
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
            this.setBoundsChangedFlag();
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
            this.setBoundsChangedFlag(true);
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
            this.setBoundsChangedFlag(true);
         }
      }
      
      public function get excludeInvisibles() : Boolean
      {
         return this._excludeInvisibles;
      }
      
      public function set excludeInvisibles(param1:Boolean) : void
      {
         if(this._excludeInvisibles != param1)
         {
            this._excludeInvisibles = param1;
            this.setBoundsChangedFlag();
         }
      }
      
      public function get autoSizeDisabled() : Boolean
      {
         return this._autoSizeDisabled;
      }
      
      public function set autoSizeDisabled(param1:Boolean) : void
      {
         this._autoSizeDisabled = param1;
      }
      
      public function get mainGridMinSize() : Number
      {
         return this._mainGridMinSize;
      }
      
      public function set mainGridMinSize(param1:Number) : void
      {
         if(this._mainGridMinSize != param1)
         {
            this._mainGridMinSize = param1;
            this.setBoundsChangedFlag();
         }
      }
      
      public function get mainGridIndex() : int
      {
         return this._mainGridIndex;
      }
      
      public function set mainGridIndex(param1:int) : void
      {
         if(this._mainGridIndex != param1)
         {
            this._mainGridIndex = param1;
            this.setBoundsChangedFlag();
         }
      }
      
      public function setBoundsChangedFlag(param1:Boolean = false) : void
      {
         if(this._updating == 0 && parent != null)
         {
            if(!param1)
            {
               this._percentReady = false;
            }
            if(!this._boundsChanged)
            {
               this._boundsChanged = true;
               if(this._layout != 0)
               {
                  GTimers.inst.callLater(this.ensureBoundsCorrect);
               }
            }
         }
      }
      
      override public function ensureSizeCorrect() : void
      {
         if(parent == null || !this._boundsChanged || this._layout == 0)
         {
            return;
         }
         this._boundsChanged = false;
         if(this._autoSizeDisabled)
         {
            this.resizeChildren(0,0);
         }
         else
         {
            this.handleLayout();
            this.updateBounds();
         }
      }
      
      public function ensureBoundsCorrect() : void
      {
         if(parent == null || !this._boundsChanged)
         {
            return;
         }
         this._boundsChanged = false;
         if(this._layout == 0)
         {
            this.updateBounds();
         }
         else if(this._autoSizeDisabled)
         {
            this.resizeChildren(0,0);
         }
         else
         {
            this.handleLayout();
            this.updateBounds();
         }
      }
      
      private function updateBounds() : void
      {
         var _loc2_:int = 0;
         var _loc3_:GObject = null;
         var _loc8_:int = 0;
         var _loc1_:int = _parent.numChildren;
         var _loc4_:int = int.MAX_VALUE;
         var _loc5_:int = int.MAX_VALUE;
         var _loc6_:int = int.MIN_VALUE;
         var _loc7_:int = int.MIN_VALUE;
         var _loc9_:int = 0;
         _loc2_ = 0;
         while(_loc2_ < _loc1_)
         {
            _loc3_ = _parent.getChildAt(_loc2_);
            if(!(_loc3_.group != this || this._excludeInvisibles && !_loc3_.internalVisible3))
            {
               _loc9_++;
               _loc8_ = _loc3_.xMin;
               if(_loc8_ < _loc4_)
               {
                  _loc4_ = _loc8_;
               }
               _loc8_ = _loc3_.yMin;
               if(_loc8_ < _loc5_)
               {
                  _loc5_ = _loc8_;
               }
               _loc8_ = _loc3_.xMin + _loc3_.width;
               if(_loc8_ > _loc6_)
               {
                  _loc6_ = _loc8_;
               }
               _loc8_ = _loc3_.yMin + _loc3_.height;
               if(_loc8_ > _loc7_)
               {
                  _loc7_ = _loc8_;
               }
            }
            _loc2_++;
         }
         var _loc10_:Number = 0;
         var _loc11_:Number = 0;
         if(_loc9_ > 0)
         {
            this._updating |= 1;
            setXY(_loc4_,_loc5_);
            this._updating &= 2;
            _loc10_ = _loc6_ - _loc4_;
            _loc11_ = _loc7_ - _loc5_;
         }
         if((this._updating & 2) == 0)
         {
            this._updating |= 2;
            setSize(_loc10_,_loc11_);
            this._updating &= 1;
         }
         else
         {
            this._updating &= 1;
            this.resizeChildren(_width - _loc10_,_height - _loc11_);
         }
      }
      
      private function handleLayout() : void
      {
         var _loc1_:GObject = null;
         var _loc2_:int = 0;
         var _loc3_:int = 0;
         var _loc4_:Number = NaN;
         var _loc5_:Number = NaN;
         this._updating |= 1;
         if(this._layout == 1)
         {
            _loc4_ = this.x;
            _loc3_ = parent.numChildren;
            _loc2_ = 0;
            while(_loc2_ < _loc3_)
            {
               _loc1_ = parent.getChildAt(_loc2_);
               if(_loc1_.group == this)
               {
                  if(!(this._excludeInvisibles && !_loc1_.internalVisible3))
                  {
                     _loc1_.xMin = _loc4_;
                     if(_loc1_.width != 0)
                     {
                        _loc4_ += _loc1_.width + this._columnGap;
                     }
                  }
               }
               _loc2_++;
            }
         }
         else if(this._layout == 2)
         {
            _loc5_ = this.y;
            _loc3_ = parent.numChildren;
            _loc2_ = 0;
            while(_loc2_ < _loc3_)
            {
               _loc1_ = parent.getChildAt(_loc2_);
               if(_loc1_.group == this)
               {
                  if(!(this._excludeInvisibles && !_loc1_.internalVisible3))
                  {
                     _loc1_.yMin = _loc5_;
                     if(_loc1_.height != 0)
                     {
                        _loc5_ += _loc1_.height + this._lineGap;
                     }
                  }
               }
               _loc2_++;
            }
         }
         this._updating &= 2;
      }
      
      internal function moveChildren(param1:Number, param2:Number) : void
      {
         var _loc4_:int = 0;
         var _loc5_:GObject = null;
         if((this._updating & 1) != 0 || parent == null)
         {
            return;
         }
         this._updating |= 1;
         var _loc3_:int = parent.numChildren;
         _loc4_ = 0;
         while(_loc4_ < _loc3_)
         {
            _loc5_ = parent.getChildAt(_loc4_);
            if(_loc5_.group == this)
            {
               _loc5_.setXY(_loc5_.x + param1,_loc5_.y + param2);
            }
            _loc4_++;
         }
         this._updating &= 2;
      }
      
      internal function resizeChildren(param1:Number, param2:Number) : void
      {
         var _loc4_:int = 0;
         var _loc5_:GObject = null;
         var _loc9_:int = 0;
         var _loc10_:Number = NaN;
         var _loc11_:Number = NaN;
         if(this._layout == 0 || (this._updating & 2) != 0 || parent == null)
         {
            return;
         }
         this._updating |= 2;
         if(this._boundsChanged)
         {
            this._boundsChanged = false;
            if(!this._autoSizeDisabled)
            {
               this.updateBounds();
               return;
            }
         }
         var _loc3_:int = parent.numChildren;
         if(!this._percentReady)
         {
            this._percentReady = true;
            this._numChildren = 0;
            this._totalSize = 0;
            this._mainChildIndex = -1;
            _loc9_ = 0;
            _loc4_ = 0;
            while(_loc4_ < _loc3_)
            {
               _loc5_ = _parent.getChildAt(_loc4_);
               if(_loc5_.group == this)
               {
                  if(!this._excludeInvisibles || _loc5_.internalVisible3)
                  {
                     if(_loc9_ == this._mainGridIndex)
                     {
                        this._mainChildIndex = _loc4_;
                     }
                     ++this._numChildren;
                     if(this._layout == 1)
                     {
                        this._totalSize += _loc5_.width;
                     }
                     else
                     {
                        this._totalSize += _loc5_.height;
                     }
                  }
                  _loc9_++;
               }
               _loc4_++;
            }
            if(this._mainChildIndex != -1)
            {
               if(this._layout == 1)
               {
                  _loc5_ = parent.getChildAt(this._mainChildIndex);
                  this._totalSize += this._mainGridMinSize - _loc5_.width;
                  _loc5_._sizePercentInGroup = this._mainGridMinSize / this._totalSize;
               }
               else
               {
                  _loc5_ = parent.getChildAt(this._mainChildIndex);
                  this._totalSize += this._mainGridMinSize - _loc5_.height;
                  _loc5_._sizePercentInGroup = this._mainGridMinSize / this._totalSize;
               }
            }
            _loc4_ = 0;
            while(_loc4_ < _loc3_)
            {
               _loc5_ = parent.getChildAt(_loc4_);
               if(_loc5_.group == this)
               {
                  if(_loc4_ != this._mainChildIndex)
                  {
                     if(this._totalSize > 0)
                     {
                        _loc5_._sizePercentInGroup = (this._layout == 1 ? _loc5_.width : _loc5_.height) / this._totalSize;
                     }
                     else
                     {
                        _loc5_._sizePercentInGroup = 0;
                     }
                  }
               }
               _loc4_++;
            }
         }
         var _loc6_:Number = 0;
         var _loc7_:Number = 1;
         var _loc8_:Boolean = false;
         if(this._layout == 1)
         {
            _loc6_ = this.width - (this._numChildren - 1) * this._columnGap;
            if(this._mainChildIndex != -1 && _loc6_ >= this._totalSize)
            {
               _loc5_ = parent.getChildAt(this._mainChildIndex);
               _loc5_.setSize(_loc6_ - (this._totalSize - this._mainGridMinSize),_loc5_._rawHeight + param2,true);
               _loc6_ -= _loc5_.width;
               _loc7_ -= _loc5_._sizePercentInGroup;
               _loc8_ = true;
            }
            _loc10_ = this.x;
            _loc4_ = 0;
            while(_loc4_ < _loc3_)
            {
               _loc5_ = parent.getChildAt(_loc4_);
               if(_loc5_.group == this)
               {
                  if(this._excludeInvisibles && !_loc5_.internalVisible3)
                  {
                     _loc5_.setSize(_loc5_._rawWidth,_loc5_._rawHeight + param2,true);
                  }
                  else
                  {
                     if(!_loc8_ || _loc4_ != this._mainChildIndex)
                     {
                        _loc5_.setSize(Math.round(_loc5_._sizePercentInGroup / _loc7_ * _loc6_),_loc5_._rawHeight + param2,true);
                        _loc7_ -= _loc5_._sizePercentInGroup;
                        _loc6_ -= _loc5_.width;
                     }
                     _loc5_.xMin = _loc10_;
                     if(_loc5_.width != 0)
                     {
                        _loc10_ += _loc5_.width + this._columnGap;
                     }
                  }
               }
               _loc4_++;
            }
         }
         else
         {
            _loc6_ = this.height - (this._numChildren - 1) * this._lineGap;
            if(this._mainChildIndex != -1 && _loc6_ >= this._totalSize)
            {
               _loc5_ = parent.getChildAt(this._mainChildIndex);
               _loc5_.setSize(_loc5_._rawWidth + param1,_loc6_ - (this._totalSize - this._mainGridMinSize),true);
               _loc6_ -= _loc5_.height;
               _loc7_ -= _loc5_._sizePercentInGroup;
               _loc8_ = true;
            }
            _loc11_ = this.y;
            _loc4_ = 0;
            while(_loc4_ < _loc3_)
            {
               _loc5_ = parent.getChildAt(_loc4_);
               if(_loc5_.group == this)
               {
                  if(this._excludeInvisibles && !_loc5_.internalVisible3)
                  {
                     _loc5_.setSize(_loc5_._rawWidth + param1,_loc5_._rawHeight,true);
                  }
                  else
                  {
                     if(!_loc8_ || _loc4_ != this._mainChildIndex)
                     {
                        _loc5_.setSize(_loc5_._rawWidth + param1,Math.round(_loc5_._sizePercentInGroup / _loc7_ * _loc6_),true);
                        _loc7_ -= _loc5_._sizePercentInGroup;
                        _loc6_ -= _loc5_.height;
                     }
                     _loc5_.yMin = _loc11_;
                     if(_loc5_.height != 0)
                     {
                        _loc11_ += _loc5_.height + this._lineGap;
                     }
                  }
               }
               _loc4_++;
            }
         }
         this._updating &= 1;
      }
      
      override protected function handleAlphaChanged() : void
      {
         var _loc3_:GObject = null;
         if(this._underConstruct)
         {
            return;
         }
         var _loc1_:int = _parent.numChildren;
         var _loc2_:int = 0;
         while(_loc2_ < _loc1_)
         {
            _loc3_ = _parent.getChildAt(_loc2_);
            if(_loc3_.group == this)
            {
               _loc3_.alpha = this.alpha;
            }
            _loc2_++;
         }
      }
      
      override internal function handleVisibleChanged() : void
      {
         var _loc3_:GObject = null;
         if(!this._parent)
         {
            return;
         }
         var _loc1_:int = _parent.numChildren;
         var _loc2_:int = 0;
         while(_loc2_ < _loc1_)
         {
            _loc3_ = _parent.getChildAt(_loc2_);
            if(_loc3_.group == this)
            {
               _loc3_.handleVisibleChanged();
            }
            _loc2_++;
         }
      }
      
      override public function setup_beforeAdd(param1:XML, param2:String) : void
      {
         var _loc3_:String = null;
         super.setup_beforeAdd(param1,param2);
         _loc3_ = param1.@layout;
         if(_loc3_ != null)
         {
            this._layout = GroupLayoutType.parse(_loc3_);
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
            this._excludeInvisibles = param1.@excludeInvisibles == "true";
            this._autoSizeDisabled = param1.@autoSizeDisabled == "true";
            _loc3_ = param1.@mainGridIndex;
            if(Boolean(_loc3_))
            {
               this._mainGridIndex = parseInt(_loc3_);
            }
         }
      }
      
      override public function setup_afterAdd(param1:XML, param2:String) : void
      {
         super.setup_afterAdd(param1,param2);
         if(!this.visible)
         {
            this.handleVisibleChanged();
         }
      }
   }
}

