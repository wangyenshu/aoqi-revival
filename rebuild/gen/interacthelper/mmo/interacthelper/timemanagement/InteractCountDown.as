// LATER: decompiled from the live interact/interacthelper (the 2014 copy is lost), written by tools/gen_module.py.
package mmo.interacthelper.timemanagement
{
   import flash.events.TimerEvent;
   import flash.utils.Timer;
   import mmo.common.DateUtil;
   
   public class InteractCountDown
   {
      
      private var _onTimer:Function;
      
      private var _onTimerComplete:Function;
      
      private var _nextTime:Number;
      
      private var _timer:Timer = new Timer(1000,0);
      
      public function InteractCountDown()
      {
         super();
      }
      
      public function startTimer(param1:Number, param2:Function, param3:Function) : void
      {
         this._nextTime = param1;
         this._onTimer = param2;
         this._onTimerComplete = param3;
         this._timer.reset();
         this._timer.addEventListener(TimerEvent.TIMER,this.onTimer);
         this._timer.start();
      }
      
      private function onTimer(param1:TimerEvent) : void
      {
         var _loc2_:Number = this._nextTime - DateUtil.getServerTime().getTime();
         this.applyFunc(this._onTimer,null,[_loc2_]);
         if(_loc2_ < 0)
         {
            this._timer.removeEventListener(TimerEvent.TIMER,this.onTimer);
            this.applyFunc(this._onTimerComplete);
            this._timer.stop();
         }
      }
      
      private function applyFunc(param1:Function, param2:* = null, param3:* = null) : void
      {
         if(param1 != null)
         {
            param1.apply(param2,param3);
         }
      }
   }
}

