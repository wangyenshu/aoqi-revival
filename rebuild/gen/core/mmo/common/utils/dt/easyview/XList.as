// LATER: decompiled from the live library_common.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.common.utils.dt.easyview
{
   import com.fairygui.GComponent;
   import com.fairygui.GObject;
   import flash.display.DisplayObject;
   import flash.events.Event;
   import flash.events.MouseEvent;
   import flash.geom.Point;
   import flash.geom.Rectangle;
   import flash.utils.clearTimeout;
   import flash.utils.setTimeout;
   import mmo.common.EventBinder;
   import mmo.common.aoqi.packer.ISetResPacker;
   import mmo.common.aoqi.packer.SetResPackerFactory;
   import mmo.common.compatible.CompactEvent;
   import mmo.common.utils.dt.TwoInt;
   import mmo.common.utils.dt.wrapper.DOWrapper;
   import mmo.common.utils.dt.wrapper.DOWrapperElement;
   import mmo.common.utils.panel.helper.ClickHelper;
   import mmo.play.globalfunctions.isTypeOf;
   
   public class XList
   {
      
      public static const ORIENTATION_HORIZONTAL:int = 1;
      
      public static const ORIENTATION_VERTICAL:int = 2;
      
      private static const DEEP_CHECK:int = 10;
      
      private static const INERTIA_DISTANCE_THRESHOLD:Number = 3;
      
      private static const INERTIA_SPEED_THRESHOLD:Number = 0.5;
      
      private static const INERTIA_SPEED_DECAY:Number = 0.1;
      
      private static const INERTIA_BEGIN_SPEED_FACTOR:Number = 1.3;
      
      private static const INERTIA_REFRESHING_DELAY:Number = 1000 / 25;
      
      private static const ITEM_HIDE_GAP:Number = 30;
      
      public var itemLength:int;
      
      public var orientation:int;
      
      public var targetForMouseEvent:DisplayObject;
      
      public var clickHelperOuter:ClickHelper;
      
      public var getItemObj:Function;
      
      public var getItemHeightAbsFunc:Function;
      
      public var getItemHeightAbsForNextFunc:Function;
      
      public var panelScale:Point;
      
      public var moveCallback:Function = null;
      
      public var nameOfItems:String = "spItems";
      
      public var prefixOfItem:String = "spItem_";
      
      private var _res:*;
      
      private var _root:*;
      
      private var _pack:ISetResPacker;
      
      private var _spItems:DOWrapperElement;
      
      private var _spScrollBar:DOWrapperElement;
      
      private var _spScrollBarBlock:DOWrapperElement;
      
      private var _spScrollBarBackRef:DOWrapperElement;
      
      private var _visibleAreaRect:Rectangle = null;
      
      private var _scrollBlockBaseSize:Rectangle = null;
      
      private var _mouseDown:Boolean = false;
      
      private var _mouseDownBlock:Boolean = false;
      
      private var _mouseDownXY:Number;
      
      private var _mouseDownStageXY:Number;
      
      private var _mouseDownOffset:Number;
      
      private var _mouseDownTimestamp:Number;
      
      private var _offset:Number = 0;
      
      private var _timeoutEffective:Boolean = false;
      
      private var _timeoutUID:uint;
      
      private var _binder:EventBinder;
      
      private var _clickHelperReactivationReq:Boolean = false;
      
      private var _wrapper:DOWrapper = new DOWrapper();
      
      public function XList()
      {
         super();
      }
      
      public function handle(param1:*, param2:*) : void
      {
         var _loc4_:int = 0;
         this._res = param1;
         this._root = param2;
         this._pack = SetResPackerFactory.newInstance(param1);
         this._spItems = this._wrapper.wrap(this.nameOfItems == null ? param1 : this._pack.getChild([this.nameOfItems]));
         this._spScrollBar = this._wrapper.wrap(this._pack.getChild(["spScrollBar"]));
         this._spScrollBarBlock = this._wrapper.wrap(this._pack.getChild(["spScrollBar","spBlock"]));
         this._spScrollBarBackRef = this._wrapper.wrap(this._pack.getChild(["spScrollBar","spBackRef"]));
         var _loc3_:DOWrapperElement = this._wrapper.wrap(this._pack.getChild([this._spItems.ref,"spVisibleArea"]));
         if(this._visibleAreaRect == null)
         {
            this._visibleAreaRect = new Rectangle(_loc3_.x,_loc3_.y,_loc3_.width,_loc3_.height);
            if(!this._spScrollBar.isRefNull())
            {
               this._scrollBlockBaseSize = new Rectangle(0,0,this._spScrollBarBlock.width,this._spScrollBarBlock.height);
            }
            this._binder = new EventBinder(null,this).bind(this.targetForMouseEvent,CompactEvent.ENTER_FRAME,this.onEnterFrame).bind(this.targetForMouseEvent,CompactEvent.REMOVED_FROM_STAGE,this.onRemovedFromStage).bind(this.targetForMouseEvent,MouseEvent.MOUSE_WHEEL,this.onMouseWheel).bind(this.targetForMouseEvent,MouseEvent.MOUSE_MOVE,this.onMouseMove).bind(this.targetForMouseEvent,MouseEvent.MOUSE_DOWN,this.onMouseDown).bind(this.targetForMouseEvent,MouseEvent.MOUSE_UP,this.onMouseUp).bind(this.targetForMouseEvent,MouseEvent.ROLL_OUT,this.onRollOut);
         }
         var _loc5_:DOWrapperElement = this._wrapper.wrapEmpty();
         _loc4_ = 0;
         while(_loc4_ < this._spItems.numChildren)
         {
            if(this._pack.getChild([this._spItems.ref,this.prefixOfItem + _loc4_]) != null)
            {
               if(_loc4_ >= this.itemLength)
               {
                  this._pack.setVisible([this._spItems.ref,this.prefixOfItem + _loc4_],false);
               }
            }
            _loc4_++;
         }
         _loc4_ = 0;
         while(_loc4_ < this.itemLength)
         {
            if(this._spItems.getChildW(this.prefixOfItem + _loc4_,_loc5_).isRefNull())
            {
               _loc5_.ref = this.getItemObj(_loc4_);
               _loc5_.name = this.prefixOfItem + _loc4_;
               _loc5_.attachToParent(this._spItems);
            }
            _loc4_++;
         }
         _loc5_.dispose();
         _loc3_.visible = false;
         this.setOffset(this._offset);
      }
      
      public function clearItems() : void
      {
         var _loc1_:int = 0;
         _loc1_ = 0;
         while(_loc1_ < this.itemLength)
         {
            this._spItems.getChildW(this.prefixOfItem + _loc1_).attachToParent(null).disposeGObject();
            _loc1_++;
         }
      }
      
      public function reRender() : void
      {
         var _loc1_:int = 0;
         var _loc2_:DOWrapperElement = this._wrapper.wrapEmpty();
         _loc1_ = 0;
         while(_loc1_ < this.itemLength)
         {
            _loc2_.ref = this.getItemObj(_loc1_);
            _loc2_.name = this.prefixOfItem + _loc1_;
            _loc2_.attachToParent(this._spItems);
            _loc1_++;
         }
         _loc2_.dispose();
         this.setOffset(this._offset);
      }
      
      public function fillToLength() : void
      {
         var _loc1_:DOWrapperElement = this._wrapper.wrapEmpty();
         var _loc2_:int = 0;
         while(_loc2_ < this.itemLength)
         {
            if(this._spItems.getChildW(this.prefixOfItem + _loc2_,_loc1_).isRefNull())
            {
               _loc1_.ref = this.getItemObj(_loc2_);
               _loc1_.name = this.prefixOfItem + _loc2_;
               _loc1_.attachToParent(this._spItems);
            }
            _loc2_++;
         }
         _loc1_.dispose();
         this.setOffset(this._offset);
      }
      
      public function isAtBegin() : Boolean
      {
         return this._offset >= 0;
      }
      
      public function isAtEnd() : Boolean
      {
         var _loc1_:Number = this.computeHeightAbsTotal();
         var _loc2_:Number = this.takeBottomAbs(this._visibleAreaRect) - _loc1_;
         return this._offset <= _loc2_;
      }
      
      public function getOffset() : Number
      {
         return this._offset;
      }
      
      public function setOffset(param1:Number) : Boolean
      {
         var _loc11_:DOWrapperElement = null;
         var _loc12_:Number = NaN;
         var _loc13_:Number = NaN;
         var _loc14_:Number = NaN;
         var _loc15_:DOWrapperElement = null;
         var _loc2_:Boolean = false;
         var _loc3_:Number = this.takeHeightAbs(this._visibleAreaRect);
         var _loc4_:Number = this.computeHeightAbsTotal();
         var _loc5_:Number = 0;
         if(_loc4_ > _loc3_)
         {
            _loc5_ = this.takeBottomAbs(this._visibleAreaRect) - _loc4_;
         }
         if(param1 > 0)
         {
            param1 = 0;
            _loc2_ = true;
         }
         else if(param1 < _loc5_)
         {
            param1 = _loc5_;
            _loc2_ = true;
         }
         this._offset = param1;
         var _loc6_:Number = this.takeBottomAbs(this._visibleAreaRect);
         var _loc7_:Number = this.takeXY(this._visibleAreaRect);
         var _loc8_:Number = _loc7_;
         var _loc9_:DOWrapperElement = this._wrapper.wrapEmpty();
         var _loc10_:int = 0;
         while(_loc10_ < this.itemLength)
         {
            _loc11_ = this._spItems.getChildW(this.prefixOfItem + _loc10_,_loc9_);
            if(this.isOV())
            {
               _loc11_.y = _loc8_ + param1;
               _loc12_ = _loc11_.y;
            }
            else
            {
               _loc11_.x = _loc8_ + param1;
               _loc12_ = _loc11_.x;
            }
            _loc11_.visible = _loc12_ + this.getItemHeightAbsFunc(_loc11_.ref,_loc10_) >= _loc7_ - XList.ITEM_HIDE_GAP && _loc12_ <= _loc6_ + XList.ITEM_HIDE_GAP;
            _loc8_ += this.getItemHeightAbsForNextFunc(_loc11_.ref,_loc10_);
            _loc10_++;
         }
         _loc9_.dispose();
         if(_loc4_ <= _loc3_)
         {
            if(!this._spScrollBar.isRefNull())
            {
               this._spScrollBar.visible = false;
            }
            if(this.moveCallback != null)
            {
               this.moveCallback();
            }
            return _loc2_;
         }
         if(!this._spScrollBar.isRefNull())
         {
            _loc13_ = this.takeHeightAbs(this._spScrollBarBackRef);
            _loc14_ = this.takeHeightAbs(this._scrollBlockBaseSize);
            _loc15_ = this._wrapper.wrapEmpty();
            if(this.isOV())
            {
               if(!this._spScrollBarBlock.getChildW("picBlock",_loc15_).isRefNull())
               {
                  this._spScrollBarBlock.height = _loc15_.height = _loc3_ / _loc4_ * _loc13_;
                  this._spScrollBarBlock.y = param1 / _loc5_ * (_loc13_ - this._spScrollBarBlock.height);
               }
               else
               {
                  this._spScrollBarBlock.scaleY = _loc3_ / _loc4_ * _loc13_ / _loc14_;
                  this._spScrollBarBlock.y = param1 / _loc5_ * (_loc13_ - _loc14_ * this._spScrollBarBlock.scaleY);
               }
            }
            else if(!this._spScrollBarBlock.getChildW("picBlock",_loc15_).isRefNull())
            {
               this._spScrollBarBlock.width = _loc15_.width = _loc3_ / _loc4_ * _loc13_;
               this._spScrollBarBlock.x = param1 / _loc5_ * (_loc13_ - this._spScrollBarBlock.width);
            }
            else
            {
               this._spScrollBarBlock.scaleX = _loc3_ / _loc4_ * _loc13_ / _loc14_;
               this._spScrollBarBlock.x = param1 / _loc5_ * (_loc13_ - _loc14_ * this._spScrollBarBlock.scaleX);
            }
            this._spScrollBar.visible = true;
            _loc15_.dispose();
         }
         if(this.moveCallback != null)
         {
            this.moveCallback();
         }
         return _loc2_;
      }
      
      public function setOffsetDelta(param1:Number) : Boolean
      {
         return this.setOffset(this._offset + param1);
      }
      
      public function setOffsetByIndexIfOutOfRange(param1:int) : Boolean
      {
         var _loc2_:DOWrapperElement = this._spItems.getChildW(this.prefixOfItem + param1);
         var _loc3_:Number = this.takeXY(_loc2_);
         var _loc4_:Number = this.takeBottomAbs(_loc2_);
         var _loc5_:Number = this.takeXY(this._visibleAreaRect);
         var _loc6_:Number = this.takeBottomAbs(this._visibleAreaRect);
         _loc2_.dispose();
         if(_loc3_ < _loc5_)
         {
            return this.setOffsetDelta(_loc5_ - _loc3_);
         }
         if(_loc4_ > _loc6_)
         {
            return this.setOffsetDelta(_loc6_ - _loc4_);
         }
         return false;
      }
      
      public function getLastFullVisibleItemIndex() : int
      {
         var _loc4_:DOWrapperElement = null;
         var _loc5_:Number = NaN;
         var _loc1_:Number = this.takeBottomAbs(this._visibleAreaRect);
         var _loc2_:DOWrapperElement = this._wrapper.wrapEmpty();
         var _loc3_:int = this.itemLength - 1;
         while(_loc3_ >= 0)
         {
            _loc4_ = this._spItems.getChildW(this.prefixOfItem + _loc3_,_loc2_);
            _loc5_ = this.takeXY(_loc4_);
            if(_loc5_ + this.getItemHeightAbsFunc(_loc4_.ref,_loc3_) <= _loc1_)
            {
               _loc2_.dispose();
               return _loc3_;
            }
            _loc3_--;
         }
         _loc2_.dispose();
         return -1;
      }
      
      public function getVisibleItemIndexesRange() : TwoInt
      {
         var _loc6_:DOWrapperElement = null;
         var _loc7_:Number = NaN;
         var _loc1_:TwoInt = new TwoInt(-1,-1);
         var _loc2_:Number = this.takeBottomAbs(this._visibleAreaRect);
         var _loc3_:Number = this.takeXY(this._visibleAreaRect);
         var _loc4_:DOWrapperElement = this._wrapper.wrapEmpty();
         var _loc5_:int = 0;
         while(_loc5_ < this.itemLength)
         {
            _loc6_ = this._spItems.getChildW(this.prefixOfItem + _loc5_,_loc4_);
            _loc7_ = this.takeXY(_loc6_);
            if(_loc1_.i == -1)
            {
               if(_loc7_ + this.getItemHeightAbsFunc(_loc6_.ref,_loc5_) >= _loc3_)
               {
                  _loc1_.i = _loc5_ - 1;
               }
            }
            else if(_loc1_.j == -1)
            {
               if(_loc7_ + this.getItemHeightAbsFunc(_loc6_.ref,_loc5_) >= _loc2_)
               {
                  if(_loc1_.j == -1)
                  {
                     _loc1_.j = _loc5_;
                  }
               }
            }
            _loc5_++;
         }
         _loc4_.dispose();
         return _loc1_;
      }
      
      public function dispose() : void
      {
         this._binder.unBindAll();
         this.killTimeoutCall();
      }
      
      private function isOV() : Boolean
      {
         return this.orientation == XList.ORIENTATION_VERTICAL;
      }
      
      private function computeHeightAbsTotal() : Number
      {
         var _loc1_:int = 0;
         var _loc2_:int = 0;
         while(_loc2_ < this.itemLength)
         {
            if(_loc2_ == this.itemLength - 1)
            {
               _loc1_ += this.getItemHeightAbsFunc(this._spItems.getChild(this.prefixOfItem + _loc2_),_loc2_);
            }
            else
            {
               _loc1_ += this.getItemHeightAbsForNextFunc(this._spItems.getChild(this.prefixOfItem + _loc2_),_loc2_);
            }
            _loc2_++;
         }
         return _loc1_;
      }
      
      private function onEnterFrame(param1:Event) : void
      {
         if(this._clickHelperReactivationReq)
         {
            this.clickHelperOuter.setPausing(false);
            this._clickHelperReactivationReq = false;
         }
      }
      
      private function onRemovedFromStage(param1:Event) : void
      {
         this.dispose();
      }
      
      private function onMouseWheel(param1:MouseEvent) : void
      {
         if(this._mouseDownBlock)
         {
            return;
         }
         if(!this.isInDisplayList())
         {
            return;
         }
         var _loc2_:DOWrapperElement = this._spItems.getChildW("spVisibleArea");
         var _loc3_:Point = _loc2_.moveRefToParent().globalToLocal(param1.stageX,param1.stageY);
         if(this._visibleAreaRect.contains(_loc3_.x,_loc3_.y))
         {
            this.setOffsetDelta(param1.delta * 15);
         }
         _loc2_.dispose();
      }
      
      private function onMouseMove(param1:MouseEvent) : void
      {
         var _loc2_:Number = NaN;
         var _loc3_:Number = NaN;
         var _loc4_:Number = NaN;
         var _loc5_:Number = NaN;
         var _loc6_:Number = NaN;
         var _loc7_:Number = NaN;
         var _loc8_:Number = NaN;
         if(this._mouseDownBlock)
         {
            _loc2_ = this.takeHeightAbs(this._visibleAreaRect);
            _loc3_ = this.takeHeightAbs(this._scrollBlockBaseSize);
            _loc4_ = this.isOV() ? param1.stageY : param1.stageX;
            _loc5_ = this.isOV() ? this.panelScale.y : this.panelScale.x;
            _loc6_ = this.isOV() ? this._spScrollBarBlock.scaleY : this._spScrollBarBlock.scaleX;
            _loc7_ = this._mouseDownXY + (_loc4_ - this._mouseDownStageXY) / _loc5_;
            _loc8_ = _loc3_ * _loc6_;
            if(this._spScrollBarBlock.getChild("picBlock") != null)
            {
               _loc8_ = this.takeHeightAbs(this._spScrollBarBlock);
            }
            this.setOffset(-_loc7_ * (_loc2_ / _loc8_));
         }
         if(this._mouseDown)
         {
            if(this.isOV())
            {
               this.setOffset(this._mouseDownOffset + (param1.stageY - this._mouseDownStageXY) / this.panelScale.y);
            }
            else
            {
               this.setOffset(this._mouseDownOffset + (param1.stageX - this._mouseDownStageXY) / this.panelScale.x);
            }
         }
      }
      
      private function onMouseDown(param1:MouseEvent) : void
      {
         var _loc2_:* = param1.target;
         if(isTypeOf(this._res,GObject))
         {
            _loc2_ = GObject.cast(_loc2_);
         }
         if(_loc2_ == null)
         {
            return;
         }
         if(_loc2_.name == "spScrollBar")
         {
            return;
         }
         var _loc3_:DOWrapperElement = this._wrapper.wrap(_loc2_);
         var _loc4_:DOWrapperElement = this._wrapper.wrap(_loc3_.parent);
         var _loc5_:int = 0;
         while(_loc5_ < XList.DEEP_CHECK)
         {
            if(_loc4_.isRefNull() || _loc4_.ref === this._res)
            {
               break;
            }
            _loc4_.moveRefToParent();
            _loc5_++;
         }
         if(_loc4_.ref != this._res)
         {
            _loc3_.dispose();
            _loc4_.dispose();
            return;
         }
         if(_loc3_.name == "spBlock")
         {
            if(this.isOV())
            {
               this._mouseDownXY = _loc3_.y;
               this._mouseDownStageXY = param1.stageY;
            }
            else
            {
               this._mouseDownXY = _loc3_.x;
               this._mouseDownStageXY = param1.stageX;
            }
            this._mouseDownBlock = true;
         }
         else
         {
            if(this.isOV())
            {
               this._mouseDownStageXY = param1.stageY;
            }
            else
            {
               this._mouseDownStageXY = param1.stageX;
            }
            this._mouseDownOffset = this._offset;
            this._mouseDownTimestamp = new Date().getTime();
            this._mouseDown = true;
         }
         _loc3_.dispose();
         _loc4_.dispose();
         this.killTimeoutCall();
      }
      
      private function onMouseUp(param1:MouseEvent) : void
      {
         var _loc2_:Number = NaN;
         var _loc3_:Number = NaN;
         var _loc4_:Number = NaN;
         var _loc5_:Number = NaN;
         var _loc6_:Number = NaN;
         var _loc7_:Number = NaN;
         var _loc8_:Number = NaN;
         this._mouseDownBlock = false;
         if(this._mouseDown)
         {
            _loc2_ = this.isOV() ? param1.stageY : param1.stageX;
            _loc3_ = _loc2_ - this._mouseDownStageXY;
            _loc4_ = _loc3_;
            if(_loc4_ < 0)
            {
               _loc4_ = -_loc4_;
            }
            if(_loc4_ > XList.INERTIA_DISTANCE_THRESHOLD)
            {
               _loc5_ = Number(XList.INERTIA_REFRESHING_DELAY);
               _loc6_ = new Date().getTime() - this._mouseDownTimestamp;
               _loc7_ = _loc4_ / _loc6_;
               _loc8_ = Number(XList.INERTIA_BEGIN_SPEED_FACTOR);
               if(_loc7_ > XList.INERTIA_SPEED_THRESHOLD)
               {
                  this.moveTimeout(_loc5_,_loc7_ * _loc8_,_loc3_ < 0 ? -1 : 1);
               }
               this.clickHelperOuter.setPausing(true);
               this._clickHelperReactivationReq = true;
            }
            this._mouseDown = false;
         }
      }
      
      private function onRollOut(param1:MouseEvent) : void
      {
         if(param1.target === param1.currentTarget)
         {
            this._mouseDownBlock = false;
         }
      }
      
      private function isInDisplayList() : Boolean
      {
         if(this._res is DisplayObject)
         {
            return (this._res as DisplayObject).stage != null;
         }
         var _loc1_:GComponent = this._res;
         var _loc2_:String = _loc1_.name;
         while(!(_loc1_ == null || _loc1_.displayObject.parent == null))
         {
            _loc1_ = _loc1_.parent;
            if(_loc1_ == this._root)
            {
               return true;
            }
         }
         return false;
      }
      
      private function killTimeoutCall() : void
      {
         if(this._timeoutEffective)
         {
            clearTimeout(this._timeoutUID);
            this._timeoutEffective = false;
         }
      }
      
      private function moveTimeout(param1:Number, param2:Number, param3:Number) : void
      {
         var self:XList = null;
         var delay:Number = param1;
         var speed:Number = param2;
         var sign:Number = param3;
         self = this;
         this._timeoutEffective = true;
         this._timeoutUID = setTimeout(function():*
         {
            self.killTimeoutCall();
            if(!self.isInDisplayList())
            {
               return;
            }
            var _loc1_:* = self.setOffsetDelta(speed * delay * sign);
            if(!_loc1_)
            {
               if(speed - XList.INERTIA_SPEED_DECAY > 0)
               {
                  self.moveTimeout(delay,speed - XList.INERTIA_SPEED_DECAY,sign);
               }
            }
         },delay);
      }
      
      private function takeXY(param1:Object) : Number
      {
         if(isTypeOf(param1,Rectangle))
         {
            return this.isOV() ? (param1 as Rectangle).y : (param1 as Rectangle).x;
         }
         if(isTypeOf(param1,DOWrapperElement))
         {
            return this.isOV() ? (param1 as DOWrapperElement).y : (param1 as DOWrapperElement).x;
         }
         throw new Error("Invalid type: " + param1);
      }
      
      private function takeHeightAbs(param1:Object) : Number
      {
         if(isTypeOf(param1,Rectangle))
         {
            return this.isOV() ? (param1 as Rectangle).height : (param1 as Rectangle).width;
         }
         if(isTypeOf(param1,DOWrapperElement))
         {
            return this.isOV() ? (param1 as DOWrapperElement).height : (param1 as DOWrapperElement).width;
         }
         throw new Error("Invalid type: " + param1);
      }
      
      private function takeBottomAbs(param1:Object) : Number
      {
         return this.takeXY(param1) + this.takeHeightAbs(param1);
      }
   }
}

