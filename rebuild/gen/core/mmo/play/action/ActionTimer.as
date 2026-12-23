// LATER: decompiled from the live play.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.play.action
{
   import flash.events.TimerEvent;
   import flash.utils.Timer;
   import mmo.framework.comm.SocketClient;
   import mmo.play.player.dressily.IDressily;
   import mmo.play.player.dressily.action.ActionCodeHelper;
   
   public class ActionTimer
   {
      
      public var action:ActionParams;
      
      private var preveActionDirection:String;
      
      private var _acitonTimer:Timer;
      
      public function ActionTimer()
      {
         super();
      }
      
      public function doAction(param1:ActionParams, param2:String) : void
      {
         this.action = param1;
         this.preveActionDirection = param2;
         this._acitonTimer = new Timer(param1.duration,1);
         this._acitonTimer.addEventListener(TimerEvent.TIMER_COMPLETE,this.onActionTimerCompleted);
         this._acitonTimer.start();
      }
      
      private function onActionTimerCompleted(param1:TimerEvent) : void
      {
         var _loc3_:String = null;
         this.dispose();
         var _loc2_:IDressily = this.action.player as IDressily;
         if(_loc2_.currentAction() == this.action.action)
         {
            _loc3_ = ActionCodeHelper.getStandActionFromAction(this.preveActionDirection,_loc2_.getMovingState());
            _loc2_.action(_loc3_);
            if(this.action.sendAction)
            {
               SocketClient.instance.sendAction(_loc3_);
            }
         }
         this.action.player.stop();
         this.action = null;
      }
      
      public function cancelAction() : void
      {
         this.onActionTimerCompleted(null);
      }
      
      public function dispose() : void
      {
         if(this._acitonTimer != null)
         {
            this._acitonTimer.stop();
            this._acitonTimer.removeEventListener(TimerEvent.TIMER_COMPLETE,this.onActionTimerCompleted);
            this._acitonTimer = null;
         }
      }
   }
}

