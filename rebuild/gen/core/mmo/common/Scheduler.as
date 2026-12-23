// LATER: decompiled from the live library_common.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.common
{
   import flash.events.EventDispatcher;
   import flash.events.TimerEvent;
   import flash.utils.Dictionary;
   import flash.utils.Timer;
   import flash.utils.getTimer;
   
   public class Scheduler extends EventDispatcher
   {
      
      private static var _instance:Scheduler;
      
      private var timer:Timer;
      
      private var tasks:Dictionary = new Dictionary();
      
      public function Scheduler()
      {
         super();
         this.timer = new Timer(1000,0);
         this.timer.addEventListener(TimerEvent.TIMER,this.onTimer);
         this.timer.start();
      }
      
      public static function get instance() : Scheduler
      {
         if(_instance == null)
         {
            _instance = new Scheduler();
         }
         return _instance;
      }
      
      private function onTimer(param1:TimerEvent) : void
      {
         var _loc2_:Object = null;
         var _loc3_:int = 0;
         var _loc4_:ITask = null;
         this.timer.stop();
         for each(_loc2_ in this.tasks)
         {
            _loc3_ = getTimer() - _loc2_.time;
            if(_loc2_.time == null)
            {
               _loc2_.time = getTimer();
            }
            if(_loc3_ >= _loc2_.interval)
            {
               _loc4_ = _loc2_.task;
               _loc4_.run(_loc2_.params);
               _loc2_.time = getTimer();
            }
         }
         this.timer.start();
      }
      
      public function addTask(param1:String, param2:int, param3:Boolean, param4:ITask, param5:Boolean = false, param6:Object = null) : void
      {
         var _loc7_:Object = {};
         _loc7_.name = param1;
         _loc7_.interval = param2;
         _loc7_.loop = param3;
         _loc7_.task = param4;
         _loc7_.params = param6;
         this.tasks[param1] = _loc7_;
         if(param5)
         {
            param4.run(param6);
            _loc7_.time = getTimer();
         }
      }
      
      public function removeTask(param1:String) : void
      {
         delete this.tasks[param1];
      }
      
      public function clear() : void
      {
         this.tasks = new Dictionary();
      }
   }
}

