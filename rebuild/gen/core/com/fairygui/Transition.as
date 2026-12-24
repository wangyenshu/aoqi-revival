// LATER: decompiled from the live library_fairygui.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package com.fairygui
{
   import com.fairygui.tween.CurveType;
   import com.fairygui.tween.EaseType;
   import com.fairygui.tween.GPath;
   import com.fairygui.tween.GPathPoint;
   import com.fairygui.tween.GTween;
   import com.fairygui.tween.GTweener;
   import com.fairygui.utils.ColorMatrix;
   import com.fairygui.utils.ToolSet;
   import flash.filters.ColorMatrixFilter;
   
   public class Transition
   {
      
      public var name:String;
      
      private var _owner:GComponent;
      
      private var _ownerBaseX:Number;
      
      private var _ownerBaseY:Number;
      
      private var _items:Vector.<TransitionItem>;
      
      private var _totalTimes:int;
      
      private var _totalTasks:int;
      
      private var _playing:Boolean;
      
      private var _paused:Boolean;
      
      private var _onComplete:Function;
      
      private var _onCompleteParam:Object;
      
      private var _options:int;
      
      private var _reversed:Boolean;
      
      private var _totalDuration:Number;
      
      private var _autoPlay:Boolean;
      
      private var _autoPlayTimes:int;
      
      private var _autoPlayDelay:Number;
      
      private var _timeScale:Number;
      
      private var _startTime:Number;
      
      private var _endTime:Number;
      
      private const OPTION_IGNORE_DISPLAY_CONTROLLER:int = 1;
      
      private const OPTION_AUTO_STOP_DISABLED:int = 2;
      
      private const OPTION_AUTO_STOP_AT_END:int = 4;
      
      private var helperPathPoints:Vector.<GPathPoint> = new Vector.<GPathPoint>();
      
      public function Transition(param1:GComponent)
      {
         super();
         this._owner = param1;
         this._items = new Vector.<TransitionItem>();
         this._totalDuration = 0;
         this._autoPlayTimes = 1;
         this._autoPlayDelay = 0;
         this._timeScale = 1;
         this._startTime = 0;
         this._endTime = 0;
      }
      
      public function play(param1:Function = null, param2:Object = null, param3:int = 1, param4:Number = 0, param5:Number = 0, param6:Number = -1) : void
      {
         this._play(param1,param2,param3,param4,param5,param6,false);
      }
      
      public function playReverse(param1:Function = null, param2:Object = null, param3:int = 1, param4:Number = 0, param5:Number = 0, param6:Number = -1) : void
      {
         this._play(param1,param2,1,param4,param5,param6,true);
      }
      
      public function changePlayTimes(param1:int) : void
      {
         this._totalTimes = param1;
      }
      
      public function setAutoPlay(param1:Boolean, param2:int = 1, param3:Number = 0) : void
      {
         if(this._autoPlay != param1)
         {
            this._autoPlay = param1;
            this._autoPlayTimes = param2;
            this._autoPlayDelay = param3;
            if(this._autoPlay)
            {
               if(this._owner.onStage)
               {
                  this.play(null,null,this._autoPlayTimes,this._autoPlayDelay);
               }
            }
            else if(!this._owner.onStage)
            {
               this.stop(false,true);
            }
         }
      }
      
      private function _play(param1:Function = null, param2:Object = null, param3:int = 1, param4:Number = 0, param5:Number = 0, param6:Number = -1, param7:Boolean = false) : void
      {
         var _loc10_:TransitionItem = null;
         var _loc11_:com.fairygui.Transition = null;
         var _loc12_:int = 0;
         var _loc13_:TransitionItem = null;
         this.stop(true,true);
         this._totalTimes = param3;
         this._reversed = param7;
         this._startTime = param5;
         this._endTime = param6;
         this._playing = true;
         this._paused = false;
         this._onComplete = param1;
         this._onCompleteParam = param2;
         var _loc8_:int = int(this._items.length);
         var _loc9_:int = 0;
         while(_loc9_ < _loc8_)
         {
            _loc10_ = this._items[_loc9_];
            if(_loc10_.target == null)
            {
               if(Boolean(_loc10_.targetId))
               {
                  _loc10_.target = this._owner.getChildById(_loc10_.targetId);
               }
               else
               {
                  _loc10_.target = this._owner;
               }
            }
            else if(_loc10_.target != this._owner && _loc10_.target.parent != this._owner)
            {
               _loc10_.target = null;
            }
            if(_loc10_.target != null && _loc10_.type == TransitionActionType.Transition)
            {
               _loc11_ = GComponent(_loc10_.target).getTransition(_loc10_.value.transName);
               if(_loc11_ == this)
               {
                  _loc11_ = null;
               }
               if(_loc11_ != null)
               {
                  if(_loc10_.value.playTimes == 0)
                  {
                     _loc12_ = _loc9_ - 1;
                     while(_loc12_ >= 0)
                     {
                        _loc13_ = this._items[_loc12_];
                        if(_loc13_.type == TransitionActionType.Transition)
                        {
                           if(_loc13_.value.trans == _loc11_)
                           {
                              _loc13_.value.stopTime = _loc10_.time - _loc13_.time;
                              break;
                           }
                        }
                        _loc12_--;
                     }
                     if(_loc12_ < 0)
                     {
                        _loc10_.value.stopTime = 0;
                     }
                     else
                     {
                        _loc11_ = null;
                     }
                  }
                  else
                  {
                     _loc10_.value.stopTime = -1;
                  }
               }
               _loc10_.value.trans = _loc11_;
            }
            _loc9_++;
         }
         if(param4 == 0)
         {
            this.onDelayedPlay();
         }
         else
         {
            GTween.delayedCall(param4).onComplete(this.onDelayedPlay);
         }
      }
      
      public function stop(param1:Boolean = true, param2:Boolean = false) : void
      {
         var _loc6_:int = 0;
         var _loc7_:TransitionItem = null;
         if(!this._playing)
         {
            return;
         }
         this._playing = false;
         this._totalTasks = 0;
         this._totalTimes = 0;
         var _loc3_:Function = this._onComplete;
         var _loc4_:Object = this._onCompleteParam;
         this._onComplete = null;
         this._onCompleteParam = null;
         GTween.kill(this);
         var _loc5_:int = int(this._items.length);
         if(this._reversed)
         {
            _loc6_ = _loc5_ - 1;
            while(_loc6_ >= 0)
            {
               _loc7_ = this._items[_loc6_];
               if(_loc7_.target != null)
               {
                  this.stopItem(_loc7_,param1);
               }
               _loc6_--;
            }
         }
         else
         {
            _loc6_ = 0;
            while(_loc6_ < _loc5_)
            {
               _loc7_ = this._items[_loc6_];
               if(_loc7_.target != null)
               {
                  this.stopItem(_loc7_,param1);
               }
               _loc6_++;
            }
         }
         if(param2 && _loc3_ != null)
         {
            if(_loc3_.length > 0)
            {
               _loc3_(_loc4_);
            }
            else
            {
               _loc3_();
            }
         }
      }
      
      private function stopItem(param1:TransitionItem, param2:Boolean) : void
      {
         var _loc3_:com.fairygui.Transition = null;
         if(param1.displayLockToken != 0)
         {
            param1.target.releaseDisplayLock(param1.displayLockToken);
            param1.displayLockToken = 0;
         }
         if(param1.tweener != null)
         {
            param1.tweener.kill(param2);
            param1.tweener = null;
            if(param1.type == TransitionActionType.Shake && !param2)
            {
               param1.target._gearLocked = true;
               param1.target.setXY(param1.target.x - param1.value.lastOffsetX,param1.target.y - param1.value.lastOffsetY);
               param1.target._gearLocked = false;
            }
         }
         if(param1.type == TransitionActionType.Transition)
         {
            _loc3_ = param1.value.trans;
            if(_loc3_ != null)
            {
               _loc3_.stop(param2,false);
            }
         }
      }
      
      public function setPaused(param1:Boolean) : void
      {
         var _loc5_:TransitionItem = null;
         if(!this._playing || this._paused == param1)
         {
            return;
         }
         this._paused = param1;
         var _loc2_:GTweener = GTween.getTween(this);
         if(_loc2_ != null)
         {
            _loc2_.setPaused(param1);
         }
         var _loc3_:int = int(this._items.length);
         var _loc4_:int = 0;
         while(_loc4_ < _loc3_)
         {
            _loc5_ = this._items[_loc4_];
            if(_loc5_.target != null)
            {
               if(_loc5_.type == TransitionActionType.Transition)
               {
                  if(_loc5_.value.trans != null)
                  {
                     _loc5_.value.trans.setPaused(param1);
                  }
               }
               else if(_loc5_.type == TransitionActionType.Animation)
               {
                  if(param1)
                  {
                     _loc5_.value.flag = _loc5_.target.getProp(ObjectPropID.Playing);
                     _loc5_.target.setProp(ObjectPropID.Playing,false);
                  }
                  else
                  {
                     _loc5_.target.setProp(ObjectPropID.Playing,_loc5_.value.flag);
                  }
               }
               if(_loc5_.tweener != null)
               {
                  _loc5_.tweener.setPaused(param1);
               }
            }
            _loc4_++;
         }
      }
      
      public function dispose() : void
      {
         var _loc3_:TransitionItem = null;
         if(this._playing)
         {
            GTween.kill(this);
         }
         var _loc1_:int = int(this._items.length);
         var _loc2_:int = 0;
         while(_loc2_ < _loc1_)
         {
            _loc3_ = this._items[_loc2_];
            if(_loc3_.tweener != null)
            {
               _loc3_.tweener.kill();
               _loc3_.tweener = null;
            }
            _loc3_.target = null;
            _loc3_.hook = null;
            if(_loc3_.tweenConfig != null)
            {
               _loc3_.tweenConfig.endHook = null;
            }
            _loc2_++;
         }
         this._items.length = 0;
         this._playing = false;
         this._onComplete = null;
         this._onCompleteParam = null;
      }
      
      public function get playing() : Boolean
      {
         return this._playing;
      }
      
      public function setValue(param1:String, ... rest) : void
      {
         var _loc4_:Object = null;
         var _loc7_:TransitionItem = null;
         var _loc3_:int = int(this._items.length);
         var _loc5_:Boolean = false;
         var _loc6_:int = 0;
         for(; _loc6_ < _loc3_; _loc6_++)
         {
            _loc7_ = this._items[_loc6_];
            if(_loc7_.label == param1)
            {
               if(_loc7_.tweenConfig != null)
               {
                  _loc4_ = _loc7_.tweenConfig.startValue;
               }
               else
               {
                  _loc4_ = _loc7_.value;
               }
               _loc5_ = true;
            }
            else
            {
               if(!(_loc7_.tweenConfig != null && _loc7_.tweenConfig.endLabel == param1))
               {
                  continue;
               }
               _loc4_ = _loc7_.tweenConfig.endValue;
               _loc5_ = true;
            }
            switch(_loc7_.type)
            {
               case TransitionActionType.XY:
               case TransitionActionType.Size:
               case TransitionActionType.Pivot:
               case TransitionActionType.Scale:
               case TransitionActionType.Skew:
                  _loc4_.b1 = true;
                  _loc4_.b2 = true;
                  _loc4_.f1 = parseFloat(rest[0]);
                  _loc4_.f2 = parseFloat(rest[1]);
                  break;
               case TransitionActionType.Alpha:
                  _loc4_.f1 = parseFloat(rest[0]);
                  break;
               case TransitionActionType.Rotation:
                  _loc4_.f1 = parseFloat(rest[0]);
                  break;
               case TransitionActionType.Color:
                  _loc4_.f1 = parseFloat(rest[0]);
                  break;
               case TransitionActionType.Animation:
                  _loc4_.frame = parseInt(rest[0]);
                  if(rest.length > 1)
                  {
                     _loc4_.playing = rest[1];
                  }
                  break;
               case TransitionActionType.Visible:
                  _loc4_.visible = rest[0];
                  break;
               case TransitionActionType.Sound:
                  _loc4_.sound = rest[0];
                  if(rest.length > 1)
                  {
                     _loc4_.volume = parseFloat(rest[1]);
                  }
                  break;
               case TransitionActionType.Transition:
                  _loc4_.transName = rest[0];
                  if(rest.length > 1)
                  {
                     _loc4_.playTimes = parseInt(rest[1]);
                  }
                  break;
               case TransitionActionType.Shake:
                  _loc4_.amplitude = parseFloat(rest[0]);
                  if(rest.length > 1)
                  {
                     _loc4_.duration = parseFloat(rest[1]);
                  }
                  break;
               case TransitionActionType.ColorFilter:
                  _loc4_.f1 = parseFloat(rest[0]);
                  _loc4_.f2 = parseFloat(rest[1]);
                  _loc4_.f3 = parseFloat(rest[2]);
                  _loc4_.f4 = parseFloat(rest[3]);
                  break;
               case TransitionActionType.Text:
               case TransitionActionType.Icon:
                  _loc4_.text = rest[0];
            }
         }
         if(!_loc5_)
         {
            throw new Error("label not exists");
         }
      }
      
      public function setHook(param1:String, param2:Function) : void
      {
         var _loc6_:TransitionItem = null;
         var _loc3_:Boolean = false;
         var _loc4_:int = int(this._items.length);
         var _loc5_:int = 0;
         while(_loc5_ < _loc4_)
         {
            _loc6_ = this._items[_loc5_];
            if(_loc6_.label == param1)
            {
               _loc6_.hook = param2;
               _loc3_ = true;
               break;
            }
            if(_loc6_.tweenConfig != null && _loc6_.tweenConfig.endLabel == param1)
            {
               _loc6_.tweenConfig.endHook = param2;
               _loc3_ = true;
               break;
            }
            _loc5_++;
         }
         if(!_loc3_)
         {
            throw new Error("label not exists");
         }
      }
      
      public function clearHooks() : void
      {
         var _loc3_:TransitionItem = null;
         var _loc1_:int = int(this._items.length);
         var _loc2_:int = 0;
         while(_loc2_ < _loc1_)
         {
            _loc3_ = this._items[_loc2_];
            _loc3_.hook = null;
            if(_loc3_.tweenConfig != null)
            {
               _loc3_.tweenConfig.endHook = null;
            }
            _loc2_++;
         }
      }
      
      public function setTarget(param1:String, param2:GObject) : void
      {
         var _loc6_:TransitionItem = null;
         var _loc3_:int = int(this._items.length);
         var _loc4_:Boolean = false;
         var _loc5_:int = 0;
         while(_loc5_ < _loc3_)
         {
            _loc6_ = this._items[_loc5_];
            if(_loc6_.label == param1)
            {
               _loc6_.targetId = param2 == this._owner || param2 == null ? "" : param2.id;
               if(this._playing)
               {
                  if(_loc6_.targetId.length > 0)
                  {
                     _loc6_.target = this._owner.getChildById(_loc6_.targetId);
                  }
                  else
                  {
                     _loc6_.target = this._owner;
                  }
               }
               else
               {
                  _loc6_.target = null;
               }
               _loc4_ = true;
            }
            _loc5_++;
         }
         if(!_loc4_)
         {
            throw new Error("label not exists");
         }
      }
      
      public function setDuration(param1:String, param2:Number) : void
      {
         var _loc6_:TransitionItem = null;
         var _loc3_:int = int(this._items.length);
         var _loc4_:Boolean = false;
         var _loc5_:int = 0;
         while(_loc5_ < _loc3_)
         {
            _loc6_ = this._items[_loc5_];
            if(_loc6_.tweenConfig != null && _loc6_.label == param1)
            {
               _loc6_.tweenConfig.duration = param2;
               _loc4_ = true;
            }
            _loc5_++;
         }
         if(!_loc4_)
         {
            throw new Error("label not exists");
         }
      }
      
      public function getLabelTime(param1:String) : Number
      {
         var _loc4_:TransitionItem = null;
         var _loc2_:int = int(this._items.length);
         var _loc3_:int = 0;
         while(_loc3_ < _loc2_)
         {
            _loc4_ = this._items[_loc3_];
            if(_loc4_.label == param1)
            {
               return _loc4_.time;
            }
            if(_loc4_.tweenConfig != null && _loc4_.tweenConfig.endLabel == param1)
            {
               return _loc4_.time + _loc4_.tweenConfig.duration;
            }
            _loc3_++;
         }
         return Number.NaN;
      }
      
      public function get timeScale() : Number
      {
         return this._timeScale;
      }
      
      public function set timeScale(param1:Number) : void
      {
         var _loc2_:int = 0;
         var _loc3_:int = 0;
         var _loc4_:TransitionItem = null;
         if(this._timeScale != param1)
         {
            this._timeScale = param1;
            if(this._playing)
            {
               _loc2_ = int(this._items.length);
               _loc3_ = 0;
               while(_loc3_ < _loc2_)
               {
                  _loc4_ = this._items[_loc3_];
                  if(_loc4_.tweener != null)
                  {
                     _loc4_.tweener.setTimeScale(param1);
                  }
                  else if(_loc4_.type == TransitionActionType.Transition)
                  {
                     if(_loc4_.value.trans != null)
                     {
                        _loc4_.value.trans.timeScale = param1;
                     }
                  }
                  else if(_loc4_.type == TransitionActionType.Animation)
                  {
                     if(_loc4_.target != null)
                     {
                        _loc4_.target.setProp(ObjectPropID.TimeScale,param1);
                     }
                  }
                  _loc3_++;
               }
            }
         }
      }
      
      internal function updateFromRelations(param1:String, param2:Number, param3:Number) : void
      {
         var _loc6_:TransitionItem = null;
         var _loc4_:int = int(this._items.length);
         if(_loc4_ == 0)
         {
            return;
         }
         var _loc5_:int = 0;
         while(_loc5_ < _loc4_)
         {
            _loc6_ = this._items[_loc5_];
            if(_loc6_.type == TransitionActionType.XY && _loc6_.targetId == param1)
            {
               if(_loc6_.tweenConfig != null)
               {
                  if(!_loc6_.tweenConfig.startValue.b3)
                  {
                     _loc6_.tweenConfig.startValue.f1 += param2;
                     _loc6_.tweenConfig.startValue.f2 += param3;
                  }
                  if(!_loc6_.tweenConfig.endValue.b3)
                  {
                     _loc6_.tweenConfig.endValue.f1 += param2;
                     _loc6_.tweenConfig.endValue.f2 += param3;
                  }
               }
               else if(!_loc6_.value.b3)
               {
                  _loc6_.value.f1 += param2;
                  _loc6_.value.f2 += param3;
               }
            }
            _loc5_++;
         }
      }
      
      internal function onOwnerAddedToStage() : void
      {
         if(this._autoPlay && !this._playing)
         {
            this.play(null,null,this._autoPlayTimes,this._autoPlayDelay);
         }
      }
      
      internal function onOwnerRemovedFromStage() : void
      {
         if((this._options & this.OPTION_AUTO_STOP_DISABLED) == 0)
         {
            this.stop((this._options & this.OPTION_AUTO_STOP_AT_END) != 0 ? true : false,false);
         }
      }
      
      private function onDelayedPlay() : void
      {
         var _loc1_:int = 0;
         var _loc2_:int = 0;
         var _loc3_:TransitionItem = null;
         var _loc4_:Function = null;
         var _loc5_:Object = null;
         this.internalPlay();
         this._playing = this._totalTasks > 0;
         if(this._playing)
         {
            if((this._options & this.OPTION_IGNORE_DISPLAY_CONTROLLER) != 0)
            {
               _loc1_ = int(this._items.length);
               _loc2_ = 0;
               while(_loc2_ < _loc1_)
               {
                  _loc3_ = this._items[_loc2_];
                  if(_loc3_.target != null && _loc3_.target != this._owner)
                  {
                     _loc3_.displayLockToken = _loc3_.target.addDisplayLock();
                  }
                  _loc2_++;
               }
            }
         }
         else if(this._onComplete != null)
         {
            _loc4_ = this._onComplete;
            _loc5_ = this._onCompleteParam;
            this._onComplete = null;
            this._onCompleteParam = null;
            if(_loc4_.length > 0)
            {
               _loc4_(_loc5_);
            }
            else
            {
               _loc4_();
            }
         }
      }
      
      private function internalPlay() : void
      {
         var _loc2_:TransitionItem = null;
         var _loc4_:int = 0;
         this._ownerBaseX = this._owner.x;
         this._ownerBaseY = this._owner.y;
         this._totalTasks = 0;
         var _loc1_:int = int(this._items.length);
         var _loc3_:Boolean = false;
         if(!this._reversed)
         {
            _loc4_ = 0;
            while(_loc4_ < _loc1_)
            {
               _loc2_ = this._items[_loc4_];
               if(_loc2_.target != null)
               {
                  if(_loc2_.type == TransitionActionType.Animation && this._startTime != 0 && _loc2_.time <= this._startTime)
                  {
                     _loc3_ = true;
                     _loc2_.value.flag = false;
                  }
                  else
                  {
                     this.playItem(_loc2_);
                  }
               }
               _loc4_++;
            }
         }
         else
         {
            _loc4_ = _loc1_ - 1;
            while(_loc4_ >= 0)
            {
               _loc2_ = this._items[_loc4_];
               if(_loc2_.target != null)
               {
                  this.playItem(_loc2_);
               }
               _loc4_--;
            }
         }
         if(_loc3_)
         {
            this.skipAnimations();
         }
      }
      
      private function playItem(param1:TransitionItem) : void
      {
         var _loc2_:Number = NaN;
         var _loc3_:TValue = null;
         var _loc4_:TValue = null;
         if(param1.tweenConfig != null)
         {
            if(this._reversed)
            {
               _loc2_ = this._totalDuration - param1.time - param1.tweenConfig.duration;
            }
            else
            {
               _loc2_ = param1.time;
            }
            if(this._endTime == -1 || _loc2_ <= this._endTime)
            {
               if(this._reversed)
               {
                  _loc3_ = param1.tweenConfig.endValue;
                  _loc4_ = param1.tweenConfig.startValue;
               }
               else
               {
                  _loc3_ = param1.tweenConfig.startValue;
                  _loc4_ = param1.tweenConfig.endValue;
               }
               param1.value.b1 = _loc3_.b1 || _loc4_.b1;
               param1.value.b2 = _loc3_.b2 || _loc4_.b2;
               switch(param1.type)
               {
                  case TransitionActionType.XY:
                  case TransitionActionType.Size:
                  case TransitionActionType.Scale:
                  case TransitionActionType.Skew:
                     param1.tweener = GTween.to2(_loc3_.f1,_loc3_.f2,_loc4_.f1,_loc4_.f2,param1.tweenConfig.duration);
                     break;
                  case TransitionActionType.Alpha:
                  case TransitionActionType.Rotation:
                     param1.tweener = GTween.to(_loc3_.f1,_loc4_.f1,param1.tweenConfig.duration);
                     break;
                  case TransitionActionType.Color:
                     param1.tweener = GTween.toColor(_loc3_.f1,_loc4_.f1,param1.tweenConfig.duration);
                     break;
                  case TransitionActionType.ColorFilter:
                     param1.tweener = GTween.to4(_loc3_.f1,_loc3_.f2,_loc3_.f3,_loc3_.f4,_loc4_.f1,_loc4_.f2,_loc4_.f3,_loc4_.f4,param1.tweenConfig.duration);
               }
               param1.tweener.setDelay(_loc2_).setEase(param1.tweenConfig.easeType).setRepeat(param1.tweenConfig.repeat,param1.tweenConfig.yoyo).setTimeScale(this._timeScale).setTarget(param1).onStart(this.onTweenStart).onUpdate(this.onTweenUpdate).onComplete(this.onTweenComplete);
               if(this._endTime >= 0)
               {
                  param1.tweener.setBreakpoint(this._endTime - _loc2_);
               }
               ++this._totalTasks;
            }
         }
         else if(param1.type == TransitionActionType.Shake)
         {
            if(this._reversed)
            {
               _loc2_ = this._totalDuration - param1.time - param1.value.duration;
            }
            else
            {
               _loc2_ = param1.time;
            }
            param1.value.offsetX = param1.value.offsetY = 0;
            param1.value.lastOffsetX = param1.value.lastOffsetY = 0;
            param1.tweener = GTween.shake(0,0,param1.value.amplitude,param1.value.duration).setDelay(_loc2_).setTimeScale(this._timeScale).setTarget(param1).onUpdate(this.onTweenUpdate).onComplete(this.onTweenComplete);
            if(this._endTime >= 0)
            {
               param1.tweener.setBreakpoint(this._endTime - param1.time);
            }
            ++this._totalTasks;
         }
         else
         {
            if(this._reversed)
            {
               _loc2_ = this._totalDuration - param1.time;
            }
            else
            {
               _loc2_ = param1.time;
            }
            if(_loc2_ <= this._startTime)
            {
               this.applyValue(param1);
               this.callHook(param1,false);
            }
            else if(this._endTime == -1 || _loc2_ <= this._endTime)
            {
               ++this._totalTasks;
               param1.tweener = GTween.delayedCall(_loc2_).setTimeScale(this._timeScale).setTarget(param1).onComplete(this.onDelayedPlayItem);
            }
         }
         if(param1.tweener != null)
         {
            param1.tweener.seek(this._startTime);
         }
      }
      
      private function skipAnimations() : void
      {
         var _loc1_:int = 0;
         var _loc2_:Number = NaN;
         var _loc3_:Number = NaN;
         var _loc4_:TValue_Animation = null;
         var _loc5_:GObject = null;
         var _loc6_:TransitionItem = null;
         var _loc9_:int = 0;
         var _loc7_:int = int(this._items.length);
         var _loc8_:int = 0;
         while(_loc8_ < _loc7_)
         {
            _loc6_ = this._items[_loc8_];
            if(!(_loc6_.type != TransitionActionType.Animation || _loc6_.time > this._startTime))
            {
               _loc4_ = TValue_Animation(_loc6_.value);
               if(!_loc4_.flag)
               {
                  _loc5_ = _loc6_.target;
                  _loc1_ = _loc5_.getProp(ObjectPropID.Frame);
                  _loc2_ = Boolean(_loc5_.getProp(ObjectPropID.Playing)) ? 0 : -1;
                  _loc3_ = 0;
                  _loc9_ = _loc8_;
                  while(_loc9_ < _loc7_)
                  {
                     _loc6_ = this._items[_loc9_];
                     if(!(_loc6_.type != TransitionActionType.Animation || _loc6_.target != _loc5_ || _loc6_.time > this._startTime))
                     {
                        _loc4_ = TValue_Animation(_loc6_.value);
                        _loc4_.flag = true;
                        if(_loc4_.frame != -1)
                        {
                           _loc1_ = _loc4_.frame;
                           if(_loc4_.playing)
                           {
                              _loc2_ = _loc6_.time;
                           }
                           else
                           {
                              _loc2_ = -1;
                           }
                           _loc3_ = 0;
                        }
                        else if(_loc4_.playing)
                        {
                           if(_loc2_ < 0)
                           {
                              _loc2_ = _loc6_.time;
                           }
                        }
                        else
                        {
                           if(_loc2_ >= 0)
                           {
                              _loc3_ += _loc6_.time - _loc2_;
                           }
                           _loc2_ = -1;
                        }
                        this.callHook(_loc6_,false);
                     }
                     _loc9_++;
                  }
                  if(_loc2_ >= 0)
                  {
                     _loc3_ += this._startTime - _loc2_;
                  }
                  _loc5_.setProp(ObjectPropID.Playing,_loc2_ >= 0);
                  _loc5_.setProp(ObjectPropID.Frame,_loc1_);
                  if(_loc3_ > 0)
                  {
                     _loc5_.setProp(ObjectPropID.DeltaTime,_loc3_ * 1000);
                  }
               }
            }
            _loc8_++;
         }
      }
      
      private function onDelayedPlayItem(param1:GTweener) : void
      {
         var _loc2_:TransitionItem = TransitionItem(param1.target);
         _loc2_.tweener = null;
         --this._totalTasks;
         this.applyValue(_loc2_);
         this.callHook(_loc2_,false);
         this.checkAllComplete();
      }
      
      private function onTweenStart(param1:GTweener) : void
      {
         var _loc3_:TValue = null;
         var _loc4_:TValue = null;
         var _loc2_:TransitionItem = TransitionItem(param1.target);
         if(_loc2_.type == TransitionActionType.XY || _loc2_.type == TransitionActionType.Size)
         {
            if(this._reversed)
            {
               _loc3_ = _loc2_.tweenConfig.endValue;
               _loc4_ = _loc2_.tweenConfig.startValue;
            }
            else
            {
               _loc3_ = _loc2_.tweenConfig.startValue;
               _loc4_ = _loc2_.tweenConfig.endValue;
            }
            if(_loc2_.type == TransitionActionType.XY)
            {
               if(_loc2_.target != this._owner)
               {
                  if(!_loc3_.b1)
                  {
                     param1.startValue.x = _loc2_.target.x;
                  }
                  else if(_loc3_.b3)
                  {
                     param1.startValue.x = _loc3_.f1 * this._owner.width;
                  }
                  if(!_loc3_.b2)
                  {
                     param1.startValue.y = _loc2_.target.y;
                  }
                  else if(_loc3_.b3)
                  {
                     param1.startValue.y = _loc3_.f2 * this._owner.height;
                  }
                  if(!_loc4_.b1)
                  {
                     param1.endValue.x = param1.startValue.x;
                  }
                  else if(_loc4_.b3)
                  {
                     param1.endValue.x = _loc4_.f1 * this._owner.width;
                  }
                  if(!_loc4_.b2)
                  {
                     param1.endValue.y = param1.startValue.y;
                  }
                  else if(_loc4_.b3)
                  {
                     param1.endValue.y = _loc4_.f2 * this._owner.height;
                  }
               }
               else
               {
                  if(!_loc3_.b1)
                  {
                     param1.startValue.x = _loc2_.target.x - this._ownerBaseX;
                  }
                  if(!_loc3_.b2)
                  {
                     param1.startValue.y = _loc2_.target.y - this._ownerBaseY;
                  }
                  if(!_loc4_.b1)
                  {
                     param1.endValue.x = param1.startValue.x;
                  }
                  if(!_loc4_.b2)
                  {
                     param1.endValue.y = param1.startValue.y;
                  }
               }
            }
            else
            {
               if(!_loc3_.b1)
               {
                  param1.startValue.x = _loc2_.target.width;
               }
               if(!_loc3_.b2)
               {
                  param1.startValue.y = _loc2_.target.height;
               }
               if(!_loc4_.b1)
               {
                  param1.endValue.x = param1.startValue.x;
               }
               if(!_loc4_.b2)
               {
                  param1.endValue.y = param1.startValue.y;
               }
            }
            if(Boolean(_loc2_.tweenConfig.path))
            {
               _loc2_.value.b1 = _loc2_.value.b2 = true;
               param1.setPath(_loc2_.tweenConfig.path);
            }
         }
         this.callHook(_loc2_,false);
      }
      
      private function onTweenUpdate(param1:GTweener) : void
      {
         var _loc2_:TransitionItem = TransitionItem(param1.target);
         switch(_loc2_.type)
         {
            case TransitionActionType.XY:
            case TransitionActionType.Size:
            case TransitionActionType.Scale:
            case TransitionActionType.Skew:
               _loc2_.value.f1 = param1.value.x;
               _loc2_.value.f2 = param1.value.y;
               if(Boolean(_loc2_.tweenConfig.path))
               {
                  _loc2_.value.f1 += param1.startValue.x;
                  _loc2_.value.f2 += param1.startValue.y;
               }
               break;
            case TransitionActionType.Alpha:
            case TransitionActionType.Rotation:
               _loc2_.value.f1 = param1.value.x;
               break;
            case TransitionActionType.Color:
               _loc2_.value.f1 = param1.value.color;
               break;
            case TransitionActionType.ColorFilter:
               _loc2_.value.f1 = param1.value.x;
               _loc2_.value.f2 = param1.value.y;
               _loc2_.value.f3 = param1.value.z;
               _loc2_.value.f4 = param1.value.w;
               break;
            case TransitionActionType.Shake:
               _loc2_.value.offsetX = param1.deltaValue.x;
               _loc2_.value.offsetY = param1.deltaValue.y;
         }
         this.applyValue(_loc2_);
      }
      
      private function onTweenComplete(param1:GTweener) : void
      {
         var _loc2_:TransitionItem = TransitionItem(param1.target);
         _loc2_.tweener = null;
         --this._totalTasks;
         if(param1.allCompleted)
         {
            this.callHook(_loc2_,true);
         }
         this.checkAllComplete();
      }
      
      private function onPlayTransCompleted(param1:TransitionItem) : void
      {
         --this._totalTasks;
         this.checkAllComplete();
      }
      
      private function callHook(param1:TransitionItem, param2:Boolean) : void
      {
         if(param2)
         {
            if(param1.tweenConfig != null && param1.tweenConfig.endHook != null)
            {
               param1.tweenConfig.endHook();
            }
         }
         else if(param1.time >= this._startTime && param1.hook != null)
         {
            param1.hook();
         }
      }
      
      private function checkAllComplete() : void
      {
         var _loc1_:int = 0;
         var _loc2_:int = 0;
         var _loc3_:TransitionItem = null;
         var _loc4_:Function = null;
         var _loc5_:Object = null;
         if(this._playing && this._totalTasks == 0)
         {
            if(this._totalTimes < 0)
            {
               this.internalPlay();
            }
            else
            {
               --this._totalTimes;
               if(this._totalTimes > 0)
               {
                  this.internalPlay();
               }
               else
               {
                  this._playing = false;
                  _loc1_ = int(this._items.length);
                  _loc2_ = 0;
                  while(_loc2_ < _loc1_)
                  {
                     _loc3_ = this._items[_loc2_];
                     if(_loc3_.target != null && _loc3_.displayLockToken != 0)
                     {
                        _loc3_.target.releaseDisplayLock(_loc3_.displayLockToken);
                        _loc3_.displayLockToken = 0;
                     }
                     _loc2_++;
                  }
                  if(this._onComplete != null)
                  {
                     _loc4_ = this._onComplete;
                     _loc5_ = this._onCompleteParam;
                     this._onComplete = null;
                     this._onCompleteParam = null;
                     if(_loc4_.length > 0)
                     {
                        _loc4_(_loc5_);
                     }
                     else
                     {
                        _loc4_();
                     }
                  }
               }
            }
         }
      }
      
      private function applyValue(param1:TransitionItem) : void
      {
         var _loc3_:com.fairygui.Transition = null;
         var _loc4_:Number = NaN;
         var _loc5_:Number = NaN;
         var _loc6_:PackageItem = null;
         var _loc7_:ColorMatrixFilter = null;
         var _loc8_:Array = null;
         var _loc9_:ColorMatrix = null;
         param1.target._gearLocked = true;
         var _loc2_:Object = param1.value;
         switch(param1.type)
         {
            case TransitionActionType.XY:
               if(param1.target == this._owner)
               {
                  if(Boolean(_loc2_.b1) && Boolean(_loc2_.b2))
                  {
                     param1.target.setXY(_loc2_.f1 + this._ownerBaseX,_loc2_.f2 + this._ownerBaseY);
                  }
                  else if(Boolean(_loc2_.b1))
                  {
                     param1.target.x = _loc2_.f1 + this._ownerBaseX;
                  }
                  else
                  {
                     param1.target.y = _loc2_.f2 + this._ownerBaseY;
                  }
               }
               else if(Boolean(_loc2_.b3))
               {
                  if(Boolean(_loc2_.b1) && Boolean(_loc2_.b2))
                  {
                     param1.target.setXY(_loc2_.f1 * this._owner.width,_loc2_.f2 * this._owner.height);
                  }
                  else if(Boolean(_loc2_.b1))
                  {
                     param1.target.x = _loc2_.f1 * this._owner.width;
                  }
                  else if(Boolean(_loc2_.b2))
                  {
                     param1.target.y = _loc2_.f2 * this._owner.height;
                  }
               }
               else if(Boolean(_loc2_.b1) && Boolean(_loc2_.b2))
               {
                  param1.target.setXY(_loc2_.f1,_loc2_.f2);
               }
               else if(Boolean(_loc2_.b1))
               {
                  param1.target.x = _loc2_.f1;
               }
               else if(Boolean(_loc2_.b2))
               {
                  param1.target.y = _loc2_.f2;
               }
               break;
            case TransitionActionType.Size:
               if(!_loc2_.b1)
               {
                  _loc2_.f1 = param1.target.width;
               }
               if(!_loc2_.b2)
               {
                  _loc2_.f2 = param1.target.height;
               }
               param1.target.setSize(_loc2_.f1,_loc2_.f2);
               break;
            case TransitionActionType.Pivot:
               param1.target.setPivot(_loc2_.f1,_loc2_.f2,param1.target.pivotAsAnchor);
               break;
            case TransitionActionType.Alpha:
               param1.target.alpha = _loc2_.f1;
               break;
            case TransitionActionType.Rotation:
               param1.target.rotation = _loc2_.f1;
               break;
            case TransitionActionType.Scale:
               param1.target.setScale(_loc2_.f1,_loc2_.f2);
               break;
            case TransitionActionType.Skew:
               param1.target.setSkew(_loc2_.f1,_loc2_.f2);
               break;
            case TransitionActionType.Color:
               param1.target.setProp(ObjectPropID.Color,_loc2_.f1);
               break;
            case TransitionActionType.Animation:
               if(_loc2_.frame >= 0)
               {
                  param1.target.setProp(ObjectPropID.Frame,_loc2_.frame);
               }
               param1.target.setProp(ObjectPropID.Playing,_loc2_.playing);
               param1.target.setProp(ObjectPropID.TimeScale,this._timeScale);
               break;
            case TransitionActionType.Visible:
               param1.target.visible = _loc2_.visible;
               break;
            case TransitionActionType.Transition:
               if(this._playing)
               {
                  _loc3_ = _loc2_.trans;
                  if(_loc3_ != null)
                  {
                     ++this._totalTasks;
                     _loc4_ = this._startTime > param1.time ? this._startTime - param1.time : 0;
                     _loc5_ = this._endTime >= 0 ? this._endTime - param1.time : -1;
                     if(_loc2_.stopTime >= 0 && (_loc5_ < 0 || _loc5_ > _loc2_.stopTime))
                     {
                        _loc5_ = Number(_loc2_.stopTime);
                     }
                     _loc3_.timeScale = this._timeScale;
                     _loc3_._play(this.onPlayTransCompleted,param1,_loc2_.playTimes,0,_loc4_,_loc5_,this._reversed);
                  }
               }
               break;
            case TransitionActionType.Sound:
               if(this._playing && param1.time >= this._startTime)
               {
                  if(_loc2_.audioClip == null)
                  {
                     _loc6_ = UIPackage.getItemByURL(_loc2_.sound);
                     if(Boolean(_loc6_))
                     {
                        _loc2_.audioClip = _loc6_.owner.getSound(_loc6_);
                     }
                  }
                  if(Boolean(_loc2_.audioClip))
                  {
                     GRoot.inst.playOneShotSound(_loc2_.audioClip,_loc2_.volume);
                  }
               }
               break;
            case TransitionActionType.Shake:
               param1.target.setXY(param1.target.x - _loc2_.lastOffsetX + _loc2_.offsetX,param1.target.y - _loc2_.lastOffsetY + _loc2_.offsetY);
               _loc2_.lastOffsetX = _loc2_.offsetX;
               _loc2_.lastOffsetY = _loc2_.offsetY;
               break;
            case TransitionActionType.ColorFilter:
               _loc8_ = param1.target.filters;
               if(_loc8_ == null || !(_loc8_[0] is ColorMatrixFilter))
               {
                  _loc7_ = new ColorMatrixFilter();
                  _loc8_ = [_loc7_];
               }
               else
               {
                  _loc7_ = ColorMatrixFilter(_loc8_[0]);
               }
               _loc9_ = new ColorMatrix();
               _loc9_.adjustBrightness(_loc2_.f1);
               _loc9_.adjustContrast(_loc2_.f2);
               _loc9_.adjustSaturation(_loc2_.f3);
               _loc9_.adjustHue(_loc2_.f4);
               _loc7_.matrix = _loc9_;
               param1.target.filters = _loc8_;
               break;
            case TransitionActionType.Text:
               param1.target.text = _loc2_.text;
               break;
            case TransitionActionType.Icon:
               param1.target.icon = _loc2_.text;
         }
         param1.target._gearLocked = false;
      }
      
      public function setup(param1:XML) : void
      {
         var _loc3_:Number = NaN;
         var _loc5_:XML = null;
         var _loc6_:TransitionItem = null;
         var _loc7_:String = null;
         var _loc8_:Array = null;
         var _loc9_:GPath = null;
         var _loc10_:int = 0;
         var _loc11_:int = 0;
         var _loc12_:GPathPoint = null;
         this.name = param1.@name;
         var _loc2_:String = param1.@options;
         if(Boolean(_loc2_))
         {
            this._options = parseInt(_loc2_);
         }
         this._autoPlay = param1.@autoPlay == "true";
         if(this._autoPlay)
         {
            _loc2_ = param1.@autoPlayRepeat;
            if(Boolean(_loc2_))
            {
               this._autoPlayTimes = parseInt(_loc2_);
            }
            _loc2_ = param1.@autoPlayDelay;
            if(Boolean(_loc2_))
            {
               this._autoPlayDelay = parseFloat(_loc2_);
            }
         }
         _loc2_ = param1.@fps;
         if(Boolean(_loc2_))
         {
            _loc3_ = 1 / parseInt(_loc2_);
         }
         else
         {
            _loc3_ = 1 / 24;
         }
         var _loc4_:XMLList = param1.item;
         for each(_loc5_ in _loc4_)
         {
            _loc6_ = new TransitionItem(this.parseItemType(_loc5_.@type));
            this._items.push(_loc6_);
            _loc6_.time = parseInt(_loc5_.@time) * _loc3_;
            _loc6_.targetId = _loc5_.@target;
            if(_loc5_.@tween == "true")
            {
               _loc6_.tweenConfig = new TweenConfig();
            }
            _loc6_.label = _loc5_.@label;
            if(_loc6_.label.length == 0)
            {
               _loc6_.label = null;
            }
            if(_loc6_.tweenConfig != null)
            {
               _loc6_.tweenConfig.duration = parseInt(_loc5_.@duration) * _loc3_;
               if(_loc6_.time + _loc6_.tweenConfig.duration > this._totalDuration)
               {
                  this._totalDuration = _loc6_.time + _loc6_.tweenConfig.duration;
               }
               _loc2_ = _loc5_.@ease;
               if(Boolean(_loc2_))
               {
                  _loc6_.tweenConfig.easeType = EaseType.parseEaseType(_loc2_);
               }
               _loc6_.tweenConfig.repeat = parseInt(_loc5_.@repeat);
               _loc6_.tweenConfig.yoyo = _loc5_.@yoyo == "true";
               _loc6_.tweenConfig.endLabel = _loc5_.@label2;
               if(_loc6_.tweenConfig.endLabel.length == 0)
               {
                  _loc6_.tweenConfig.endLabel = null;
               }
               _loc7_ = _loc5_.@endValue;
               if(Boolean(_loc7_))
               {
                  this.decodeValue(_loc6_,_loc5_.@startValue,_loc6_.tweenConfig.startValue);
                  this.decodeValue(_loc6_,_loc7_,_loc6_.tweenConfig.endValue);
               }
               else
               {
                  _loc6_.tweenConfig = null;
                  this.decodeValue(_loc6_,_loc5_.@startValue,_loc6_.value);
               }
               _loc2_ = _loc5_.@path;
               if(Boolean(_loc2_))
               {
                  _loc8_ = _loc2_.split(",");
                  _loc9_ = new GPath();
                  _loc6_.tweenConfig.path = _loc9_;
                  this.helperPathPoints.length = 0;
                  _loc10_ = int(_loc8_.length);
                  _loc11_ = 0;
                  while(_loc11_ < _loc10_)
                  {
                     _loc12_ = new GPathPoint();
                     _loc12_.curveType = parseInt(_loc8_[_loc11_++]);
                     switch(_loc12_.curveType)
                     {
                        case CurveType.Bezier:
                           _loc12_.x = parseInt(_loc8_[_loc11_++]);
                           _loc12_.y = parseInt(_loc8_[_loc11_++]);
                           _loc12_.control1_x = parseInt(_loc8_[_loc11_++]);
                           _loc12_.control1_y = parseInt(_loc8_[_loc11_++]);
                           break;
                        case CurveType.CubicBezier:
                           _loc12_.x = parseInt(_loc8_[_loc11_++]);
                           _loc12_.y = parseInt(_loc8_[_loc11_++]);
                           _loc12_.control1_x = parseInt(_loc8_[_loc11_++]);
                           _loc12_.control1_y = parseInt(_loc8_[_loc11_++]);
                           _loc12_.control2_x = parseInt(_loc8_[_loc11_++]);
                           _loc12_.control2_y = parseInt(_loc8_[_loc11_++]);
                           _loc12_.smooth = _loc8_[_loc11_++] == "1";
                           break;
                        default:
                           _loc12_.x = parseInt(_loc8_[_loc11_++]);
                           _loc12_.y = parseInt(_loc8_[_loc11_++]);
                     }
                     this.helperPathPoints.push(_loc12_);
                  }
                  _loc9_.create(this.helperPathPoints);
               }
            }
            else
            {
               if(_loc6_.time > this._totalDuration)
               {
                  this._totalDuration = _loc6_.time;
               }
               this.decodeValue(_loc6_,_loc5_.@value,_loc6_.value);
            }
         }
      }
      
      private function parseItemType(param1:String) : int
      {
         var _loc2_:int = 0;
         switch(param1)
         {
            case "XY":
               _loc2_ = TransitionActionType.XY;
               break;
            case "Size":
               _loc2_ = TransitionActionType.Size;
               break;
            case "Scale":
               _loc2_ = TransitionActionType.Scale;
               break;
            case "Pivot":
               _loc2_ = TransitionActionType.Pivot;
               break;
            case "Alpha":
               _loc2_ = TransitionActionType.Alpha;
               break;
            case "Rotation":
               _loc2_ = TransitionActionType.Rotation;
               break;
            case "Color":
               _loc2_ = TransitionActionType.Color;
               break;
            case "Animation":
               _loc2_ = TransitionActionType.Animation;
               break;
            case "Visible":
               _loc2_ = TransitionActionType.Visible;
               break;
            case "Sound":
               _loc2_ = TransitionActionType.Sound;
               break;
            case "Transition":
               _loc2_ = TransitionActionType.Transition;
               break;
            case "Shake":
               _loc2_ = TransitionActionType.Shake;
               break;
            case "ColorFilter":
               _loc2_ = TransitionActionType.ColorFilter;
               break;
            case "Skew":
               _loc2_ = TransitionActionType.Skew;
               break;
            case "Text":
               _loc2_ = TransitionActionType.Text;
               break;
            case "Icon":
               _loc2_ = TransitionActionType.Icon;
               break;
            default:
               _loc2_ = TransitionActionType.Unknown;
         }
         return _loc2_;
      }
      
      private function decodeValue(param1:TransitionItem, param2:String, param3:Object) : void
      {
         var _loc4_:Array = null;
         var _loc5_:int = 0;
         switch(param1.type)
         {
            case TransitionActionType.XY:
            case TransitionActionType.Size:
            case TransitionActionType.Pivot:
            case TransitionActionType.Skew:
               _loc4_ = param2.split(",");
               if(_loc4_[0] == "-")
               {
                  param3.b1 = false;
               }
               else
               {
                  param3.f1 = parseFloat(_loc4_[0]);
                  param3.b1 = true;
               }
               if(_loc4_[1] == "-")
               {
                  param3.b2 = false;
               }
               else
               {
                  param3.f2 = parseFloat(_loc4_[1]);
                  param3.b2 = true;
               }
               if(_loc4_.length > 2 && param1.type == TransitionActionType.XY)
               {
                  param3.b3 = true;
                  param3.f1 = parseFloat(_loc4_[2]);
                  param3.f2 = parseFloat(_loc4_[3]);
               }
               break;
            case TransitionActionType.Alpha:
               param3.f1 = parseFloat(param2);
               break;
            case TransitionActionType.Rotation:
               param3.f1 = parseFloat(param2);
               break;
            case TransitionActionType.Scale:
               _loc4_ = param2.split(",");
               param3.f1 = parseFloat(_loc4_[0]);
               param3.f2 = parseFloat(_loc4_[1]);
               break;
            case TransitionActionType.Color:
               param3.f1 = ToolSet.convertFromHtmlColor(param2);
               break;
            case TransitionActionType.Animation:
               _loc4_ = param2.split(",");
               if(_loc4_[0] == "-")
               {
                  param3.frame = -1;
               }
               else
               {
                  param3.frame = parseInt(_loc4_[0]);
               }
               param3.playing = _loc4_[1] == "p";
               break;
            case TransitionActionType.Visible:
               param3.visible = param2 == "true";
               break;
            case TransitionActionType.Sound:
               _loc4_ = param2.split(",");
               param3.sound = _loc4_[0];
               if(_loc4_.length > 1)
               {
                  _loc5_ = parseInt(_loc4_[1]);
                  if(_loc5_ == 0 || _loc5_ == 100)
                  {
                     param3.volume = 1;
                  }
                  else
                  {
                     param3.volume = _loc5_ / 100;
                  }
               }
               else
               {
                  param3.volume = 1;
               }
               break;
            case TransitionActionType.Transition:
               _loc4_ = param2.split(",");
               param3.transName = _loc4_[0];
               if(_loc4_.length > 1)
               {
                  param3.playTimes = parseInt(_loc4_[1]);
               }
               else
               {
                  param3.playTimes = 1;
               }
               break;
            case TransitionActionType.Shake:
               _loc4_ = param2.split(",");
               param3.amplitude = parseFloat(_loc4_[0]);
               param3.duration = parseFloat(_loc4_[1]);
               break;
            case TransitionActionType.ColorFilter:
               _loc4_ = param2.split(",");
               param3.f1 = parseFloat(_loc4_[0]);
               param3.f2 = parseFloat(_loc4_[1]);
               param3.f3 = parseFloat(_loc4_[2]);
               param3.f4 = parseFloat(_loc4_[3]);
               break;
            case TransitionActionType.Text:
            case TransitionActionType.Icon:
               param3.text = param2;
         }
      }
   }
}

