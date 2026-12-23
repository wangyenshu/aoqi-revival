// LATER: decompiled from the live play.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.play.player.movable.strategy
{
   import flash.display.DisplayObject;
   import flash.events.Event;
   import flash.geom.Point;
   import mmo.play.player.movable.IMovable;
   import mmo.play.player.movable.MovableEvent;
   
   public class StandBehindStrategy extends AbstractMovingStrategy implements IMovingStrategy
   {
      
      private static const POS_X:Vector.<Number> = Vector.<Number>([-1,1,1,-1]);
      
      private static const POS_Y:Vector.<Number> = Vector.<Number>([-1,-1,1,1]);
      
      private var _target:IMovable;
      
      private var _getDistOffset:Function;
      
      public function StandBehindStrategy(param1:IMovable)
      {
         super();
         this._target = param1;
      }
      
      private static function calcDistance2(param1:Number, param2:Number, param3:Number, param4:Number) : Number
      {
         return (param1 - param3) * (param1 - param3) + (param2 - param4) * (param2 - param4);
      }
      
      override public function dispose() : void
      {
         this._target.removeEventListener(MovableEvent.JUMPED,this.onTargetJumped);
         this._target.removeEventListener(MovableEvent.CHANGED_DIRECTION,this.onTargetChangeDirection);
         this._target.removeEventListener(MovableEvent.CHANGED_SPEED,this.onTargetChangeSpeed);
         this._target.removeEventListener(MovableEvent.ARRIVED,this.onTargetArrived);
         this._target.removeEventListener(MovableEvent.ON_VISIBLE_CHANGED,this.onVisibleChanged);
         this._target = null;
         super.dispose();
      }
      
      override public function setControlItem(param1:IMovable) : void
      {
         super.setControlItem(param1);
         this._target.addEventListener(MovableEvent.JUMPED,this.onTargetJumped,false,0,true);
         this._target.addEventListener(MovableEvent.CHANGED_DIRECTION,this.onTargetChangeDirection,false,0,true);
         this._target.addEventListener(MovableEvent.CHANGED_SPEED,this.onTargetChangeSpeed,false,0,true);
         this._target.addEventListener(MovableEvent.ARRIVED,this.onTargetArrived,false,0,true);
         this._target.addEventListener(MovableEvent.ON_VISIBLE_CHANGED,this.onVisibleChanged,false,0,true);
         DisplayObject(this._controlItem).visible = DisplayObject(this._target).visible;
         this.jumpControlItem();
      }
      
      protected function getFollowingOffset() : Point
      {
         if(this._target.isFreelyMove)
         {
            return new Point(100,15);
         }
         return new Point(60,15);
      }
      
      private function getFollowingOffsetDistance2() : Number
      {
         return this.getFollowingOffset().x * this.getFollowingOffset().x + this.getFollowingOffset().y * this.getFollowingOffset().y;
      }
      
      private function onVisibleChanged(param1:MovableEvent) : void
      {
         DisplayObject(this._controlItem).visible = param1.params.newValue;
      }
      
      private function onTargetChangeDirection(param1:Event) : void
      {
         this._controlItem.addEventListener(Event.ENTER_FRAME,this.onFrame,false,0,true);
      }
      
      private function onTargetJumped(param1:Event) : void
      {
         this.jumpControlItem();
      }
      
      private function onTargetChangeSpeed(param1:Event) : void
      {
         this._controlItem.walkSpeed = this._target.walkSpeed;
         this.moveControlItem();
      }
      
      private function onTargetArrived(param1:MovableEvent) : void
      {
         this._controlItem.removeEventListener(Event.ENTER_FRAME,this.onFrame);
         this.moveControlItem();
      }
      
      private function calcDestPoint() : Point
      {
         var _loc1_:int = (this._target.direction + 1 + 3) / 2 & 3;
         var _loc2_:Point = this.getFollowingOffset();
         var _loc3_:Number = POS_X[_loc1_] * _loc2_.x;
         var _loc4_:Number = POS_Y[_loc1_] * _loc2_.y;
         var _loc5_:Number = _loc3_ + this._target.nextX;
         var _loc6_:Number = _loc4_ + this._target.nextY;
         return new Point(_loc5_,_loc6_);
      }
      
      private function jumpControlItem() : void
      {
         var _loc1_:Point = this.calcDestPoint();
         this._controlItem.jumpTo(_loc1_.x,_loc1_.y);
      }
      
      private function moveControlItem() : void
      {
         var _loc1_:Point = this.calcDestPoint();
         this._controlItem.moveFreely(_loc1_.x,_loc1_.y);
      }
      
      private function onFrame(param1:Event) : void
      {
         if(this._controlItem == null || this._target == null)
         {
            return;
         }
         var _loc2_:Number = calcDistance2(this._controlItem.x,this._controlItem.y,this._target.x,this._target.y);
         if(_loc2_ > this.getFollowingOffsetDistance2())
         {
            this._controlItem.removeEventListener(Event.ENTER_FRAME,this.onFrame);
            this.moveControlItem();
         }
      }
   }
}

