// LATER: decompiled from the live library_fairygui.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package com.fairygui.display
{
   import com.fairygui.utils.GTimers;
   import flash.display.Bitmap;
   import flash.display.Sprite;
   import flash.events.Event;
   import flash.geom.Rectangle;
   
   public class MovieClip extends Sprite
   {
      
      public var interval:int;
      
      public var swing:Boolean;
      
      public var repeatDelay:int;
      
      public var timeScale:Number;
      
      private var _bitmap:Bitmap;
      
      private var _frameCount:int;
      
      private var _frames:Vector.<Frame>;
      
      private var _boundsRect:Rectangle;
      
      private var _smoothing:Boolean;
      
      private var _frame:int;
      
      private var _playing:Boolean;
      
      private var _ready:Boolean;
      
      private var _start:int;
      
      private var _end:int;
      
      private var _times:int;
      
      private var _endAt:int;
      
      private var _status:int;
      
      private var _frameElapsed:Number;
      
      private var _reversed:Boolean;
      
      private var _repeatedCount:int;
      
      private var _callback:Function;
      
      public function MovieClip()
      {
         super();
         this._bitmap = new Bitmap();
         addChild(this._bitmap);
         this._playing = true;
         this._frameCount = 0;
         this._frame = 0;
         this._smoothing = true;
         this._reversed = false;
         this._frameElapsed = 0;
         this._repeatedCount = 0;
         this.timeScale = 1;
         this.setPlaySettings();
         this.addEventListener(Event.ADDED_TO_STAGE,this.__addedToStage);
         this.addEventListener(Event.REMOVED_FROM_STAGE,this.__removedFromStage);
      }
      
      public function get frames() : Vector.<Frame>
      {
         return this._frames;
      }
      
      public function set frames(param1:Vector.<Frame>) : void
      {
         this._frames = param1;
         if(this._frames != null)
         {
            this._frameCount = this._frames.length;
         }
         else
         {
            this._frameCount = 0;
         }
         if(this._end == -1 || this._end > this._frameCount - 1)
         {
            this._end = this._frameCount - 1;
         }
         if(this._endAt == -1 || this._endAt > this._frameCount - 1)
         {
            this._endAt = this._frameCount - 1;
         }
         if(this._frame < 0 || this._frame > this._frameCount - 1)
         {
            this._frame = this._frameCount - 1;
         }
         this._ready = this.checkReady();
         this.drawFrame();
         this._frameElapsed = 0;
         this._repeatedCount = 0;
         this._reversed = false;
         this.checkTimer();
      }
      
      public function get frameCount() : int
      {
         return this._frameCount;
      }
      
      public function get boundsRect() : Rectangle
      {
         return this._boundsRect;
      }
      
      public function set boundsRect(param1:Rectangle) : void
      {
         this._boundsRect = param1;
      }
      
      public function get frame() : int
      {
         return this._frame;
      }
      
      public function set frame(param1:int) : void
      {
         if(this._frame != param1)
         {
            if(this._frames != null && param1 >= this._frameCount)
            {
               param1 = this._frameCount - 1;
            }
            this._frame = param1;
            this._frameElapsed = 0;
            this.drawFrame();
         }
      }
      
      public function get playing() : Boolean
      {
         return this._playing;
      }
      
      public function set playing(param1:Boolean) : void
      {
         if(this._playing != param1)
         {
            this._playing = param1;
            this.checkTimer();
         }
      }
      
      public function get smoothing() : Boolean
      {
         return this._smoothing;
      }
      
      public function set smoothing(param1:Boolean) : void
      {
         this._smoothing = param1;
         this._bitmap.smoothing = this._smoothing;
      }
      
      public function rewind() : void
      {
         this._frame = 0;
         this._frameElapsed = 0;
         this._reversed = false;
         this._repeatedCount = 0;
         this.drawFrame();
      }
      
      public function syncStatus(param1:MovieClip) : void
      {
         this._frame = param1._frame;
         this._frameElapsed = param1._frameElapsed;
         this._reversed = param1._reversed;
         this._repeatedCount = param1._repeatedCount;
         this.drawFrame();
      }
      
      public function advance(param1:Number) : void
      {
         var _loc5_:int = 0;
         var _loc6_:int = 0;
         var _loc2_:int = this._frame;
         var _loc3_:Boolean = this._reversed;
         var _loc4_:int = param1;
         while(true)
         {
            _loc5_ = this.interval + this._frames[this._frame].addDelay;
            if(this._frame == 0 && this._repeatedCount > 0)
            {
               _loc5_ += this.repeatDelay;
            }
            if(param1 < _loc5_)
            {
               this._frameElapsed = 0;
               break;
            }
            param1 -= _loc5_;
            if(this.swing)
            {
               if(this._reversed)
               {
                  --this._frame;
                  if(this._frame <= 0)
                  {
                     this._frame = 0;
                     ++this._repeatedCount;
                     this._reversed = !this._reversed;
                  }
               }
               else
               {
                  ++this._frame;
                  if(this._frame > this._frameCount - 1)
                  {
                     this._frame = Math.max(0,this._frameCount - 2);
                     ++this._repeatedCount;
                     this._reversed = !this._reversed;
                  }
               }
            }
            else
            {
               ++this._frame;
               if(this._frame > this._frameCount - 1)
               {
                  this._frame = 0;
                  ++this._repeatedCount;
               }
            }
            if(this._frame == _loc2_ && this._reversed == _loc3_)
            {
               _loc6_ = _loc4_ - param1;
               param1 -= Math.floor(param1 / _loc6_) * _loc6_;
            }
         }
         this.drawFrame();
      }
      
      public function setPlaySettings(param1:int = 0, param2:int = -1, param3:int = 0, param4:int = -1, param5:Function = null) : void
      {
         this._start = param1;
         this._end = param2;
         if(this._end == -1 || this._end > this._frameCount - 1)
         {
            this._end = this._frameCount - 1;
         }
         this._times = param3;
         this._endAt = param4;
         if(this._endAt == -1)
         {
            this._endAt = this._end;
         }
         this._status = 0;
         this._callback = param5;
         this.frame = param1;
      }
      
      private function checkReady() : Boolean
      {
         var _loc2_:Frame = null;
         var _loc1_:int = 0;
         while(_loc1_ < this._frameCount)
         {
            _loc2_ = this._frames[_loc1_];
            if(_loc2_.rect.width != 0 && _loc2_.image == null)
            {
               return false;
            }
            _loc1_++;
         }
         return true;
      }
      
      private function update() : void
      {
         var _loc3_:Function = null;
         if(!this._ready)
         {
            if(this.checkReady())
            {
               this._ready = true;
               if(!this._playing)
               {
                  GTimers.inst.remove(this.update);
                  this.drawFrame();
               }
            }
         }
         if(!this._playing || this._frameCount == 0 || this._status == 3)
         {
            return;
         }
         var _loc1_:int = GTimers.deltaTime;
         if(this.timeScale != 1)
         {
            _loc1_ *= this.timeScale;
         }
         this._frameElapsed += _loc1_;
         var _loc2_:int = this.interval + this._frames[this._frame].addDelay;
         if(this._frame == 0 && this._repeatedCount > 0)
         {
            _loc2_ += this.repeatDelay;
         }
         if(this._frameElapsed < _loc2_)
         {
            return;
         }
         this._frameElapsed -= _loc2_;
         if(this._frameElapsed > this.interval)
         {
            this._frameElapsed = this.interval;
         }
         if(this.swing)
         {
            if(this._reversed)
            {
               --this._frame;
               if(this._frame <= 0)
               {
                  this._frame = 0;
                  ++this._repeatedCount;
                  this._reversed = !this._reversed;
               }
            }
            else
            {
               ++this._frame;
               if(this._frame > this._frameCount - 1)
               {
                  this._frame = Math.max(0,this._frameCount - 2);
                  ++this._repeatedCount;
                  this._reversed = !this._reversed;
               }
            }
         }
         else
         {
            ++this._frame;
            if(this._frame > this._frameCount - 1)
            {
               this._frame = 0;
               ++this._repeatedCount;
            }
         }
         if(this._status == 1)
         {
            this._frame = this._start;
            this._frameElapsed = 0;
            this._status = 0;
         }
         else if(this._status == 2)
         {
            this._frame = this._endAt;
            this._frameElapsed = 0;
            this._status = 3;
            if(this._callback != null)
            {
               _loc3_ = this._callback;
               this._callback = null;
               if(_loc3_.length == 1)
               {
                  _loc3_(this);
               }
               else
               {
                  _loc3_();
               }
            }
         }
         else if(this._frame == this._end)
         {
            if(this._times > 0)
            {
               --this._times;
               if(this._times == 0)
               {
                  this._status = 2;
               }
               else
               {
                  this._status = 1;
               }
            }
            else if(this._start != 0)
            {
               this._status = 1;
            }
         }
         this.drawFrame();
      }
      
      private function drawFrame() : void
      {
         var _loc1_:Frame = null;
         if(this._frameCount > 0 && this._frame < this._frames.length)
         {
            _loc1_ = this._frames[this._frame];
            this._bitmap.bitmapData = _loc1_.image;
            if(this._bitmap.smoothing != this._smoothing)
            {
               this._bitmap.smoothing = this._smoothing;
            }
            this._bitmap.x = _loc1_.rect.x;
            this._bitmap.y = _loc1_.rect.y;
         }
         else
         {
            this._bitmap.bitmapData = null;
         }
      }
      
      private function checkTimer() : void
      {
         if((this._playing || !this._ready) && this._frameCount > 0 && this.stage != null)
         {
            GTimers.inst.add(1,0,this.update);
         }
         else
         {
            GTimers.inst.remove(this.update);
         }
      }
      
      private function __addedToStage(param1:Event) : void
      {
         if((this._playing || !this._ready) && this._frameCount > 0)
         {
            GTimers.inst.add(1,0,this.update);
         }
      }
      
      private function __removedFromStage(param1:Event) : void
      {
         GTimers.inst.remove(this.update);
      }
   }
}

