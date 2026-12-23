// LATER: decompiled from the live library_common.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.common.notification
{
   import flash.events.TimerEvent;
   import flash.utils.Timer;
   import mmo.common.EventBinder;
   import mmo.loader.Loader;
   
   public class NotifyQueue
   {
      
      private static var _instance:NotifyQueue = null;
      
      private static const DISPLAY_INTERVAL:Number = 200;
      
      private static const MAX_VISIBLE_COUNT:int = 5;
      
      private var _queue:Array = [];
      
      private var _waitList:Array = [];
      
      private var _timer:Timer;
      
      private var _binder:EventBinder;
      
      private var _resourceLoading:Boolean = false;
      
      private var _resourceLoaded:Boolean = false;
      
      private var _nextDisplayTime:Number = 0;
      
      public function NotifyQueue()
      {
         super();
      }
      
      public static function add(param1:String, param2:String = "", param3:Boolean = true) : void
      {
         if(NotifyQueue._instance == null)
         {
            NotifyQueue._instance = new NotifyQueue();
         }
         return NotifyQueue._instance.push(param1,param2,param3);
      }
      
      private function push(param1:String, param2:String = "", param3:Boolean = true) : void
      {
         var message:String = param1;
         var materialStr:String = param2;
         var isBaseLayer:Boolean = param3;
         this._waitList.push({
            "message":message,
            "materialStr":materialStr,
            "isBaseLayer":isBaseLayer
         });
         if(this._resourceLoaded)
         {
            this.start();
            return;
         }
         if(this._resourceLoading)
         {
            return;
         }
         this._resourceLoading = true;
         Loader.load(this.getUrl(),function():void
         {
            _resourceLoading = false;
            _resourceLoaded = true;
            start();
         },null,Loader.FUI);
      }
      
      private function start() : void
      {
         if(!this._timer)
         {
            this._timer = new Timer(1,0);
            this._binder = new EventBinder(null);
            this._binder.bind(this._timer,TimerEvent.TIMER,this.onTimer);
         }
         this._timer.start();
      }
      
      protected function getUrl() : String
      {
         return "common/tips/tips.fui";
      }
      
      private function onTimer(param1:TimerEvent) : void
      {
         var request:Object = null;
         var content:NotifyContent = null;
         var evt:TimerEvent = param1;
         var nowTime:Number = new Date().getTime();
         this.loop(nowTime);
         if(this._waitList.length > 0 && this._queue.length < MAX_VISIBLE_COUNT && nowTime >= this._nextDisplayTime)
         {
            request = this._waitList.shift();
            if(request.materialStr != "")
            {
               content = new NotifyContentWithIcon(request.message,request.materialStr,request.isBaseLayer);
            }
            else
            {
               content = new NotifyContent(request.message,request.isBaseLayer);
            }
            content.init();
            this._queue.forEach(function(param1:NotifyContent, ... rest):void
            {
               param1.move();
            });
            content.addContent();
            this._queue.push(content);
            this._nextDisplayTime = nowTime + DISPLAY_INTERVAL;
         }
      }
      
      private function loop(param1:Number) : void
      {
         var _loc3_:NotifyContent = null;
         var _loc2_:int = this._queue.length - 1;
         while(_loc2_ >= 0)
         {
            _loc3_ = this._queue[_loc2_];
            if(_loc3_.endTime <= param1)
            {
               _loc3_.disposeRes();
               this._queue.splice(_loc2_,1);
            }
            _loc2_--;
         }
         if(this._queue.length == 0 && this._waitList.length == 0)
         {
            this.stop();
         }
      }
      
      private function stop() : void
      {
         if(Boolean(this._timer))
         {
            this._timer.stop();
            this._timer = null;
         }
         if(Boolean(this._binder))
         {
            this._binder.unBindAll();
            this._binder = null;
         }
         this._nextDisplayTime = 0;
      }
   }
}

