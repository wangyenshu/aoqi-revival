// LATER: decompiled from the live play.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.play.player.movable.strategy
{
   import flash.events.TimerEvent;
   import flash.geom.Point;
   import flash.utils.Timer;
   import mmo.loader.layer.LayerEvent;
   import mmo.loader.layer.LayerManager;
   import mmo.play.player.movable.IMovable;
   import mmo.play.player.movable.MovableEvent;
   import mmo.play.scene.SceneBase;
   import mmo.play.scene.SceneInfo;
   import mmo.play.scene.SceneManager;
   
   public class RoundPointStrategy extends AbstractMovingStrategy implements IMovingStrategy
   {
      
      private var centerX:Number;
      
      private var centerY:Number;
      
      private var radius:Number;
      
      private var _delayMin:int;
      
      private var _delayMax:int;
      
      protected var _timer:Timer;
      
      public function RoundPointStrategy(param1:Point, param2:Number, param3:int = 0, param4:int = 0)
      {
         super();
         this.centerX = param1.x;
         this.centerY = param1.y;
         this.radius = param2;
         this._delayMin = param3;
         this._delayMax = param4;
      }
      
      override public function setControlItem(param1:IMovable) : void
      {
         super.setControlItem(param1);
         this._controlItem.addEventListener(MovableEvent.ARRIVED,this.onMovableArrived,false,0,true);
         LayerManager.instance.addEventListener(LayerEvent.HIDE,this.onLayerHide);
         this.onMovableArrived(null);
      }
      
      private function onLayerHide(param1:LayerEvent) : void
      {
         LayerManager.instance.addEventListener(LayerEvent.SHOW,this.onLayerShow);
      }
      
      private function onLayerShow(param1:LayerEvent) : void
      {
         LayerManager.instance.removeEventListener(LayerEvent.SHOW,this.onLayerShow);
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
         LayerManager.instance.removeEventListener(LayerEvent.HIDE,this.onLayerHide);
         LayerManager.instance.removeEventListener(LayerEvent.SHOW,this.onLayerShow);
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
         var _loc1_:SceneInfo = SceneManager.getInstance().loadedSceneInfo;
         if(_loc1_ == null || _loc1_.scene == null || _loc1_.scene.getMapArray() == null)
         {
            return;
         }
         var _loc2_:SceneBase = _loc1_.scene;
         var _loc3_:int = _loc2_.getGridSize();
         var _loc4_:int = int(((Math.random() * 2 - 1) * this.radius + this.centerX) / _loc3_);
         var _loc5_:int = int(((Math.random() * 2 - 1) * this.radius + this.centerY) / _loc3_);
         var _loc6_:int = 0;
         while(_loc4_ < 0 || _loc5_ < 0 || _loc4_ >= _loc2_.getMapArray().length || _loc5_ >= _loc2_.getMapArray()[0].length || _loc2_.getMapArray()[_loc4_][_loc5_] > 0)
         {
            _loc4_ = int(((Math.random() * 2 - 1) * this.radius + this.centerX) / _loc3_);
            _loc5_ = int(((Math.random() * 2 - 1) * this.radius + this.centerY) / _loc3_);
            _loc6_++;
            if(_loc6_ > this.radius * this.radius / _loc3_)
            {
               break;
            }
         }
         var _loc7_:int = _loc4_ * _loc3_;
         var _loc8_:int = _loc5_ * _loc3_;
         if(this._controlItem != null)
         {
            this._controlItem.walkTo(_loc7_,_loc8_);
         }
      }
   }
}