import com.fairygui.GObject;
import com.fairygui.Transition;
import com.fairygui.tween.EaseType;
import com.fairygui.tween.GPath;
import com.fairygui.tween.GTweener;
import flash.media.Sound;

class TransitionActionType
{
   
   public static const XY:int = 0;
   
   public static const Size:int = 1;
   
   public static const Scale:int = 2;
   
   public static const Pivot:int = 3;
   
   public static const Alpha:int = 4;
   
   public static const Rotation:int = 5;
   
   public static const Color:int = 6;
   
   public static const Animation:int = 7;
   
   public static const Visible:int = 8;
   
   public static const Sound:int = 9;
   
   public static const Transition:int = 10;
   
   public static const Shake:int = 11;
   
   public static const ColorFilter:int = 12;
   
   public static const Skew:int = 13;
   
   public static const Text:int = 14;
   
   public static const Icon:int = 15;
   
   public static const Unknown:int = 16;
   
   public function TransitionActionType()
   {
      super();
   }
}

class TransitionItem
{
   
   public var time:Number;
   
   public var targetId:String;
   
   public var type:int;
   
   public var tweenConfig:TweenConfig;
   
   public var label:String;
   
   public var value:Object;
   
   public var hook:Function;
   
   public var tweener:GTweener;
   
