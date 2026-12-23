// LATER: decompiled from the live play.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.play.player.movable.strategy
{
   import flash.display.DisplayObject;
   import flash.events.Event;
   import flash.events.TimerEvent;
   import flash.geom.Point;
   import flash.utils.Timer;
   import mmo.common.geometry.GeometryUtil;
   import mmo.common.geometry.elemnet.Segment;
   import mmo.common.geometry.relations.ProjectTypes;
   import mmo.play.player.movable.IMovable;
   import mmo.play.player.movable.MovableEvent;
   import mmo.play.player.sceneplayer.PlayerBase;
   import mmo.play.scene.SceneManager;
   import mmo.play.scene.pathfinder.PathFinder;
   
   public class FollowSlowlyStrategy extends AbstractMovingStrategy implements IMovingStrategy
   {
      
      private static const SPEED_SCALE:Number = 0.75;
      
      private static const DELTA_DISTANCE:Number = 80;
      
      private static const SQRT_DELTA_DIS:Number = 9;
      
      private static const TORLERANCE:Number = 100;
      
      private static const MIN_DELTA_X:Number = 70;
      
      private static const MAX_DELTA_Y:Number = 40;
      
      private var _target:PlayerBase;
      
      private var _walkSpeed:Number;
      
      private var _waitTimer:Timer;
      
      private var _destination:Point;
      
      public function FollowSlowlyStrategy(param1:IMovable)
      {
         super();
         this._target = param1 as PlayerBase;
      }
      
      override public function dispose() : void
      {
         this._target.removeEventListener(MovableEvent.ON_VISIBLE_CHANGED,this.onVisibleChanged);
         this._target.removeEventListener(MovableEvent.CHANGED_SPEED,this.onSpeedChange);
         this._target.removeEventListener(MovableEvent.JUMPED,this.onTargetJumped);
         this._target.removeEventListener(MovableEvent.CHANGED_DIRECTION,this.onTargetMoved);
         this._controlItem.removeEventListener(MovableEvent.ARRIVED,this.onControlItemArrived);
         this._target = null;
         this._controlItem = null;
         super.dispose();
      }
      
      override public function setControlItem(param1:IMovable) : void
      {
         super.setControlItem(param1);
         this._target.addEventListener(MovableEvent.ON_VISIBLE_CHANGED,this.onVisibleChanged,false,0,true);
         this._target.addEventListener(MovableEvent.CHANGED_SPEED,this.onSpeedChange);
         this._target.addEventListener(MovableEvent.JUMPED,this.onTargetJumped,false,0,true);
         this._target.addEventListener(MovableEvent.CHANGED_DIRECTION,this.onTargetMoved,false,0,true);
         this._controlItem.addEventListener(MovableEvent.ARRIVED,this.onControlItemArrived,false,0,true);
         var _loc2_:Point = PathFinder.instance.searchnearpoint(this._target.currentX + MIN_DELTA_X,this._target.currentY + MAX_DELTA_Y);
         if(!PathFinder.instance.validatePointIsInUnMovableArea(_loc2_))
         {
            _loc2_ = SceneManager.getInstance().loadedSceneInfo.scene.getDefaultLocation();
         }
         this._controlItem.jumpTo(_loc2_.x,_loc2_.y);
         DisplayObject(this._controlItem).visible = DisplayObject(this._target).visible;
         this._walkSpeed = this._target.walkSpeed * SPEED_SCALE;
      }
      
      private function onVisibleChanged(param1:MovableEvent) : void
      {
         DisplayObject(this._controlItem).visible = param1.params.newValue;
      }
      
      private function onSpeedChange(param1:MovableEvent) : void
      {
         this._walkSpeed = this._target.walkSpeed * SPEED_SCALE;
      }
      
      private function onTargetMoved(param1:MovableEvent) : void
      {
         this.moveControlItem();
      }
      
      private function onControlItemArrived(param1:MovableEvent) : void
      {
         this.checkDistanceAndTryMove();
      }
      
      private function moveControlItem() : void
      {
         var _loc9_:Number = NaN;
         this.clearControlItmeMovingState();
         var _loc1_:Point = new Point(this._target.currentX,this._target.currentY);
         var _loc2_:Point = new Point(this._target.nextX,this._target.nextY);
         var _loc3_:Point = new Point((_controlItem as PlayerBase).currentX,(_controlItem as PlayerBase).currentY);
         var _loc4_:Segment = new Segment(_loc1_,_loc2_);
         var _loc5_:Number = Point.distance(_loc3_,_loc1_);
         var _loc6_:Number = Point.distance(_loc3_,_loc2_);
         var _loc7_:Point = GeometryUtil.getProjectPoint(_loc3_,_loc4_);
         var _loc8_:uint = uint(GeometryUtil.getProjectType2(_loc7_,_loc4_));
         if(_loc8_ != ProjectTypes.PROJECT_ON_EXTEND_2)
         {
            this._destination = Point.interpolate(_loc1_,_loc2_,DELTA_DISTANCE / _loc4_.length);
            this.ensureDeltaX(_loc2_,this._destination);
            this.ensureDeltaY(_loc2_,this._destination);
            this._destination = PathFinder.instance.searchnearpoint(this._destination.x,this._destination.y);
            if(_loc8_ == ProjectTypes.PROJECT_ON_EXTNED_1)
            {
               _controlItem.moveTo(this._destination.x,this._destination.y,this._walkSpeed);
               this._destination = null;
            }
            else if(_loc8_ == ProjectTypes.PROJECT_ON_LINE)
            {
               _loc9_ = Point.distance(_loc3_,_loc1_) / this._target.walkSpeed;
               this._waitTimer = new Timer(_loc9_ * 1000,1);
               this._waitTimer.addEventListener(TimerEvent.TIMER,this.onWaitComplete);
               this._waitTimer.start();
            }
         }
      }
      
      private function ensureDeltaX(param1:Point, param2:Point) : void
      {
         var _loc3_:Number = param1.x - param2.x;
         if(_loc3_ > 0 && _loc3_ < MIN_DELTA_X)
         {
            param2.x = param1.x - MIN_DELTA_X;
         }
         else if(_loc3_ < 0 && _loc3_ > -MIN_DELTA_X)
         {
            param2.x = param1.x + MIN_DELTA_X;
         }
      }
      
      private function ensureDeltaY(param1:Point, param2:Point) : void
      {
         var _loc3_:Number = param1.y - param2.y;
         if(_loc3_ > 0 && _loc3_ > MAX_DELTA_Y)
         {
            param2.y = param1.y - MAX_DELTA_Y;
         }
         else if(_loc3_ < 0 && _loc3_ < -MAX_DELTA_Y)
         {
            param2.y = param1.y + MAX_DELTA_Y;
         }
      }
      
      private function clearControlItmeMovingState() : void
      {
         if(_controlItem.isMoving())
         {
            _controlItem.stop();
         }
         if(this._waitTimer != null)
         {
            this._waitTimer.stop();
            this._waitTimer.removeEventListener(TimerEvent.TIMER,this.onWaitComplete);
            this._waitTimer = null;
         }
      }
      
      private function onWaitComplete(param1:TimerEvent) : void
      {
         if(this._waitTimer != null)
         {
            this._waitTimer.stop();
            this._waitTimer.removeEventListener(TimerEvent.TIMER,this.onWaitComplete);
            this._waitTimer = null;
         }
         if(this._controlItem != null && this._destination != null)
         {
            _controlItem.moveTo(this._destination.x,this._destination.y,this._walkSpeed);
         }
      }
      
      private function onTargetJumped(param1:Event) : void
      {
         var _loc2_:Point = new Point(this._target.currentX,this._target.currentY);
         switch(this._target.direction)
         {
            case 0:
               _loc2_.x += SQRT_DELTA_DIS;
               _loc2_.y += SQRT_DELTA_DIS;
               break;
            case 1:
               _loc2_.y += DELTA_DISTANCE;
               break;
            case 2:
               _loc2_.x -= SQRT_DELTA_DIS;
               _loc2_.y += SQRT_DELTA_DIS;
               break;
            case 3:
               _loc2_.x -= DELTA_DISTANCE;
               break;
            case 4:
               _loc2_.x -= SQRT_DELTA_DIS;
               _loc2_.y -= SQRT_DELTA_DIS;
               break;
            case 5:
               _loc2_.y -= DELTA_DISTANCE;
               break;
            case 6:
               _loc2_.x += SQRT_DELTA_DIS;
               _loc2_.y -= SQRT_DELTA_DIS;
               break;
            case 7:
               _loc2_.x += DELTA_DISTANCE;
         }
         _loc2_ = PathFinder.instance.searchnearpoint(_loc2_.x,_loc2_.y);
         this._controlItem.jumpTo(_loc2_.x,_loc2_.y);
      }
      
      private function checkDistanceAndTryMove() : void
      {
         var _loc1_:Point = new Point(this._target.currentX,this._target.currentY);
         var _loc2_:Point = new Point((_controlItem as PlayerBase).currentX,(_controlItem as PlayerBase).currentY);
         var _loc3_:Number = Point.distance(_loc1_,_loc2_);
         if(_loc3_ > TORLERANCE)
         {
            this.moveControlItem();
         }
      }
   }
}

