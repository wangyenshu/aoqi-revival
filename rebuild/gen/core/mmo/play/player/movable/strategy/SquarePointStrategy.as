// LATER: decompiled from the live play.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.play.player.movable.strategy
{
   import flash.events.TimerEvent;
   import flash.geom.Point;
   import flash.utils.Timer;
   import mmo.play.player.movable.IMovable;
   import mmo.play.player.movable.MovableEvent;
   import mmo.play.scene.SceneBase;
   import mmo.play.scene.SceneManager;
   
   public class SquarePointStrategy extends AbstractMovingStrategy implements IMovingStrategy
   {
      
      private var centerX:Number;
      
      private var centerY:Number;
      
      private var radiusWeight:Number;
      
      private var radiusHeight:Number;
      
      private var _delayMin:int;
      
      private var _delayMax:int;
      
      protected var _timer:Timer;
      
      public function SquarePointStrategy(param1:Point, param2:Number, param3:Number, param4:int = 0, param5:int = 0)
      {
         super();
         this.centerX = param1.x;
         this.centerY = param1.y;
         this.radiusWeight = param2;
         this.radiusHeight = param3;
         this._delayMin = param4;
         this._delayMax = param5;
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
         if(_loc1_ == null || _loc1_.getMapArray() == null)
         {
            return;
         }
         var _loc2_:int = _loc1_.getGridSize();
         var _loc3_:int = int(((Math.random() * 2 - 1) * this.radiusWeight + this.centerX) / _loc2_);
         var _loc4_:int = int(((Math.random() * 2 - 1) * this.radiusHeight + this.centerY) / _loc2_);
         var _loc5_:int = 0;
         while(_loc3_ < 0 || _loc4_ < 0 || _loc3_ >= _loc1_.getMapArray().length || _loc4_ >= _loc1_.getMapArray()[0].length || _loc1_.getMapArray()[_loc3_][_loc4_] > 0)
         {
            _loc3_ = int(((Math.random() * 2 - 1) * this.radiusWeight + this.centerX) / _loc2_);
            _loc4_ = int(((Math.random() * 2 - 1) * this.radiusHeight + this.centerY) / _loc2_);
            _loc5_++;
            if(_loc5_ > this.radiusWeight * this.radiusHeight / _loc2_)
            {
               break;
            }
         }
         var _loc6_:int = _loc3_ * _loc2_;
         var _loc7_:int = _loc4_ * _loc2_;
         if(this._controlItem != null)
         {
            this._controlItem.walkTo(_loc6_,_loc7_);
         }
      }
   }
}

