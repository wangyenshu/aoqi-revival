// LATER: decompiled from the live play.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.play.util
{
   import flash.utils.Timer;
   import mmo.common.ITask;
   import mmo.common.Scheduler;
   import mmo.common.dialog.NewDialog;
   
   public class TimeOutMonitor implements ITask
   {
      
      public static const instance:TimeOutMonitor = new TimeOutMonitor();
      
      private var items:Array = [];
      
      private var timer:Timer;
      
      public function TimeOutMonitor()
      {
         super();
      }
      
      public function addItem(param1:String, param2:Number = 60000, param3:int = 0) : void
      {
         if(this.items.indexOf(param1) != -1)
         {
            return;
         }
         if(this.items.length == 0)
         {
            this.startCheck();
         }
         param2 += new Date().getTime();
         this.items.push({
            "key":param1,
            "time":param2,
            "itemId":param3
         });
      }
      
      public function removeItem(param1:String) : void
      {
         var _loc3_:Object = null;
         var _loc2_:int = 0;
         while(_loc2_ < this.items.length)
         {
            _loc3_ = this.items[_loc2_];
            if(_loc3_.key == param1)
            {
               this.removeItemByIndex(_loc2_);
               return;
            }
            _loc2_++;
         }
      }
      
      private function removeItemByIndex(param1:int) : void
      {
         this.items.splice(param1,1);
         if(this.items.length == 0)
         {
            this.stopCheck();
         }
      }
      
      private function startCheck() : void
      {
         Scheduler.instance.addTask("TimeOutMonitor",1000,true,this);
      }
      
      private function stopCheck() : void
      {
         Scheduler.instance.removeTask("TimeOutMonitor");
      }
      
      public function run(param1:Object) : void
      {
         var _loc4_:Object = null;
         var _loc5_:Number = NaN;
         var _loc2_:Number = new Date().getTime();
         var _loc3_:int = this.items.length - 1;
         while(_loc3_ >= 0)
         {
            _loc4_ = this.items[_loc3_];
            _loc5_ = Number(_loc4_.time);
            if(_loc2_ >= _loc5_)
            {
               this.removeItemByIndex(_loc3_);
               NewDialog.showFailMessage("进入奥奇传说超时" + "，请联系客服！\n" + "操作:" + _loc4_.key + "_" + _loc4_.itemId);
            }
            _loc3_--;
         }
      }
   }
}

