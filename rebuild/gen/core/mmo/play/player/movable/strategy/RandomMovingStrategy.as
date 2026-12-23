// LATER: decompiled from the live play.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.play.player.movable.strategy
{
   import flash.events.TimerEvent;
   import flash.utils.Timer;
   import mmo.play.player.movable.IMovable;
   import mmo.play.player.movable.MovableEvent;
   import mmo.play.scene.SceneBase;
   import mmo.play.scene.SceneManager;
   
   public class RandomMovingStrategy extends AbstractMovingStrategy implements IMovingStrategy
   {
      
      private var _delayMin:int;
      
      private var _delayMax:int;
      
      private var _timer:Timer;
      
      public function RandomMovingStrategy(param1:int = 0, param2:int = 0)
      {
         super();
         this._delayMin = param1;
         this._delayMax = param2;
      }
      
      override public function setControlItem(param1:IMovable) : void
      {
         super.setControlItem(param1);
         this._controlItem.addEventListener(MovableEvent.ARRIVED,this.onMovableArrived,false,0,true);
         this.onMovableArrived(null);
      }
      
      override public function dispose() : void
      {
         if(this._timer != null)
         {
            this._timer.stop();
            this._timer = null;
         }
         if(this._controlItem != null)
         {
            this._controlItem.removeEventListener(MovableEvent.ARRIVED,this.onMovableArrived);
         }
         super.dispose();
      }
      
      private function onMovableArrived(param1:MovableEvent) : void
      {
         var _loc2_:int = this.calcDelayTime();
         if(_loc2_ > 0)
         {
            this._timer = new Timer(_loc2_,1);
            this._timer.addEventListener(TimerEvent.TIMER_COMPLETE,this.onTimer,false,0,true);
            this._timer.start();
         }
         else
         {
            this.getDestination();
         }
      }
      
      private function calcDelayTime() : int
      {
         var _loc1_:int = 0;
         if(this._delayMax - this._delayMin <= 0)
         {
            _loc1_ = 0;
         }
         else
         {
            _loc1_ = Math.random() * (this._delayMax - this._delayMin);
         }
         return int(this._delayMin + _loc1_);
      }
      
      private function onTimer(param1:TimerEvent) : void
      {
         if(this._controlItem == null)
         {
            return;
         }
         this.getDestination();
      }
      
      private function getDestination() : void
      {
         var _loc1_:SceneBase = SceneManager.getInstance().loadedSceneInfo.scene;
         if(_loc1_ == null)
         {
            return;
         }
         var _loc2_:int = int(Math.random() * _loc1_.getSceneWidth() / _loc1_.getGridSize());
         var _loc3_:int = int(Math.random() * _loc1_.getSceneHeight() / _loc1_.getGridSize());
         while(_loc2_ < 0 || _loc3_ < 0 || _loc2_ >= _loc1_.getMapArray().length || _loc3_ >= _loc1_.getMapArray()[0].length || _loc1_.getMapArray()[_loc2_][_loc3_] > 0)
         {
            _loc2_ = int(Math.random() * _loc1_.getSceneWidth() / _loc1_.getGridSize());
            _loc3_ = int(Math.random() * _loc1_.getSceneHeight() / _loc1_.getGridSize());
         }
         var _loc4_:int = _loc2_ * _loc1_.getGridSize();
         var _loc5_:int = _loc3_ * _loc1_.getGridSize();
         if(this._controlItem != null)
         {
            this._controlItem.walkTo(_loc4_,_loc5_);
         }
      }
   }
}

