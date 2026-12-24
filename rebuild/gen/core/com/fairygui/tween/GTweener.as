// LATER: decompiled from the live library_fairygui.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package com.fairygui.tween
{
   import flash.geom.Point;
   
   public class GTweener
   {
      
      private static var helperPoint:Point = new Point();
      
      internal var _target:Object;
      
      internal var _propType:Object;
      
      internal var _killed:Boolean;
      
      internal var _paused:Boolean;
      
      private var _delay:Number;
      
      private var _duration:Number;
      
      private var _breakpoint:Number;
      
      private var _easeType:int;
      
      private var _easeOvershootOrAmplitude:Number;
      
      private var _easePeriod:Number;
      
      private var _repeat:int;
      
      private var _yoyo:Boolean;
      
      private var _timeScale:Number;
      
      private var _snapping:Boolean;
      
      private var _userData:*;
      
      private var _path:GPath;
      
      private var _onUpdate:Function;
      
      private var _onStart:Function;
      
      private var _onComplete:Function;
      
      private var _startValue:TweenValue;
      
      private var _endValue:TweenValue;
      
      private var _value:TweenValue;
      
      private var _deltaValue:TweenValue;
      
      private var _valueSize:int;
      
      private var _started:Boolean;
      
      private var _ended:int;
      
      private var _elapsedTime:Number;
      
      private var _normalizedTime:Number;
      
      public function GTweener()
      {
         super();
         this._startValue = new TweenValue();
         this._endValue = new TweenValue();
         this._value = new TweenValue();
         this._deltaValue = new TweenValue();
      }
      
      public function setDelay(param1:Number) : GTweener
      {
         this._delay = param1;
         return this;
      }
      
      public function get delay() : Number
      {
         return this._delay;
      }
      
      public function setDuration(param1:Number) : GTweener
      {
         this._duration = param1;
         return this;
      }
      
      public function get duration() : Number
      {
         return this._duration;
      }
      
      public function setBreakpoint(param1:Number) : GTweener
      {
         this._breakpoint = param1;
         return this;
      }
      
      public function setEase(param1:int) : GTweener
      {
         this._easeType = param1;
         return this;
      }
      
      public function setEasePeriod(param1:Number) : GTweener
      {
         this._easePeriod = param1;
         return this;
      }
      
      public function setEaseOvershootOrAmplitude(param1:Number) : GTweener
      {
         this._easeOvershootOrAmplitude = param1;
         return this;
      }
      
      public function setRepeat(param1:int, param2:Boolean = false) : GTweener
      {
         this._repeat = param1;
         this._yoyo = param2;
         return this;
      }
      
      public function get repeat() : int
      {
         return this._repeat;
      }
      
      public function setTimeScale(param1:Number) : GTweener
      {
         this._timeScale = param1;
         return this;
      }
      
      public function setSnapping(param1:Boolean) : GTweener
      {
         this._snapping = param1;
         return this;
      }
      
      public function setPath(param1:GPath) : GTweener
      {
         this._path = param1;
         return this;
      }
      
      public function setTarget(param1:Object, param2:Object = null) : GTweener
      {
         this._target = param1;
         this._propType = param2;
         return this;
      }
      
      public function get target() : Object
      {
         return this._target;
      }
      
      public function setUserData(param1:*) : GTweener
      {
         this._userData = param1;
         return this;
      }
      
      public function get userData() : *
      {
         return this._userData;
      }
      
      public function onUpdate(param1:Function) : GTweener
      {
         this._onUpdate = param1;
         return this;
      }
      
      public function onStart(param1:Function) : GTweener
      {
         this._onStart = param1;
         return this;
      }
      
      public function onComplete(param1:Function) : GTweener
      {
         this._onComplete = param1;
         return this;
      }
      
      public function get startValue() : TweenValue
      {
         return this._startValue;
      }
      
      public function get endValue() : TweenValue
      {
         return this._endValue;
      }
      
      public function get value() : TweenValue
      {
         return this._value;
      }
      
      public function get deltaValue() : TweenValue
      {
         return this._deltaValue;
      }
      
      public function get normalizedTime() : Number
      {
         return this._normalizedTime;
      }
      
      public function get completed() : Boolean
      {
         return this._ended != 0;
      }
      
      public function get allCompleted() : Boolean
      {
         return this._ended == 1;
      }
      
      public function setPaused(param1:Boolean) : GTweener
      {
         this._paused = param1;
         return this;
      }
      
      public function seek(param1:Number) : void
      {
         if(this._killed)
         {
            return;
         }
         this._elapsedTime = param1;
         if(this._elapsedTime < this._delay)
         {
            if(!this._started)
            {
               return;
            }
            this._elapsedTime = this._delay;
         }
         this.update();
      }
      
      public function kill(param1:Boolean = false) : void
      {
         if(this._killed)
         {
            return;
         }
         if(param1)
         {
            if(this._ended == 0)
            {
               if(this._breakpoint >= 0)
               {
                  this._elapsedTime = this._delay + this._breakpoint;
               }
               else if(this._repeat >= 0)
               {
                  this._elapsedTime = this._delay + this._duration * (this._repeat + 1);
               }
               else
               {
                  this._elapsedTime = this._delay + this._duration * 2;
               }
               this.update();
            }
            this.callCompleteCallback();
         }
         this._killed = true;
      }
      
      internal function _to(param1:Number, param2:Number, param3:Number) : GTweener
      {
         this._valueSize = 1;
         this._startValue.x = param1;
         this._endValue.x = param2;
         this._value.x = param1;
         this._duration = param3;
         return this;
      }
      
      internal function _to2(param1:Number, param2:Number, param3:Number, param4:Number, param5:Number) : GTweener
      {
         this._valueSize = 2;
         this._startValue.x = param1;
         this._endValue.x = param3;
         this._startValue.y = param2;
         this._endValue.y = param4;
         this._value.x = param1;
         this._value.y = param2;
         this._duration = param5;
         return this;
      }
      
      internal function _to3(param1:Number, param2:Number, param3:Number, param4:Number, param5:Number, param6:Number, param7:Number) : GTweener
      {
         this._valueSize = 3;
         this._startValue.x = param1;
         this._endValue.x = param4;
         this._startValue.y = param2;
         this._endValue.y = param5;
         this._startValue.z = param3;
         this._endValue.z = param6;
         this._value.x = param1;
         this._value.y = param2;
         this._value.z = param3;
         this._duration = param7;
         return this;
      }
      
      internal function _to4(param1:Number, param2:Number, param3:Number, param4:Number, param5:Number, param6:Number, param7:Number, param8:Number, param9:Number) : GTweener
      {
         this._valueSize = 4;
         this._startValue.x = param1;
         this._endValue.x = param5;
         this._startValue.y = param2;
         this._endValue.y = param6;
         this._startValue.z = param3;
         this._endValue.z = param7;
         this._startValue.w = param4;
         this._endValue.w = param8;
         this._value.x = param1;
         this._value.y = param2;
         this._value.z = param3;
         this._value.w = param4;
         this._duration = param9;
         return this;
      }
      
      internal function _toColor(param1:uint, param2:uint, param3:Number) : GTweener
      {
         this._valueSize = 4;
         this._startValue.color = param1;
         this._endValue.color = param2;
         this._value.color = param1;
         this._duration = param3;
         return this;
      }
      
      internal function _shake(param1:Number, param2:Number, param3:Number, param4:Number) : GTweener
      {
         this._valueSize = 5;
         this._startValue.x = param1;
         this._startValue.y = param2;
         this._startValue.w = param3;
         this._duration = param4;
         return this;
      }
      
      internal function _init() : void
      {
         this._delay = 0;
         this._duration = 0;
         this._breakpoint = -1;
         this._easeType = EaseType.QuadOut;
         this._timeScale = 1;
         this._easePeriod = 0;
         this._easeOvershootOrAmplitude = 1.70158;
         this._snapping = false;
         this._repeat = 0;
         this._yoyo = false;
         this._valueSize = 0;
         this._started = false;
         this._paused = false;
         this._killed = false;
         this._elapsedTime = 0;
         this._normalizedTime = 0;
         this._ended = 0;
      }
      
      internal function _reset() : void
      {
         this._target = null;
         this._userData = null;
         this._path = null;
         this._onStart = this._onUpdate = this._onComplete = null;
      }
      
      internal function _update(param1:Number) : void
      {
         if(this._timeScale != 1)
         {
            param1 *= this._timeScale;
         }
         if(param1 == 0)
         {
            return;
         }
         if(this._ended != 0)
         {
            this.callCompleteCallback();
            this._killed = true;
            return;
         }
         this._elapsedTime += param1;
         this.update();
         if(this._ended != 0)
         {
            if(!this._killed)
            {
               this.callCompleteCallback();
               this._killed = true;
            }
         }
      }
      
      private function update() : void
      {
         var _loc3_:int = 0;
         var _loc4_:Number = NaN;
         var _loc5_:Number = NaN;
         var _loc6_:Number = NaN;
         var _loc7_:int = 0;
         var _loc8_:Number = NaN;
         var _loc9_:Number = NaN;
         var _loc10_:Number = NaN;
         this._ended = 0;
         if(this._valueSize == 0)
         {
            if(this._elapsedTime >= this._delay + this._duration)
            {
               this._ended = 1;
            }
            return;
         }
         if(!this._started)
         {
            if(this._elapsedTime < this._delay)
            {
               return;
            }
            this._started = true;
            this.callStartCallback();
            if(this._killed)
            {
               return;
            }
         }
         var _loc1_:Boolean = false;
         var _loc2_:Number = this._elapsedTime - this._delay;
         if(this._breakpoint >= 0 && _loc2_ >= this._breakpoint)
         {
            _loc2_ = this._breakpoint;
            this._ended = 2;
         }
         if(this._repeat != 0)
         {
            _loc3_ = Math.floor(_loc2_ / this._duration);
            _loc2_ -= this._duration * _loc3_;
            if(this._yoyo)
            {
               _loc1_ = _loc3_ % 2 == 1;
            }
            if(this._repeat > 0 && this._repeat - _loc3_ < 0)
            {
               if(this._yoyo)
               {
                  _loc1_ = this._repeat % 2 == 1;
               }
               _loc2_ = this._duration;
               this._ended = 1;
            }
         }
         else if(_loc2_ >= this._duration)
         {
            _loc2_ = this._duration;
            this._ended = 1;
         }
         this._normalizedTime = EaseManager.evaluate(this._easeType,_loc1_ ? this._duration - _loc2_ : _loc2_,this._duration,this._easeOvershootOrAmplitude,this._easePeriod);
         this._value.setZero();
         this._deltaValue.setZero();
         if(this._valueSize == 5)
         {
            if(this._ended == 0)
            {
               _loc4_ = this._startValue.w * (1 - this._normalizedTime);
               _loc5_ = (Math.random() * 2 - 1) * _loc4_;
               _loc6_ = (Math.random() * 2 - 1) * _loc4_;
               _loc5_ = _loc5_ > 0 ? Math.ceil(_loc5_) : Math.floor(_loc5_);
               _loc6_ = _loc6_ > 0 ? Math.ceil(_loc6_) : Math.floor(_loc6_);
               this._deltaValue.x = _loc5_;
               this._deltaValue.y = _loc6_;
               this._value.x = this._startValue.x + _loc5_;
               this._value.y = this._startValue.y + _loc6_;
            }
            else
            {
               this._value.x = this._startValue.x;
               this._value.y = this._startValue.y;
            }
         }
         else if(Boolean(this._path))
         {
            this._path.getPointAt(this._normalizedTime,helperPoint);
            if(this._snapping)
            {
               helperPoint.x = Math.round(helperPoint.x);
               helperPoint.y = Math.round(helperPoint.y);
            }
            this._deltaValue.x = helperPoint.x - this._value.x;
            this._deltaValue.y = helperPoint.y - this._value.y;
            this._value.x = helperPoint.x;
            this._value.y = helperPoint.y;
         }
         else
         {
            _loc7_ = 0;
            while(_loc7_ < this._valueSize)
            {
               _loc8_ = this._startValue.getField(_loc7_);
               _loc9_ = this._endValue.getField(_loc7_);
               _loc10_ = _loc8_ + (_loc9_ - _loc8_) * this._normalizedTime;
               if(this._snapping)
               {
                  _loc10_ = Math.round(_loc10_);
               }
               this._deltaValue.setField(_loc7_,_loc10_ - this._value.getField(_loc7_));
               this._value.setField(_loc7_,_loc10_);
               _loc7_++;
            }
         }
         if(this._target != null && this._propType != null)
         {
            if(this._propType is Function)
            {
               switch(this._valueSize)
               {
                  case 1:
                     this._propType.call(this._target,this._value.x);
                     break;
                  case 2:
                     this._propType.call(this._target,this._value.x,this._value.y);
                     break;
                  case 3:
                     this._propType.call(this._target,this._value.x,this._value.y,this._value.z);
                     break;
                  case 4:
                     this._propType.call(this._target,this._value.x,this._value.y,this._value.z,this._value.w);
                     break;
                  case 5:
                     this._propType.call(this._target,this._value.color);
                     break;
                  case 6:
                     this._propType.call(this._target,this._value.x,this._value.y);
               }
            }
            else if(this._valueSize == 5)
            {
               this._target[this._propType] = this._value.color;
            }
            else
            {
               this._target[this._propType] = this._value.x;
            }
         }
         this.callUpdateCallback();
      }
      
      private function callStartCallback() : void
      {
         if(this._onStart != null)
         {
            try
            {
               if(this._onStart.length != 0)
               {
                  this._onStart(this);
               }
               else
               {
                  this._onStart();
               }
            }
            catch(err:Error)
            {
            }
         }
      }
      
      private function callUpdateCallback() : void
      {
         if(this._onUpdate != null)
         {
            try
            {
               if(this._onUpdate.length != 0)
               {
                  this._onUpdate(this);
               }
               else
               {
                  this._onUpdate();
               }
            }
            catch(err:Error)
            {
            }
         }
      }
      
      private function callCompleteCallback() : void
      {
         if(this._onComplete != null)
         {
            try
            {
               if(this._onComplete.length != 0)
               {
                  this._onComplete(this);
               }
               else
               {
                  this._onComplete();
               }
            }
            catch(err:Error)
            {
            }
         }
      }
   }
}

