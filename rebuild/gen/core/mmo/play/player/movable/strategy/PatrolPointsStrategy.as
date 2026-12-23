// LATER: decompiled from the live play.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.play.player.movable.strategy
{
   import flash.geom.Point;
   import mmo.play.player.movable.IMovable;
   import mmo.play.player.movable.MovableEvent;
   import mmo.play.scene.SceneBase;
   import mmo.play.scene.SceneManager;
   
   public class PatrolPointsStrategy extends AbstractMovingStrategy implements IMovingStrategy
   {
      
      private var points:Vector.<Point>;
      
      public function PatrolPointsStrategy(param1:Vector.<Point>)
      {
         super();
         this.points = param1;
      }
      
      override public function setControlItem(param1:IMovable) : void
      {
         super.setControlItem(param1);
         this._controlItem.addEventListener(MovableEvent.ARRIVED,this.onMovableArrived,false,0,true);
         this.onMovableArrived(null);
      }
      
      override public function dispose() : void
      {
         this._controlItem.removeEventListener(MovableEvent.ARRIVED,this.onMovableArrived);
         super.dispose();
      }
      
      private function onMovableArrived(param1:MovableEvent) : void
      {
         var _loc2_:Object = this.getDestination(this._controlItem.x,this._controlItem.y);
         if(_loc2_ != null)
         {
            this._controlItem.walkTo(_loc2_.x,_loc2_.y);
         }
      }
      
      private function getDestination(param1:Number, param2:Number) : Object
      {
         var _loc3_:SceneBase = SceneManager.getInstance().loadedSceneInfo.scene;
         var _loc4_:Number = int(this.points[0].x / _loc3_.getGridSize());
         var _loc5_:Number = int(this.points[0].y / _loc3_.getGridSize());
         var _loc6_:int = 0;
         var _loc7_:int = int(this.points.length);
         while(_loc6_ < _loc7_)
         {
            if(Math.abs(this.points[_loc6_].x - param1) + Math.abs(this.points[_loc6_].y - param2) <= 16)
            {
               _loc4_ = int(this.points[(_loc6_ + 1) % _loc7_].x / _loc3_.getGridSize());
               _loc5_ = int(this.points[(_loc6_ + 1) % _loc7_].y / _loc3_.getGridSize());
            }
            _loc6_++;
         }
         while(_loc4_ < 0 || _loc5_ < 0 || _loc4_ >= _loc3_.getMapArray().length || _loc5_ >= _loc3_.getMapArray()[0].length || _loc3_.getMapArray()[_loc4_][_loc5_] > 0)
         {
            _loc4_ = int(Math.random() * _loc3_.getSceneWidth() / _loc3_.getGridSize());
            _loc5_ = int(Math.random() * _loc3_.getSceneHeight() / _loc3_.getGridSize());
         }
         return {
            "x":_loc4_ * _loc3_.getGridSize(),
            "y":_loc5_ * _loc3_.getGridSize()
         };
      }
   }
}

