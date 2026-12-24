// LATER: decompiled from the live library_fairygui.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package com.fairygui
{
   internal class RelationItem
   {
      
      private var _owner:GObject;
      
      private var _target:GObject;
      
      private var _defs:Vector.<RelationDef>;
      
      private var _targetX:Number;
      
      private var _targetY:Number;
      
      private var _targetWidth:Number;
      
      private var _targetHeight:Number;
      
      public function RelationItem(param1:GObject)
      {
         super();
         this._owner = param1;
         this._defs = new Vector.<RelationDef>();
      }
      
      final public function get owner() : GObject
      {
         return this._owner;
      }
      
      public function set target(param1:GObject) : void
      {
         if(this._target != param1)
         {
            if(Boolean(this._target))
            {
               this.releaseRefTarget(this._target);
            }
            this._target = param1;
            if(Boolean(this._target))
            {
               this.addRefTarget(this._target);
            }
         }
      }
      
      final public function get target() : GObject
      {
         return this._target;
      }
      
      public function add(param1:int, param2:Boolean) : void
      {
         var _loc3_:RelationDef = null;
         if(param1 == RelationType.Size)
         {
            this.add(RelationType.Width,param2);
            this.add(RelationType.Height,param2);
            return;
         }
         for each(_loc3_ in this._defs)
         {
            if(_loc3_.type == param1)
            {
               return;
            }
         }
         this.internalAdd(param1,param2);
      }
      
      public function internalAdd(param1:int, param2:Boolean) : void
      {
         if(param1 == RelationType.Size)
         {
            this.internalAdd(RelationType.Width,param2);
            this.internalAdd(RelationType.Height,param2);
            return;
         }
         var _loc3_:RelationDef = new RelationDef();
         _loc3_.percent = param2;
         _loc3_.type = param1;
         _loc3_.axis = param1 <= RelationType.Right_Right || param1 == RelationType.Width || param1 >= RelationType.LeftExt_Left && param1 <= RelationType.RightExt_Right ? 0 : 1;
         this._defs.push(_loc3_);
         if(param2 || param1 == RelationType.Left_Center || param1 == RelationType.Center_Center || param1 == RelationType.Right_Center || param1 == RelationType.Top_Middle || param1 == RelationType.Middle_Middle || param1 == RelationType.Bottom_Middle)
         {
            this._owner.pixelSnapping = true;
         }
      }
      
      public function remove(param1:int) : void
      {
         if(param1 == RelationType.Size)
         {
            this.remove(RelationType.Width);
            this.remove(RelationType.Height);
            return;
         }
         var _loc2_:int = int(this._defs.length);
         var _loc3_:int = 0;
         while(_loc3_ < _loc2_)
         {
            if(this._defs[_loc3_].type == param1)
            {
               this._defs.splice(_loc3_,1);
               break;
            }
            _loc3_++;
         }
      }
      
      public function copyFrom(param1:RelationItem) : void
      {
         var _loc2_:RelationDef = null;
         var _loc3_:RelationDef = null;
         this.target = param1.target;
         this._defs.length = 0;
         for each(_loc2_ in param1._defs)
         {
            _loc3_ = new RelationDef();
            _loc3_.copyFrom(_loc2_);
            this._defs.push(_loc3_);
         }
      }
      
      public function dispose() : void
      {
         if(this._target != null)
         {
            this.releaseRefTarget(this._target);
            this._target = null;
         }
      }
      
      final public function get isEmpty() : Boolean
      {
         return this._defs.length == 0;
      }
      
      public function applyOnSelfResized(param1:Number, param2:Number, param3:Boolean) : void
      {
         var _loc8_:RelationDef = null;
         var _loc9_:Transition = null;
         var _loc4_:int = int(this._defs.length);
         if(_loc4_ == 0)
         {
            return;
         }
         var _loc5_:Number = this._owner.x;
         var _loc6_:Number = this._owner.y;
         var _loc7_:int = 0;
         while(_loc7_ < _loc4_)
         {
            _loc8_ = this._defs[_loc7_];
            switch(_loc8_.type)
            {
               case RelationType.Center_Center:
                  this._owner.x -= (0.5 - (param3 ? this._owner.pivotX : 0)) * param1;
                  break;
               case RelationType.Right_Center:
               case RelationType.Right_Left:
               case RelationType.Right_Right:
                  this._owner.x -= (1 - (param3 ? this._owner.pivotX : 0)) * param1;
                  break;
               case RelationType.Middle_Middle:
                  this._owner.y -= (0.5 - (param3 ? this._owner.pivotY : 0)) * param2;
                  break;
               case RelationType.Bottom_Middle:
               case RelationType.Bottom_Top:
               case RelationType.Bottom_Bottom:
                  this._owner.y -= (1 - (param3 ? this._owner.pivotY : 0)) * param2;
            }
            _loc7_++;
         }
         if(_loc5_ != this._owner.x || _loc6_ != this._owner.y)
         {
            _loc5_ = this._owner.x - _loc5_;
            _loc6_ = this._owner.y - _loc6_;
            this._owner.updateGearFromRelations(1,_loc5_,_loc6_);
            if(this._owner.parent != null && this._owner.parent._transitions.length > 0)
            {
               for each(_loc9_ in this._owner.parent._transitions)
               {
                  _loc9_.updateFromRelations(this._owner.id,_loc5_,_loc6_);
               }
            }
         }
      }
      
      private function applyOnXYChanged(param1:RelationDef, param2:Number, param3:Number) : void
      {
         var _loc4_:Number = NaN;
         switch(param1.type)
         {
            case RelationType.Left_Left:
            case RelationType.Left_Center:
            case RelationType.Left_Right:
            case RelationType.Center_Center:
            case RelationType.Right_Left:
            case RelationType.Right_Center:
            case RelationType.Right_Right:
               this._owner.x += param2;
               break;
            case RelationType.Top_Top:
            case RelationType.Top_Middle:
            case RelationType.Top_Bottom:
            case RelationType.Middle_Middle:
            case RelationType.Bottom_Top:
            case RelationType.Bottom_Middle:
            case RelationType.Bottom_Bottom:
               this._owner.y += param3;
               break;
            case RelationType.Width:
            case RelationType.Height:
               break;
            case RelationType.LeftExt_Left:
            case RelationType.LeftExt_Right:
               if(this._owner != this._target.parent)
               {
                  _loc4_ = this._owner.xMin;
                  this._owner.width = this._owner._rawWidth - param2;
                  this._owner.xMin = _loc4_ + param2;
               }
               else
               {
                  this._owner.width = this._owner._rawWidth - param2;
               }
               break;
            case RelationType.RightExt_Left:
            case RelationType.RightExt_Right:
               if(this._owner != this._target.parent)
               {
                  _loc4_ = this._owner.xMin;
                  this._owner.width = this._owner._rawWidth + param2;
                  this._owner.xMin = _loc4_;
               }
               else
               {
                  this._owner.width = this._owner._rawWidth + param2;
               }
               break;
            case RelationType.TopExt_Top:
            case RelationType.TopExt_Bottom:
               if(this._owner != this._target.parent)
               {
                  _loc4_ = this._owner.yMin;
                  this._owner.height = this._owner._rawHeight - param3;
                  this._owner.yMin = _loc4_ + param3;
               }
               else
               {
                  this._owner.height = this._owner._rawHeight - param3;
               }
               break;
            case RelationType.BottomExt_Top:
            case RelationType.BottomExt_Bottom:
               if(this._owner != this._target.parent)
               {
                  _loc4_ = this._owner.yMin;
                  this._owner.height = this._owner._rawHeight + param3;
                  this._owner.yMin = _loc4_;
               }
               else
               {
                  this._owner.height = this._owner._rawHeight + param3;
               }
         }
      }
      
      private function applyOnSizeChanged(param1:RelationDef) : void
      {
         var _loc5_:Number = NaN;
         var _loc6_:Number = NaN;
         var _loc2_:Number = 0;
         var _loc3_:Number = 0;
         var _loc4_:Number = 0;
         if(param1.axis == 0)
         {
            if(this._target != this._owner.parent)
            {
               _loc2_ = this._target.x;
               if(this._target.pivotAsAnchor)
               {
                  _loc3_ = this._target.pivotX;
               }
            }
            if(param1.percent)
            {
               if(this._targetWidth != 0)
               {
                  _loc4_ = this._target._width / this._targetWidth;
               }
            }
            else
            {
               _loc4_ = this._target._width - this._targetWidth;
            }
         }
         else
         {
            if(this._target != this._owner.parent)
            {
               _loc2_ = this._target.y;
               if(this._target.pivotAsAnchor)
               {
                  _loc3_ = this._target.pivotY;
               }
            }
            if(param1.percent)
            {
               if(this._targetHeight != 0)
               {
                  _loc4_ = this._target._height / this._targetHeight;
               }
            }
            else
            {
               _loc4_ = this._target._height - this._targetHeight;
            }
         }
         switch(param1.type)
         {
            case RelationType.Left_Left:
               if(param1.percent)
               {
                  this._owner.xMin = _loc2_ + (this._owner.xMin - _loc2_) * _loc4_;
               }
               else if(_loc3_ != 0)
               {
                  this._owner.x += _loc4_ * -_loc3_;
               }
               break;
            case RelationType.Left_Center:
               if(param1.percent)
               {
                  this._owner.xMin = _loc2_ + (this._owner.xMin - _loc2_) * _loc4_;
               }
               else
               {
                  this._owner.x += _loc4_ * (0.5 - _loc3_);
               }
               break;
            case RelationType.Left_Right:
               if(param1.percent)
               {
                  this._owner.xMin = _loc2_ + (this._owner.xMin - _loc2_) * _loc4_;
               }
               else
               {
                  this._owner.x += _loc4_ * (1 - _loc3_);
               }
               break;
            case RelationType.Center_Center:
               if(param1.percent)
               {
                  this._owner.xMin = _loc2_ + (this._owner.xMin + this._owner._rawWidth * 0.5 - _loc2_) * _loc4_ - this._owner._rawWidth * 0.5;
               }
               else
               {
                  this._owner.x += _loc4_ * (0.5 - _loc3_);
               }
               break;
            case RelationType.Right_Left:
               if(param1.percent)
               {
                  this._owner.xMin = _loc2_ + (this._owner.xMin + this._owner._rawWidth - _loc2_) * _loc4_ - this._owner._rawWidth;
               }
               else if(_loc3_ != 0)
               {
                  this._owner.x += _loc4_ * -_loc3_;
               }
               break;
            case RelationType.Right_Center:
               if(param1.percent)
               {
                  this._owner.xMin = _loc2_ + (this._owner.xMin + this._owner._rawWidth - _loc2_) * _loc4_ - this._owner._rawWidth;
               }
               else
               {
                  this._owner.x += _loc4_ * (0.5 - _loc3_);
               }
               break;
            case RelationType.Right_Right:
               if(param1.percent)
               {
                  this._owner.xMin = _loc2_ + (this._owner.xMin + this._owner._rawWidth - _loc2_) * _loc4_ - this._owner._rawWidth;
               }
               else
               {
                  this._owner.x += _loc4_ * (1 - _loc3_);
               }
               break;
            case RelationType.Top_Top:
               if(param1.percent)
               {
                  this._owner.yMin = _loc2_ + (this._owner.yMin - _loc2_) * _loc4_;
               }
               else if(_loc3_ != 0)
               {
                  this._owner.y += _loc4_ * -_loc3_;
               }
               break;
            case RelationType.Top_Middle:
               if(param1.percent)
               {
                  this._owner.yMin = _loc2_ + (this._owner.yMin - _loc2_) * _loc4_;
               }
               else
               {
                  this._owner.y += _loc4_ * (0.5 - _loc3_);
               }
               break;
            case RelationType.Top_Bottom:
               if(param1.percent)
               {
                  this._owner.yMin = _loc2_ + (this._owner.yMin - _loc2_) * _loc4_;
               }
               else
               {
                  this._owner.y += _loc4_ * (1 - _loc3_);
               }
               break;
            case RelationType.Middle_Middle:
               if(param1.percent)
               {
                  this._owner.yMin = _loc2_ + (this._owner.yMin + this._owner._rawHeight * 0.5 - _loc2_) * _loc4_ - this._owner._rawHeight * 0.5;
               }
               else
               {
                  this._owner.y += _loc4_ * (0.5 - _loc3_);
               }
               break;
            case RelationType.Bottom_Top:
               if(param1.percent)
               {
                  this._owner.yMin = _loc2_ + (this._owner.yMin + this._owner._rawHeight - _loc2_) * _loc4_ - this._owner._rawHeight;
               }
               else if(_loc3_ != 0)
               {
                  this._owner.y += _loc4_ * -_loc3_;
               }
               break;
            case RelationType.Bottom_Middle:
               if(param1.percent)
               {
                  this._owner.yMin = _loc2_ + (this._owner.yMin + this._owner._rawHeight - _loc2_) * _loc4_ - this._owner._rawHeight;
               }
               else
               {
                  this._owner.y += _loc4_ * (0.5 - _loc3_);
               }
               break;
            case RelationType.Bottom_Bottom:
               if(param1.percent)
               {
                  this._owner.yMin = _loc2_ + (this._owner.yMin + this._owner._rawHeight - _loc2_) * _loc4_ - this._owner._rawHeight;
               }
               else
               {
                  this._owner.y += _loc4_ * (1 - _loc3_);
               }
               break;
            case RelationType.Width:
               if(this._owner._underConstruct && this._owner == this._target.parent)
               {
                  _loc5_ = this._owner.sourceWidth - this._target.initWidth;
               }
               else
               {
                  _loc5_ = this._owner._rawWidth - this._targetWidth;
               }
               if(param1.percent)
               {
                  _loc5_ *= _loc4_;
               }
               if(this._target == this._owner.parent)
               {
                  if(this._owner.pivotAsAnchor)
                  {
                     _loc6_ = this._owner.xMin;
                     this._owner.setSize(this._target._width + _loc5_,this._owner._rawHeight,true);
                     this._owner.xMin = _loc6_;
                  }
                  else
                  {
                     this._owner.setSize(this._target._width + _loc5_,this._owner._rawHeight,true);
                  }
               }
               else
               {
                  this._owner.width = this._target._width + _loc5_;
               }
               break;
            case RelationType.Height:
               if(this._owner._underConstruct && this._owner == this._target.parent)
               {
                  _loc5_ = this._owner.sourceHeight - this._target.initHeight;
               }
               else
               {
                  _loc5_ = this._owner._rawHeight - this._targetHeight;
               }
               if(param1.percent)
               {
                  _loc5_ *= _loc4_;
               }
               if(this._target == this._owner.parent)
               {
                  if(this._owner.pivotAsAnchor)
                  {
                     _loc6_ = this._owner.yMin;
                     this._owner.setSize(this._owner._rawWidth,this._target._height + _loc5_,true);
                     this._owner.yMin = _loc6_;
                  }
                  else
                  {
                     this._owner.setSize(this._owner._rawWidth,this._target._height + _loc5_,true);
                  }
               }
               else
               {
                  this._owner.height = this._target._height + _loc5_;
               }
               break;
            case RelationType.LeftExt_Left:
               _loc6_ = this._owner.xMin;
               if(param1.percent)
               {
                  _loc5_ = _loc2_ + (_loc6_ - _loc2_) * _loc4_ - _loc6_;
               }
               else
               {
                  _loc5_ = _loc4_ * -_loc3_;
               }
               this._owner.width = this._owner._rawWidth - _loc5_;
               this._owner.xMin = _loc6_ + _loc5_;
               break;
            case RelationType.LeftExt_Right:
               _loc6_ = this._owner.xMin;
               if(param1.percent)
               {
                  _loc5_ = _loc2_ + (_loc6_ - _loc2_) * _loc4_ - _loc6_;
               }
               else
               {
                  _loc5_ = _loc4_ * (1 - _loc3_);
               }
               this._owner.width = this._owner._rawWidth - _loc5_;
               this._owner.xMin = _loc6_ + _loc5_;
               break;
            case RelationType.RightExt_Left:
               _loc6_ = this._owner.xMin;
               if(param1.percent)
               {
                  _loc5_ = _loc2_ + (_loc6_ + this._owner._rawWidth - _loc2_) * _loc4_ - (_loc6_ + this._owner._rawWidth);
               }
               else
               {
                  _loc5_ = _loc4_ * -_loc3_;
               }
               this._owner.width = this._owner._rawWidth + _loc5_;
               this._owner.xMin = _loc6_;
               break;
            case RelationType.RightExt_Right:
               _loc6_ = this._owner.xMin;
               if(param1.percent)
               {
                  if(this._owner == this._target.parent)
                  {
                     if(this._owner._underConstruct)
                     {
                        this._owner.width = _loc2_ + this._target._width - this._target._width * _loc3_ + (this._owner.sourceWidth - _loc2_ - this._target.initWidth + this._target.initWidth * _loc3_) * _loc4_;
                     }
                     else
                     {
                        this._owner.width = _loc2_ + (this._owner._rawWidth - _loc2_) * _loc4_;
                     }
                  }
                  else
                  {
                     _loc5_ = _loc2_ + (_loc6_ + this._owner._rawWidth - _loc2_) * _loc4_ - (_loc6_ + this._owner._rawWidth);
                     this._owner.width = this._owner._rawWidth + _loc5_;
                     this._owner.xMin = _loc6_;
                  }
               }
               else if(this._owner == this._target.parent)
               {
                  if(this._owner._underConstruct)
                  {
                     this._owner.width = this._owner.sourceWidth + (this._target._width - this._target.initWidth) * (1 - _loc3_);
                  }
                  else
                  {
                     this._owner.width = this._owner._rawWidth + _loc4_ * (1 - _loc3_);
                  }
               }
               else
               {
                  _loc5_ = _loc4_ * (1 - _loc3_);
                  this._owner.width = this._owner._rawWidth + _loc5_;
                  this._owner.xMin = _loc6_;
               }
               break;
            case RelationType.TopExt_Top:
               _loc6_ = this._owner.yMin;
               if(param1.percent)
               {
                  _loc5_ = _loc2_ + (_loc6_ - _loc2_) * _loc4_ - _loc6_;
               }
               else
               {
                  _loc5_ = _loc4_ * -_loc3_;
               }
               this._owner.height = this._owner._rawHeight - _loc5_;
               this._owner.yMin = _loc6_ + _loc5_;
               break;
            case RelationType.TopExt_Bottom:
               _loc6_ = this._owner.yMin;
               if(param1.percent)
               {
                  _loc5_ = _loc2_ + (_loc6_ - _loc2_) * _loc4_ - _loc6_;
               }
               else
               {
                  _loc5_ = _loc4_ * (1 - _loc3_);
               }
               this._owner.height = this._owner._rawHeight - _loc5_;
               this._owner.yMin = _loc6_ + _loc5_;
               break;
            case RelationType.BottomExt_Top:
               _loc6_ = this._owner.yMin;
               if(param1.percent)
               {
                  _loc5_ = _loc2_ + (_loc6_ + this._owner._rawHeight - _loc2_) * _loc4_ - (_loc6_ + this._owner._rawHeight);
               }
               else
               {
                  _loc5_ = _loc4_ * -_loc3_;
               }
               this._owner.height = this._owner._rawHeight + _loc5_;
               this._owner.yMin = _loc6_;
               break;
            case RelationType.BottomExt_Bottom:
               _loc6_ = this._owner.yMin;
               if(param1.percent)
               {
                  if(this._owner == this._target.parent)
                  {
                     if(this._owner._underConstruct)
                     {
                        this._owner.height = _loc2_ + this._target._height - this._target._height * _loc3_ + (this._owner.sourceHeight - _loc2_ - this._target.initHeight + this._target.initHeight * _loc3_) * _loc4_;
                     }
                     else
                     {
                        this._owner.height = _loc2_ + (this._owner._rawHeight - _loc2_) * _loc4_;
                     }
                  }
                  else
                  {
                     _loc5_ = _loc2_ + (_loc6_ + this._owner._rawHeight - _loc2_) * _loc4_ - (_loc6_ + this._owner._rawHeight);
                     this._owner.height = this._owner._rawHeight + _loc5_;
                     this._owner.yMin = _loc6_;
                  }
               }
               else if(this._owner == this._target.parent)
               {
                  if(this._owner._underConstruct)
                  {
                     this._owner.height = this._owner.sourceHeight + (this._target._height - this._target.initHeight) * (1 - _loc3_);
                  }
                  else
                  {
                     this._owner.height = this._owner._rawHeight + _loc4_ * (1 - _loc3_);
                  }
               }
               else
               {
                  _loc5_ = _loc4_ * (1 - _loc3_);
                  this._owner.height = this._owner._rawHeight + _loc5_;
                  this._owner.yMin = _loc6_;
               }
         }
      }
      
      private function addRefTarget(param1:GObject) : void
      {
         if(param1 != this._owner.parent)
         {
            param1.addXYChangeCallback(this.__targetXYChanged);
         }
         param1.addSizeChangeCallback(this.__targetSizeChanged);
         param1.addSizeDelayChangeCallback(this.__targetSizeWillChange);
         this._targetX = this._target.x;
         this._targetY = this._target.y;
         this._targetWidth = this._target._width;
         this._targetHeight = this._target._height;
      }
      
      private function releaseRefTarget(param1:GObject) : void
      {
         param1.removeXYChangeCallback(this.__targetXYChanged);
         param1.removeSizeChangeCallback(this.__targetSizeChanged);
         param1.removeSizeDelayChangeCallback(this.__targetSizeWillChange);
      }
      
      private function __targetXYChanged(param1:GObject) : void
      {
         var _loc6_:RelationDef = null;
         var _loc7_:Transition = null;
         if(this._owner.relations.handling != null || Boolean(this._owner.group != null) && Boolean(this._owner.group._updating))
         {
            this._targetX = this._target.x;
            this._targetY = this._target.y;
            return;
         }
         this._owner.relations.handling = param1;
         var _loc2_:Number = this._owner.x;
         var _loc3_:Number = this._owner.y;
         var _loc4_:Number = this._target.x - this._targetX;
         var _loc5_:Number = this._target.y - this._targetY;
         for each(_loc6_ in this._defs)
         {
            this.applyOnXYChanged(_loc6_,_loc4_,_loc5_);
         }
         this._targetX = this._target.x;
         this._targetY = this._target.y;
         if(_loc2_ != this._owner.x || _loc3_ != this._owner.y)
         {
            _loc2_ = this._owner.x - _loc2_;
            _loc3_ = this._owner.y - _loc3_;
            this._owner.updateGearFromRelations(1,_loc2_,_loc3_);
            if(this._owner.parent != null && this._owner.parent._transitions.length > 0)
            {
               for each(_loc7_ in this._owner.parent._transitions)
               {
                  _loc7_.updateFromRelations(this._owner.id,_loc2_,_loc3_);
               }
            }
         }
         this._owner.relations.handling = null;
      }
      
      private function __targetSizeChanged(param1:GObject) : void
      {
         var _loc6_:RelationDef = null;
         var _loc7_:Transition = null;
         if(this._owner.relations.sizeDirty)
         {
            this._owner.relations.ensureRelationsSizeCorrect();
         }
         if(this._owner.relations.handling != null)
         {
            this._targetWidth = this._target._width;
            this._targetHeight = this._target._height;
            return;
         }
         this._owner.relations.handling = param1;
         var _loc2_:Number = this._owner.x;
         var _loc3_:Number = this._owner.y;
         var _loc4_:Number = this._owner._rawWidth;
         var _loc5_:Number = this._owner._rawHeight;
         for each(_loc6_ in this._defs)
         {
            this.applyOnSizeChanged(_loc6_);
         }
         this._targetWidth = this._target._width;
         this._targetHeight = this._target._height;
         if(_loc2_ != this._owner.x || _loc3_ != this._owner.y)
         {
            _loc2_ = this._owner.x - _loc2_;
            _loc3_ = this._owner.y - _loc3_;
            this._owner.updateGearFromRelations(1,_loc2_,_loc3_);
            if(this._owner.parent != null && this._owner.parent._transitions.length > 0)
            {
               for each(_loc7_ in this._owner.parent._transitions)
               {
                  _loc7_.updateFromRelations(this._owner.id,_loc2_,_loc3_);
               }
            }
         }
         if(_loc4_ != this._owner._rawWidth || _loc5_ != this._owner._rawHeight)
         {
            _loc4_ = this._owner._rawWidth - _loc4_;
            _loc5_ = this._owner._rawHeight - _loc5_;
            this._owner.updateGearFromRelations(2,_loc4_,_loc5_);
         }
         this._owner.relations.handling = null;
      }
      
      private function __targetSizeWillChange(param1:GObject) : void
      {
         this._owner.relations.sizeDirty = true;
      }
   }
}

class RelationDef
{
   
   public var percent:Boolean;
   
   public var type:int;
   
   public var axis:int;
   
   public function RelationDef()
   {
      super();
   }
   
   public function copyFrom(param1:RelationDef) : void
   {
      this.percent = param1.percent;
      this.type = param1.type;
      this.axis = param1.axis;
   }
}
