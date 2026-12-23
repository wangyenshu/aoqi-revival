// LATER: decompiled from the live play.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.play.player.movable.strategy
{
   import flash.display.DisplayObject;
   import flash.events.Event;
   import flash.geom.Point;
   import mmo.loader.common.datastructures.HashMap;
   import mmo.play.player.dressily.IDressily;
   import mmo.play.player.movable.IMovable;
   import mmo.play.player.movable.MovableEvent;
   import mmo.play.player.sceneplayer.Player;
   
   public class TeamBehindStrategy extends AbstractMovingStrategy implements IMovingStrategy
   {
      
      private static const POS_X:Vector.<Number> = Vector.<Number>([1,-1,-1,-1,-1,1,1,1]);
      
      private static const PosHm:HashMap = new HashMap();
      
      PosHm.add("dd",1);
      PosHm.add("uu",1);
      PosHm.add("ld",1);
      PosHm.add("rd",-1);
      PosHm.add("ll",1);
      PosHm.add("rr",-1);
      PosHm.add("lu",1);
      PosHm.add("ru",-1);
      
      private var _target:Player;
      
      private var _targetDressily:IDressily;
      
      private var _getDistOffset:Function;
      
      private var _point:Point;
      
      private var _player:Player;
      
      private var _action:String;
      
      public function TeamBehindStrategy(param1:Player, param2:Point)
      {
         super();
         this._point = param2;
         this._target = param1;
         this._targetDressily = this._target.dressily;
      }
      
      override public function dispose() : void
      {
         this._target.removeEventListener(MovableEvent.JUMPED,this.onTargetJumped);
         this._target.removeEventListener(MovableEvent.CHANGED_DIRECTION,this.onTargetChangeDirection);
         this._target.removeEventListener(MovableEvent.CHANGED_SPEED,this.onTargetChangeSpeed);
         this._target.removeEventListener(MovableEvent.ARRIVED,this.onTargetArrived);
         this._target.removeEventListener(MovableEvent.ON_VISIBLE_CHANGED,this.onVisibleChanged);
         if(this._target != null)
         {
            this._target = null;
         }
         super.dispose();
      }
      
      override public function setControlItem(param1:IMovable) : void
      {
         super.setControlItem(param1);
         this._player = param1 as Player;
         this._target.addEventListener(MovableEvent.JUMPED,this.onTargetJumped,false,0,true);
         this._target.addEventListener(MovableEvent.CHANGED_DIRECTION,this.onTargetChangeDirection,false,0,true);
         this._target.addEventListener(MovableEvent.CHANGED_SPEED,this.onTargetChangeSpeed,false,0,true);
         this._target.addEventListener(MovableEvent.ARRIVED,this.onTargetArrived,false,0,true);
         this._target.addEventListener(MovableEvent.ON_VISIBLE_CHANGED,this.onVisibleChanged,false,0,true);
         DisplayObject(this._controlItem).visible = DisplayObject(this._target).visible;
         this.jumpControlItem();
         this.doAction(this._target.currentAction());
      }
      
      protected function getFollowingOffset() : Point
      {
         return this._point;
      }
      
      private function getFollowingOffsetDistance2() : Number
      {
         return this.getFollowingOffset().x * this.getFollowingOffset().x + this.getFollowingOffset().y * this.getFollowingOffset().y;
      }
      
      private function onVisibleChanged(param1:MovableEvent) : void
      {
         if(DisplayObject(this._controlItem).visible != param1.params.newValue)
         {
            DisplayObject(this._controlItem).visible = param1.params.newValue;
         }
      }
      
      private function doAction(param1:String) : void
      {
         if(this._player == null)
         {
            return;
         }
         if(this._target == null)
         {
            return;
         }
         if(this._target.avatarSprite == null)
         {
            return;
         }
         if(param1.substr(3,1) != "r")
         {
            param1 = this._target.currentAction();
            param1 = param1 == "" ? "ddzn" : param1;
         }
         this._player.action(param1);
      }
      
      private function onTargetChangeDirection(param1:Event) : void
      {
         this._controlItem.x = this.calcMyPoint().x;
         this._controlItem.y = this.calcMyPoint().y;
         this.moveControlItem();
      }
      
      private function onFrame(param1:Event) : void
      {
         if(Boolean(this.calcDestPoint().y - this.calcMyPoint().y))
         {
            return;
         }
         this._controlItem.x = this.calcMyPoint().x;
         this._controlItem.y = this.calcMyPoint().y;
         this.moveControlItem();
      }
      
      private function onTargetJumped(param1:Event) : void
      {
         this.jumpControlItem();
      }
      
      private function onTargetChangeSpeed(param1:Event) : void
      {
         this._controlItem.walkSpeed = this._target.walkSpeed;
      }
      
      private function onTargetArrived(param1:MovableEvent) : void
      {
      }
      
      private function calcPoint() : Point
      {
         var _loc1_:int = this._target.direction;
         var _loc2_:Point = this.getFollowingOffset();
         var _loc3_:Number = PosHm.getValue((this._target as IDressily).currentAction().substr(0,2)) * _loc2_.x;
         var _loc4_:Number = _loc2_.y;
         return new Point(_loc3_,_loc4_);
      }
      
      private function calcDestPoint() : Point
      {
         var _loc1_:Point = this.calcPoint();
         var _loc2_:Number = _loc1_.x + this._target.nextX;
         var _loc3_:Number = _loc1_.y + this._target.nextY;
         return new Point(_loc2_,_loc3_);
      }
      
      private function calcMyPoint() : Point
      {
         var _loc1_:Point = this.calcPoint();
         var _loc2_:Number = _loc1_.x + this._target.x;
         var _loc3_:Number = _loc1_.y + this._target.y;
         return new Point(_loc2_,_loc3_);
      }
      
      private function jumpControlItem() : void
      {
         var _loc1_:Point = this.calcDestPoint();
         this._controlItem.movability = true;
         this._controlItem.jumpTo(_loc1_.x,_loc1_.y);
      }
      
      private function moveControlItem() : void
      {
         var _loc1_:Point = this.calcDestPoint();
         this._controlItem.movability = true;
         this._controlItem.walkSpeed = this._target.walkSpeed;
         this._controlItem.moveFreely(_loc1_.x,_loc1_.y);
      }
   }
}

