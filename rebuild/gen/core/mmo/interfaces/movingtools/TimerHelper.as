// LATER: decompiled from the live library_interfaces.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.interfaces.movingtools
{
   import flash.events.TimerEvent;
   import flash.utils.Timer;
   
   public class TimerHelper
   {
      
      private var timer:Timer = null;
      
      private var onTimeObjects:Array = [];
      
      public function TimerHelper(param1:Number = 1000, param2:int = 0)
      {
         super();
         this.timer = new Timer(param1,param2);
      }
      
      public function start() : void
      {
         if(this.timer.running)
         {
            return;
         }
         this.timer.addEventListener(TimerEvent.TIMER,this.onTime);
         this.timer.start();
      }
      
      public function dispose() : void
      {
         this.timer.removeEventListener(TimerEvent.TIMER,this.onTime);
         this.timer.reset();
         this.timer.stop();
         this.onTimeObjects = [];
      }
      
      public function register(param1:ITimerRunnable) : void
      {
         this.onTimeObjects.push(param1);
      }
      
      public function remove(param1:ITimerRunnable) : void
      {
         var _loc2_:ITimerRunnable = null;
         var _loc3_:uint = 0;
         while(_loc3_ < this.onTimeObjects.length)
         {
            _loc2_ = this.onTimeObjects[_loc3_] as ITimerRunnable;
            if(_loc2_ == param1)
            {
               this.onTimeObjects.splice(_loc3_,1);
               break;
            }
            _loc3_++;
         }
      }
      
      private function onTime(param1:TimerEvent) : void
      {
         var _loc2_:ITimerRunnable = null;
         for each(_loc2_ in this.onTimeObjects)
         {
            _loc2_.onTime(param1);
         }
      }
   }
}

