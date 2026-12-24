// LATER: decompiled from the live library_fairygui.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package com.fairygui.action
{
   import com.fairygui.Controller;
   import com.fairygui.Transition;
   
   public class PlayTransitionAction extends ControllerAction
   {
      
      public var transitionName:String;
      
      public var playTimes:int;
      
      public var delay:Number;
      
      public var stopOnExit:Boolean;
      
      private var _currentTransition:Transition;
      
      public function PlayTransitionAction()
      {
         super();
         this.playTimes = 1;
         this.delay = 0;
      }
      
      override protected function enter(param1:Controller) : void
      {
         var _loc2_:Transition = param1.parent.getTransition(this.transitionName);
         if(Boolean(_loc2_))
         {
            if(Boolean(this._currentTransition) && this._currentTransition.playing)
            {
               _loc2_.changePlayTimes(this.playTimes);
            }
            else
            {
               _loc2_.play(null,null,this.playTimes,this.delay);
            }
            this._currentTransition = _loc2_;
         }
      }
      
      override protected function leave(param1:Controller) : void
      {
         if(this.stopOnExit && Boolean(this._currentTransition))
         {
            this._currentTransition.stop();
            this._currentTransition = null;
         }
      }
      
      override public function setup(param1:XML) : void
      {
         var _loc2_:String = null;
         super.setup(param1);
         this.transitionName = param1.@transition;
         _loc2_ = param1.@repeat;
         if(Boolean(_loc2_))
         {
            this.playTimes = parseInt(_loc2_);
         }
         _loc2_ = param1.@delay;
         if(Boolean(_loc2_))
         {
            this.delay = parseFloat(_loc2_);
         }
         _loc2_ = param1.@stopOnExit;
         this.stopOnExit = _loc2_ == "true";
      }
   }
}

