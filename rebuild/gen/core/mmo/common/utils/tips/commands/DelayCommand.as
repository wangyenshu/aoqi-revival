// LATER: decompiled from the live library_common.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.common.utils.tips.commands
{
   import flash.events.TimerEvent;
   import flash.utils.Timer;
   import mmo.common.utils.tips.TipsInfo;
   import mmo.util.command.ISceneCommand;
   import mmo.util.command.SceneSimpleCommand;
   
   public class DelayCommand extends SceneSimpleCommand implements ISceneCommand
   {
      
      private var _timer:Timer;
      
      private var _content:Object;
      
      public function DelayCommand()
      {
         super();
      }
      
      override public function execute(param1:Object) : void
      {
         this._content = param1;
         var _loc2_:TipsInfo = param1["info"] as TipsInfo;
         if(_loc2_.delay > 0)
         {
            this._timer = new Timer(_loc2_.delay,1);
            this._timer.addEventListener(TimerEvent.TIMER_COMPLETE,this.onTimer);
            this._timer.start();
         }
         else
         {
            this.onTimer(null);
         }
      }
      
      override public function cancel() : void
      {
         this.dispose();
         super.cancel();
      }
      
      private function onTimer(param1:TimerEvent) : void
      {
         this.succeed(this._content);
         this.dispose();
      }
      
      private function dispose() : void
      {
         if(this._timer != null)
         {
            this._timer.stop();
            this._timer.removeEventListener(TimerEvent.TIMER_COMPLETE,this.onTimer);
            this._timer = null;
         }
         this._content = null;
      }
   }
}

