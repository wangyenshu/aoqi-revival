// LATER: decompiled from the live play.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.play.player.talkable.command
{
   import flash.display.MovieClip;
   import flash.display.Sprite;
   import flash.events.TimerEvent;
   import flash.utils.Timer;
   import mmo.common.DisplayUtil;
   import mmo.util.command.ISceneCommand;
   import mmo.util.command.SceneSimpleCommand;
   
   public class TimerCommand extends SceneSimpleCommand implements ISceneCommand
   {
      
      private var _timer:Timer;
      
      private var _content:Object;
      
      public function TimerCommand()
      {
         super();
      }
      
      override public function execute(param1:Object) : void
      {
         var _loc2_:int = 0;
         this._content = param1;
         var _loc3_:String = param1["message"] as String;
         if(_loc3_ == null)
         {
            _loc2_ = 4000;
         }
         else
         {
            _loc2_ = _loc3_.length * 100;
            if(_loc2_ < 3000)
            {
               _loc2_ = 3000;
            }
            if(_loc2_ > 10000)
            {
               _loc2_ = 10000;
            }
         }
         this._timer = new Timer(_loc2_,1);
         this._timer.addEventListener(TimerEvent.TIMER_COMPLETE,this.onTimerCompleted);
         this._timer.start();
      }
      
      override public function cancel() : void
      {
         this._timer.removeEventListener(TimerEvent.TIMER_COMPLETE,this.onTimerCompleted);
         this._timer = null;
         var _loc1_:Sprite = this._content["container"] as Sprite;
         var _loc2_:Sprite = this._content["player"] as Sprite;
         if(_loc2_.contains(_loc1_))
         {
            DisplayUtil.stopAndRemove(_loc1_);
         }
         this._content = null;
      }
      
      private function onTimerCompleted(param1:TimerEvent) : void
      {
         this._timer.removeEventListener(TimerEvent.TIMER_COMPLETE,this.onTimerCompleted);
         this._timer = null;
         var _loc2_:MovieClip = this._content["face"] as MovieClip;
         if(_loc2_ != null)
         {
            DisplayUtil.stopAndRemove(_loc2_);
         }
         succeed(this._content);
         this._content = null;
      }
   }
}

