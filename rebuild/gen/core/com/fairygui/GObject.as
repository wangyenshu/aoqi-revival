// LATER: decompiled from the live library_fairygui.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package com.fairygui
{
   import com.fairygui.event.DragEvent;
   import com.fairygui.event.GTouchEvent;
   import com.fairygui.event.IBubbleEvent;
   import com.fairygui.gears.GearBase;
   import com.fairygui.gears.GearDisplay;
   import com.fairygui.gears.GearDisplay2;
   import com.fairygui.gears.GearLook;
   import com.fairygui.gears.GearSize;
   import com.fairygui.gears.GearXY;
   import com.fairygui.utils.ColorMatrix;
   import com.fairygui.utils.GTimers;
   import com.fairygui.utils.SimpleDispatcher;
   import com.fairygui.utils.ToolSet;
   import flash.display.DisplayObject;
   import flash.display.DisplayObjectContainer;
   import flash.display.InteractiveObject;
   import flash.display.Stage;
   import flash.events.Event;
   import flash.events.EventDispatcher;
   import flash.events.MouseEvent;
   import flash.events.TouchEvent;
   import flash.filters.ColorMatrixFilter;
   import flash.geom.Matrix;
   import flash.geom.Point;
   import flash.geom.Rectangle;
   import flash.text.TextField;
   import flash.text.TextFieldType;
   import flash.ui.Mouse;
   import flash.utils.Dictionary;
   import flash.utils.getDefinitionByName;
   import flash.utils.getTimer;
   
   [Event(name="clickGTouch",type="com.fairygui.event.GTouchEvent")]
   [Event(name="dragGTouch",type="com.fairygui.event.GTouchEvent")]
   [Event(name="endGTouch",type="com.fairygui.event.GTouchEvent")]
   [Event(name="beginGTouch",type="com.fairygui.event.GTouchEvent")]
   [Event(name="dragMoving",type="com.fairygui.event.DragEvent")]
   [Event(name="endDrag",type="com.fairygui.event.DragEvent")]
   [Event(name="startDrag",type="com.fairygui.event.DragEvent")]
   public class GObject extends EventDispatcher
   {
      
      public static var draggingObject:GObject;
      
      internal static var _gInstanceCounter:uint;
      
      private static var sUpdateInDragging:Boolean;
      
      internal static const XY_CHANGED:int = 1;
      
      internal static const SIZE_CHANGED:int = 2;
      
      internal static const SIZE_DELAY_CHANGE:int = 3;
      
      internal static const MAX_GEAR_INDEX:int = 9;
      
      private static var _ownerMap:Dictionary = new Dictionary(true);
      
      private static const MTOUCH_EVENTS:Array = [GTouchEvent.BEGIN,GTouchEvent.DRAG,GTouchEvent.END,GTouchEvent.CLICK];
      
      private static var sGlobalDragStart:Point = new Point();
      
      private static var sGlobalRect:Rectangle = new Rectangle();
      
      private static var sHelperPoint:Point = new Point();
      
      private static var sDragHelperRect:Rectangle = new Rectangle();
      
      public var packageItem:PackageItem;
      
      public var sourceWidth:Number = 0;
      
      public var sourceHeight:Number = 0;
      
      public var initWidth:Number = 0;
      
      public var initHeight:Number = 0;
      
      public var minWidth:Number = 0;
      
      public var minHeight:Number = 0;
      
      public var maxWidth:Number = 0;
      
      public var maxHeight:Number = 0;
      
      private var _x:Number = 0;
      
      private var _y:Number = 0;
      
      private var _alpha:Number = 1;
      
      private var _rotation:Number = 0;
      
      private var _visible:Boolean = true;
      
      private var _touchable:Boolean = true;
      
      private var _grayed:Boolean;
      
      private var _draggable:Boolean;
      
      private var _pivotX:Number = 0;
      
      private var _pivotY:Number = 0;
      
      protected var _scaleX:Number = 1;
      
      protected var _scaleY:Number = 1;
      
      protected var _yOffset:int;
      
      protected var _displayObject:DisplayObject;
      
      private var _skewX:Number = 0;
      
      private var _skewY:Number = 0;
      
      private var _pivotAsAnchor:Boolean;
      
      private var _pivotOffsetX:Number = 0;
      
      private var _pivotOffsetY:Number = 0;
      
      private var _sortingOrder:int;
      
      private var _internalVisible:Boolean = true;
      
      private var _handlingController:Boolean;
      
      private var _focusable:Boolean;
      
      private var _tooltips:String;
      
      private var _pixelSnapping:Boolean;
      
      private var _data:Object;
      
      private var _relations:Relations;
      
      private var _group:GGroup;
      
      private var _gears:Vector.<GearBase>;
      
      private var _dragBounds:Rectangle;
      
      private var _currentDownTarget:Object;
      
      internal var _parent:GComponent;
      
      internal var _dispatcher:SimpleDispatcher;
      
      internal var _width:Number = 0;
      
      internal var _height:Number = 0;
      
      internal var _rawWidth:Number = 0;
      
      internal var _rawHeight:Number = 0;
      
      internal var _id:String;
      
      internal var _name:String;
      
      internal var _underConstruct:Boolean;
      
      internal var _sizePercentInGroup:Number;
      
      internal var _treeNode:GTreeNode;
      
      public var _gearLocked:Boolean;
      
      private var _currentEventTarget:*;
      
      private var _touchPointId:int;
      
      private var _lastClick:int;
      
      private var _buttonStatus:int;
      
      private var _touchDownPoint:Point;
      
      public function GObject(param1:DisplayObject = null)
      {
         super();
         this._id = "_n" + _gInstanceCounter++;
         this._name = "";
         if(Boolean(param1))
         {
            this._x = param1.x;
            this._y = param1.y;
            this._alpha = param1.alpha;
            this._rotation = param1.rotation;
            this._visible = param1.visible;
            this._scaleX = param1.scaleX;
            this._scaleY = param1.scaleY;
            this._width = param1.width;
            this._height = param1.height;
         }
         this.createDisplayObject(param1);
         this._relations = new Relations(this);
         this._dispatcher = new SimpleDispatcher();
         this._gears = new Vector.<GearBase>(MAX_GEAR_INDEX + 1,true);
      }
      
      public static function castEventTarget(param1:Event) : *
      {
         var _loc2_:* = param1.target;
         if(_loc2_ is GObject)
         {
            return _loc2_._currentEventTarget;
         }
         return _loc2_;
      }
      
      public static function cast(param1:DisplayObject) : GObject
      {
         return _ownerMap[param1];
      }
      
      final public function get id() : String
      {
         return this._id;
      }
      
      final public function get name() : String
      {
         return this._name;
      }
      
      final public function set name(param1:String) : void
      {
         this._name = param1;
      }
      
      final public function set data(param1:Object) : void
      {
         this._data = param1;
      }
      
      final public function get data() : Object
      {
         return this._data;
      }
      
      final public function get x() : Number
      {
         return this._x;
      }
      
      final public function set x(param1:Number) : void
      {
         this.setXY(param1,this._y);
      }
      
      final public function get y() : Number
      {
         return this._y;
      }
      
      final public function set y(param1:Number) : void
      {
         this.setXY(this._x,param1);
      }
      
      final public function setXY(param1:Number, param2:Number) : void
      {
         var _loc3_:Number = NaN;
         var _loc4_:Number = NaN;
         if(this._x != param1 || this._y != param2)
         {
            _loc3_ = param1 - this._x;
            _loc4_ = param2 - this._y;
            this._x = param1;
            this._y = param2;
            this.handlePositionChanged();
            if(this is GGroup)
            {
               GGroup(this).moveChildren(_loc3_,_loc4_);
            }
            this.updateGear(1);
            if(this.parent != null && !(this.parent is GList))
            {
               this._parent.setBoundsChangedFlag();
               if(this._group != null)
               {
                  this._group.setBoundsChangedFlag(true);
               }
               this._dispatcher.dispatch(this,XY_CHANGED);
            }
            if(draggingObject == this && !sUpdateInDragging)
            {
               this.localToGlobalRect(0,0,this.width,this.height,sGlobalRect);
            }
         }
      }
      
      final public function get xMin() : Number
      {
         return this._pivotAsAnchor ? this._x - this._width * this._pivotX : this._x;
      }
      
      final public function set xMin(param1:Number) : void
      {
         if(this._pivotAsAnchor)
         {
            this.setXY(param1 + this._width * this._pivotX,this._y);
         }
         else
         {
            this.setXY(param1,this._y);
         }
      }
      
      final public function get yMin() : Number
      {
         return this._pivotAsAnchor ? this._y - this._height * this._pivotY : this._y;
      }
      
      final public function set yMin(param1:Number) : void
      {
         if(this._pivotAsAnchor)
         {
            this.setXY(this._x,param1 + this._height * this._pivotY);
         }
         else
         {
            this.setXY(this._x,param1);
         }
      }
      
      public function get pixelSnapping() : Boolean
      {
         return this._pixelSnapping;
      }
      
      public function set pixelSnapping(param1:Boolean) : void
      {
         if(this._pixelSnapping != param1)
         {
            this._pixelSnapping = param1;
            this.handlePositionChanged();
         }
      }
      
      public function center(param1:Boolean = false) : void
      {
         var _loc2_:GComponent = null;
         if(this.parent != null)
         {
            _loc2_ = this.parent;
         }
         else
         {
            _loc2_ = this.root;
         }
         this.setXY(int((_loc2_.width - this.width) / 2),int((_loc2_.height - this.height) / 2));
         if(param1)
         {
            this.addRelation(_loc2_,RelationType.Center_Center);
            this.addRelation(_loc2_,RelationType.Middle_Middle);
         }
      }
      
      final public function get width() : Number
      {
         if(!this._underConstruct)
         {
            this.ensureSizeCorrect();
            if(this._relations.sizeDirty)
            {
               this._relations.ensureRelationsSizeCorrect();
            }
         }
         return this._width;
      }
      
      final public function set width(param1:Number) : void
      {
         this.setSize(param1,this._rawHeight);
      }
      
      final public function get height() : Number
      {
         if(!this._underConstruct)
         {
            this.ensureSizeCorrect();
            if(this._relations.sizeDirty)
            {
               this._relations.ensureRelationsSizeCorrect();
            }
         }
         return this._height;
      }
      
      final public function set height(param1:Number) : void
      {
         this.setSize(this._rawWidth,param1);
      }
      
      public function setSize(param1:Number, param2:Number, param3:Boolean = false) : void
      {
         var _loc4_:Number = NaN;
         var _loc5_:Number = NaN;
         if(this._rawWidth != param1 || this._rawHeight != param2)
         {
            this._rawWidth = param1;
            this._rawHeight = param2;
            if(param1 < this.minWidth)
            {
               param1 = this.minWidth;
            }
            if(param2 < this.minHeight)
            {
               param2 = this.minHeight;
            }
            if(this.maxWidth > 0 && param1 > this.maxWidth)
            {
               param1 = this.maxWidth;
            }
            if(this.maxHeight > 0 && param2 > this.maxHeight)
            {
               param2 = this.maxHeight;
            }
            _loc4_ = param1 - this._width;
            _loc5_ = param2 - this._height;
            this._width = param1;
            this._height = param2;
            this.handleSizeChanged();
            if(this._pivotX != 0 || this._pivotY != 0)
            {
               if(!this._pivotAsAnchor)
               {
                  if(!param3)
                  {
                     this.setXY(this.x - this._pivotX * _loc4_,this.y - this._pivotY * _loc5_);
                  }
                  this.updatePivotOffset();
               }
               else
               {
                  this.applyPivot();
               }
            }
            if(this is GGroup)
            {
               GGroup(this).resizeChildren(_loc4_,_loc5_);
            }
            this.updateGear(2);
            if(Boolean(this._parent))
            {
               this._parent.setBoundsChangedFlag();
               this._relations.onOwnerSizeChanged(_loc4_,_loc5_,this._pivotAsAnchor || !param3);
               if(this._group != null)
               {
                  this._group.setBoundsChangedFlag();
               }
            }
            this._dispatcher.dispatch(this,SIZE_CHANGED);
         }
      }
      
      public function ensureSizeCorrect() : void
      {
      }
      
      final public function get actualWidth() : Number
      {
         return this.width * this._scaleX;
      }
      
      final public function get actualHeight() : Number
      {
         return this.height * this._scaleY;
      }
      
      final public function get scaleX() : Number
      {
         return this._scaleX;
      }
      
      final public function set scaleX(param1:Number) : void
      {
         this.setScale(param1,this._scaleY);
      }
      
      final public function get scaleY() : Number
      {
         return this._scaleY;
      }
      
      final public function set scaleY(param1:Number) : void
      {
         this.setScale(this._scaleX,param1);
      }
      
      final public function setScale(param1:Number, param2:Number) : void
      {
         if(this._scaleX != param1 || this._scaleY != param2)
         {
            this._scaleX = param1;
            this._scaleY = param2;
            this.handleScaleChanged();
            this.applyPivot();
            this.updateGear(2);
         }
      }
      
      public function get skewX() : Number
      {
         return this._skewX;
      }
      
      public function set skewX(param1:Number) : *
      {
         this.setSkew(param1,this._skewY);
      }
      
      public function get skewY() : Number
      {
         return this._skewY;
      }
      
      public function set skewY(param1:Number) : *
      {
         this.setSkew(this._skewX,param1);
      }
      
      public function setSkew(param1:Number, param2:Number) : void
      {
         var _loc3_:Matrix = null;
         if(this._skewX != param1 || this._skewY != param2)
         {
            this._skewX = param1;
            this._skewY = param2;
            if(Boolean(this._displayObject))
            {
               _loc3_ = this.displayObject.transform.matrix;
               _loc3_.a = Math.cos(param2 / 180 * Math.PI);
               _loc3_.b = Math.sin(param2 / 180 * Math.PI);
               _loc3_.c = -Math.sin(param1 / 180 * Math.PI);
               _loc3_.d = Math.cos(param1 / 180 * Math.PI);
               this.displayObject.transform.matrix = _loc3_;
               this.applyPivot();
            }
         }
      }
      
      final public function get pivotX() : Number
      {
         return this._pivotX;
      }
      
      final public function set pivotX(param1:Number) : void
      {
         this.setPivot(param1,this._pivotY);
      }
      
      final public function get pivotY() : Number
      {
         return this._pivotY;
      }
      
      final public function set pivotY(param1:Number) : void
      {
         this.setPivot(this._pivotX,param1);
      }
      
      final public function setPivot(param1:Number, param2:Number, param3:Boolean = false) : void
      {
         if(this._pivotX != param1 || this._pivotY != param2 || this._pivotAsAnchor != param3)
         {
            this._pivotX = param1;
            this._pivotY = param2;
            this._pivotAsAnchor = param3;
            this.updatePivotOffset();
            this.handlePositionChanged();
         }
      }
      
      final public function get pivotAsAnchor() : Boolean
      {
         return this._pivotAsAnchor;
      }
      
      protected function internalSetPivot(param1:Number, param2:Number, param3:Boolean) : void
      {
         this._pivotX = param1;
         this._pivotY = param2;
         this._pivotAsAnchor = param3;
         if(this._pivotAsAnchor)
         {
            this.handlePositionChanged();
         }
      }
      
      private function updatePivotOffset() : void
      {
         var _loc1_:Number = NaN;
         var _loc2_:Number = NaN;
         var _loc3_:Number = NaN;
         var _loc4_:Number = NaN;
         var _loc5_:Number = NaN;
         var _loc6_:Number = NaN;
         var _loc7_:Number = NaN;
         var _loc8_:Number = NaN;
         var _loc9_:Number = NaN;
         var _loc10_:Number = NaN;
         var _loc11_:Number = NaN;
         var _loc12_:Number = NaN;
         if(this._pivotX != 0 || this._pivotY != 0)
         {
            _loc1_ = this.normalizeRotation;
            if(_loc1_ != 0 || this._scaleX != 1 || this._scaleY != 1 || this._skewX != 0 || this._skewY != 0)
            {
               if(this._skewX != 0 || this._skewY != 0)
               {
                  _loc2_ = this._pivotX * this._height * this._scaleX;
                  _loc3_ = this._pivotY * this._height * this._scaleY;
                  this._pivotOffsetX = _loc2_ - _loc2_ * Math.cos(this._skewY * ToolSet.DEG_TO_RAD) + _loc3_ * Math.sin(this._skewX * ToolSet.DEG_TO_RAD);
                  this._pivotOffsetY = _loc2_ * Math.sin(-this._skewY * ToolSet.DEG_TO_RAD) + _loc3_ - _loc3_ * Math.cos(-this._skewX * ToolSet.DEG_TO_RAD);
               }
               else
               {
                  _loc4_ = _loc1_ * ToolSet.DEG_TO_RAD;
                  _loc5_ = Math.cos(_loc4_);
                  _loc6_ = Math.sin(_loc4_);
                  _loc7_ = this._scaleX * _loc5_;
                  _loc8_ = this._scaleX * _loc6_;
                  _loc9_ = this._scaleY * -_loc6_;
                  _loc10_ = this._scaleY * _loc5_;
                  _loc11_ = this._pivotX * this._width;
                  _loc12_ = this._pivotY * this._height;
                  this._pivotOffsetX = _loc11_ - (_loc7_ * _loc11_ + _loc9_ * _loc12_);
                  this._pivotOffsetY = _loc12_ - (_loc10_ * _loc12_ + _loc8_ * _loc11_);
               }
            }
            else
            {
               this._pivotOffsetX = 0;
               this._pivotOffsetY = 0;
            }
         }
         else
         {
            this._pivotOffsetX = 0;
            this._pivotOffsetY = 0;
         }
      }
      
      private function applyPivot() : void
      {
         if(this._pivotX != 0 || this._pivotY != 0)
         {
            this.updatePivotOffset();
            this.handlePositionChanged();
         }
      }
      
      final public function get touchable() : Boolean
      {
         return this._touchable;
      }
      
      public function set touchable(param1:Boolean) : void
      {
         if(this._touchable != param1)
         {
            this._touchable = param1;
            this.updateGear(3);
            if(this is GImage || this is GMovieClip || this is GTextField && !(this is GTextInput) && !(this is GRichTextField))
            {
               return;
            }
            if(this._displayObject is InteractiveObject)
            {
               if(this is GComponent)
               {
                  GComponent(this).handleTouchable(this._touchable);
               }
               else
               {
                  InteractiveObject(this._displayObject).mouseEnabled = this._touchable;
                  if(this._displayObject is DisplayObjectContainer)
                  {
                     DisplayObjectContainer(this._displayObject).mouseChildren = this._touchable;
                  }
               }
            }
         }
      }
      
      final public function get grayed() : Boolean
      {
         return this._grayed;
      }
      
      public function set grayed(param1:Boolean) : void
      {
         if(this._grayed != param1)
         {
            this._grayed = param1;
            this.handleGrayedChanged();
            this.updateGear(3);
         }
      }
      
      final public function get rotation() : Number
      {
         return this._rotation;
      }
      
      public function set rotation(param1:Number) : void
      {
         if(this._rotation != param1)
         {
            this._rotation = param1;
            if(Boolean(this._displayObject))
            {
               this._displayObject.rotation = this.normalizeRotation;
            }
            this.applyPivot();
            this.updateGear(3);
         }
      }
      
      public function get normalizeRotation() : Number
      {
         var _loc1_:Number = this._rotation % 360;
         if(_loc1_ > 180)
         {
            _loc1_ -= 360;
         }
         else if(_loc1_ < -180)
         {
            _loc1_ = 360 + _loc1_;
         }
         return _loc1_;
      }
      
      final public function get alpha() : Number
      {
         return this._alpha;
      }
      
      public function set alpha(param1:Number) : void
      {
         if(this._alpha != param1)
         {
            this._alpha = param1;
            this.handleAlphaChanged();
            this.updateGear(3);
         }
      }
      
      final public function get visible() : Boolean
      {
         return this._visible;
      }
      
      public function set visible(param1:Boolean) : void
      {
         if(this._visible != param1)
         {
            this._visible = param1;
            this.handleVisibleChanged();
            if(Boolean(this._parent))
            {
               this._parent.setBoundsChangedFlag();
            }
            if(Boolean(this._group) && this._group.excludeInvisibles)
            {
               this._group.setBoundsChangedFlag();
            }
         }
      }
      
      internal function get internalVisible() : Boolean
      {
         return this._internalVisible && (!this._group || this._group.internalVisible);
      }
      
      internal function get internalVisible2() : Boolean
      {
         return this._visible && (!this._group || this._group.internalVisible2);
      }
      
      internal function get internalVisible3() : Boolean
      {
         return this._internalVisible && this._visible;
      }
      
      final public function get sortingOrder() : int
      {
         return this._sortingOrder;
      }
      
      public function set sortingOrder(param1:int) : void
      {
         var _loc2_:int = 0;
         if(param1 < 0)
         {
            param1 = 0;
         }
         if(this._sortingOrder != param1)
         {
            _loc2_ = this._sortingOrder;
            this._sortingOrder = param1;
            if(this._parent != null)
            {
               this._parent.childSortingOrderChanged(this,_loc2_,this._sortingOrder);
            }
         }
      }
      
      final public function get focusable() : Boolean
      {
         return this._focusable;
      }
      
      public function set focusable(param1:Boolean) : void
      {
         this._focusable = param1;
      }
      
      public function get focused() : Boolean
      {
         return this.root.focus == this;
      }
      
      public function requestFocus() : void
      {
         var _loc1_:GObject = this;
         while(Boolean(_loc1_) && !_loc1_._focusable)
         {
            _loc1_ = _loc1_.parent;
         }
         if(_loc1_ != null)
         {
            this.root.focus = _loc1_;
         }
      }
      
      final public function get tooltips() : String
      {
         return this._tooltips;
      }
      
      public function set tooltips(param1:String) : void
      {
         if(Boolean(this._tooltips) && Mouse.supportsCursor)
         {
            this.removeEventListener(MouseEvent.ROLL_OVER,this.__rollOver);
            this.removeEventListener(MouseEvent.ROLL_OUT,this.__rollOut);
         }
         this._tooltips = param1;
         if(Boolean(this._tooltips) && Mouse.supportsCursor)
         {
            this.addEventListener(MouseEvent.ROLL_OVER,this.__rollOver);
            this.addEventListener(MouseEvent.ROLL_OUT,this.__rollOut);
         }
      }
      
      private function __rollOver(param1:Event) : void
      {
         GTimers.inst.callDelay(100,this.__doShowTooltips);
      }
      
      private function __doShowTooltips() : void
      {
         var _loc1_:GRoot = this.root;
         if(Boolean(_loc1_))
         {
            this.root.showTooltips(this._tooltips);
         }
      }
      
      private function __rollOut(param1:Event) : void
      {
         GTimers.inst.remove(this.__doShowTooltips);
         this.root.hideTooltips();
      }
      
      public function get blendMode() : String
      {
         return this._displayObject.blendMode;
      }
      
      public function set blendMode(param1:String) : void
      {
         this._displayObject.blendMode = param1;
      }
      
      public function get filters() : Array
      {
         return this._displayObject.filters;
      }
      
      public function set filters(param1:Array) : void
      {
         if(this._displayObject != null)
         {
            this._displayObject.filters = param1;
         }
      }
      
      final public function get inContainer() : Boolean
      {
         return this._displayObject != null && this._displayObject.parent != null;
      }
      
      final public function get onStage() : Boolean
      {
         return this._displayObject != null && this._displayObject.stage != null;
      }
      
      final public function get resourceURL() : String
      {
         if(this.packageItem != null)
         {
            return "ui://" + this.packageItem.owner.id + this.packageItem.id;
         }
         return null;
      }
      
      final public function set group(param1:GGroup) : void
      {
         if(this._group != param1)
         {
            if(this._group != null)
            {
               this._group.setBoundsChangedFlag();
            }
            this._group = param1;
            if(this._group != null)
            {
               this._group.setBoundsChangedFlag();
            }
            this.handleVisibleChanged();
            if(this._parent != null)
            {
               this._parent.childStateChanged(this);
            }
         }
      }
      
      final public function get group() : GGroup
      {
         return this._group;
      }
      
      public function getGear(param1:int) : GearBase
      {
         var _loc2_:GearBase = this._gears[param1];
         if(_loc2_ == null)
         {
            this._gears[param1] = _loc2_ = GearBase.create(this,param1);
         }
         return _loc2_;
      }
      
      protected function updateGear(param1:int) : void
      {
         if(this._underConstruct || this._gearLocked)
         {
            return;
         }
         var _loc2_:GearBase = this._gears[param1];
         if(_loc2_ != null && _loc2_.controller != null)
         {
            _loc2_.updateState();
         }
      }
      
      public function checkGearController(param1:int, param2:Controller) : Boolean
      {
         return this._gears[param1] != null && this._gears[param1].controller == param2;
      }
      
      public function updateGearFromRelations(param1:int, param2:Number, param3:Number) : void
      {
         if(this._gears[param1] != null)
         {
            this._gears[param1].updateFromRelations(param2,param3);
         }
      }
      
      public function addDisplayLock() : uint
      {
         var _loc2_:uint = 0;
         var _loc1_:GearDisplay = GearDisplay(this._gears[0]);
         if(Boolean(_loc1_) && Boolean(_loc1_.controller))
         {
            _loc2_ = _loc1_.addLock();
            this.checkGearDisplay();
            return _loc2_;
         }
         return 0;
      }
      
      public function releaseDisplayLock(param1:uint) : void
      {
         var _loc2_:GearDisplay = GearDisplay(this._gears[0]);
         if(Boolean(_loc2_) && Boolean(_loc2_.controller))
         {
            _loc2_.releaseLock(param1);
            this.checkGearDisplay();
         }
      }
      
      private function checkGearDisplay() : void
      {
         if(this._handlingController)
         {
            return;
         }
         var _loc1_:Boolean = this._gears[0] == null || GearDisplay(this._gears[0]).connected;
         if(this._gears[8] != null)
         {
            _loc1_ = GearDisplay2(this._gears[8]).evaluate(_loc1_);
         }
         if(_loc1_ != this._internalVisible)
         {
            this._internalVisible = _loc1_;
            if(Boolean(this._parent))
            {
               this._parent.childStateChanged(this);
               if(Boolean(this._group) && this._group.excludeInvisibles)
               {
                  this._group.setBoundsChangedFlag();
               }
            }
         }
      }
      
      final public function get gearDisplay() : GearDisplay
      {
         return GearDisplay(this.getGear(0));
      }
      
      final public function get gearXY() : GearXY
      {
         return GearXY(this.getGear(1));
      }
      
      final public function get gearSize() : GearSize
      {
         return GearSize(this.getGear(2));
      }
      
      final public function get gearLook() : GearLook
      {
         return GearLook(this.getGear(3));
      }
      
      final public function get relations() : Relations
      {
         return this._relations;
      }
      
      final public function addRelation(param1:GObject, param2:int, param3:Boolean = false) : void
      {
         this._relations.add(param1,param2,param3);
      }
      
      final public function removeRelation(param1:GObject, param2:int) : void
      {
         this._relations.remove(param1,param2);
      }
      
      final public function get displayObject() : DisplayObject
      {
         return this._displayObject;
      }
      
      final public function get parent() : GComponent
      {
         return this._parent;
      }
      
      final public function set parent(param1:GComponent) : void
      {
         this._parent = param1;
      }
      
      final public function removeFromParent() : void
      {
         if(Boolean(this._parent))
         {
            this._parent.removeChild(this);
         }
      }
      
      public function get root() : GRoot
      {
         if(this is GRoot)
         {
            return GRoot(this);
         }
         var _loc1_:GObject = this._parent;
         while(Boolean(_loc1_))
         {
            if(_loc1_ is GRoot)
            {
               return GRoot(_loc1_);
            }
            _loc1_ = _loc1_.parent;
         }
         return GRoot.inst;
      }
      
      final public function get asCom() : GComponent
      {
         return this as GComponent;
      }
      
      final public function get asButton() : GButton
      {
         return this as GButton;
      }
      
      final public function get asLabel() : GLabel
      {
         return this as GLabel;
      }
      
      final public function get asProgress() : GProgressBar
      {
         return this as GProgressBar;
      }
      
      final public function get asTextField() : GTextField
      {
         return this as GTextField;
      }
      
      final public function get asRichTextField() : GRichTextField
      {
         return this as GRichTextField;
      }
      
      final public function get asTextInput() : GTextInput
      {
         return this as GTextInput;
      }
      
      final public function get asLoader() : GLoader
      {
         return this as GLoader;
      }
      
      final public function get asList() : GList
      {
         return this as GList;
      }
      
      final public function get asTree() : GTree
      {
         return this as GTree;
      }
      
      final public function get asGraph() : GGraph
      {
         return this as GGraph;
      }
      
      final public function get asGroup() : GGroup
      {
         return this as GGroup;
      }
      
      final public function get asSlider() : GSlider
      {
         return this as GSlider;
      }
      
      final public function get asComboBox() : GComboBox
      {
         return this as GComboBox;
      }
      
      final public function get asImage() : GImage
      {
         return this as GImage;
      }
      
      final public function get asMovieClip() : GMovieClip
      {
         return this as GMovieClip;
      }
      
      public function get text() : String
      {
         return null;
      }
      
      public function set text(param1:String) : void
      {
      }
      
      public function get icon() : String
      {
         return null;
      }
      
      public function set icon(param1:String) : void
      {
      }
      
      final public function get treeNode() : GTreeNode
      {
         return this._treeNode;
      }
      
      public function get isDisposed() : Boolean
      {
         return this._displayObject == null;
      }
      
      public function dispose() : void
      {
         var _loc3_:GearBase = null;
         if(this.isDisposed)
         {
            return;
         }
         var _loc1_:Object = getDefinitionByName("com.greensock.TweenLite");
         if(_loc1_ != null)
         {
            _loc1_["killTweensOf"](this);
         }
         this.removeFromParent();
         this._relations.dispose();
         delete _ownerMap[this._displayObject];
         this._displayObject = null;
         var _loc2_:int = 0;
         while(_loc2_ <= MAX_GEAR_INDEX)
         {
            _loc3_ = this._gears[_loc2_];
            if(_loc3_ != null)
            {
               _loc3_.dispose();
            }
            _loc2_++;
         }
         this._group = null;
         this._currentDownTarget = null;
      }
      
      public function addClickListener(param1:Function) : void
      {
         this.addEventListener(GTouchEvent.CLICK,param1);
      }
      
      public function removeClickListener(param1:Function) : void
      {
         this.removeEventListener(GTouchEvent.CLICK,param1);
      }
      
      public function hasClickListener() : Boolean
      {
         return hasEventListener(GTouchEvent.CLICK);
      }
      
      public function addXYChangeCallback(param1:Function) : void
      {
         this._dispatcher.addListener(XY_CHANGED,param1);
      }
      
      public function addSizeChangeCallback(param1:Function) : void
      {
         this._dispatcher.addListener(SIZE_CHANGED,param1);
      }
      
      internal function addSizeDelayChangeCallback(param1:Function) : void
      {
         this._dispatcher.addListener(SIZE_DELAY_CHANGE,param1);
      }
      
      public function removeXYChangeCallback(param1:Function) : void
      {
         this._dispatcher.removeListener(XY_CHANGED,param1);
      }
      
      public function removeSizeChangeCallback(param1:Function) : void
      {
         this._dispatcher.removeListener(SIZE_CHANGED,param1);
      }
      
      internal function removeSizeDelayChangeCallback(param1:Function) : void
      {
         this._dispatcher.removeListener(SIZE_DELAY_CHANGE,param1);
      }
      
      override public function addEventListener(param1:String, param2:Function, param3:Boolean = false, param4:int = 0, param5:Boolean = false) : void
      {
         super.addEventListener(param1,param2,false,param4,param5);
         if(this._displayObject != null)
         {
            if(MTOUCH_EVENTS.indexOf(param1) != -1)
            {
               this.initMTouch();
            }
            else
            {
               this._displayObject.addEventListener(param1,this._reDispatch,param3,param4,param5);
            }
         }
      }
      
      override public function removeEventListener(param1:String, param2:Function, param3:Boolean = false) : void
      {
         super.removeEventListener(param1,param2,false);
         if(this._displayObject != null && !this.hasEventListener(param1))
         {
            this._displayObject.removeEventListener(param1,this._reDispatch,true);
            this._displayObject.removeEventListener(param1,this._reDispatch,false);
         }
      }
      
      private function _reDispatch(param1:Event) : void
      {
         this._currentEventTarget = GObject.cast(param1.target as DisplayObject);
         if(this._currentEventTarget == null)
         {
            this._currentEventTarget = param1.target;
         }
         var _loc2_:Event = param1.clone();
         this.dispatchEvent(_loc2_);
         this._currentEventTarget = null;
         if(param1.bubbles && _loc2_ is IBubbleEvent && IBubbleEvent(_loc2_).propagationStopped)
         {
            param1.stopPropagation();
         }
      }
      
      final public function get draggable() : Boolean
      {
         return this._draggable;
      }
      
      final public function set draggable(param1:Boolean) : void
      {
         if(this._draggable != param1)
         {
            this._draggable = param1;
            this.initDrag();
         }
      }
      
      final public function get dragBounds() : Rectangle
      {
         return this._dragBounds;
      }
      
      final public function set dragBounds(param1:Rectangle) : void
      {
         this._dragBounds = param1;
      }
      
      public function startDrag(param1:int = -1) : void
      {
         if(this._displayObject.stage == null)
         {
            return;
         }
         this.dragBegin(null);
         this.triggerDown(param1);
      }
      
      public function stopDrag() : void
      {
         this.dragEnd();
      }
      
      public function get dragging() : Boolean
      {
         return draggingObject == this;
      }
      
      public function localToGlobal(param1:Number = 0, param2:Number = 0) : Point
      {
         if(this._pivotAsAnchor)
         {
            param1 += this._pivotX * this._width;
            param2 += this._pivotY * this._height;
         }
         sHelperPoint.x = param1;
         sHelperPoint.y = param2;
         return this._displayObject.localToGlobal(sHelperPoint);
      }
      
      public function globalToLocal(param1:Number = 0, param2:Number = 0) : Point
      {
         sHelperPoint.x = param1;
         sHelperPoint.y = param2;
         var _loc3_:Point = this._displayObject.globalToLocal(sHelperPoint);
         if(this._pivotAsAnchor)
         {
            _loc3_.x -= this._pivotX * this._width;
            _loc3_.y -= this._pivotY * this._height;
         }
         return _loc3_;
      }
      
      public function localToRoot(param1:Number = 0, param2:Number = 0) : Point
      {
         if(this._pivotAsAnchor)
         {
            param1 += this._pivotX * this._width;
            param2 += this._pivotY * this._height;
         }
         sHelperPoint.x = param1;
         sHelperPoint.y = param2;
         var _loc3_:Point = this._displayObject.localToGlobal(sHelperPoint);
         _loc3_.x /= GRoot.contentScaleFactor;
         _loc3_.y /= GRoot.contentScaleFactor;
         return _loc3_;
      }
      
      public function rootToLocal(param1:Number = 0, param2:Number = 0) : Point
      {
         sHelperPoint.x = param1;
         sHelperPoint.y = param2;
         sHelperPoint.x *= GRoot.contentScaleFactor;
         sHelperPoint.y *= GRoot.contentScaleFactor;
         var _loc3_:Point = this._displayObject.globalToLocal(sHelperPoint);
         if(this._pivotAsAnchor)
         {
            _loc3_.x -= this._pivotX * this._width;
            _loc3_.y -= this._pivotY * this._height;
         }
         return _loc3_;
      }
      
      public function localToGlobalRect(param1:Number = 0, param2:Number = 0, param3:Number = 0, param4:Number = 0, param5:Rectangle = null) : Rectangle
      {
         if(param5 == null)
         {
            param5 = new Rectangle();
         }
         var _loc6_:Point = this.localToGlobal(param1,param2);
         param5.x = _loc6_.x;
         param5.y = _loc6_.y;
         _loc6_ = this.localToGlobal(param1 + param3,param2 + param4);
         param5.right = _loc6_.x;
         param5.bottom = _loc6_.y;
         return param5;
      }
      
      public function globalToLocalRect(param1:Number = 0, param2:Number = 0, param3:Number = 0, param4:Number = 0, param5:Rectangle = null) : Rectangle
      {
         if(param5 == null)
         {
            param5 = new Rectangle();
         }
         var _loc6_:Point = this.globalToLocal(param1,param2);
         param5.x = _loc6_.x;
         param5.y = _loc6_.y;
         _loc6_ = this.globalToLocal(param1 + param3,param2 + param4);
         param5.right = _loc6_.x;
         param5.bottom = _loc6_.y;
         return param5;
      }
      
      protected function createDisplayObject(param1:DisplayObject = null) : void
      {
         this._displayObject = param1;
         if(param1 != null)
         {
            _ownerMap[param1] = this;
         }
      }
      
      protected function switchDisplayObject(param1:DisplayObject) : void
      {
         var _loc3_:int = 0;
         if(param1 == this._displayObject)
         {
            return;
         }
         var _loc2_:DisplayObject = this._displayObject;
         if(this._displayObject != null && this._displayObject.parent != null)
         {
            _loc3_ = this._displayObject.parent.getChildIndex(this._displayObject);
            this._displayObject.parent.addChildAt(param1,_loc3_);
            this._displayObject.parent.removeChild(this._displayObject);
         }
         this._displayObject = param1;
         this._displayObject.x = _loc2_.x;
         this._displayObject.y = _loc2_.y;
         this._displayObject.rotation = _loc2_.rotation;
         this._displayObject.alpha = _loc2_.alpha;
         this._displayObject.visible = _loc2_.visible;
         this._displayObject.scaleX = _loc2_.scaleX;
         this._displayObject.scaleY = _loc2_.scaleY;
         this._displayObject.filters = _loc2_.filters;
         _loc2_.filters = null;
         if(this._displayObject is InteractiveObject && _loc2_ is InteractiveObject)
         {
            InteractiveObject(this._displayObject).mouseEnabled = InteractiveObject(_loc2_).mouseEnabled;
            if(this._displayObject is DisplayObjectContainer)
            {
               DisplayObjectContainer(this._displayObject).mouseChildren = DisplayObjectContainer(_loc2_).mouseChildren;
            }
         }
         delete _ownerMap[_loc2_];
         _ownerMap[param1] = this;
      }
      
      protected function handlePositionChanged() : void
      {
         var _loc1_:Number = NaN;
         var _loc2_:Number = NaN;
         if(Boolean(this._displayObject))
         {
            _loc1_ = this._x;
            _loc2_ = this._y + this._yOffset;
            if(this._pivotAsAnchor)
            {
               _loc1_ -= this._pivotX * this._width;
               _loc2_ -= this._pivotY * this._height;
            }
            if(this._pixelSnapping)
            {
               _loc1_ = Math.round(_loc1_);
               _loc2_ = Math.round(_loc2_);
            }
            this._displayObject.x = _loc1_ + this._pivotOffsetX;
            this._displayObject.y = _loc2_ + this._pivotOffsetY;
         }
      }
      
      protected function handleSizeChanged() : void
      {
      }
      
      protected function handleScaleChanged() : void
      {
         if(this._displayObject != null)
         {
            this._displayObject.scaleX = this._scaleX;
            this._displayObject.scaleY = this._scaleY;
         }
      }
      
      public function handleControllerChanged(param1:Controller) : void
      {
         var _loc3_:GearBase = null;
         this._handlingController = true;
         var _loc2_:int = 0;
         while(_loc2_ <= MAX_GEAR_INDEX)
         {
            _loc3_ = this._gears[_loc2_];
            if(_loc3_ != null && _loc3_.controller == param1)
            {
               _loc3_.apply();
            }
            _loc2_++;
         }
         this._handlingController = false;
         this.checkGearDisplay();
      }
      
      protected function handleGrayedChanged() : void
      {
         if(Boolean(this._displayObject))
         {
            if(this._grayed)
            {
               this._displayObject.filters = ToolSet.GRAY_FILTERS;
            }
            else
            {
               this._displayObject.filters = null;
            }
         }
      }
      
      protected function handleAlphaChanged() : void
      {
         if(Boolean(this._displayObject))
         {
            this._displayObject.alpha = this._alpha;
         }
      }
      
      internal function handleVisibleChanged() : void
      {
         if(Boolean(this._displayObject))
         {
            this._displayObject.visible = this.internalVisible2;
         }
      }
      
      public function getProp(param1:int) : *
      {
         switch(param1)
         {
            case ObjectPropID.Text:
               return this.text;
            case ObjectPropID.Icon:
               return this.icon;
            case ObjectPropID.Color:
               return 0;
            case ObjectPropID.OutlineColor:
               return 0;
            case ObjectPropID.Playing:
               return false;
            case ObjectPropID.Frame:
               return 0;
            case ObjectPropID.DeltaTime:
               return 0;
            case ObjectPropID.TimeScale:
               return 1;
            case ObjectPropID.FontSize:
               return 0;
            case ObjectPropID.Selected:
               return false;
            default:
               return undefined;
         }
      }
      
      public function setProp(param1:int, param2:*) : void
      {
         switch(param1)
         {
            case ObjectPropID.Text:
               this.text = param2;
               break;
            case ObjectPropID.Icon:
               this.icon = param2;
         }
      }
      
      public function constructFromResource() : void
      {
      }
      
      public function setup_beforeAdd(param1:XML, param2:String) : void
      {
         var _loc3_:String = null;
         var _loc4_:Array = null;
         var _loc5_:ColorMatrix = null;
         var _loc6_:ColorMatrixFilter = null;
         this._id = param1.@id;
         this._name = param1.@name;
         _loc3_ = param1.@xy;
         _loc4_ = _loc3_.split(",");
         this.setXY(parseInt(_loc4_[0]),parseInt(_loc4_[1]));
         _loc3_ = param1.@size;
         if(Boolean(_loc3_))
         {
            _loc4_ = _loc3_.split(",");
            this.initWidth = parseInt(_loc4_[0]);
            this.initHeight = parseInt(_loc4_[1]);
            this.setSize(this.initWidth,this.initHeight,true);
         }
         _loc3_ = param1.@restrictSize;
         if(Boolean(_loc3_))
         {
            _loc4_ = _loc3_.split(",");
            this.minWidth = parseInt(_loc4_[0]);
            this.maxWidth = parseInt(_loc4_[1]);
            this.minHeight = parseInt(_loc4_[2]);
            this.maxHeight = parseInt(_loc4_[3]);
         }
         _loc3_ = param1.@scale;
         if(Boolean(_loc3_))
         {
            _loc4_ = _loc3_.split(",");
            this.setScale(parseFloat(_loc4_[0]),parseFloat(_loc4_[1]));
         }
         _loc3_ = param1.@skew;
         if(Boolean(_loc3_))
         {
            _loc4_ = _loc3_.split(",");
            this.setSkew(parseFloat(_loc4_[0]),parseFloat(_loc4_[1]));
         }
         _loc3_ = param1.@rotation;
         if(Boolean(_loc3_))
         {
            this.rotation = parseFloat(_loc3_);
         }
         _loc3_ = param1.@alpha;
         if(Boolean(_loc3_))
         {
            this.alpha = parseFloat(_loc3_);
         }
         _loc3_ = param1.@pivot;
         if(Boolean(_loc3_))
         {
            _loc4_ = _loc3_.split(",");
            _loc3_ = param1.@anchor;
            this.setPivot(parseFloat(_loc4_[0]),parseFloat(_loc4_[1]),_loc3_ == "true");
         }
         if(param1.@touchable == "false")
         {
            this.touchable = false;
         }
         if(param1.@visible == "false")
         {
            this.visible = false;
         }
         if(param1.@grayed == "true")
         {
            this.grayed = true;
         }
         this.tooltips = param1.@tooltips;
         _loc3_ = param1.@blend;
         if(Boolean(_loc3_))
         {
            this.blendMode = _loc3_;
         }
         _loc3_ = param1.@filter;
         if(Boolean(_loc3_))
         {
            switch(_loc3_)
            {
               case "color":
                  _loc3_ = param1.@filterData;
                  _loc4_ = _loc3_.split(",");
                  _loc5_ = new ColorMatrix();
                  _loc5_.adjustBrightness(parseFloat(_loc4_[0]));
                  _loc5_.adjustContrast(parseFloat(_loc4_[1]));
                  _loc5_.adjustSaturation(parseFloat(_loc4_[2]));
                  _loc5_.adjustHue(parseFloat(_loc4_[3]));
                  _loc6_ = new ColorMatrixFilter(_loc5_);
                  this.filters = [_loc6_];
            }
         }
         _loc3_ = param1.@customData;
         if(Boolean(_loc3_))
         {
            this.data = _loc3_;
         }
      }
      
      public function setup_afterAdd(param1:XML, param2:String) : void
      {
         var _loc5_:XML = null;
         var _loc6_:int = 0;
         var _loc3_:String = param1.@group;
         if(Boolean(_loc3_))
         {
            this._group = this._parent.getChildById(_loc3_) as GGroup;
         }
         var _loc4_:Object = param1.elements();
         for each(_loc5_ in _loc4_)
         {
            _loc6_ = GearBase.getIndexByName(_loc5_.name().localName);
            if(_loc6_ != -1)
            {
               this.getGear(_loc6_).setup(_loc5_);
            }
         }
      }
      
      protected function transformUrl(param1:String, param2:String) : String
      {
         var _loc3_:Number = NaN;
         if(Boolean(param1) && param1.indexOf("ui://") == 0)
         {
            _loc3_ = param1.indexOf("/",5);
            if(_loc3_ >= 0)
            {
               return param1;
            }
            param1 = param1.substr(0,5) + param2 + param1.substring(13);
         }
         return param1;
      }
      
      public function get isDown() : Boolean
      {
         return this._buttonStatus == 1;
      }
      
      public function triggerDown(param1:int = -1) : void
      {
         var _loc2_:Stage = this._displayObject.stage;
         if(_loc2_ != null)
         {
            this._buttonStatus = 1;
            if(!GRoot.touchPointInput)
            {
               this._displayObject.stage.addEventListener(MouseEvent.MOUSE_UP,this.__stageMouseup,false,20);
               if(hasEventListener(GTouchEvent.DRAG))
               {
                  this._displayObject.stage.addEventListener(MouseEvent.MOUSE_MOVE,this.__mousemove);
               }
            }
            else
            {
               this._touchPointId = param1;
               this._displayObject.stage.addEventListener(TouchEvent.TOUCH_END,this.__stageMouseup,false,20);
               if(hasEventListener(GTouchEvent.DRAG))
               {
                  this._displayObject.stage.addEventListener(TouchEvent.TOUCH_MOVE,this.__mousemove);
               }
            }
         }
      }
      
      private function initMTouch() : void
      {
         if(!GRoot.touchPointInput)
         {
            this._displayObject.addEventListener(MouseEvent.MOUSE_DOWN,this.__mousedown);
            this._displayObject.addEventListener(MouseEvent.MOUSE_UP,this.__mouseup);
         }
         else
         {
            this._displayObject.addEventListener(TouchEvent.TOUCH_BEGIN,this.__mousedown);
            this._displayObject.addEventListener(TouchEvent.TOUCH_END,this.__mouseup);
         }
      }
      
      private function __mousedown(param1:Event) : void
      {
         this._currentDownTarget = param1.target;
         var _loc2_:GTouchEvent = new GTouchEvent(GTouchEvent.BEGIN);
         _loc2_.copyFrom(param1);
         this.dispatchEvent(_loc2_);
         if(_loc2_.isPropagationStop)
         {
            param1.stopPropagation();
         }
         if(this._touchDownPoint == null)
         {
            this._touchDownPoint = new Point();
         }
         if(!GRoot.touchPointInput)
         {
            this._touchDownPoint.x = MouseEvent(param1).stageX;
            this._touchDownPoint.y = MouseEvent(param1).stageY;
            this.triggerDown();
         }
         else
         {
            this._touchDownPoint.x = TouchEvent(param1).stageX;
            this._touchDownPoint.y = TouchEvent(param1).stageY;
            this.triggerDown(TouchEvent(param1).touchPointID);
         }
      }
      
      private function __mousemove(param1:Event) : void
      {
         var _loc3_:int = 0;
         if(this._buttonStatus != 1 || GRoot.touchPointInput && this._touchPointId != TouchEvent(param1).touchPointID)
         {
            return;
         }
         if(GRoot.touchPointInput)
         {
            _loc3_ = UIConfig.touchDragSensitivity;
            if(this._touchDownPoint != null && Math.abs(this._touchDownPoint.x - TouchEvent(param1).stageX) < _loc3_ && Math.abs(this._touchDownPoint.y - TouchEvent(param1).stageY) < _loc3_)
            {
               return;
            }
         }
         else
         {
            _loc3_ = UIConfig.clickDragSensitivity;
            if(this._touchDownPoint != null && Math.abs(this._touchDownPoint.x - MouseEvent(param1).stageX) < _loc3_ && Math.abs(this._touchDownPoint.y - MouseEvent(param1).stageY) < _loc3_)
            {
               return;
            }
         }
         if(param1 is MouseEvent)
         {
            MouseEvent(param1).updateAfterEvent();
         }
         var _loc2_:GTouchEvent = new GTouchEvent(GTouchEvent.DRAG);
         _loc2_.copyFrom(param1);
         this.dispatchEvent(_loc2_);
         if(_loc2_.isPropagationStop)
         {
            param1.stopPropagation();
         }
      }
      
      private function __mouseup(param1:Event) : void
      {
         if(this._buttonStatus != 1 || GRoot.touchPointInput && this._touchPointId != TouchEvent(param1).touchPointID)
         {
            return;
         }
         this._buttonStatus = 2;
      }
      
      private function __stageMouseup(param1:Event) : void
      {
         var _loc2_:int = 0;
         var _loc3_:int = 0;
         var _loc4_:GTouchEvent = null;
         var _loc5_:GObject = null;
         if(!GRoot.touchPointInput)
         {
            param1.currentTarget.removeEventListener(MouseEvent.MOUSE_UP,this.__stageMouseup);
            param1.currentTarget.removeEventListener(MouseEvent.MOUSE_MOVE,this.__mousemove);
         }
         else
         {
            if(this._touchPointId != TouchEvent(param1).touchPointID)
            {
               return;
            }
            param1.currentTarget.removeEventListener(TouchEvent.TOUCH_END,this.__stageMouseup);
            param1.currentTarget.removeEventListener(TouchEvent.TOUCH_MOVE,this.__mousemove);
         }
         if(this._buttonStatus == 2 && this._currentDownTarget != null && this._currentDownTarget == param1.target)
         {
            _loc2_ = 1;
            _loc3_ = getTimer();
            if(_loc3_ - this._lastClick < 500)
            {
               _loc2_ = 2;
               this._lastClick = 0;
            }
            else
            {
               this._lastClick = _loc3_;
            }
            _loc4_ = new GTouchEvent(GTouchEvent.CLICK);
            _loc4_.copyFrom(param1,_loc2_);
            this.dispatchEvent(_loc4_);
            if(_loc4_.isPropagationStop)
            {
               _loc5_ = this.parent;
               while(_loc5_ != null)
               {
                  _loc5_._buttonStatus = 0;
                  _loc5_ = _loc5_.parent;
               }
            }
         }
         this._buttonStatus = 0;
         this._currentDownTarget = null;
         _loc4_ = new GTouchEvent(GTouchEvent.END);
         _loc4_.copyFrom(param1);
         this.dispatchEvent(_loc4_);
      }
      
      public function cancelClick() : void
      {
         var _loc3_:GObject = null;
         this._buttonStatus = 0;
         var _loc1_:int = GComponent(this).numChildren;
         var _loc2_:int = 0;
         while(_loc2_ < _loc1_)
         {
            _loc3_ = GComponent(this).getChildAt(_loc2_);
            _loc3_._buttonStatus = 0;
            if(_loc3_ is GComponent)
            {
               _loc3_.cancelClick();
            }
            _loc2_++;
         }
      }
      
      private function initDrag() : void
      {
         if(this._draggable)
         {
            this.addEventListener(GTouchEvent.BEGIN,this.__begin);
         }
         else
         {
            this.removeEventListener(GTouchEvent.BEGIN,this.__begin);
         }
      }
      
      private function dragBegin(param1:GTouchEvent) : void
      {
         if(draggingObject != null)
         {
            draggingObject.stopDrag();
            draggingObject = null;
         }
         if(param1 != null)
         {
            sGlobalDragStart.x = param1.stageX;
            sGlobalDragStart.y = param1.stageY;
         }
         else
         {
            sGlobalDragStart.x = this._displayObject.stage.mouseX;
            sGlobalDragStart.y = this._displayObject.stage.mouseY;
         }
         this.localToGlobalRect(0,0,this.width,this.height,sGlobalRect);
         draggingObject = this;
         this.addEventListener(GTouchEvent.DRAG,this.__dragging);
         this.addEventListener(GTouchEvent.END,this.__dragEnd);
      }
      
      private function dragEnd() : void
      {
         if(draggingObject == this)
         {
            this.removeEventListener(GTouchEvent.DRAG,this.__dragStart);
            this.removeEventListener(GTouchEvent.END,this.__dragEnd);
            this.removeEventListener(GTouchEvent.DRAG,this.__dragging);
            draggingObject = null;
         }
      }
      
      private function __begin(param1:GTouchEvent) : void
      {
         if(param1.realTarget is TextField && TextField(param1.realTarget).type == TextFieldType.INPUT)
         {
            return;
         }
         this.addEventListener(GTouchEvent.DRAG,this.__dragStart);
      }
      
      private function __dragStart(param1:GTouchEvent) : void
      {
         this.removeEventListener(GTouchEvent.DRAG,this.__dragStart);
         if(param1.realTarget is TextField && TextField(param1.realTarget).type == TextFieldType.INPUT)
         {
            return;
         }
         var _loc2_:DragEvent = new DragEvent(DragEvent.DRAG_START);
         _loc2_.stageX = param1.stageX;
         _loc2_.stageY = param1.stageY;
         _loc2_.touchPointID = param1.touchPointID;
         dispatchEvent(_loc2_);
         if(!_loc2_.isDefaultPrevented())
         {
            this.dragBegin(param1);
         }
      }
      
      private function __dragging(param1:GTouchEvent) : void
      {
         var _loc6_:Rectangle = null;
         if(this.parent == null)
         {
            return;
         }
         var _loc2_:Number = param1.stageX - sGlobalDragStart.x + sGlobalRect.x;
         var _loc3_:Number = param1.stageY - sGlobalDragStart.y + sGlobalRect.y;
         if(this._dragBounds != null)
         {
            _loc6_ = GRoot.inst.localToGlobalRect(this._dragBounds.x,this._dragBounds.y,this._dragBounds.width,this._dragBounds.height,sDragHelperRect);
            if(_loc2_ < _loc6_.x)
            {
               _loc2_ = _loc6_.x;
            }
            else if(_loc2_ + sGlobalRect.width > _loc6_.right)
            {
               _loc2_ = _loc6_.right - sGlobalRect.width;
               if(_loc2_ < _loc6_.x)
               {
                  _loc2_ = _loc6_.x;
               }
            }
            if(_loc3_ < _loc6_.y)
            {
               _loc3_ = _loc6_.y;
            }
            else if(_loc3_ + sGlobalRect.height > _loc6_.bottom)
            {
               _loc3_ = _loc6_.bottom - sGlobalRect.height;
               if(_loc3_ < _loc6_.y)
               {
                  _loc3_ = _loc6_.y;
               }
            }
         }
         sUpdateInDragging = true;
         var _loc4_:Point = this.parent.globalToLocal(_loc2_,_loc3_);
         this.setXY(Math.round(_loc4_.x),Math.round(_loc4_.y));
         sUpdateInDragging = false;
         var _loc5_:DragEvent = new DragEvent(DragEvent.DRAG_MOVING);
         _loc5_.stageX = param1.stageX;
         _loc5_.stageY = param1.stageY;
         _loc5_.touchPointID = param1.touchPointID;
         dispatchEvent(_loc5_);
      }
      
      private function __dragEnd(param1:GTouchEvent) : void
      {
         var _loc2_:DragEvent = null;
         if(draggingObject == this)
         {
            this.stopDrag();
            _loc2_ = new DragEvent(DragEvent.DRAG_END);
            _loc2_.stageX = param1.stageX;
            _loc2_.stageY = param1.stageY;
            _loc2_.touchPointID = param1.touchPointID;
            dispatchEvent(_loc2_);
         }
      }
   }
}