   public var target:GObject;
   
   public var displayLockToken:uint;
   
   public function TransitionItem(param1:int)
   {
      super();
      this.type = param1;
      switch(param1)
      {
         case TransitionActionType.XY:
         case TransitionActionType.Size:
         case TransitionActionType.Scale:
         case TransitionActionType.Pivot:
         case TransitionActionType.Skew:
         case TransitionActionType.Alpha:
         case TransitionActionType.Rotation:
         case TransitionActionType.Color:
         case TransitionActionType.ColorFilter:
            this.value = new TValue();
            break;
         case TransitionActionType.Animation:
            this.value = new TValue_Animation();
            break;
         case TransitionActionType.Shake:
            this.value = new TValue_Shake();
            break;
         case TransitionActionType.Sound:
            this.value = new TValue_Sound();
            break;
         case TransitionActionType.Transition:
            this.value = new TValue_Transition();
            break;
         case TransitionActionType.Visible:
            this.value = new TValue_Visible();
            break;
         case TransitionActionType.Text:
         case TransitionActionType.Icon:
            this.value = new TValue_Text();
      }
   }
}

class TweenConfig
{
   
   public var duration:Number;
   
   public var easeType:int;
   
   public var repeat:int;
   
   public var yoyo:Boolean;
   
   public var startValue:TValue;
   
