// LATER: decompiled from the live library_common.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.common.utils.counter
{
   import com.fairygui.GComponent;
   import flash.display.DisplayObject;
   import flash.display.Sprite;
   import flash.events.EventDispatcher;
   import flash.events.TimerEvent;
   import flash.utils.Timer;
   import mmo.common.aoqi.packer.ISetResPacker;
   import mmo.common.aoqi.packer.SetGResPacker;
   import mmo.common.aoqi.packer.SetResPacker;
   
   public class Counter extends EventDispatcher
   {
      
      private var _curNum:int;
      
      private var _endNum:int;
      
      private var _interval:int;
      
      private var _intervalCounter:int;
      
      private var _timer:Timer;
      
      private var _isDown:Boolean = true;
      
      private var _autoGenMc:Boolean;
      
      private var _setRes:ISetResPacker;
      
      public function Counter(param1:*, param2:Boolean = false)
      {
         super();
         this._autoGenMc = param2;
         if(param1 == null)
         {
            if(!this._autoGenMc)
            {
               throw new Error("Counter 传入container为null!");
            }
            param1 = new Sprite();
         }
         this.initSetResPacker(param1);
         this.initComponent(param1);
      }
      
      private function initSetResPacker(param1:*) : void
      {
         if(param1 is DisplayObject)
         {
            this._setRes = new SetResPacker(param1 as DisplayObject);
         }
         else if(param1 is GComponent)
         {
            this._setRes = new SetGResPacker(param1 as GComponent);
         }
      }
      
      public function start() : void
      {
         if(this._timer != null)
         {
            return;
         }
         this._timer = new Timer(1000,0);
         this._timer.addEventListener(TimerEvent.TIMER,this.onTick);
         this._timer.start();
      }
      
      public function stop() : void
      {
         if(this._timer == null)
         {
            return;
         }
         this._timer.stop();
         this._timer.removeEventListener(TimerEvent.TIMER,this.onTick);
         this._timer = null;
      }
      
      public function reset() : void
      {
         if(this._timer == null)
         {
            return;
         }
         var _loc1_:Boolean = this._timer.running;
         if(_loc1_)
         {
            this.start();
         }
      }
      
      public function get curNum() : int
      {
         return this._curNum;
      }
      
      public function set curNum(param1:int) : void
      {
         this._curNum = param1;
         this.updateComponent();
         this.reset();
      }
      
      public function get interval() : int
      {
         return this._interval;
      }
      
      public function set interval(param1:int) : void
      {
         this._interval = param1;
         this.reset();
      }
      
      public function get isDown() : Boolean
      {
         return this._isDown;
      }
      
      public function set isDown(param1:Boolean) : void
      {
         this._isDown = param1;
         this.reset();
      }
      
      public function get endNum() : int
      {
         return this._endNum;
      }
      
      public function set endNum(param1:int) : void
      {
         this._endNum = param1;
         this.reset();
      }
      
      private function initComponent(param1:*) : void
      {
         this._setRes.setByObj({
            "sec0?":1,
            "sec1?":1,
            "min0?":1,
            "min1?":1,
            "hour0?":1,
            "hour1?":1,
            "day0?":1,
            "day1?":1
         });
      }
      
      private function onTick(param1:TimerEvent) : void
      {
         var _loc2_:int = this._isDown ? -1 : 1;
         this._curNum += _loc2_;
         this.updateComponent();
         this.plusIntervalCounter();
         if(this._curNum == this._endNum)
         {
            this.stop();
            if(this.hasEventListener(CounterEvent.COUNTER_END))
            {
               this.dispatchEvent(new CounterEvent(CounterEvent.COUNTER_END,null));
            }
         }
      }
      
      public function updateComponent() : void
      {
         var _loc1_:int = this._curNum / 86400;
         var _loc2_:int = (this._curNum - _loc1_ * 86400) / 3600;
         var _loc3_:int = (this._curNum - _loc1_ * 86400 - _loc2_ * 3600) / 60;
         var _loc4_:int = this._curNum - _loc1_ * 86400 - _loc2_ * 3600 - _loc3_ * 60;
         var _loc5_:int = (this._curNum - _loc1_ * 86400) / 3600 + _loc1_ * 24;
         this._setRes.setByObj({
            "sec0?":this.getOnePlace(_loc4_),
            "sec1?":this.getTenPlace(_loc4_),
            "min0?":this.getOnePlace(_loc3_),
            "min1?":this.getTenPlace(_loc3_),
            "hour0?":this.getOnePlace(_loc2_),
            "hour1?":this.getTenPlace(_loc2_),
            "day0?":this.getOnePlace(_loc1_),
            "day1?":this.getTenPlace(_loc1_),
            "sec?":this.addPrefixZero(_loc4_),
            "min?":this.addPrefixZero(_loc3_),
            "hour?":this.addPrefixZero(_loc2_),
            "day?":this.addPrefixZero(_loc1_),
            "txtTime?":this.addPrefixZero(_loc3_) + ":" + this.addPrefixZero(_loc4_),
            "txtFullTime?":this.addPrefixZero(_loc1_) + "天" + this.addPrefixZero(_loc2_) + "小时" + this.addPrefixZero(_loc3_) + "分" + this.addPrefixZero(_loc4_) + "秒",
            "txtWithOutDay?":this.addPrefixZero(_loc5_) + ":" + this.addPrefixZero(_loc3_) + ":" + this.addPrefixZero(_loc4_)
         });
      }
      
      private function addPrefixZero(param1:int) : String
      {
         if(param1 < 10)
         {
            return "0" + param1;
         }
         return param1.toString();
      }
      
      private function getOnePlace(param1:int) : int
      {
         var _loc2_:int = param1 % 10;
         return _loc2_ + 1;
      }
      
      private function getTenPlace(param1:int) : int
      {
         var _loc2_:int = param1 % 10;
         var _loc3_:int = (param1 - _loc2_) % 100 / 10;
         return _loc3_ + 1;
      }
      
      private function plusIntervalCounter() : void
      {
         if(this._interval == 0)
         {
            return;
         }
         ++this._intervalCounter;
         if(this._intervalCounter >= this._interval)
         {
            if(this.hasEventListener(CounterEvent.COUNTER_INTERVAL))
            {
               this.dispatchEvent(new CounterEvent(CounterEvent.COUNTER_INTERVAL,null));
            }
            this._intervalCounter = 0;
         }
      }
   }
}

