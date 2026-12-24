// LATER: decompiled from the live library_fairygui.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package com.fairygui
{
   import com.fairygui.event.GTouchEvent;
   import com.fairygui.tween.GTween;
   import com.fairygui.tween.GTweener;
   import com.fairygui.utils.GTimers;
   import com.fairygui.utils.ToolSet;
   import flash.display.DisplayObject;
   import flash.display.Sprite;
   import flash.events.Event;
   import flash.events.EventDispatcher;
   import flash.events.MouseEvent;
   import flash.geom.Point;
   import flash.geom.Rectangle;
   import flash.text.TextField;
   import flash.text.TextFieldType;
   import flash.ui.Mouse;
   import flash.utils.getTimer;
   
   [Event(name="pullUpRelease",type="flash.events.Event")]
   [Event(name="pullDownRelease",type="flash.events.Event")]
   [Event(name="scrollEnd",type="flash.events.Event")]
   [Event(name="scroll",type="flash.events.Event")]
   public class ScrollPane extends EventDispatcher
   {
      
      public static var draggingPane:ScrollPane;
      
      private static var _gestureFlag:int = 0;
      
      private static var sHelperPoint:Point = new Point();
      
      private static var sHelperRect:Rectangle = new Rectangle();
      
      private static var sEndPos:Point = new Point();
      
      private static var sOldChange:Point = new Point();
      
      public static const SCROLL_END:String = "scrollEnd";
      
      public static const PULL_DOWN_RELEASE:String = "pullDownRelease";
      
      public static const PULL_UP_RELEASE:String = "pullUpRelease";
      
      public static const TWEEN_TIME_GO:Number = 0.5;
      
      public static const TWEEN_TIME_DEFAULT:Number = 0.3;
      
      public static const PULL_RATIO:Number = 0.5;
      
      private var _owner:GComponent;
      
      private var _container:Sprite;
      
      private var _maskContainer:Sprite;
      
      private var _alignContainer:Sprite;
      
      private var _scrollType:int;
      
      private var _scrollStep:int;
      
      private var _mouseWheelStep:int;
      
      private var _decelerationRate:Number;
      
      private var _scrollBarMargin:Margin;
      
      private var _bouncebackEffect:Boolean;
      
      private var _touchEffect:Boolean;
      
      private var _scrollBarDisplayAuto:Boolean;
      
      private var _vScrollNone:Boolean;
      
      private var _hScrollNone:Boolean;
      
      private var _needRefresh:Boolean;
      
      private var _refreshBarAxis:String;
      
      private var _displayOnLeft:Boolean;
      
      private var _snapToItem:Boolean;
      
      internal var _displayInDemand:Boolean;
      
      private var _mouseWheelEnabled:Boolean;
      
      private var _pageMode:Boolean;
      
      private var _inertiaDisabled:Boolean;
      
      private var _floating:Boolean;
      
      private var _xPos:Number;
      
      private var _yPos:Number;
      
      private var _viewSize:Point;
      
      private var _contentSize:Point;
      
      private var _overlapSize:Point;
      
      private var _pageSize:Point;
      
      private var _containerPos:Point;
      
      private var _beginTouchPos:Point;
      
      private var _lastTouchPos:Point;
      
      private var _lastTouchGlobalPos:Point;
      
      private var _velocity:Point;
      
      private var _velocityScale:Number;
      
      private var _lastMoveTime:Number;
      
      private var _isHoldAreaDone:Boolean;
      
      private var _aniFlag:int;
      
      internal var _loop:int;
      
      private var _headerLockedSize:int;
      
      private var _footerLockedSize:int;
      
      private var _refreshEventDispatching:Boolean;
      
      private var _hover:Boolean;
      
      private var _tweening:int;
      
      private var _tweenTime:Point;
      
      private var _tweenDuration:Point;
      
      private var _tweenStart:Point;
      
      private var _tweenChange:Point;
      
      private var _pageController:Controller;
      
      private var _hzScrollBar:GScrollBar;
      
      private var _vtScrollBar:GScrollBar;
      
      private var _header:GComponent;
      
      private var _footer:GComponent;
      
      public var isDragged:Boolean;
      
      public function ScrollPane(param1:GComponent, param2:int, param3:Margin, param4:int, param5:int, param6:String, param7:String, param8:String, param9:String)
      {
         var _loc10_:String = null;
         super();
         this._owner = param1;
         param1.opaque = true;
         this._maskContainer = new Sprite();
         this._maskContainer.mouseEnabled = false;
         this._owner._rootContainer.addChild(this._maskContainer);
         this._container = this._owner._container;
         this._container.x = 0;
         this._container.y = 0;
         this._container.mouseEnabled = false;
         this._maskContainer.addChild(this._container);
         this._scrollBarMargin = param3;
         this._scrollType = param2;
         this._scrollStep = UIConfig.defaultScrollStep;
         this._mouseWheelStep = this._scrollStep * 2;
         this._decelerationRate = UIConfig.defaultScrollDecelerationRate;
         this._displayOnLeft = (param5 & 1) != 0;
         this._snapToItem = (param5 & 2) != 0;
         this._displayInDemand = (param5 & 4) != 0;
         this._pageMode = (param5 & 8) != 0;
         if(Boolean(param5 & 0x10))
         {
            this._touchEffect = true;
         }
         else if(Boolean(param5 & 0x20))
         {
            this._touchEffect = false;
         }
         else
         {
            this._touchEffect = UIConfig.defaultScrollTouchEffect;
         }
         if(Boolean(param5 & 0x40))
         {
            this._bouncebackEffect = true;
         }
         else if(Boolean(param5 & 0x80))
         {
            this._bouncebackEffect = false;
         }
         else
         {
            this._bouncebackEffect = UIConfig.defaultScrollBounceEffect;
         }
         this._inertiaDisabled = (param5 & 0x0100) != 0;
         this._floating = (param5 & 0x0400) != 0;
         if((param5 & 0x0200) == 0)
         {
            this._maskContainer.scrollRect = new Rectangle();
         }
         this._mouseWheelEnabled = true;
         this._xPos = 0;
         this._yPos = 0;
         this._aniFlag = 0;
         this._footerLockedSize = 0;
         this._headerLockedSize = 0;
         if(param4 == ScrollBarDisplayType.Default)
         {
            param4 = UIConfig.defaultScrollBarDisplay;
         }
         this._viewSize = new Point();
         this._contentSize = new Point();
         this._pageSize = new Point(1,1);
         this._overlapSize = new Point();
         this._tweenTime = new Point();
         this._tweenStart = new Point();
         this._tweenDuration = new Point();
         this._tweenChange = new Point();
         this._velocity = new Point();
         this._containerPos = new Point();
         this._beginTouchPos = new Point();
         this._lastTouchPos = new Point();
         this._lastTouchGlobalPos = new Point();
         if(param4 != ScrollBarDisplayType.Hidden)
         {
            if(this._scrollType == ScrollType.Both || this._scrollType == ScrollType.Vertical)
            {
               _loc10_ = Boolean(param6) ? param6 : UIConfig.verticalScrollBar;
               if(Boolean(_loc10_))
               {
                  this._vtScrollBar = UIPackage.createObjectFromURL(_loc10_) as GScrollBar;
                  if(!this._vtScrollBar)
                  {
                     throw new Error("cannot create scrollbar from " + _loc10_);
                  }
                  this._vtScrollBar.setScrollPane(this,true);
                  this._owner._rootContainer.addChild(this._vtScrollBar.displayObject);
               }
            }
            if(this._scrollType == ScrollType.Both || this._scrollType == ScrollType.Horizontal)
            {
               _loc10_ = Boolean(param7) ? param7 : UIConfig.horizontalScrollBar;
               if(Boolean(_loc10_))
               {
                  this._hzScrollBar = UIPackage.createObjectFromURL(_loc10_) as GScrollBar;
                  if(!this._hzScrollBar)
                  {
                     throw new Error("cannot create scrollbar from " + _loc10_);
                  }
                  this._hzScrollBar.setScrollPane(this,false);
                  this._owner._rootContainer.addChild(this._hzScrollBar.displayObject);
               }
            }
            this._scrollBarDisplayAuto = param4 == ScrollBarDisplayType.Auto;
            if(this._scrollBarDisplayAuto)
            {
               if(Boolean(this._vtScrollBar))
               {
                  this._vtScrollBar.displayObject.visible = false;
               }
               if(Boolean(this._hzScrollBar))
               {
                  this._hzScrollBar.displayObject.visible = false;
               }
               if(Mouse.supportsCursor)
               {
                  this._owner._rootContainer.addEventListener(MouseEvent.ROLL_OVER,this.__rollOver);
                  this._owner._rootContainer.addEventListener(MouseEvent.ROLL_OUT,this.__rollOut);
               }
            }
         }
         else
         {
            this._mouseWheelEnabled = false;
         }
         if(Boolean(param8))
         {
            this._header = UIPackage.createObjectFromURL(param8) as GComponent;
            if(this._header == null)
            {
               throw new Error("FairyGUI: cannot create scrollPane header from " + param8);
            }
         }
         if(Boolean(param9))
         {
            this._footer = UIPackage.createObjectFromURL(param9) as GComponent;
            if(this._footer == null)
            {
               throw new Error("FairyGUI: cannot create scrollPane footer from " + param9);
            }
         }
         if(this._header != null || this._footer != null)
         {
            this._refreshBarAxis = this._scrollType == ScrollType.Both || this._scrollType == ScrollType.Vertical ? "y" : "x";
         }
         this.setSize(param1.width,param1.height);
         this._owner._rootContainer.addEventListener(MouseEvent.MOUSE_WHEEL,this.__mouseWheel);
         this._owner.addEventListener(GTouchEvent.BEGIN,this.__mouseDown);
         this._owner.addEventListener(GTouchEvent.END,this.__mouseUp);
      }
      
      private static function easeFunc(param1:Number, param2:Number) : Number
      {
         param1 = param1 / param2 - 1;
         return param1 * param1 * param1 + 1;
      }
      
      public function dispose() : void
      {
         if(this._tweening != 0)
         {
            GTimers.inst.remove(this.tweenUpdate);
         }
         this._pageController = null;
         if(this._hzScrollBar != null)
         {
            this._hzScrollBar.dispose();
         }
         if(this._vtScrollBar != null)
         {
            this._vtScrollBar.dispose();
         }
         if(this._header != null)
         {
            this._header.dispose();
         }
         if(this._footer != null)
         {
            this._footer.dispose();
         }
      }
      
      public function get owner() : GComponent
      {
         return this._owner;
      }
      
      public function get hzScrollBar() : GScrollBar
      {
         return this._hzScrollBar;
      }
      
      public function get vtScrollBar() : GScrollBar
      {
         return this._vtScrollBar;
      }
      
      public function get header() : GComponent
      {
         return this._header;
      }
      
      public function get footer() : GComponent
      {
         return this._footer;
      }
      
      public function get bouncebackEffect() : Boolean
      {
         return this._bouncebackEffect;
      }
      
      public function set bouncebackEffect(param1:Boolean) : void
      {
         this._bouncebackEffect = param1;
      }
      
      public function get touchEffect() : Boolean
      {
         return this._touchEffect;
      }
      
      public function set touchEffect(param1:Boolean) : void
      {
         this._touchEffect = param1;
      }
      
      [Deprecated(replacement="ScrollPane.scrollStep")]
      public function set scrollSpeed(param1:int) : void
      {
         this.scrollStep = param1;
      }
      
      [Deprecated(replacement="ScrollPane.scrollStep")]
      public function get scrollSpeed() : int
      {
         return this.scrollStep;
      }
      
      public function set scrollStep(param1:int) : void
      {
         this._scrollStep = param1;
         if(this._scrollStep == 0)
         {
            this._scrollStep = UIConfig.defaultScrollStep;
         }
         this._mouseWheelStep = this._scrollStep * 2;
      }
      
      public function get scrollStep() : int
      {
         return this._scrollStep;
      }
      
      public function get snapToItem() : Boolean
      {
         return this._snapToItem;
      }
      
      public function set snapToItem(param1:Boolean) : void
      {
         this._snapToItem = param1;
      }
      
      public function get mouseWheelEnabled() : Boolean
      {
         return this._mouseWheelEnabled;
      }
      
      public function set mouseWheelEnabled(param1:Boolean) : void
      {
         this._mouseWheelEnabled = param1;
      }
      
      public function get decelerationRate() : Number
      {
         return this._decelerationRate;
      }
      
      public function set decelerationRate(param1:Number) : void
      {
         this._decelerationRate = param1;
      }
      
      public function get percX() : Number
      {
         return this._overlapSize.x == 0 ? 0 : this._xPos / this._overlapSize.x;
      }
      
      public function set percX(param1:Number) : void
      {
         this.setPercX(param1,false);
      }
      
      public function setPercX(param1:Number, param2:Boolean = false) : void
      {
         this._owner.ensureBoundsCorrect();
         this.setPosX(this._overlapSize.x * ToolSet.clamp01(param1),param2);
      }
      
      public function get percY() : Number
      {
         return this._overlapSize.y == 0 ? 0 : this._yPos / this._overlapSize.y;
      }
      
      public function set percY(param1:Number) : void
      {
         this.setPercY(param1,false);
      }
      
      public function setPercY(param1:Number, param2:Boolean = false) : void
      {
         this._owner.ensureBoundsCorrect();
         this.setPosY(this._overlapSize.y * ToolSet.clamp01(param1),param2);
      }
      
      public function get posX() : Number
      {
         return this._xPos;
      }
      
      public function set posX(param1:Number) : void
      {
         this.setPosX(param1,false);
      }
      
      public function setPosX(param1:Number, param2:Boolean = false) : void
      {
         this._owner.ensureBoundsCorrect();
         if(this._loop == 1)
         {
            param1 = this.loopCheckingNewPos(param1,"x");
         }
         param1 = ToolSet.clamp(param1,0,this._overlapSize.x);
         if(param1 != this._xPos)
         {
            this._xPos = param1;
            this.posChanged(param2);
         }
      }
      
      public function get posY() : Number
      {
         return this._yPos;
      }
      
      public function set posY(param1:Number) : void
      {
         this.setPosY(param1,false);
      }
      
      public function setPosY(param1:Number, param2:Boolean = false) : void
      {
         this._owner.ensureBoundsCorrect();
         if(this._loop == 1)
         {
            param1 = this.loopCheckingNewPos(param1,"y");
         }
         param1 = ToolSet.clamp(param1,0,this._overlapSize.y);
         if(param1 != this._yPos)
         {
            this._yPos = param1;
            this.posChanged(param2);
         }
      }
      
      public function get contentWidth() : Number
      {
         return this._contentSize.x;
      }
      
      public function get contentHeight() : Number
      {
         return this._contentSize.y;
      }
      
      public function get viewWidth() : Number
      {
         return this._viewSize.x;
      }
      
      public function set viewWidth(param1:Number) : void
      {
         param1 = param1 + this._owner.margin.left + this._owner.margin.right;
         if(this._vtScrollBar != null && !this._floating)
         {
            param1 += this._vtScrollBar.width;
         }
         this._owner.width = param1;
      }
      
      public function get viewHeight() : Number
      {
         return this._viewSize.y;
      }
      
      public function set viewHeight(param1:Number) : void
      {
         param1 = param1 + this._owner.margin.top + this._owner.margin.bottom;
         if(this._hzScrollBar != null && !this._floating)
         {
            param1 += this._hzScrollBar.height;
         }
         this._owner.height = param1;
      }
      
      public function get currentPageX() : int
      {
         if(!this._pageMode)
         {
            return 0;
         }
         var _loc1_:int = Math.floor(this._xPos / this._pageSize.x);
         if(this._xPos - _loc1_ * this._pageSize.x > this._pageSize.x * 0.5)
         {
            _loc1_++;
         }
         return _loc1_;
      }
      
      public function set currentPageX(param1:int) : void
      {
         this.setCurrentPageX(param1,false);
      }
      
      public function get currentPageY() : int
      {
         if(!this._pageMode)
         {
            return 0;
         }
         var _loc1_:int = Math.floor(this._yPos / this._pageSize.y);
         if(this._yPos - _loc1_ * this._pageSize.y > this._pageSize.y * 0.5)
         {
            _loc1_++;
         }
         return _loc1_;
      }
      
      public function set currentPageY(param1:int) : void
      {
         this.setCurrentPageY(param1,false);
      }
      
      public function setCurrentPageX(param1:int, param2:Boolean) : void
      {
         this._owner.ensureBoundsCorrect();
         if(this._pageMode && this._overlapSize.x > 0)
         {
            this.setPosX(param1 * this._pageSize.x,param2);
         }
      }
      
      public function setCurrentPageY(param1:int, param2:Boolean) : void
      {
         this._owner.ensureBoundsCorrect();
         if(this._pageMode && this._overlapSize.y > 0)
         {
            this.setPosY(param1 * this._pageSize.y,param2);
         }
      }
      
      public function get isBottomMost() : Boolean
      {
         return this._yPos == this._overlapSize.y || this._overlapSize.y == 0;
      }
      
      public function get isRightMost() : Boolean
      {
         return this._xPos == this._overlapSize.x || this._overlapSize.x == 0;
      }
      
      public function get pageController() : Controller
      {
         return this._pageController;
      }
      
      public function set pageController(param1:Controller) : void
      {
         this._pageController = param1;
      }
      
      public function get scrollingPosX() : Number
      {
         return ToolSet.clamp(-this._container.x,0,this._overlapSize.x);
      }
      
      public function get scrollingPosY() : Number
      {
         return ToolSet.clamp(-this._container.y,0,this._overlapSize.y);
      }
      
      public function scrollTop(param1:Boolean = false) : void
      {
         this.setPercY(0,param1);
      }
      
      public function scrollBottom(param1:Boolean = false) : void
      {
         this.setPercY(1,param1);
      }
      
      public function scrollUp(param1:Number = 1, param2:Boolean = false) : void
      {
         if(this._pageMode)
         {
            this.setPosY(this._yPos - this._pageSize.y * param1,param2);
         }
         else
         {
            this.setPosY(this._yPos - this._scrollStep * param1,param2);
         }
      }
      
      public function scrollDown(param1:Number = 1, param2:Boolean = false) : void
      {
         if(this._pageMode)
         {
            this.setPosY(this._yPos + this._pageSize.y * param1,param2);
         }
         else
         {
            this.setPosY(this._yPos + this._scrollStep * param1,param2);
         }
      }
      
      public function scrollLeft(param1:Number = 1, param2:Boolean = false) : void
      {
         if(this._pageMode)
         {
            this.setPosX(this._xPos - this._pageSize.x * param1,param2);
         }
         else
         {
            this.setPosX(this._xPos - this._scrollStep * param1,param2);
         }
      }
      
      public function scrollRight(param1:Number = 1, param2:Boolean = false) : void
      {
         if(this._pageMode)
         {
            this.setPosX(this._xPos + this._pageSize.x * param1,param2);
         }
         else
         {
            this.setPosX(this._xPos + this._scrollStep * param1,param2);
         }
      }
      
      public function scrollToView(param1:*, param2:Boolean = false, param3:Boolean = false) : void
      {
         var _loc4_:Rectangle = null;
         var _loc5_:Number = NaN;
         var _loc6_:Number = NaN;
         this._owner.ensureBoundsCorrect();
         if(this._needRefresh)
         {
            this.refresh();
         }
         if(param1 is GObject)
         {
            if(param1.parent != this._owner)
            {
               GObject(param1).parent.localToGlobalRect(param1.x,param1.y,param1.width,param1.height,sHelperRect);
               _loc4_ = this._owner.globalToLocalRect(sHelperRect.x,sHelperRect.y,sHelperRect.width,sHelperRect.height,sHelperRect);
            }
            else
            {
               _loc4_ = sHelperRect;
               _loc4_.setTo(param1.x,param1.y,param1.width,param1.height);
            }
         }
         else
         {
            _loc4_ = Rectangle(param1);
         }
         if(this._overlapSize.y > 0)
         {
            _loc5_ = this._yPos + this._viewSize.y;
            if(param3 || _loc4_.y <= this._yPos || _loc4_.height >= this._viewSize.y)
            {
               if(this._pageMode)
               {
                  this.setPosY(Math.floor(_loc4_.y / this._pageSize.y) * this._pageSize.y,param2);
               }
               else
               {
                  this.setPosY(_loc4_.y,param2);
               }
            }
            else if(_loc4_.y + _loc4_.height > _loc5_)
            {
               if(this._pageMode)
               {
                  this.setPosY(Math.floor(_loc4_.y / this._pageSize.y) * this._pageSize.y,param2);
               }
               else if(_loc4_.height <= this._viewSize.y / 2)
               {
                  this.setPosY(_loc4_.y + _loc4_.height * 2 - this._viewSize.y,param2);
               }
               else
               {
                  this.setPosY(_loc4_.y + _loc4_.height - this._viewSize.y,param2);
               }
            }
         }
         if(this._overlapSize.x > 0)
         {
            _loc6_ = this._xPos + this._viewSize.x;
            if(param3 || _loc4_.x <= this._xPos || _loc4_.width >= this._viewSize.x)
            {
               if(this._pageMode)
               {
                  this.setPosX(Math.floor(_loc4_.x / this._pageSize.x) * this._pageSize.x,param2);
               }
               else
               {
                  this.setPosX(_loc4_.x,param2);
               }
            }
            else if(_loc4_.x + _loc4_.width > _loc6_)
            {
               if(this._pageMode)
               {
                  this.setPosX(Math.floor(_loc4_.x / this._pageSize.x) * this._pageSize.x,param2);
               }
               else if(_loc4_.width <= this._viewSize.x / 2)
               {
                  this.setPosX(_loc4_.x + _loc4_.width * 2 - this._viewSize.x,param2);
               }
               else
               {
                  this.setPosX(_loc4_.x + _loc4_.width - this._viewSize.x,param2);
               }
            }
         }
         if(!param2 && this._needRefresh)
         {
            this.refresh();
         }
      }
      
      public function isChildInView(param1:GObject) : Boolean
      {
         var _loc2_:Number = NaN;
         if(this._overlapSize.y > 0)
         {
            _loc2_ = param1.y + this._container.y;
            if(_loc2_ < -param1.height || _loc2_ > this._viewSize.y)
            {
               return false;
            }
         }
         if(this._overlapSize.x > 0)
         {
            _loc2_ = param1.x + this._container.x;
            if(_loc2_ < -param1.width || _loc2_ > this._viewSize.x)
            {
               return false;
            }
         }
         return true;
      }
      
      public function cancelDragging() : void
      {
         this._owner.removeEventListener(GTouchEvent.DRAG,this.__mouseMove);
         if(draggingPane == this)
         {
            draggingPane = null;
         }
         _gestureFlag = 0;
         this.isDragged = false;
         this._maskContainer.mouseChildren = true;
      }
      
      public function lockHeader(param1:int) : void
      {
         if(this._headerLockedSize == param1)
         {
            return;
         }
         this._headerLockedSize = param1;
         if(!this._refreshEventDispatching && this._container[this._refreshBarAxis] >= 0)
         {
            this._tweenStart.setTo(this._container.x,this._container.y);
            this._tweenChange.setTo(0,0);
            this._tweenChange[this._refreshBarAxis] = this._headerLockedSize - this._tweenStart[this._refreshBarAxis];
            this._tweenDuration.setTo(TWEEN_TIME_DEFAULT,TWEEN_TIME_DEFAULT);
            this.startTween(2);
         }
      }
      
      public function lockFooter(param1:int) : void
      {
         var _loc2_:Number = NaN;
         if(this._footerLockedSize == param1)
         {
            return;
         }
         this._footerLockedSize = param1;
         if(!this._refreshEventDispatching && this._container[this._refreshBarAxis] <= -this._overlapSize[this._refreshBarAxis])
         {
            this._tweenStart.setTo(this._container.x,this._container.y);
            this._tweenChange.setTo(0,0);
            _loc2_ = Number(this._overlapSize[this._refreshBarAxis]);
            if(_loc2_ == 0)
            {
               _loc2_ = Math.max(this._contentSize[this._refreshBarAxis] + this._footerLockedSize - this._viewSize[this._refreshBarAxis],0);
            }
            else
            {
               _loc2_ += this._footerLockedSize;
            }
            this._tweenChange[this._refreshBarAxis] = -_loc2_ - this._tweenStart[this._refreshBarAxis];
            this._tweenDuration.setTo(TWEEN_TIME_DEFAULT,TWEEN_TIME_DEFAULT);
            this.startTween(2);
         }
      }
      
      internal function onOwnerSizeChanged() : void
      {
         this.setSize(this._owner.width,this._owner.height);
         this.posChanged(false);
      }
      
      internal function handleControllerChanged(param1:Controller) : void
      {
         if(this._pageController == param1)
         {
            if(this._scrollType == ScrollType.Horizontal)
            {
               this.setCurrentPageX(param1.selectedIndex,true);
            }
            else
            {
               this.setCurrentPageY(param1.selectedIndex,true);
            }
         }
      }
      
      private function updatePageController() : void
      {
         var _loc1_:int = 0;
         var _loc2_:Controller = null;
         if(this._pageController != null && !this._pageController.changing)
         {
            if(this._scrollType == ScrollType.Horizontal)
            {
               _loc1_ = this.currentPageX;
            }
            else
            {
               _loc1_ = this.currentPageY;
            }
            if(_loc1_ < this._pageController.pageCount)
            {
               _loc2_ = this._pageController;
               this._pageController = null;
               _loc2_.selectedIndex = _loc1_;
               this._pageController = _loc2_;
            }
         }
      }
      
      internal function adjustMaskContainer() : void
      {
         var _loc1_:Number = NaN;
         var _loc2_:Number = NaN;
         if(this._displayOnLeft && this._vtScrollBar != null && !this._floating)
         {
            _loc1_ = Math.floor(this._owner.margin.left + this._vtScrollBar.width);
         }
         else
         {
            _loc1_ = Math.floor(this._owner.margin.left);
         }
         _loc2_ = Math.floor(this._owner.margin.top);
         this._maskContainer.x = _loc1_;
         this._maskContainer.y = _loc2_;
         if(this._owner._alignOffset.x != 0 || this._owner._alignOffset.y != 0)
         {
            if(this._alignContainer == null)
            {
               this._alignContainer = new Sprite();
               this._alignContainer.mouseEnabled = false;
               this._maskContainer.addChild(this._alignContainer);
               this._alignContainer.addChild(this._container);
            }
            this._alignContainer.x = this._owner._alignOffset.x;
            this._alignContainer.y = this._owner._alignOffset.y;
         }
         else if(Boolean(this._alignContainer))
         {
            this._alignContainer.x = this._alignContainer.y = 0;
         }
      }
      
      private function setSize(param1:Number, param2:Number) : void
      {
         this.adjustMaskContainer();
         if(Boolean(this._hzScrollBar))
         {
            this._hzScrollBar.y = param2 - this._hzScrollBar.height;
            if(Boolean(this._vtScrollBar))
            {
               this._hzScrollBar.width = param1 - this._vtScrollBar.width - this._scrollBarMargin.left - this._scrollBarMargin.right;
               if(this._displayOnLeft)
               {
                  this._hzScrollBar.x = this._scrollBarMargin.left + this._vtScrollBar.width;
               }
               else
               {
                  this._hzScrollBar.x = this._scrollBarMargin.left;
               }
            }
            else
            {
               this._hzScrollBar.width = param1 - this._scrollBarMargin.left - this._scrollBarMargin.right;
               this._hzScrollBar.x = this._scrollBarMargin.left;
            }
         }
         if(Boolean(this._vtScrollBar))
         {
            if(!this._displayOnLeft)
            {
               this._vtScrollBar.x = param1 - this._vtScrollBar.width;
            }
            if(Boolean(this._hzScrollBar))
            {
               this._vtScrollBar.height = param2 - this._hzScrollBar.height - this._scrollBarMargin.top - this._scrollBarMargin.bottom;
            }
            else
            {
               this._vtScrollBar.height = param2 - this._scrollBarMargin.top - this._scrollBarMargin.bottom;
            }
            this._vtScrollBar.y = this._scrollBarMargin.top;
         }
         this._viewSize.x = param1;
         this._viewSize.y = param2;
         if(Boolean(this._hzScrollBar) && !this._floating)
         {
            this._viewSize.y -= this._hzScrollBar.height;
         }
         if(Boolean(this._vtScrollBar) && !this._floating)
         {
            this._viewSize.x -= this._vtScrollBar.width;
         }
         this._viewSize.x -= this._owner.margin.left + this._owner.margin.right;
         this._viewSize.y -= this._owner.margin.top + this._owner.margin.bottom;
         this._viewSize.x = Math.max(1,this._viewSize.x);
         this._viewSize.y = Math.max(1,this._viewSize.y);
         this._pageSize.x = this._viewSize.x;
         this._pageSize.y = this._viewSize.y;
         this.handleSizeChanged();
      }
      
      internal function setContentSize(param1:Number, param2:Number) : void
      {
         if(this._contentSize.x == param1 && this._contentSize.y == param2)
         {
            return;
         }
         this._contentSize.x = param1;
         this._contentSize.y = param2;
         this.handleSizeChanged();
      }
      
      internal function changeContentSizeOnScrolling(param1:Number, param2:Number, param3:Number, param4:Number) : void
      {
         var _loc5_:Boolean = this._xPos == this._overlapSize.x;
         var _loc6_:Boolean = this._yPos == this._overlapSize.y;
         this._contentSize.x += param1;
         this._contentSize.y += param2;
         this.handleSizeChanged();
         if(this._tweening == 1)
         {
            if(param1 != 0 && _loc5_ && this._tweenChange.x < 0)
            {
               this._xPos = this._overlapSize.x;
               this._tweenChange.x = -this._xPos - this._tweenStart.x;
            }
            if(param2 != 0 && _loc6_ && this._tweenChange.y < 0)
            {
               this._yPos = this._overlapSize.y;
               this._tweenChange.y = -this._yPos - this._tweenStart.y;
            }
         }
         else if(this._tweening == 2)
         {
            if(param3 != 0)
            {
               this._container.x -= param3;
               this._tweenStart.x -= param3;
               this._xPos = -this._container.x;
            }
            if(param4 != 0)
            {
               this._container.y -= param4;
               this._tweenStart.y -= param4;
               this._yPos = -this._container.y;
            }
         }
         else if(this.isDragged)
         {
            if(param3 != 0)
            {
               this._container.x -= param3;
               this._containerPos.x -= param3;
               this._xPos = -this._container.x;
            }
            if(param4 != 0)
            {
               this._container.y -= param4;
               this._containerPos.y -= param4;
               this._yPos = -this._container.y;
            }
         }
         else
         {
            if(param1 != 0 && _loc5_)
            {
               this._xPos = this._overlapSize.x;
               this._container.x = -this._xPos;
            }
            if(param2 != 0 && _loc6_)
            {
               this._yPos = this._overlapSize.y;
               this._container.y = -this._yPos;
            }
         }
         if(this._pageMode)
         {
            this.updatePageController();
         }
      }
      
      private function handleSizeChanged(param1:Boolean = false) : void
      {
         var _loc3_:Number = NaN;
         if(this._displayInDemand)
         {
            this._vScrollNone = this._contentSize.y <= this._viewSize.y;
            this._hScrollNone = this._contentSize.x <= this._viewSize.x;
         }
         if(Boolean(this._vtScrollBar))
         {
            if(this._contentSize.y == 0)
            {
               this._vtScrollBar.setDisplayPerc(0);
            }
            else
            {
               this._vtScrollBar.setDisplayPerc(Math.min(1,this._viewSize.y / this._contentSize.y));
            }
         }
         if(Boolean(this._hzScrollBar))
         {
            if(this._contentSize.x == 0)
            {
               this._hzScrollBar.setDisplayPerc(0);
            }
            else
            {
               this._hzScrollBar.setDisplayPerc(Math.min(1,this._viewSize.x / this._contentSize.x));
            }
         }
         this.updateScrollBarVisible();
         var _loc2_:Rectangle = this._maskContainer.scrollRect;
         if(Boolean(_loc2_))
         {
            _loc2_.width = this._viewSize.x;
            _loc2_.height = this._viewSize.y;
            if(this._vScrollNone && Boolean(this._vtScrollBar))
            {
               _loc2_.width += this._vtScrollBar.width;
            }
            if(this._hScrollNone && Boolean(this._hzScrollBar))
            {
               _loc2_.height += this._hzScrollBar.height;
            }
            this._maskContainer.scrollRect = _loc2_;
         }
         if(this._scrollType == ScrollType.Horizontal || this._scrollType == ScrollType.Both)
         {
            this._overlapSize.x = Math.ceil(Math.max(0,this._contentSize.x - this._viewSize.x));
         }
         else
         {
            this._overlapSize.x = 0;
         }
         if(this._scrollType == ScrollType.Vertical || this._scrollType == ScrollType.Both)
         {
            this._overlapSize.y = Math.ceil(Math.max(0,this._contentSize.y - this._viewSize.y));
         }
         else
         {
            this._overlapSize.y = 0;
         }
         this._xPos = ToolSet.clamp(this._xPos,0,this._overlapSize.x);
         this._yPos = ToolSet.clamp(this._yPos,0,this._overlapSize.y);
         if(this._refreshBarAxis != null)
         {
            _loc3_ = Number(this._overlapSize[this._refreshBarAxis]);
            if(_loc3_ == 0)
            {
               _loc3_ = Math.max(this._contentSize[this._refreshBarAxis] + this._footerLockedSize - this._viewSize[this._refreshBarAxis],0);
            }
            else
            {
               _loc3_ += this._footerLockedSize;
            }
            if(this._refreshBarAxis == "x")
            {
               this._container.x = ToolSet.clamp(this._container.x,-_loc3_,this._headerLockedSize);
               this._container.y = ToolSet.clamp(this._container.y,-this._overlapSize.y,0);
            }
            else
            {
               this._container.x = ToolSet.clamp(this._container.x,-this._overlapSize.x,0);
               this._container.y = ToolSet.clamp(this._container.y,-_loc3_,this._headerLockedSize);
            }
            if(this._header != null)
            {
               if(this._refreshBarAxis == "x")
               {
                  this._header.height = this._viewSize.y;
               }
               else
               {
                  this._header.width = this._viewSize.x;
               }
            }
            if(this._footer != null)
            {
               if(this._refreshBarAxis == "y")
               {
                  this._footer.height = this._viewSize.y;
               }
               else
               {
                  this._footer.width = this._viewSize.x;
               }
            }
         }
         else
         {
            this._container.x = ToolSet.clamp(this._container.x,-this._overlapSize.x,0);
            this._container.y = ToolSet.clamp(this._container.y,-this._overlapSize.y,0);
         }
         this.updateScrollBarPos();
         if(this._pageMode)
         {
            this.updatePageController();
         }
      }
      
      private function posChanged(param1:Boolean) : void
      {
         if(this._aniFlag == 0)
         {
            this._aniFlag = param1 ? 1 : -1;
         }
         else if(this._aniFlag == 1 && !param1)
         {
            this._aniFlag = -1;
         }
         this._needRefresh = true;
         GTimers.inst.callLater(this.refresh);
      }
      
      private function refresh() : void
      {
         this._needRefresh = false;
         GTimers.inst.remove(this.refresh);
         if(this._pageMode || this._snapToItem)
         {
            sEndPos.setTo(-this._xPos,-this._yPos);
            this.alignPosition(sEndPos,false);
            this._xPos = -sEndPos.x;
            this._yPos = -sEndPos.y;
         }
         this.refresh2();
         dispatchEvent(new Event(Event.SCROLL));
         if(this._needRefresh)
         {
            this._needRefresh = false;
            GTimers.inst.remove(this.refresh);
            this.refresh2();
         }
         this.updateScrollBarPos();
         this._aniFlag = 0;
      }
      
      private function refresh2() : void
      {
         var _loc1_:Number = NaN;
         var _loc2_:Number = NaN;
         if(this._aniFlag == 1 && !this.isDragged)
         {
            if(this._overlapSize.x > 0)
            {
               _loc1_ = -int(this._xPos);
            }
            else
            {
               if(this._container.x != 0)
               {
                  this._container.x = 0;
               }
               _loc1_ = 0;
            }
            if(this._overlapSize.y > 0)
            {
               _loc2_ = -int(this._yPos);
            }
            else
            {
               if(this._container.y != 0)
               {
                  this._container.y = 0;
               }
               _loc2_ = 0;
            }
            if(_loc1_ != this._container.x || _loc2_ != this._container.y)
            {
               this._tweenDuration.setTo(TWEEN_TIME_GO,TWEEN_TIME_GO);
               this._tweenStart.setTo(this._container.x,this._container.y);
               this._tweenChange.setTo(_loc1_ - this._tweenStart.x,_loc2_ - this._tweenStart.y);
               this.startTween(1);
            }
            else if(this._tweening != 0)
            {
               this.killTween();
            }
         }
         else
         {
            if(this._tweening != 0)
            {
               this.killTween();
            }
            this._container.x = int(-this._xPos);
            this._container.y = int(-this._yPos);
            this.loopCheckingCurrent();
         }
         if(this._pageMode)
         {
            this.updatePageController();
         }
      }
      
      private function __mouseDown(param1:GTouchEvent) : void
      {
         if(!this._touchEffect)
         {
            return;
         }
         if(this._tweening != 0)
         {
            this.killTween();
            this.isDragged = true;
         }
         else
         {
            this.isDragged = false;
         }
         var _loc2_:Point = this._owner.globalToLocal(param1.stageX,param1.stageY);
         this._containerPos.setTo(this._container.x,this._container.y);
         this._beginTouchPos.copyFrom(_loc2_);
         this._lastTouchPos.copyFrom(_loc2_);
         this._lastTouchGlobalPos.setTo(param1.stageX,param1.stageY);
         this._isHoldAreaDone = false;
         this._velocity.setTo(0,0);
         this._velocityScale = 1;
         this._lastMoveTime = getTimer() / 1000;
         this._owner.addEventListener(GTouchEvent.DRAG,this.__mouseMove);
      }
      
      private function __mouseMove(param1:GTouchEvent) : void
      {
         var _loc3_:int = 0;
         var _loc4_:Number = NaN;
         var _loc5_:Number = NaN;
         var _loc6_:Boolean = false;
         var _loc7_:Boolean = false;
         var _loc8_:Boolean = false;
         var _loc18_:Number = NaN;
         var _loc19_:Number = NaN;
         if(!this._touchEffect)
         {
            return;
         }
         if(draggingPane != null && draggingPane != this || GObject.draggingObject != null)
         {
            return;
         }
         var _loc2_:Point = this._owner.globalToLocal(param1.stageX,param1.stageY);
         if(GRoot.touchScreen)
         {
            _loc3_ = UIConfig.touchScrollSensitivity;
         }
         else
         {
            _loc3_ = 8;
         }
         if(this._scrollType == ScrollType.Vertical)
         {
            if(!this._isHoldAreaDone)
            {
               _gestureFlag |= 1;
               _loc4_ = Math.abs(this._beginTouchPos.y - _loc2_.y);
               if(_loc4_ < _loc3_)
               {
                  return;
               }
               if((_gestureFlag & 2) != 0)
               {
                  _loc5_ = Math.abs(this._beginTouchPos.x - _loc2_.x);
                  if(_loc4_ < _loc5_)
                  {
                     return;
                  }
               }
            }
            _loc6_ = true;
         }
         else if(this._scrollType == ScrollType.Horizontal)
         {
            if(!this._isHoldAreaDone)
            {
               _gestureFlag |= 2;
               _loc4_ = Math.abs(this._beginTouchPos.x - _loc2_.x);
               if(_loc4_ < _loc3_)
               {
                  return;
               }
               if((_gestureFlag & 1) != 0)
               {
                  _loc5_ = Math.abs(this._beginTouchPos.y - _loc2_.y);
                  if(_loc4_ < _loc5_)
                  {
                     return;
                  }
               }
            }
            _loc7_ = true;
         }
         else
         {
            _gestureFlag = 3;
            if(!this._isHoldAreaDone)
            {
               _loc4_ = Math.abs(this._beginTouchPos.y - _loc2_.y);
               if(_loc4_ < _loc3_)
               {
                  _loc4_ = Math.abs(this._beginTouchPos.x - _loc2_.x);
                  if(_loc4_ < _loc3_)
                  {
                     return;
                  }
               }
            }
            _loc6_ = _loc7_ = true;
         }
         var _loc9_:Number = int(this._containerPos.x + _loc2_.x - this._beginTouchPos.x);
         var _loc10_:Number = int(this._containerPos.y + _loc2_.y - this._beginTouchPos.y);
         if(_loc6_)
         {
            if(_loc10_ > 0)
            {
               if(!this._bouncebackEffect)
               {
                  this._container.y = 0;
               }
               else if(this._header != null && this._header.maxHeight != 0)
               {
                  this._container.y = int(Math.min(_loc10_ * 0.5,this._header.maxHeight));
               }
               else
               {
                  this._container.y = int(Math.min(_loc10_ * 0.5,this._viewSize.y * PULL_RATIO));
               }
            }
            else if(_loc10_ < -this._overlapSize.y)
            {
               if(!this._bouncebackEffect)
               {
                  this._container.y = -this._overlapSize.y;
               }
               else if(this._footer != null && this._footer.maxHeight > 0)
               {
                  this._container.y = int(Math.max((_loc10_ + this._overlapSize.y) * 0.5,-this._footer.maxHeight) - this._overlapSize.y);
               }
               else
               {
                  this._container.y = int(Math.max((_loc10_ + this._overlapSize.y) * 0.5,-this._viewSize.y * PULL_RATIO) - this._overlapSize.y);
               }
            }
            else
            {
               this._container.y = _loc10_;
            }
         }
         if(_loc7_)
         {
            if(_loc9_ > 0)
            {
               if(!this._bouncebackEffect)
               {
                  this._container.x = 0;
               }
               else if(this._header != null && this._header.maxWidth != 0)
               {
                  this._container.x = int(Math.min(_loc9_ * 0.5,this._header.maxWidth));
               }
               else
               {
                  this._container.x = int(Math.min(_loc9_ * 0.5,this._viewSize.x * PULL_RATIO));
               }
            }
            else if(_loc9_ < 0 - this._overlapSize.x)
            {
               if(!this._bouncebackEffect)
               {
                  this._container.x = -this._overlapSize.x;
               }
               else if(this._footer != null && this._footer.maxWidth > 0)
               {
                  this._container.x = int(Math.max((_loc9_ + this._overlapSize.x) * 0.5,-this._footer.maxWidth) - this._overlapSize.x);
               }
               else
               {
                  this._container.x = int(Math.max((_loc9_ + this._overlapSize.x) * 0.5,-this._viewSize.x * PULL_RATIO) - this._overlapSize.x);
               }
            }
            else
            {
               this._container.x = _loc9_;
            }
         }
         var _loc11_:Number = this._owner.displayObject.stage.frameRate;
         var _loc12_:Number = getTimer() / 1000;
         var _loc13_:Number = Math.max(_loc12_ - this._lastMoveTime,1 / _loc11_);
         var _loc14_:Number = _loc2_.x - this._lastTouchPos.x;
         var _loc15_:Number = _loc2_.y - this._lastTouchPos.y;
         if(!_loc7_)
         {
            _loc14_ = 0;
         }
         if(!_loc6_)
         {
            _loc15_ = 0;
         }
         if(_loc13_ != 0)
         {
            _loc18_ = _loc13_ * _loc11_ - 1;
            if(_loc18_ > 1)
            {
               _loc19_ = Math.pow(0.833,_loc18_);
               this._velocity.x *= _loc19_;
               this._velocity.y *= _loc19_;
            }
            this._velocity.x = ToolSet.lerp(this._velocity.x,_loc14_ * 60 / _loc11_ / _loc13_,_loc13_ * 10);
            this._velocity.y = ToolSet.lerp(this._velocity.y,_loc15_ * 60 / _loc11_ / _loc13_,_loc13_ * 10);
         }
         var _loc16_:Number = this._lastTouchGlobalPos.x - param1.stageX;
         var _loc17_:Number = this._lastTouchGlobalPos.y - param1.stageY;
         if(_loc14_ != 0)
         {
            this._velocityScale = Math.abs(_loc16_ / _loc14_);
         }
         else if(_loc15_ != 0)
         {
            this._velocityScale = Math.abs(_loc17_ / _loc15_);
         }
         this._lastTouchPos.setTo(_loc2_.x,_loc2_.y);
         this._lastTouchGlobalPos.setTo(param1.stageX,param1.stageY);
         this._lastMoveTime = _loc12_;
         if(this._overlapSize.x > 0)
         {
            this._xPos = ToolSet.clamp(-this._container.x,0,this._overlapSize.x);
         }
         if(this._overlapSize.y > 0)
         {
            this._yPos = ToolSet.clamp(-this._container.y,0,this._overlapSize.y);
         }
         if(this._loop != 0)
         {
            _loc9_ = this._container.x;
            _loc10_ = this._container.y;
            if(this.loopCheckingCurrent())
            {
               this._containerPos.x += this._container.x - _loc9_;
               this._containerPos.y += this._container.y - _loc10_;
            }
         }
         draggingPane = this;
         this._isHoldAreaDone = true;
         this.isDragged = true;
         this._maskContainer.mouseChildren = false;
         this.updateScrollBarPos();
         this.updateScrollBarVisible();
         if(this._pageMode)
         {
            this.updatePageController();
         }
         dispatchEvent(new Event(Event.SCROLL));
      }
      
      private function __mouseUp(param1:Event) : void
      {
         var _loc3_:Number = NaN;
         var _loc4_:Number = NaN;
         var _loc5_:Number = NaN;
         var _loc6_:Number = NaN;
         this._owner.removeEventListener(GTouchEvent.DRAG,this.__mouseMove);
         if(draggingPane == this)
         {
            draggingPane = null;
         }
         _gestureFlag = 0;
         if(!this.isDragged || !this._touchEffect)
         {
            this.isDragged = false;
            this._maskContainer.mouseChildren = true;
            return;
         }
         this.isDragged = false;
         this._maskContainer.mouseChildren = true;
         this._tweenStart.setTo(this._container.x,this._container.y);
         sEndPos.copyFrom(this._tweenStart);
         var _loc2_:Boolean = false;
         if(this._container.x > 0)
         {
            sEndPos.x = 0;
            _loc2_ = true;
         }
         else if(this._container.x < -this._overlapSize.x)
         {
            sEndPos.x = -this._overlapSize.x;
            _loc2_ = true;
         }
         if(this._container.y > 0)
         {
            sEndPos.y = 0;
            _loc2_ = true;
         }
         else if(this._container.y < -this._overlapSize.y)
         {
            sEndPos.y = -this._overlapSize.y;
            _loc2_ = true;
         }
         if(_loc2_)
         {
            this._tweenChange.setTo(sEndPos.x - this._tweenStart.x,sEndPos.y - this._tweenStart.y);
            if(this._tweenChange.x < -UIConfig.touchDragSensitivity || this._tweenChange.y < -UIConfig.touchDragSensitivity)
            {
               this._refreshEventDispatching = true;
               dispatchEvent(new Event(ScrollPane.PULL_DOWN_RELEASE));
               this._refreshEventDispatching = false;
            }
            else if(this._tweenChange.x > UIConfig.touchDragSensitivity || this._tweenChange.y > UIConfig.touchDragSensitivity)
            {
               this._refreshEventDispatching = true;
               dispatchEvent(new Event(ScrollPane.PULL_UP_RELEASE));
               this._refreshEventDispatching = false;
            }
            if(this._headerLockedSize > 0 && sEndPos[this._refreshBarAxis] == 0)
            {
               sEndPos[this._refreshBarAxis] = this._headerLockedSize;
               this._tweenChange.x = sEndPos.x - this._tweenStart.x;
               this._tweenChange.y = sEndPos.y - this._tweenStart.y;
            }
            else if(this._footerLockedSize > 0 && sEndPos[this._refreshBarAxis] == -this._overlapSize[this._refreshBarAxis])
            {
               _loc3_ = Number(this._overlapSize[this._refreshBarAxis]);
               if(_loc3_ == 0)
               {
                  _loc3_ = Math.max(this._contentSize[this._refreshBarAxis] + this._footerLockedSize - this._viewSize[this._refreshBarAxis],0);
               }
               else
               {
                  _loc3_ += this._footerLockedSize;
               }
               sEndPos[this._refreshBarAxis] = -_loc3_;
               this._tweenChange.x = sEndPos.x - this._tweenStart.x;
               this._tweenChange.y = sEndPos.y - this._tweenStart.y;
            }
            this._tweenDuration.setTo(TWEEN_TIME_DEFAULT,TWEEN_TIME_DEFAULT);
         }
         else
         {
            if(!this._inertiaDisabled)
            {
               _loc4_ = this._owner.displayObject.stage.frameRate;
               _loc5_ = (getTimer() / 1000 - this._lastMoveTime) * _loc4_ - 1;
               if(_loc5_ > 1)
               {
                  _loc6_ = Math.pow(0.833,_loc5_);
                  this._velocity.x *= _loc6_;
                  this._velocity.y *= _loc6_;
               }
               this.updateTargetAndDuration(this._tweenStart,sEndPos);
            }
            else
            {
               this._tweenDuration.setTo(TWEEN_TIME_DEFAULT,TWEEN_TIME_DEFAULT);
            }
            sOldChange.setTo(sEndPos.x - this._tweenStart.x,sEndPos.y - this._tweenStart.y);
            this.loopCheckingTarget(sEndPos);
            if(this._pageMode || this._snapToItem)
            {
               this.alignPosition(sEndPos,true);
            }
            this._tweenChange.x = sEndPos.x - this._tweenStart.x;
            this._tweenChange.y = sEndPos.y - this._tweenStart.y;
            if(this._tweenChange.x == 0 && this._tweenChange.y == 0)
            {
               this.updateScrollBarVisible();
               return;
            }
            if(this._pageMode || this._snapToItem)
            {
               this.fixDuration("x",sOldChange.x);
               this.fixDuration("y",sOldChange.y);
            }
         }
         this.startTween(2);
      }
      
      private function __mouseWheel(param1:MouseEvent) : void
      {
         if(!this._mouseWheelEnabled && (!this._vtScrollBar || !this._vtScrollBar._rootContainer.hitTestObject(DisplayObject(param1.target))) && (!this._hzScrollBar || !this._hzScrollBar._rootContainer.hitTestObject(DisplayObject(param1.target))))
         {
            return;
         }
         var _loc2_:DisplayObject = this._owner.displayObject.stage.focus;
         if(_loc2_ is TextField && TextField(_loc2_).type == TextFieldType.INPUT)
         {
            return;
         }
         var _loc3_:Number = param1.delta;
         _loc3_ = _loc3_ > 0 ? -1 : (_loc3_ < 0 ? 1 : 0);
         if(this._overlapSize.x > 0 && this._overlapSize.y == 0)
         {
            if(this._pageMode)
            {
               this.setPosX(this._xPos + this._pageSize.x * _loc3_,false);
            }
            else
            {
               this.setPosX(this._xPos + this._mouseWheelStep * _loc3_,false);
            }
         }
         else if(this._pageMode)
         {
            this.setPosY(this._yPos + this._pageSize.y * _loc3_,false);
         }
         else
         {
            this.setPosY(this._yPos + this._mouseWheelStep * _loc3_,false);
         }
      }
      
      private function __rollOver(param1:Event) : void
      {
         this._hover = true;
         this.updateScrollBarVisible();
      }
      
      private function __rollOut(param1:Event) : void
      {
         this._hover = false;
         this.updateScrollBarVisible();
      }
      
      private function updateScrollBarPos() : void
      {
         if(this._vtScrollBar != null)
         {
            this._vtScrollBar.setScrollPerc(this._overlapSize.y == 0 ? 0 : ToolSet.clamp(-this._container.y,0,this._overlapSize.y) / this._overlapSize.y);
         }
         if(this._hzScrollBar != null)
         {
            this._hzScrollBar.setScrollPerc(this._overlapSize.x == 0 ? 0 : ToolSet.clamp(-this._container.x,0,this._overlapSize.x) / this._overlapSize.x);
         }
         this.checkRefreshBar();
      }
      
      internal function updateScrollBarVisible() : void
      {
         if(Boolean(this._vtScrollBar))
         {
            if(this._viewSize.y <= this._vtScrollBar.minSize || this._vScrollNone)
            {
               this._vtScrollBar.displayObject.visible = false;
            }
            else
            {
               this.updateScrollBarVisible2(this._vtScrollBar);
            }
         }
         if(Boolean(this._hzScrollBar))
         {
            if(this._viewSize.x <= this._hzScrollBar.minSize || this._hScrollNone)
            {
               this._hzScrollBar.displayObject.visible = false;
            }
            else
            {
               this.updateScrollBarVisible2(this._hzScrollBar);
            }
         }
      }
      
      private function updateScrollBarVisible2(param1:GScrollBar) : void
      {
         if(this._scrollBarDisplayAuto)
         {
            GTween.kill(param1,false,"alpha");
         }
         if(this._scrollBarDisplayAuto && !this._hover && this._tweening == 0 && !this.isDragged && !param1.gripDragging)
         {
            if(param1.displayObject.visible)
            {
               GTween.to(1,0,0.5).setDelay(0.5).onComplete(this.__barTweenComplete).setTarget(param1,"alpha");
            }
         }
         else
         {
            param1.alpha = 1;
            param1.displayObject.visible = true;
         }
      }
      
      private function __barTweenComplete(param1:GTweener) : void
      {
         var _loc2_:GObject = GObject(param1.target);
         _loc2_.alpha = 1;
         _loc2_.displayObject.visible = false;
      }
      
      private function getLoopPartSize(param1:Number, param2:String) : Number
      {
         return (this._contentSize[param2] + (param2 == "x" ? GList(this._owner).columnGap : GList(this._owner).lineGap)) / param1;
      }
      
      private function loopCheckingCurrent() : Boolean
      {
         var _loc1_:Boolean = false;
         if(this._loop == 1 && this._overlapSize.x > 0)
         {
            if(this._xPos < 0.001)
            {
               this._xPos += this.getLoopPartSize(2,"x");
               _loc1_ = true;
            }
            else if(this._xPos >= this._overlapSize.x)
            {
               this._xPos -= this.getLoopPartSize(2,"x");
               _loc1_ = true;
            }
         }
         else if(this._loop == 2 && this._overlapSize.y > 0)
         {
            if(this._yPos < 0.001)
            {
               this._yPos += this.getLoopPartSize(2,"y");
               _loc1_ = true;
            }
            else if(this._yPos >= this._overlapSize.y)
            {
               this._yPos -= this.getLoopPartSize(2,"y");
               _loc1_ = true;
            }
         }
         if(_loc1_)
         {
            this._container.x = int(-this._xPos);
            this._container.y = int(-this._yPos);
         }
         return _loc1_;
      }
      
      private function loopCheckingTarget(param1:Point) : void
      {
         if(this._loop == 1)
         {
            this.loopCheckingTarget2(param1,"x");
         }
         if(this._loop == 2)
         {
            this.loopCheckingTarget2(param1,"y");
         }
      }
      
      private function loopCheckingTarget2(param1:Point, param2:String) : void
      {
         var _loc3_:Number = NaN;
         var _loc4_:Number = NaN;
         if(param1[param2] > 0)
         {
            _loc3_ = this.getLoopPartSize(2,param2);
            _loc4_ = this._tweenStart[param2] - _loc3_;
            if(_loc4_ <= 0 && _loc4_ >= -this._overlapSize[param2])
            {
               param1[param2] -= _loc3_;
               this._tweenStart[param2] = _loc4_;
            }
         }
         else if(param1[param2] < -this._overlapSize[param2])
         {
            _loc3_ = this.getLoopPartSize(2,param2);
            _loc4_ = this._tweenStart[param2] + _loc3_;
            if(_loc4_ <= 0 && _loc4_ >= -this._overlapSize[param2])
            {
               param1[param2] += _loc3_;
               this._tweenStart[param2] = _loc4_;
            }
         }
      }
      
      private function loopCheckingNewPos(param1:Number, param2:String) : Number
      {
         var _loc5_:Number = NaN;
         if(this._overlapSize[param2] == 0)
         {
            return param1;
         }
         var _loc3_:Number = param2 == "x" ? this._xPos : this._yPos;
         var _loc4_:Boolean = false;
         if(param1 < 0.001)
         {
            param1 += this.getLoopPartSize(2,param2);
            if(param1 > _loc3_)
            {
               _loc5_ = this.getLoopPartSize(6,param2);
               _loc5_ = Math.ceil((param1 - _loc3_) / _loc5_) * _loc5_;
               _loc3_ = ToolSet.clamp(_loc3_ + _loc5_,0,this._overlapSize[param2]);
               _loc4_ = true;
            }
         }
         else if(param1 >= this._overlapSize[param2])
         {
            param1 -= this.getLoopPartSize(2,param2);
            if(param1 < _loc3_)
            {
               _loc5_ = this.getLoopPartSize(6,param2);
               _loc5_ = Math.ceil((_loc3_ - param1) / _loc5_) * _loc5_;
               _loc3_ = ToolSet.clamp(_loc3_ - _loc5_,0,this._overlapSize[param2]);
               _loc4_ = true;
            }
         }
         if(_loc4_)
         {
            if(param2 == "x")
            {
               this._container.x = -int(_loc3_);
            }
            else
            {
               this._container.y = -int(_loc3_);
            }
         }
         return param1;
      }
      
      private function alignPosition(param1:Point, param2:Boolean) : void
      {
         var _loc3_:Point = null;
         if(this._pageMode)
         {
            param1.x = this.alignByPage(param1.x,"x",param2);
            param1.y = this.alignByPage(param1.y,"y",param2);
         }
         else if(this._snapToItem)
         {
            _loc3_ = this._owner.getSnappingPosition(-param1.x,-param1.y,sHelperPoint);
            if(param1.x < 0 && param1.x > -this._overlapSize.x)
            {
               param1.x = -_loc3_.x;
            }
            if(param1.y < 0 && param1.y > -this._overlapSize.y)
            {
               param1.y = -_loc3_.y;
            }
         }
      }
      
      private function alignByPage(param1:Number, param2:String, param3:Boolean) : Number
      {
         var _loc4_:int = 0;
         var _loc5_:Number = NaN;
         var _loc6_:Number = NaN;
         var _loc7_:Number = NaN;
         var _loc8_:Number = NaN;
         var _loc9_:int = 0;
         var _loc10_:int = 0;
         if(param1 > 0)
         {
            _loc4_ = 0;
         }
         else if(param1 < -this._overlapSize[param2])
         {
            _loc4_ = Math.ceil(this._contentSize[param2] / this._pageSize[param2]) - 1;
         }
         else
         {
            _loc4_ = Math.floor(-param1 / this._pageSize[param2]);
            _loc5_ = param3 ? param1 - this._containerPos[param2] : param1 - this._container[param2];
            _loc6_ = Math.min(this._pageSize[param2],this._contentSize[param2] - (_loc4_ + 1) * this._pageSize[param2]);
            _loc7_ = -param1 - _loc4_ * this._pageSize[param2];
            if(Math.abs(_loc5_) > this._pageSize[param2])
            {
               if(_loc7_ > _loc6_ * 0.5)
               {
                  _loc4_++;
               }
            }
            else if(_loc7_ > _loc6_ * (_loc5_ < 0 ? 0.3 : 0.7))
            {
               _loc4_++;
            }
            param1 = -_loc4_ * this._pageSize[param2];
            if(param1 < -this._overlapSize[param2])
            {
               param1 = -this._overlapSize[param2];
            }
         }
         if(param3)
         {
            _loc8_ = Number(this._tweenStart[param2]);
            if(_loc8_ > 0)
            {
               _loc9_ = 0;
            }
            else if(_loc8_ < -this._overlapSize[param2])
            {
               _loc9_ = Math.ceil(this._contentSize[param2] / this._pageSize[param2]) - 1;
            }
            else
            {
               _loc9_ = Math.floor(-_loc8_ / this._pageSize[param2]);
            }
            _loc10_ = Math.floor(-this._containerPos[param2] / this._pageSize[param2]);
            if(Math.abs(_loc4_ - _loc10_) > 1 && Math.abs(_loc9_ - _loc10_) <= 1)
            {
               if(_loc4_ > _loc10_)
               {
                  _loc4_ = _loc10_ + 1;
               }
               else
               {
                  _loc4_ = _loc10_ - 1;
               }
               param1 = -_loc4_ * this._pageSize[param2];
            }
         }
         return param1;
      }
      
      private function updateTargetAndDuration(param1:Point, param2:Point) : void
      {
         param2.x = this.updateTargetAndDuration2(param1.x,"x");
         param2.y = this.updateTargetAndDuration2(param1.y,"y");
      }
      
      private function updateTargetAndDuration2(param1:Number, param2:String) : Number
      {
         var _loc5_:Number = NaN;
         var _loc6_:Number = NaN;
         var _loc7_:int = 0;
         var _loc3_:Number = Number(this._velocity[param2]);
         var _loc4_:Number = 0;
         if(param1 > 0)
         {
            param1 = 0;
         }
         else if(param1 < -this._overlapSize[param2])
         {
            param1 = -this._overlapSize[param2];
         }
         else
         {
            _loc5_ = Math.abs(_loc3_) * this._velocityScale;
            if(GRoot.touchPointInput)
            {
               _loc5_ *= 1136 / Math.max(GRoot.inst.nativeStage.stageWidth,GRoot.inst.nativeStage.stageHeight);
            }
            _loc6_ = 0;
            if(this._pageMode || !GRoot.touchPointInput)
            {
               if(_loc5_ > 500)
               {
                  _loc6_ = Math.pow((_loc5_ - 500) / 500,2);
               }
            }
            else if(_loc5_ > 1000)
            {
               _loc6_ = Math.pow((_loc5_ - 1000) / 1000,2);
            }
            if(_loc6_ != 0)
            {
               if(_loc6_ > 1)
               {
                  _loc6_ = 1;
               }
               _loc5_ *= _loc6_;
               _loc3_ *= _loc6_;
               this._velocity[param2] = _loc3_;
               _loc4_ = Math.log(60 / _loc5_) / Math.log(this._decelerationRate) / 60;
               _loc7_ = int(_loc3_ * _loc4_ * 0.4);
               param1 += _loc7_;
            }
         }
         if(_loc4_ < TWEEN_TIME_DEFAULT)
         {
            _loc4_ = TWEEN_TIME_DEFAULT;
         }
         this._tweenDuration[param2] = _loc4_;
         return param1;
      }
      
      private function fixDuration(param1:String, param2:Number) : void
      {
         if(this._tweenChange[param1] == 0 || Math.abs(this._tweenChange[param1]) >= Math.abs(param2))
         {
            return;
         }
         var _loc3_:Number = Math.abs(this._tweenChange[param1] / param2) * this._tweenDuration[param1];
         if(_loc3_ < TWEEN_TIME_DEFAULT)
         {
            _loc3_ = TWEEN_TIME_DEFAULT;
         }
         this._tweenDuration[param1] = _loc3_;
      }
      
      private function startTween(param1:int) : void
      {
         this._tweenTime.setTo(0,0);
         this._tweening = param1;
         GTimers.inst.callBy60Fps(this.tweenUpdate);
         this.updateScrollBarVisible();
      }
      
      private function killTween() : void
      {
         if(this._tweening == 1)
         {
            this._container.x = this._tweenStart.x + this._tweenChange.x;
            this._container.y = this._tweenStart.y + this._tweenChange.y;
            dispatchEvent(new Event(Event.SCROLL));
         }
         this._tweening = 0;
         GTimers.inst.remove(this.tweenUpdate);
         this.updateScrollBarVisible();
         dispatchEvent(new Event(SCROLL_END));
      }
      
      private function checkRefreshBar() : void
      {
         var _loc2_:Point = null;
         var _loc3_:Number = NaN;
         if(this._header == null && this._footer == null)
         {
            return;
         }
         var _loc1_:Number = Number(this._container[this._refreshBarAxis]);
         if(this._header != null)
         {
            if(_loc1_ > 0)
            {
               if(this._header.displayObject.parent == null)
               {
                  this._maskContainer.addChildAt(this._header.displayObject,0);
               }
               _loc2_ = sHelperPoint;
               _loc2_.setTo(this._header.width,this._header.height);
               _loc2_[this._refreshBarAxis] = _loc1_;
               this._header.setSize(_loc2_.x,_loc2_.y);
            }
            else if(this._header.displayObject.parent != null)
            {
               this._maskContainer.removeChild(this._header.displayObject);
            }
         }
         if(this._footer != null)
         {
            _loc3_ = Number(this._overlapSize[this._refreshBarAxis]);
            if(_loc1_ < -_loc3_ || _loc3_ == 0 && this._footerLockedSize > 0)
            {
               if(this._footer.displayObject.parent == null)
               {
                  this._maskContainer.addChildAt(this._footer.displayObject,0);
               }
               _loc2_ = sHelperPoint;
               _loc2_.setTo(this._footer.x,this._footer.y);
               if(_loc3_ > 0)
               {
                  _loc2_[this._refreshBarAxis] = _loc1_ + this._contentSize[this._refreshBarAxis];
               }
               else
               {
                  _loc2_[this._refreshBarAxis] = Math.max(Math.min(_loc1_ + this._viewSize[this._refreshBarAxis],this._viewSize[this._refreshBarAxis] - this._footerLockedSize),this._viewSize[this._refreshBarAxis] - this._contentSize[this._refreshBarAxis]);
               }
               this._footer.setXY(_loc2_.x,_loc2_.y);
               _loc2_.setTo(this._footer.width,this._footer.height);
               if(_loc3_ > 0)
               {
                  _loc2_[this._refreshBarAxis] = -_loc3_ - _loc1_;
               }
               else
               {
                  _loc2_[this._refreshBarAxis] = this._viewSize[this._refreshBarAxis] - this._footer[this._refreshBarAxis];
               }
               this._footer.setSize(_loc2_.x,_loc2_.y);
            }
            else if(this._footer.displayObject.parent != null)
            {
               this._maskContainer.removeChild(this._footer.displayObject);
            }
         }
      }
      
      private function tweenUpdate() : void
      {
         var _loc1_:Number = this.runTween("x");
         var _loc2_:Number = this.runTween("y");
         this._container.x = _loc1_;
         this._container.y = _loc2_;
         if(this._tweening == 2)
         {
            if(this._overlapSize.x > 0)
            {
               this._xPos = ToolSet.clamp(-_loc1_,0,this._overlapSize.x);
            }
            if(this._overlapSize.y > 0)
            {
               this._yPos = ToolSet.clamp(-_loc2_,0,this._overlapSize.y);
            }
            if(this._pageMode)
            {
               this.updatePageController();
            }
         }
         if(this._tweenChange.x == 0 && this._tweenChange.y == 0)
         {
            this._tweening = 0;
            GTimers.inst.remove(this.tweenUpdate);
            this.loopCheckingCurrent();
            this.updateScrollBarPos();
            this.updateScrollBarVisible();
            dispatchEvent(new Event(Event.SCROLL));
            dispatchEvent(new Event(SCROLL_END));
         }
         else
         {
            this.updateScrollBarPos();
            dispatchEvent(new Event(Event.SCROLL));
         }
      }
      
      private function runTween(param1:String) : Number
      {
         var _loc2_:Number = NaN;
         var _loc3_:Number = NaN;
         var _loc4_:Number = NaN;
         var _loc5_:Number = NaN;
         var _loc6_:Number = NaN;
         if(this._tweenChange[param1] != 0)
         {
            this._tweenTime[param1] += GTimers.deltaTime / 1000;
            if(this._tweenTime[param1] >= this._tweenDuration[param1])
            {
               _loc2_ = this._tweenStart[param1] + this._tweenChange[param1];
               this._tweenChange[param1] = 0;
            }
            else
            {
               _loc5_ = easeFunc(this._tweenTime[param1],this._tweenDuration[param1]);
               _loc2_ = this._tweenStart[param1] + int(this._tweenChange[param1] * _loc5_);
            }
            _loc3_ = 0;
            _loc4_ = -this._overlapSize[param1];
            if(this._headerLockedSize > 0 && this._refreshBarAxis == param1)
            {
               _loc3_ = this._headerLockedSize;
            }
            if(this._footerLockedSize > 0 && this._refreshBarAxis == param1)
            {
               _loc6_ = Number(this._overlapSize[this._refreshBarAxis]);
               if(_loc6_ == 0)
               {
                  _loc6_ = Math.max(this._contentSize[this._refreshBarAxis] + this._footerLockedSize - this._viewSize[this._refreshBarAxis],0);
               }
               else
               {
                  _loc6_ += this._footerLockedSize;
               }
               _loc4_ = -_loc6_;
            }
            if(this._tweening == 2 && this._bouncebackEffect)
            {
               if(_loc2_ > 20 + _loc3_ && this._tweenChange[param1] > 0 || _loc2_ > _loc3_ && this._tweenChange[param1] == 0)
               {
                  this._tweenTime[param1] = 0;
                  this._tweenDuration[param1] = TWEEN_TIME_DEFAULT;
                  this._tweenChange[param1] = -_loc2_ + _loc3_;
                  this._tweenStart[param1] = _loc2_;
               }
               else if(_loc2_ < _loc4_ - 20 && this._tweenChange[param1] < 0 || _loc2_ < _loc4_ && this._tweenChange[param1] == 0)
               {
                  this._tweenTime[param1] = 0;
                  this._tweenDuration[param1] = TWEEN_TIME_DEFAULT;
                  this._tweenChange[param1] = _loc4_ - _loc2_;
                  this._tweenStart[param1] = _loc2_;
               }
            }
            else if(_loc2_ > _loc3_)
            {
               _loc2_ = _loc3_;
               this._tweenChange[param1] = 0;
            }
            else if(_loc2_ < _loc4_)
            {
               _loc2_ = _loc4_;
               this._tweenChange[param1] = 0;
            }
         }
         else
         {
            _loc2_ = Number(this._container[param1]);
         }
         return _loc2_;
      }
   }
}

