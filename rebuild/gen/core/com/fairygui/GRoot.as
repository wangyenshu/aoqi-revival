// LATER: decompiled from the live library_fairygui.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package com.fairygui
{
   import com.fairygui.event.FocusChangeEvent;
   import flash.display.DisplayObject;
   import flash.display.Stage;
   import flash.events.Event;
   import flash.events.EventPhase;
   import flash.events.MouseEvent;
   import flash.geom.Point;
   import flash.media.Sound;
   import flash.media.SoundTransform;
   import flash.system.Capabilities;
   import flash.system.TouchscreenType;
   import flash.text.TextField;
   import flash.ui.Multitouch;
   import flash.ui.MultitouchInputMode;
   
   [Event(name="focusChanged",type="com.fairygui.event.FocusChangeEvent")]
   public class GRoot extends GComponent
   {
      
      private static var _inst:GRoot;
      
      public static var touchScreen:Boolean;
      
      public static var touchPointInput:Boolean;
      
      public static var eatUIEvents:Boolean;
      
      public static var contentScaleFactor:Number = 1;
      
      public static var contentScaleLevel:int = 0;
      
      private var _nativeStage:Stage;
      
      private var _modalLayer:GGraph;
      
      private var _popupStack:Vector.<GObject>;
      
      private var _justClosedPopups:Vector.<GObject>;
      
      private var _modalWaitPane:GObject;
      
      private var _focusedObject:GObject;
      
      private var _tooltipWin:GObject;
      
      private var _defaultTooltipWin:GObject;
      
      private var _hitUI:Boolean;
      
      private var _contextMenuDisabled:Boolean;
      
      private var _volumeScale:Number;
      
      private var _designResolutionX:int;
      
      private var _designResolutionY:int;
      
      private var _screenMatchMode:int;
      
      private var _popupCloseFlags:Vector.<Boolean>;
      
      public var buttonDown:Boolean;
      
      public var ctrlKeyDown:Boolean;
      
      public var shiftKeyDown:Boolean;
      
      public function GRoot()
      {
         super();
         if(_inst == null)
         {
            _inst = this;
         }
         this._volumeScale = 1;
         this._contextMenuDisabled = Capabilities.playerType == "Desktop";
         this._popupStack = new Vector.<GObject>();
         this._justClosedPopups = new Vector.<GObject>();
         this._popupCloseFlags = new Vector.<Boolean>();
         displayObject.addEventListener(Event.ADDED_TO_STAGE,this.__addedToStage);
      }
      
      public static function get inst() : GRoot
      {
         if(_inst == null)
         {
            new GRoot();
         }
         return _inst;
      }
      
      public function get nativeStage() : Stage
      {
         return this._nativeStage;
      }
      
      public function setContentScaleFactor(param1:int, param2:int, param3:int = 0) : void
      {
         this._designResolutionX = param1;
         this._designResolutionY = param2;
         this._screenMatchMode = param3;
         if(this._designResolutionX == 0)
         {
            this._screenMatchMode = ScreenMatchMode.MatchWidth;
         }
         else if(this._designResolutionY == 0)
         {
            this._screenMatchMode = ScreenMatchMode.MatchHeight;
         }
         this.applyScaleFactor();
      }
      
      private function applyScaleFactor() : void
      {
         var _loc5_:int = 0;
         var _loc6_:Number = NaN;
         var _loc7_:Number = NaN;
         var _loc1_:int = this._nativeStage.stageWidth;
         var _loc2_:int = this._nativeStage.stageHeight;
         if(this._designResolutionX == 0 || this._designResolutionY == 0)
         {
            this.setSize(_loc1_,_loc2_);
            return;
         }
         var _loc3_:int = this._designResolutionX;
         var _loc4_:int = this._designResolutionY;
         if(_loc1_ > _loc2_ && _loc3_ < _loc4_ || _loc1_ < _loc2_ && _loc3_ > _loc4_)
         {
            _loc5_ = _loc3_;
            _loc3_ = _loc4_;
            _loc4_ = _loc5_;
         }
         if(this._screenMatchMode == ScreenMatchMode.MatchWidthOrHeight)
         {
            _loc6_ = _loc1_ / _loc3_;
            _loc7_ = _loc2_ / _loc4_;
            contentScaleFactor = Math.min(_loc6_,_loc7_);
         }
         else if(this._screenMatchMode == ScreenMatchMode.MatchWidth)
         {
            contentScaleFactor = _loc1_ / _loc3_;
         }
         else
         {
            contentScaleFactor = _loc2_ / _loc4_;
         }
         this.setSize(Math.round(_loc1_ / contentScaleFactor),Math.round(_loc2_ / contentScaleFactor));
         this.scaleX = contentScaleFactor;
         this.scaleY = contentScaleFactor;
         this.updateContentScaleLevel();
      }
      
      private function updateContentScaleLevel() : void
      {
         var _loc1_:Number = contentScaleFactor;
         if(this._nativeStage.hasOwnProperty("contentsScaleFactor"))
         {
            _loc1_ *= this._nativeStage["contentsScaleFactor"];
         }
         if(_loc1_ >= 8)
         {
            contentScaleLevel = 4;
         }
         else if(_loc1_ >= 3.5)
         {
            contentScaleLevel = 3;
         }
         else if(_loc1_ >= 2.5)
         {
            contentScaleLevel = 2;
         }
         else if(_loc1_ >= 1.5)
         {
            contentScaleLevel = 1;
         }
         else
         {
            contentScaleLevel = 0;
         }
      }
      
      public function setFlashContextMenuDisabled(param1:Boolean) : void
      {
         this._contextMenuDisabled = param1;
         if(Boolean(this._nativeStage))
         {
            if(this._contextMenuDisabled)
            {
               this._nativeStage.addEventListener("rightMouseDown",this.__stageMouseDownCapture,true);
               this._nativeStage.addEventListener("rightMouseUp",this.__stageMouseUpCapture,true);
            }
            else
            {
               this._nativeStage.removeEventListener("rightMouseDown",this.__stageMouseDownCapture,true);
               this._nativeStage.removeEventListener("rightMouseUp",this.__stageMouseUpCapture,true);
            }
         }
      }
      
      public function showWindow(param1:Window) : void
      {
         addChild(param1);
         param1.requestFocus();
         if(param1.x > this.width)
         {
            param1.x = this.width - param1.width;
         }
         else if(param1.x + param1.width < 0)
         {
            param1.x = 0;
         }
         if(param1.y > this.height)
         {
            param1.y = this.height - param1.height;
         }
         else if(param1.y + param1.height < 0)
         {
            param1.y = 0;
         }
         this.adjustModalLayer();
      }
      
      public function hideWindow(param1:Window) : void
      {
         param1.hide();
      }
      
      public function hideWindowImmediately(param1:Window) : void
      {
         if(param1.parent == this)
         {
            removeChild(param1);
         }
         this.adjustModalLayer();
      }
      
      public function bringToFront(param1:Window) : void
      {
         var _loc3_:int = 0;
         var _loc4_:GObject = null;
         var _loc2_:int = this.numChildren;
         if(this._modalLayer.parent != null && !param1.modal)
         {
            _loc3_ = this.getChildIndex(this._modalLayer) - 1;
         }
         else
         {
            _loc3_ = _loc2_ - 1;
         }
         while(_loc3_ >= 0)
         {
            _loc4_ = this.getChildAt(_loc3_);
            if(_loc4_ == param1)
            {
               return;
            }
            if(_loc4_ is Window)
            {
               break;
            }
            _loc3_--;
         }
         if(_loc3_ >= 0)
         {
            this.setChildIndex(param1,_loc3_);
         }
      }
      
      public function showModalWait(param1:String = null) : void
      {
         if(UIConfig.globalModalWaiting != null)
         {
            if(this._modalWaitPane == null)
            {
               this._modalWaitPane = UIPackage.createObjectFromURL(UIConfig.globalModalWaiting);
            }
            this._modalWaitPane.setSize(this.width,this.height);
            this._modalWaitPane.addRelation(this,RelationType.Size);
            addChild(this._modalWaitPane);
            this._modalWaitPane.text = param1;
         }
      }
      
      public function closeModalWait() : void
      {
         if(this._modalWaitPane != null && this._modalWaitPane.parent != null)
         {
            removeChild(this._modalWaitPane);
         }
      }
      
      public function closeAllExceptModals() : void
      {
         var _loc4_:GObject = null;
         var _loc1_:Vector.<GObject> = _children.slice();
         var _loc2_:int = int(_loc1_.length);
         var _loc3_:int = 0;
         while(_loc3_ < _loc2_)
         {
            _loc4_ = _loc1_[_loc3_];
            if(_loc4_ is Window && !(_loc4_ as Window).modal)
            {
               (_loc4_ as Window).hide();
            }
            _loc3_++;
         }
      }
      
      public function closeAllWindows() : void
      {
         var _loc4_:GObject = null;
         var _loc1_:Vector.<GObject> = _children.slice();
         var _loc2_:int = int(_loc1_.length);
         var _loc3_:int = 0;
         while(_loc3_ < _loc2_)
         {
            _loc4_ = _loc1_[_loc3_];
            if(_loc4_ is Window)
            {
               (_loc4_ as Window).hide();
            }
            _loc3_++;
         }
      }
      
      public function getTopWindow() : Window
      {
         var _loc3_:GObject = null;
         var _loc1_:int = this.numChildren;
         var _loc2_:int = _loc1_ - 1;
         while(_loc2_ >= 0)
         {
            _loc3_ = this.getChildAt(_loc2_);
            if(_loc3_ is Window)
            {
               return Window(_loc3_);
            }
            _loc2_--;
         }
         return null;
      }
      
      public function getWindowBefore(param1:Window) : Window
      {
         var _loc5_:GObject = null;
         var _loc2_:int = this.numChildren;
         var _loc3_:Boolean = false;
         var _loc4_:int = _loc2_ - 1;
         while(_loc4_ >= 0)
         {
            _loc5_ = this.getChildAt(_loc4_);
            if(_loc5_ is Window)
            {
               if(_loc3_)
               {
                  return Window(_loc5_);
               }
               if(_loc5_ == param1)
               {
                  _loc3_ = true;
               }
            }
            _loc4_--;
         }
         return null;
      }
      
      public function get modalLayer() : GGraph
      {
         return this._modalLayer;
      }
      
      public function get hasModalWindow() : Boolean
      {
         return this._modalLayer.parent != null;
      }
      
      public function get modalWaiting() : Boolean
      {
         return Boolean(this._modalWaitPane) && this._modalWaitPane.inContainer;
      }
      
      public function showPopup(param1:GObject, param2:GObject = null, param3:Object = null, param4:Boolean = false) : void
      {
         var _loc5_:Point = null;
         var _loc6_:int = 0;
         var _loc7_:int = 0;
         var _loc8_:Number = NaN;
         var _loc9_:Number = NaN;
         var _loc10_:int = 0;
         var _loc11_:int = 0;
         var _loc12_:GObject = null;
         if(this._popupStack.length > 0)
         {
            _loc10_ = this._popupStack.indexOf(param1);
            if(_loc10_ != -1)
            {
               _loc11_ = this._popupStack.length - 1;
               while(_loc11_ >= _loc10_)
               {
                  this.closePopup(this._popupStack.pop());
                  this._popupCloseFlags.pop();
                  _loc11_--;
               }
            }
         }
         this._popupStack.push(param1);
         this._popupCloseFlags.push(param4);
         if(param2 != null)
         {
            _loc12_ = param2;
            while(_loc12_ != null)
            {
               if(_loc12_.parent == this)
               {
                  if(param1.sortingOrder < _loc12_.sortingOrder)
                  {
                     param1.sortingOrder = _loc12_.sortingOrder;
                  }
                  break;
               }
               _loc12_ = _loc12_.parent;
            }
         }
         addChild(param1);
         this.adjustModalLayer();
         if(Boolean(param2))
         {
            _loc5_ = param2.localToRoot();
            _loc6_ = param2.width;
            _loc7_ = param2.height;
         }
         else
         {
            _loc5_ = this.globalToLocal(this.nativeStage.mouseX,this.nativeStage.mouseY);
         }
         _loc8_ = _loc5_.x;
         if(_loc8_ + param1.width > this.width)
         {
            _loc8_ = _loc8_ + _loc6_ - param1.width;
         }
         _loc9_ = _loc5_.y + _loc7_;
         if(param3 == null && _loc9_ + param1.height > this.height || param3 == false)
         {
            _loc9_ = _loc5_.y - param1.height - 1;
            if(_loc9_ < 0)
            {
               _loc9_ = 0;
               _loc8_ += _loc6_ / 2;
               if(_loc8_ + param1.width > this.width)
               {
                  _loc8_ = this.width - param1.width;
               }
            }
         }
         param1.setXY(int(_loc8_),int(_loc9_));
      }
      
      public function togglePopup(param1:GObject, param2:GObject = null, param3:Object = null, param4:Boolean = false) : void
      {
         if(this._justClosedPopups.indexOf(param1) != -1)
         {
            return;
         }
         this.showPopup(param1,param2,param3,param4);
      }
      
      public function hidePopup(param1:GObject = null) : void
      {
         var _loc2_:int = 0;
         var _loc3_:int = 0;
         var _loc4_:int = 0;
         if(param1 != null)
         {
            _loc2_ = this._popupStack.indexOf(param1);
            if(_loc2_ != -1)
            {
               _loc3_ = this._popupStack.length - 1;
               while(_loc3_ >= _loc2_)
               {
                  this.closePopup(this._popupStack.pop());
                  this._popupCloseFlags.pop();
                  _loc3_--;
               }
            }
         }
         else
         {
            _loc4_ = int(this._popupStack.length);
            _loc3_ = _loc4_ - 1;
            while(_loc3_ >= 0)
            {
               this.closePopup(this._popupStack[_loc3_]);
               _loc3_--;
            }
            this._popupStack.length = 0;
            this._popupCloseFlags.length = 0;
         }
      }
      
      public function get hasAnyPopup() : Boolean
      {
         return this._popupStack.length != 0;
      }
      
      private function closePopup(param1:GObject) : void
      {
         if(param1.parent != null)
         {
            if(param1 is Window)
            {
               Window(param1).hide();
            }
            else
            {
               removeChild(param1);
            }
         }
      }
      
      public function showTooltips(param1:String) : void
      {
         var _loc2_:String = null;
         if(this._defaultTooltipWin == null)
         {
            _loc2_ = UIConfig.tooltipsWin;
            if(!_loc2_)
            {
               return;
            }
            this._defaultTooltipWin = UIPackage.createObjectFromURL(_loc2_);
            this._defaultTooltipWin.touchable = false;
         }
         this._defaultTooltipWin.text = param1;
         this.showTooltipsWin(this._defaultTooltipWin);
      }
      
      public function showTooltipsWin(param1:GObject, param2:Point = null) : void
      {
         var _loc3_:int = 0;
         var _loc4_:int = 0;
         this.hideTooltips();
         this._tooltipWin = param1;
         if(param2 == null)
         {
            _loc3_ = this._nativeStage.mouseX + 10;
            _loc4_ = this._nativeStage.mouseY + 20;
         }
         else
         {
            _loc3_ = param2.x;
            _loc4_ = param2.y;
         }
         var _loc5_:Point = this.globalToLocal(_loc3_,_loc4_);
         _loc3_ = _loc5_.x;
         _loc4_ = _loc5_.y;
         if(_loc3_ + this._tooltipWin.width > this.width)
         {
            _loc3_ = _loc3_ - this._tooltipWin.width - 1;
            if(_loc3_ < 0)
            {
               _loc3_ = 10;
            }
         }
         if(_loc4_ + this._tooltipWin.height > this.height)
         {
            _loc4_ = _loc4_ - this._tooltipWin.height - 1;
            if(_loc3_ - this._tooltipWin.width - 1 > 0)
            {
               _loc3_ = _loc3_ - this._tooltipWin.width - 1;
            }
            if(_loc4_ < 0)
            {
               _loc4_ = 10;
            }
         }
         this._tooltipWin.x = _loc3_;
         this._tooltipWin.y = _loc4_;
         addChild(this._tooltipWin);
      }
      
      public function hideTooltips() : void
      {
         if(this._tooltipWin != null)
         {
            if(Boolean(this._tooltipWin.parent))
            {
               removeChild(this._tooltipWin);
            }
            this._tooltipWin = null;
         }
      }
      
      public function getObjectUnderMouse() : GObject
      {
         return this.getObjectUnderPoint(this._nativeStage.mouseX,this._nativeStage.mouseY);
      }
      
      public function getObjectUnderPoint(param1:Number, param2:Number) : GObject
      {
         var _loc4_:int = 0;
         var _loc5_:int = 0;
         var _loc6_:GObject = null;
         var _loc3_:Array = this._nativeStage.getObjectsUnderPoint(new Point(param1,param2));
         if(!_loc3_ || _loc3_.length == 0)
         {
            return null;
         }
         _loc4_ = int(_loc3_.length);
         _loc5_ = _loc4_ - 1;
         while(_loc5_ >= 0)
         {
            _loc6_ = this.isTouchableGObject(_loc3_[_loc5_]);
            if(Boolean(_loc6_))
            {
               return _loc6_;
            }
            _loc5_--;
         }
         return null;
      }
      
      private function isTouchableGObject(param1:DisplayObject) : GObject
      {
         var _loc3_:GObject = null;
         var _loc2_:GObject = null;
         while(param1 != null && !(param1 is Stage))
         {
            _loc3_ = GObject.cast(param1);
            if(!_loc2_)
            {
               _loc2_ = _loc3_;
               if(_loc2_.touchable)
               {
                  return _loc2_;
               }
            }
            else if(_loc3_.touchable)
            {
               if(_loc3_ is GRoot)
               {
                  return null;
               }
               return _loc2_;
            }
            param1 = param1.parent;
         }
         return null;
      }
      
      public function get focus() : GObject
      {
         if(Boolean(this._focusedObject) && !this._focusedObject.onStage)
         {
            this._focusedObject = null;
         }
         return this._focusedObject;
      }
      
      public function set focus(param1:GObject) : void
      {
         if(Boolean(param1) && (!param1.focusable || !param1.onStage))
         {
            return;
         }
         this.setFocus(param1);
         if(param1 is GTextInput)
         {
            this._nativeStage.focus = TextField(GTextInput(param1).displayObject);
         }
      }
      
      private function setFocus(param1:GObject) : void
      {
         var _loc2_:GObject = null;
         if(this._focusedObject != param1)
         {
            if(this._focusedObject != null && this._focusedObject.onStage)
            {
               _loc2_ = this._focusedObject;
            }
            this._focusedObject = param1;
            dispatchEvent(new FocusChangeEvent(FocusChangeEvent.CHANGED,_loc2_,param1));
         }
      }
      
      public function get volumeScale() : Number
      {
         return this._volumeScale;
      }
      
      public function set volumeScale(param1:Number) : void
      {
         this._volumeScale = param1;
      }
      
      public function playOneShotSound(param1:Sound, param2:Number = 1) : void
      {
         var _loc3_:Number = this._volumeScale * param2;
         if(_loc3_ == 1)
         {
            param1.play();
         }
         else
         {
            param1.play(0,0,new SoundTransform(_loc3_));
         }
      }
      
      private function adjustModalLayer() : void
      {
         var _loc3_:GObject = null;
         var _loc1_:int = this.numChildren;
         if(this._modalWaitPane != null && this._modalWaitPane.parent != null)
         {
            setChildIndex(this._modalWaitPane,_loc1_ - 1);
         }
         var _loc2_:int = _loc1_ - 1;
         while(_loc2_ >= 0)
         {
            _loc3_ = this.getChildAt(_loc2_);
            if(_loc3_ is Window && (_loc3_ as Window).modal)
            {
               if(this._modalLayer.parent == null)
               {
                  addChildAt(this._modalLayer,_loc2_);
               }
               else
               {
                  setChildIndexBefore(this._modalLayer,_loc2_);
               }
               return;
            }
            _loc2_--;
         }
         if(this._modalLayer.parent != null)
         {
            removeChild(this._modalLayer);
         }
      }
      
      private function __addedToStage(param1:Event) : void
      {
         displayObject.removeEventListener(Event.ADDED_TO_STAGE,this.__addedToStage);
         this._nativeStage = displayObject.stage;
         touchScreen = Capabilities.os.toLowerCase().slice(0,3) != "win" && Capabilities.os.toLowerCase().slice(0,3) != "mac" && Capabilities.touchscreenType != TouchscreenType.NONE;
         if(touchScreen)
         {
            Multitouch.inputMode = MultitouchInputMode.TOUCH_POINT;
            touchPointInput = true;
         }
         this.updateContentScaleLevel();
         this._nativeStage.addEventListener(MouseEvent.MOUSE_DOWN,this.__stageMouseDownCapture,true);
         this._nativeStage.addEventListener(MouseEvent.MOUSE_DOWN,this.__stageMouseDown,false,1);
         this._nativeStage.addEventListener(MouseEvent.MOUSE_UP,this.__stageMouseUpCapture,true);
         this._nativeStage.addEventListener(MouseEvent.MOUSE_UP,this.__stageMouseUp,false,1);
         if(this._contextMenuDisabled)
         {
            this._nativeStage.addEventListener("rightMouseDown",this.__stageMouseDownCapture,true);
            this._nativeStage.addEventListener("rightMouseUp",this.__stageMouseUpCapture,true);
         }
         this._modalLayer = new GGraph();
         this._modalLayer.setSize(this.width,this.height);
         this._modalLayer.drawRect(0,0,0,UIConfig.modalLayerColor,UIConfig.modalLayerAlpha);
         this._modalLayer.addRelation(this,RelationType.Size);
         if(Capabilities.os.toLowerCase().slice(0,3) == "win" || Capabilities.os.toLowerCase().slice(0,3) == "mac")
         {
            this._nativeStage.addEventListener(Event.RESIZE,this.__winResize);
         }
         else
         {
            this._nativeStage.addEventListener("orientationChange",this.__orientationChange);
         }
         this.__winResize(null);
      }
      
      private function __stageMouseDownCapture(param1:MouseEvent) : void
      {
         var _loc3_:GObject = null;
         var _loc4_:Boolean = false;
         var _loc5_:GObject = null;
         var _loc6_:int = 0;
         var _loc7_:int = 0;
         var _loc8_:int = 0;
         this.ctrlKeyDown = param1.ctrlKey;
         this.shiftKeyDown = param1.shiftKey;
         this.buttonDown = true;
         this._hitUI = param1.target != this._nativeStage;
         var _loc2_:DisplayObject = param1.target as DisplayObject;
         while(_loc2_ != this._nativeStage && _loc2_ != null)
         {
            if(_loc2_ is DisplayObject)
            {
               _loc3_ = GObject.cast(_loc2_);
               if(Boolean(_loc3_) && Boolean(_loc3_.touchable) && _loc3_.focusable)
               {
                  this.setFocus(_loc3_);
                  break;
               }
            }
            _loc2_ = _loc2_.parent;
         }
         if(this._tooltipWin != null)
         {
            this.hideTooltips();
         }
         this._justClosedPopups.length = 0;
         if(this._popupStack.length > 0)
         {
            _loc2_ = param1.target as DisplayObject;
            _loc4_ = false;
            while(_loc2_ != this._nativeStage && _loc2_ != null)
            {
               if(_loc2_ is DisplayObject)
               {
                  _loc6_ = this._popupStack.indexOf(GObject.cast(_loc2_));
                  if(_loc6_ != -1)
                  {
                     _loc7_ = this._popupStack.length - 1;
                     while(_loc7_ > _loc6_)
                     {
                        if(!this._popupCloseFlags[_loc7_])
                        {
                           _loc5_ = this._popupStack[_loc7_];
                           this._popupStack.splice(_loc7_,1);
                           this._popupCloseFlags.splice(_loc7_,1);
                           this.closePopup(_loc5_);
                           this._justClosedPopups.push(_loc5_);
                        }
                        _loc7_--;
                     }
                     _loc4_ = true;
                     break;
                  }
               }
               _loc2_ = _loc2_.parent;
            }
            if(!_loc4_)
            {
               _loc8_ = int(this._popupStack.length);
               _loc7_ = _loc8_ - 1;
               while(_loc7_ >= 0)
               {
                  if(!this._popupCloseFlags[_loc7_])
                  {
                     _loc5_ = this._popupStack[_loc7_];
                     this._popupStack.splice(_loc7_,1);
                     this._popupCloseFlags.splice(_loc7_,1);
                     this.closePopup(_loc5_);
                     this._justClosedPopups.push(_loc5_);
                  }
                  _loc7_--;
               }
            }
         }
      }
      
      private function __stageMouseDown(param1:MouseEvent) : void
      {
         if(param1.eventPhase == EventPhase.AT_TARGET)
         {
            this.__stageMouseDownCapture(param1);
         }
         if(eatUIEvents && param1.target != this._nativeStage)
         {
            param1.stopImmediatePropagation();
         }
      }
      
      private function __stageMouseUpCapture(param1:MouseEvent) : void
      {
         var _loc2_:DisplayObject = null;
         var _loc3_:Boolean = false;
         var _loc4_:GObject = null;
         var _loc5_:int = 0;
         var _loc6_:int = 0;
         var _loc7_:int = 0;
         this.buttonDown = false;
         if(this._popupStack.length > 0)
         {
            _loc2_ = param1.target as DisplayObject;
            _loc3_ = false;
            while(_loc2_ != this._nativeStage && _loc2_ != null)
            {
               if(_loc2_ is DisplayObject)
               {
                  _loc5_ = this._popupStack.indexOf(GObject.cast(_loc2_));
                  if(_loc5_ != -1)
                  {
                     _loc6_ = this._popupStack.length - 1;
                     while(_loc6_ > _loc5_)
                     {
                        if(this._popupCloseFlags[_loc6_])
                        {
                           _loc4_ = this._popupStack[_loc6_];
                           this._popupStack.splice(_loc6_,1);
                           this._popupCloseFlags.splice(_loc6_,1);
                           this.closePopup(_loc4_);
                           this._justClosedPopups.push(_loc4_);
                        }
                        _loc6_--;
                     }
                     _loc3_ = true;
                     break;
                  }
               }
               _loc2_ = _loc2_.parent;
            }
            if(!_loc3_)
            {
               _loc7_ = int(this._popupStack.length);
               _loc6_ = _loc7_ - 1;
               while(_loc6_ >= 0)
               {
                  if(this._popupCloseFlags[_loc6_])
                  {
                     _loc4_ = this._popupStack[_loc6_];
                     this._popupStack.splice(_loc6_,1);
                     this._popupCloseFlags.splice(_loc6_,1);
                     this.closePopup(_loc4_);
                     this._justClosedPopups.push(_loc4_);
                  }
                  _loc6_--;
               }
            }
         }
      }
      
      private function __stageMouseUp(param1:MouseEvent) : void
      {
         if(param1.eventPhase == EventPhase.AT_TARGET)
         {
            this.__stageMouseUpCapture(param1);
         }
         if(eatUIEvents && (this._hitUI || param1.target != this._nativeStage))
         {
            param1.stopImmediatePropagation();
         }
         this._hitUI = false;
      }
      
      private function __winResize(param1:Event) : void
      {
         this.applyScaleFactor();
      }
      
      private function __orientationChange(param1:Event) : void
      {
         this.applyScaleFactor();
      }
   }
}

