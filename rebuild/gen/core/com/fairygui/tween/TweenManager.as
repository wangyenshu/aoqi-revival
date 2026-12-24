// LATER: decompiled from the live library_fairygui.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package com.fairygui.tween
{
   import com.fairygui.GObject;
   import flash.events.Event;
   import flash.events.TimerEvent;
   import flash.utils.Timer;
   import flash.utils.getTimer;
   
   public class TweenManager
   {
      
      private static var _lastTime:int;
      
      private static var _activeTweens:Array = new Array(30);
      
      private static var _tweenerPool:Vector.<GTweener> = new Vector.<GTweener>();
      
      private static var _totalActiveTweens:int = 0;
      
      private static var _timer:Timer = null;
      
      public function TweenManager()
      {
         super();
      }
      
      internal static function createTween() : GTweener
      {
         var _loc1_:GTweener = null;
         if(!_timer)
         {
            _timer = new Timer(10);
            _timer.addEventListener(TimerEvent.TIMER,update);
            _timer.start();
            _lastTime = getTimer();
         }
         var _loc2_:int = int(_tweenerPool.length);
         if(_loc2_ > 0)
         {
            _loc1_ = _tweenerPool.pop();
         }
         else
         {
            _loc1_ = new GTweener();
         }
         _loc1_._init();
         _activeTweens[_totalActiveTweens++] = _loc1_;
         return _loc1_;
      }
      
      internal static function isTweening(param1:Object, param2:Object) : Boolean
      {
         var _loc5_:GTweener = null;
         if(param1 == null)
         {
            return false;
         }
         var _loc3_:Boolean = param2 == null;
         var _loc4_:int = 0;
         while(_loc4_ < _totalActiveTweens)
         {
            _loc5_ = _activeTweens[_loc4_];
            if(_loc5_ != null && _loc5_.target == param1 && !_loc5_._killed && (_loc3_ || _loc5_._propType == param2))
            {
               return true;
            }
            _loc4_++;
         }
         return false;
      }
      
      internal static function killTweens(param1:Object, param2:Boolean, param3:Object) : Boolean
      {
         var _loc8_:GTweener = null;
         if(param1 == null)
         {
            return false;
         }
         var _loc4_:Boolean = false;
         var _loc5_:int = _totalActiveTweens;
         var _loc6_:Boolean = param3 == null;
         var _loc7_:int = 0;
         while(_loc7_ < _loc5_)
         {
            _loc8_ = _activeTweens[_loc7_];
            if(_loc8_ != null && _loc8_.target == param1 && !_loc8_._killed && (_loc6_ || _loc8_._propType == param3))
            {
               _loc8_.kill(param2);
               _loc4_ = true;
            }
            _loc7_++;
         }
         return _loc4_;
      }
      
      internal static function getTween(param1:Object, param2:Object) : GTweener
      {
         var _loc6_:GTweener = null;
         if(param1 == null)
         {
            return null;
         }
         var _loc3_:int = _totalActiveTweens;
         var _loc4_:Boolean = param2 == null;
         var _loc5_:int = 0;
         while(_loc5_ < _loc3_)
         {
            _loc6_ = _activeTweens[_loc5_];
            if(_loc6_ != null && _loc6_.target == param1 && !_loc6_._killed && (_loc4_ || _loc6_._propType == param2))
            {
               return _loc6_;
            }
            _loc5_++;
         }
         return null;
      }
      
      internal static function update(param1:Event) : void
      {
         var _loc7_:GTweener = null;
         var _loc8_:int = 0;
         var _loc2_:int = getTimer();
         var _loc3_:Number = _loc2_ - _lastTime;
         _lastTime = _loc2_;
         _loc3_ /= 1000;
         var _loc4_:int = _totalActiveTweens;
         var _loc5_:int = -1;
         var _loc6_:int = 0;
         while(_loc6_ < _loc4_)
         {
            _loc7_ = _activeTweens[_loc6_];
            if(_loc7_ == null)
            {
               if(_loc5_ == -1)
               {
                  _loc5_ = _loc6_;
               }
            }
            else if(_loc7_._killed)
            {
               _loc7_._reset();
               _tweenerPool.push(_loc7_);
               _activeTweens[_loc6_] = null;
               if(_loc5_ == -1)
               {
                  _loc5_ = _loc6_;
               }
            }
            else
            {
               if(_loc7_._target is GObject && GObject(_loc7_._target).isDisposed)
               {
                  _loc7_._killed = true;
               }
               else if(!_loc7_._paused)
               {
                  _loc7_._update(_loc3_);
               }
               if(_loc5_ != -1)
               {
                  _activeTweens[_loc5_] = _loc7_;
                  _activeTweens[_loc6_] = null;
                  _loc5_++;
               }
            }
            _loc6_++;
         }
         if(_loc5_ >= 0)
         {
            if(_totalActiveTweens != _loc4_)
            {
               _loc8_ = _loc4_;
               _loc4_ = _totalActiveTweens - _loc4_;
               _loc6_ = 0;
               while(_loc6_ < _loc4_)
               {
                  _activeTweens[_loc5_++] = _activeTweens[_loc8_++];
                  _loc6_++;
               }
            }
            _totalActiveTweens = _loc5_;
         }
      }
   }
}

