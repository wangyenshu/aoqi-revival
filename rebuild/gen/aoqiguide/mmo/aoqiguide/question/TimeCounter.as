// LATER: decompiled from the live aoqiguide/aoqiguideservice.swf (the 2014 copy is lost), written by tools/gen_module.py.
package mmo.aoqiguide.question
{
   import flash.events.TimerEvent;
   import flash.utils.Timer;
   import mmo.aoqiguide.AoqiGuideManager;
   import mmo.interfaces.ServiceContainer;
   import mmo.interfaces.aoqiguide.IAoqiGuideService;
   
   public class TimeCounter
   {
      
      private var _timer:Timer;
      
      private var _curNum:int;
      
      public function TimeCounter(param1:int)
      {
         super();
         this._curNum = param1;
         this._timer = new Timer(1000,0);
         this._timer.addEventListener(TimerEvent.TIMER,this.onTick);
         this._timer.start();
      }
      
      private function onTick(param1:TimerEvent) : void
      {
         var _loc2_:IAoqiGuideService = null;
         --this._curNum;
         if(this._curNum == 0)
         {
            this._timer.stop();
            this.removeListener();
            QuestionManager.instance.isTimeForQuestion = true;
            _loc2_ = ServiceContainer.getService(IAoqiGuideService) as IAoqiGuideService;
            AoqiGuideManager.instance.checkHighLightIcon(null);
         }
      }
      
      private function removeListener() : void
      {
         this._timer.removeEventListener(TimerEvent.TIMER,this.onTick);
         this._timer = null;
      }
   }
}

