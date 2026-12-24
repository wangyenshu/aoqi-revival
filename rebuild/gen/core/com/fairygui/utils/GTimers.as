// LATER: decompiled from the live library_fairygui.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package com.fairygui.utils
{
   import flash.events.TimerEvent;
   import flash.utils.Dictionary;
   import flash.utils.Timer;
   import flash.utils.getTimer;
   
   public class GTimers
   {
      
      public static var deltaTime:int;
      
      public static var time:Number;
      
      public static var workCount:uint;
      
      public static const inst:GTimers = new GTimers();
      
      private static const FPS24:int = int(1000 / 24);
      
      private static const FPS60:int = int(1000 / 60);
      
      private var _items:Object;
      
      private var _itemMap:Dictionary;
      
      private var _itemPool:Object;
      
      private var _timer:Timer;
      
      private var _lastTime:Number;
      
      private var _enumI:int;
      
      private var _enumCount:int;
      
      public function GTimers()
      {
         super();
         this._items = new Vector.<TimerItem>();
         this._itemMap = new Dictionary();
         this._itemPool = new Vector.<TimerItem>();
         deltaTime = 1;
         this._lastTime = getTimer();
         time = this._lastTime;
         this._timer = new Timer(10);
         this._timer.addEventListener(TimerEvent.TIMER,this.__timer);
         this._timer.start();
      }
      
      private function getItem() : TimerItem
      {
         if(Boolean(this._itemPool.length))
         {
            return this._itemPool.pop();
         }
         return new TimerItem();
      }
      
      public function add(param1:int, param2:int, param3:Function, param4:Object = null) : void
      {
         var _loc5_:TimerItem = this._itemMap[param3];
         if(!_loc5_)
         {
            _loc5_ = this.getItem();
            _loc5_.callback = param3;
            _loc5_.hasParam = param3.length == 1;
            this._itemMap[param3] = _loc5_;
            this._items.push(_loc5_);
         }
         _loc5_.delay = param1;
         _loc5_.counter = 0;
         _loc5_.repeat = param2;
         _loc5_.param = param4;
         _loc5_.end = false;
      }
      
      public function callLater(param1:Function, param2:Object = null) : void
      {
         this.add(1,1,param1,param2);
      }
      
      public function callDelay(param1:int, param2:Function, param3:Object = null) : void
      {
         this.add(param1,1,param2,param3);
      }
      
      public function callBy24Fps(param1:Function, param2:Object = null) : void
      {
         this.add(FPS24,0,param1,param2);
      }
      
      public function callBy60Fps(param1:Function, param2:Object = null) : void
      {
         this.add(FPS60,0,param1,param2);
      }
      
      public function exists(param1:Function) : Boolean
      {
         return this._itemMap[param1] != undefined;
      }
      
      public function remove(param1:Function) : void
      {
         var _loc3_:int = 0;
         var _loc2_:TimerItem = this._itemMap[param1];
         if(Boolean(_loc2_))
         {
            _loc3_ = int(this._items.indexOf(_loc2_));
            this._items.splice(_loc3_,1);
            if(_loc3_ < this._enumI)
            {
               --this._enumI;
            }
            --this._enumCount;
            _loc2_.callback = null;
            _loc2_.param = null;
            delete this._itemMap[param1];
            this._itemPool.push(_loc2_);
         }
      }
      
      public function step() : void
      {
         this.__timer(null);
      }
      
      private function __timer(param1:TimerEvent) : void
      {
         var _loc2_:TimerItem = null;
         time = getTimer();
         ++workCount;
         deltaTime = time - this._lastTime;
         this._lastTime = time;
         this._enumI = 0;
         this._enumCount = this._items.length;
         while(this._enumI < this._enumCount)
         {
            _loc2_ = this._items[this._enumI];
            ++this._enumI;
            if(_loc2_.advance(deltaTime))
            {
               if(_loc2_.end)
               {
                  --this._enumI;
                  --this._enumCount;
                  this._items.splice(this._enumI,1);
                  delete this._itemMap[_loc2_.callback];
                  this._itemPool.push(_loc2_);
               }
               if(_loc2_.hasParam)
               {
                  _loc2_.callback(_loc2_.param);
               }
               else
               {
                  _loc2_.callback();
               }
            }
         }
      }
   }
}

class TimerItem
{
   
   public var delay:int;
   
   public var counter:int;
   
   public var repeat:int;
   
   public var callback:Function;
   
   public var param:Object;
   
   public var hasParam:Boolean;
   
   public var end:Boolean;
   
   public function TimerItem()
   {
      super();
   }
   
   public function advance(param1:int) : Boolean
   {
      this.counter += param1;
      if(this.counter >= this.delay)
      {
         this.counter -= this.delay;
         if(this.counter > this.delay)
         {
            this.counter = this.delay;
         }
         if(this.repeat > 0)
         {
            --this.repeat;
            if(this.repeat == 0)
            {
               this.end = true;
            }
         }
         return true;
      }
      return false;
   }
}
