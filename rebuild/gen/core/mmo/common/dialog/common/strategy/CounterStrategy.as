// LATER: decompiled from the live library_common.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.common.dialog.common.strategy
{
   import mmo.common.utils.counter.Counter;
   import mmo.common.utils.counter.CounterEvent;
   
   public class CounterStrategy extends DialogStrategy
   {
      
      private var _endCall:Function;
      
      private var _intervalCall:Function;
      
      private var _counter:Counter;
      
      public function CounterStrategy(param1:Function = null, param2:Function = null)
      {
         super();
         this._endCall = param1;
         this._intervalCall = param2;
      }
      
      public function startCounter(param1:*, param2:int) : void
      {
         this.stopCounter();
         this._counter = new Counter(param1);
         this._counter.endNum = 0;
         this._counter.isDown = true;
         this._counter.curNum = param2;
         this._counter.addEventListener(CounterEvent.COUNTER_END,this.onCounterEnd);
         if(this._intervalCall != null)
         {
            this._counter.interval = 1;
            this._counter.addEventListener(CounterEvent.COUNTER_INTERVAL,this.onInterval);
         }
         this._counter.start();
      }
      
      public function stopCounter() : void
      {
         if(this._counter != null)
         {
            this._counter.stop();
            this._counter.removeEventListener(CounterEvent.COUNTER_END,this.onCounterEnd);
            if(this._intervalCall != null)
            {
               this._counter.removeEventListener(CounterEvent.COUNTER_INTERVAL,this.onInterval);
            }
            this._counter = null;
         }
      }
      
      private function onInterval(param1:CounterEvent = null) : void
      {
         if(this._intervalCall != null)
         {
            this._intervalCall.apply();
         }
      }
      
      private function onCounterEnd(param1:CounterEvent = null) : void
      {
         this.stopCounter();
         if(this._endCall != null)
         {
            this._endCall.apply();
         }
      }
      
      override public function dispose() : void
      {
         this.stopCounter();
      }
   }
}

