// LATER: decompiled from the live library_interfaces.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.interfaces.movingtools
{
   import flash.events.Event;
   import flash.events.EventDispatcher;
   
   public class EnterFrameHelper
   {
      
      private var loaderContainer:EventDispatcher = null;
      
      private var running:Boolean = false;
      
      private var runningObjects:Array = [];
      
      public function EnterFrameHelper(param1:EventDispatcher)
      {
         super();
         this.loaderContainer = param1;
      }
      
      public function start() : void
      {
         if(this.running)
         {
            return;
         }
         this.loaderContainer.addEventListener(Event.ENTER_FRAME,this.onFrame);
         this.running = true;
      }
      
      public function dispose() : void
      {
         this.running = false;
         this.loaderContainer.removeEventListener(Event.ENTER_FRAME,this.onFrame);
         this.runningObjects = [];
      }
      
      public function register(param1:IEnterFrameRunnable) : void
      {
         this.runningObjects.push(param1);
      }
      
      public function remove(param1:IEnterFrameRunnable) : void
      {
         var _loc2_:IEnterFrameRunnable = null;
         var _loc3_:uint = 0;
         while(_loc3_ < this.runningObjects.length)
         {
            _loc2_ = this.runningObjects[_loc3_] as IEnterFrameRunnable;
            if(_loc2_ == param1)
            {
               this.runningObjects.splice(_loc3_,1);
               break;
            }
            _loc3_++;
         }
      }
      
      private function onFrame(param1:Event) : void
      {
         var _loc2_:IEnterFrameRunnable = null;
         for each(_loc2_ in this.runningObjects)
         {
            _loc2_.onFrame(param1);
         }
      }
   }
}

