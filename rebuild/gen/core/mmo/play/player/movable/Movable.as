// LATER: decompiled from the live play.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.play.player.movable
{
   import com.greensock.TweenLite;
   import com.greensock.easing.Linear;
   import flash.display.Sprite;
   import flash.events.Event;
   import flash.events.EventDispatcher;
   import flash.events.MouseEvent;
   import flash.geom.Point;
   import mmo.interfaces.callback.FunCallInfo;
   import mmo.play.player.movable.strategy.CatchPetStrategy;
   import mmo.play.player.movable.strategy.FollowSlowlyStrategy;
   import mmo.play.player.movable.strategy.IMovingStrategy;
   import mmo.play.player.movable.strategy.MouseControlStrategy;
   import mmo.play.player.movable.strategy.PatrolPointsStrategy;
   import mmo.play.player.movable.strategy.PetCatchPlayerStrategy;
   import mmo.play.player.movable.strategy.RandomMovingStrategy;
   import mmo.play.player.movable.strategy.RoundPointStrategy;
   import mmo.play.player.movable.strategy.SquarePointStrategy;
   import mmo.play.player.movable.strategy.StandBehindStrategy;
   import mmo.play.player.movable.strategy.TeamBehindStrategy;
   import mmo.play.scene.SceneManager;
   import mmo.play.scene.pathfinder.PathFinder;
   
   public class Movable extends EventDispatcher implements IMovable
   {
      
      public static const DEFAULT_WALK_SPEED:int = 110;
      
      private static const MOVING_DELAY:Number = 0.1;
      
      private var _target:IMoveTarget;
      
      private var _eventHandler:FunCallInfo;
      
      private var _movability:Boolean;
      
      private var _isMoving:Boolean;
      
      private var _direction:int;
      
      private var _walkSpeed:int;
      
      private var _walkSpeedScale:Number;
      
      private var _walkArray:Vector.<Point>;
      
      private var _x:Number;
      
      private var _y:Number;
      
      private var _destX:int;
      
      private var _destY:int;
      
      private var _nextRoadPointX:int;
      
      private var _nextRoadPointY:int;
      
      private var _avatarOffset:Point;
      
      private var _movingStrategy:IMovingStrategy;
      
      private var _movingDelay:Number;
      
      private var _followSpeed:int = -1;
      
      private var _positionProxy:IMovablePositionProxy;
      
      private var _moveEase:Function = Linear.easeNone;
      
      private var _isFreelyMove:Boolean = false;
      
      private var _tweenLite:TweenLite;
      
      public function Movable(param1:IMoveTarget, param2:FunCallInfo)
      {
         super();
         this._target = param1;
         this._eventHandler = param2;
         this._walkSpeed = Movable.DEFAULT_WALK_SPEED;
         this._walkSpeedScale = 1;
         this._movability = true;
      }
      
      private static function easeNone(param1:Number, param2:Number, param3:Number, param4:Number) : Number
      {
         return int(param3 * param1 / param4 + param2);
      }
      
      public static function calcDirection(param1:int, param2:int) : int
      {
         var _loc3_:Number = 0.92388 * param1 + 0.38268 * param2;
         var _loc4_:Number = 0.92388 * param2 - 0.38268 * param1;
         if(_loc4_ < 0)
         {
            if(_loc3_ < 0)
            {
               if(Math.abs(_loc4_) < Math.abs(_loc3_))
               {
                  return 0;
               }
               return 1;
            }
            if(Math.abs(_loc4_) > Math.abs(_loc3_))
            {
               return 2;
            }
            return 3;
         }
         if(_loc3_ > 0)
         {
            if(Math.abs(_loc4_) < Math.abs(_loc3_))
            {
               return 4;
            }
            return 5;
         }
         if(Math.abs(_loc4_) > Math.abs(_loc3_))
         {
            return 6;
         }
         return 7;
      }
      
      protected function get targetSymbol() : Sprite
      {
         return this._target.targetSymbol;
      }
      
      public function get x() : Number
      {
         if(this._positionProxy != null)
         {
            return this._positionProxy.x;
         }
         return this._x;
      }
      
      public function set x(param1:Number) : void
      {
         this._x = param1;
      }
      
      public function get y() : Number
      {
         if(this._positionProxy != null)
         {
            return this._positionProxy.x;
         }
         return this._y;
      }
      
      public function set y(param1:Number) : void
      {
         this._y = param1;
      }
      
      final public function get direction() : int
      {
         return this._direction;
      }
      
      final public function get destX() : int
      {
         return this._destX;
      }
      
      final public function get destY() : int
      {
         return this._destY;
      }
      
      final public function get nextX() : int
      {
         return this._nextRoadPointX;
      }
      
      final public function get nextY() : int
      {
         return this._nextRoadPointY;
      }
      
      public function set isFreelyMove(param1:Boolean) : void
      {
         this._isFreelyMove = param1;
      }
      
      public function get isFreelyMove() : Boolean
      {
         return this._isFreelyMove;
      }
      
      final public function set moveEase(param1:Function) : void
      {
         if(param1 == null)
         {
            return;
         }
         this._moveEase = param1;
      }
      
      final public function set walkSpeed(param1:int) : void
      {
         if(this._walkSpeed != param1)
         {
            this._walkSpeed = param1;
            if(this._isMoving)
            {
               this.stopMove();
               this.moveStepByStep(this._nextRoadPointX,this._nextRoadPointY);
            }
            this.dispatchInnerEvent(new MovableEvent(MovableEvent.CHANGED_SPEED,{
               "x":this._destX,
               "y":this._destY,
               "speed":this.walkSpeed
            }));
         }
      }
      
      final public function get walkSpeed() : int
      {
         if(this._positionProxy != null)
         {
            return this._positionProxy.walkSpeed;
         }
         if(this._followSpeed != -1)
         {
            return this._followSpeed;
         }
         return this._walkSpeed * this._walkSpeedScale;
      }
      
      final public function get orgSpeed() : int
      {
         return this._walkSpeed;
      }
      
      final public function set walkSpeedScale(param1:Number) : void
      {
         if(Math.abs(this._walkSpeedScale - param1) > 0.00001)
         {
            this._walkSpeedScale = param1;
            if(this._isMoving)
            {
               this.stopMove();
               this.moveStepByStep(this._nextRoadPointX,this._nextRoadPointY);
            }
            this.dispatchInnerEvent(new MovableEvent(MovableEvent.CHANGED_SPEED,{
               "x":this._destX,
               "y":this._destY,
               "speed":this.walkSpeed
            }));
         }
      }
      
      final public function get walkSpeedScale() : Number
      {
         return this._walkSpeedScale;
      }
      
      public function isMoving() : Boolean
      {
         return this._isMoving;
      }
      
      public function get movability() : Boolean
      {
         return this._movability;
      }
      
      public function set movability(param1:Boolean) : void
      {
         this._movability = param1;
      }
      
      public function walkTo(param1:int, param2:int) : Object
      {
         return this._walkTo(param1,param2);
      }
      
      private function _walkTo(param1:int, param2:int, param3:int = -1) : Object
      {
         if(!this._movability)
         {
            return null;
         }
         if(SceneManager.getInstance().isSuspend)
         {
            return null;
         }
         var _loc4_:MovableEvent = new MovableEvent(MovableEvent.MOVE_PREPARED,{
            "x":param1,
            "y":param2
         });
         this.dispatchInnerEvent(_loc4_);
         if(_loc4_.canceled)
         {
            return null;
         }
         if(this._isFreelyMove)
         {
            return this.moveFreely(param1,param2);
         }
         var _loc5_:Vector.<Point> = PathFinder.instance.search(this.x,this.y,param1,param2);
         if(_loc5_ == null)
         {
            return null;
         }
         this.stopMove();
         this._followSpeed = param3;
         this._destX = param1;
         this._destY = param2;
         this.onMoveBegin(param1,param2,this.walkSpeed);
         this._walkArray = _loc5_;
         this.moveNextStep();
         return {
            "x":param1,
            "y":param2
         };
      }
      
      public function moveFreely(param1:int, param2:int) : Object
      {
         if(!this._movability)
         {
            return null;
         }
         var _loc3_:MovableEvent = new MovableEvent(MovableEvent.MOVE_PREPARED,{
            "x":param1,
            "y":param2
         });
         this.dispatchInnerEvent(_loc3_);
         if(_loc3_.canceled)
         {
            return null;
         }
         var _loc4_:Vector.<Point> = Vector.<Point>([new Point(param1,param2)]);
         if(_loc4_ == null)
         {
            return null;
         }
         this.stopMove();
         this._destX = param1;
         this._destY = param2;
         this.onMoveBegin(param1,param2,this.walkSpeed);
         this._walkArray = _loc4_;
         this.moveNextStep();
         return {
            "x":param1,
            "y":param2
         };
      }
      
      public function moveTo(param1:int, param2:int, param3:int = -1) : Object
      {
         if(param3 != -1)
         {
            this.walkSpeed = param3;
         }
         return this.walkTo(param1,param2);
      }
      
      public function followTo(param1:int, param2:int, param3:int) : Object
      {
         return this._walkTo(param1,param2,param3);
      }
      
      public function jumpTo(param1:int, param2:int) : Object
      {
         if(!this._movability)
         {
            return null;
         }
         this.stopMove();
         this.targetSymbol.x = param1;
         this.targetSymbol.y = param2;
         this._destX = param1;
         this._destY = param2;
         this._nextRoadPointX = param1;
         this._nextRoadPointY = param2;
         this.dispatchInnerEvent(new MovableEvent(MovableEvent.JUMPED,{
            "x":param1,
            "y":param2
         }));
         return {
            "x":param1,
            "y":param2
         };
      }
      
      public function stop() : Object
      {
         var _loc1_:Point = PathFinder.instance.searchnearpoint(this.x,this.y);
         return this.jumpTo(_loc1_.x,_loc1_.y);
      }
      
      public function setStrategy(param1:IMovingStrategy) : void
      {
         if(this._movingStrategy != null)
         {
            this._movingStrategy.dispose();
         }
         this._movingStrategy = param1;
         if(this._movingStrategy != null)
         {
            this._movingStrategy.setControlItem(this._target);
         }
      }
      
      public function dispose() : void
      {
         this.stopMove();
         if(Boolean(this._tweenLite))
         {
            this._tweenLite.kill();
            this._tweenLite = null;
         }
         if(this._movingStrategy != null)
         {
            this._movingStrategy.dispose();
            this._movingStrategy = null;
         }
         if(this._positionProxy != null)
         {
            this._positionProxy.dispose();
            this._positionProxy = null;
         }
         this._target = null;
      }
      
      public function set positionProxy(param1:IMovablePositionProxy) : void
      {
         this._positionProxy = param1;
      }
      
      public function get positionProxy() : IMovablePositionProxy
      {
         return this._positionProxy;
      }
      
      protected function dispatchInnerEvent(param1:Event) : *
      {
         if(this._target == null)
         {
            return;
         }
         this._eventHandler.apply([param1]);
      }
      
      protected function onMoveBegin(param1:int, param2:int, param3:int) : void
      {
         this.dispatchInnerEvent(new MovableEvent(MovableEvent.MOVE_BEGIN,{
            "x":param1,
            "y":param2,
            "speed":param3
         }));
      }
      
      protected function moveStepByStep(param1:int, param2:int) : void
      {
         this._isMoving = true;
         this._nextRoadPointX = param1;
         this._nextRoadPointY = param2;
         var _loc3_:int = param1 - this.targetSymbol.x;
         var _loc4_:int = param2 - this.targetSymbol.y;
         this._direction = calcDirection(_loc3_,_loc4_);
         var _loc5_:Number = Math.sqrt(Math.pow(_loc3_,2) + Math.pow(_loc4_,2));
         var _loc6_:Number = _loc5_ / this.walkSpeed;
         this.dispatchInnerEvent(new MovableEvent(MovableEvent.CHANGED_DIRECTION,{
            "x":param1,
            "y":param2
         }));
         this._tweenLite = TweenLite.to(this.targetSymbol,_loc6_,{
            "x":param1,
            "y":param2,
            "onComplete":this.moveStepComplete,
            "ease":this._moveEase
         });
      }
      
      protected function onArrived() : void
      {
         this._isMoving = false;
         this.dispatchInnerEvent(new MovableEvent(MovableEvent.ARRIVED));
      }
      
      private function stopMove() : void
      {
         if(this._isMoving)
         {
            this._tweenLite.kill();
            TweenLite.killTweensOf(this);
            this._isMoving = false;
         }
      }
      
      private function moveNextStep() : void
      {
         var _loc1_:Object = null;
         if(this._walkArray.length > 0)
         {
            _loc1_ = this._walkArray.shift();
            this.moveStepByStep(_loc1_.x,_loc1_.y);
         }
         else
         {
            this.onArrived();
         }
      }
      
      private function moveStepComplete() : void
      {
         this.moveNextStep();
      }
      
      private function onMouseEvent(param1:MouseEvent) : void
      {
         param1.stopImmediatePropagation();
         this.dispatchInnerEvent(param1);
      }
      
      private function compileMe() : void
      {
         var _loc1_:PatrolPointsStrategy = null;
         var _loc2_:RandomMovingStrategy = null;
         var _loc3_:RoundPointStrategy = null;
         var _loc4_:StandBehindStrategy = null;
         var _loc5_:FollowSlowlyStrategy = null;
         var _loc6_:MouseControlStrategy = null;
         var _loc7_:CatchPetStrategy = null;
         var _loc8_:PetCatchPlayerStrategy = null;
         var _loc9_:SquarePointStrategy = null;
         var _loc10_:TeamBehindStrategy = null;
      }
   }
}