   public var endValue:TValue;
   
   public var path:GPath;
   
   public var endLabel:String;
   
   public var endHook:Function;
   
   public function TweenConfig()
   {
      super();
      this.easeType = EaseType.QuadOut;
      this.startValue = new TValue();
      this.endValue = new TValue();
   }
}

class TValue_Visible
{
   
   public var visible:Boolean;
   
   public function TValue_Visible()
   {
      super();
   }
}

class TValue_Animation
{
   
   public var frame:int;
   
   public var playing:Boolean;
   
   public var flag:Boolean;
   
   public function TValue_Animation()
   {
      super();
   }
}

class TValue_Sound
{
   
   public var sound:String;
   
   public var volume:Number;
   
   public var audioClip:Sound;
   
   public function TValue_Sound()
   {
      super();
   }
}

class TValue_Transition
{
   
   public var transName:String;
   
   public var playTimes:int;
   
   public var trans:Transition;
   
   public var stopTime:Number;
   
   public function TValue_Transition()
   {
      super();
   }
}

class TValue_Shake
{
   
   public var amplitude:Number;
   
   public var duration:Number;
   
   public var offsetX:Number;
   
   public var offsetY:Number;
   
   public var lastOffsetX:Number;
   
   public var lastOffsetY:Number;
   
   public function TValue_Shake()
   {
      super();
   }
}

class TValue_Text
{
   
   public var text:String;
   
   public function TValue_Text()
   {
      super();
   }
}

class TValue
{
   
   public var f1:Number;
   
   public var f2:Number;
   
   public var f3:Number;
   
   public var f4:Number;
   
   public var b1:Boolean;
   
   public var b2:Boolean;
   
   public var b3:Boolean;
   
   public function TValue()
   {
      super();
      this.b1 = this.b2 = true;
   }
}
