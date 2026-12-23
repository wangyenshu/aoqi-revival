// LATER: decompiled from the live play.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.play.player.movable
{
   import flash.events.Event;
   import flash.events.EventDispatcher;
   import mmo.interfaces.IDispose;
   import mmo.interfaces.callback.FunCallInfo;
   import mmo.play.player.movable.strategy.IMovingStrategy;
   
   public class MoveController extends EventDispatcher implements IMoveController, IDispose
   {
      
      private var _defaultTarget:IMoveTarget;
      
      private var _defaultMoveModule:IMovable;
      
      private var _followTarget:IMoveTarget;
      
      private var _syncMessage:Boolean = false;
      
      private var _currentMoveModule:IMovable;
      
      private var _innerEventHandler:FunCallInfo;
      
      private var _eventHandlerList:Vector.<FunCallInfo> = new Vector.<FunCallInfo>();
      
      private var _isDisposed:Boolean = false;
      
      public function MoveController(param1:IMoveTarget)
      {
         super();
         this._innerEventHandler = new FunCallInfo(this.onEvent);
         this._defaultTarget = param1;
         this._defaultMoveModule = new Movable(param1,this._innerEventHandler);
         this._currentMoveModule = this._defaultMoveModule;
      }
      
      private function get syncMessage() : Boolean
      {
         if(Boolean(this._followTarget) && this._syncMessage)
         {
            return this._syncMessage;
         }
         return false;
      }
      
      public function get target() : IMoveTarget
      {
         return this._defaultTarget;
      }
      
      public function get followTarget() : IMoveTarget
      {
         return this._followTarget;
      }
      
      public function get x() : Number
      {
         if(this._isDisposed)
         {
            return 0;
         }
         return this._currentMoveModule.x;
      }
      
      public function set x(param1:Number) : void
      {
         if(this._isDisposed)
         {
            return;
         }
         if(this.syncMessage)
         {
            this._currentMoveModule.x = param1;
         }
         this._defaultMoveModule.x = param1;
      }
      
      public function get y() : Number
      {
         if(this._isDisposed)
         {
            return 0;
         }
         return this._currentMoveModule.y;
      }
      
      public function set y(param1:Number) : void
      {
         if(this._isDisposed)
         {
            return;
         }
         if(this.syncMessage)
         {
            this._currentMoveModule.y = param1;
         }
         this._defaultMoveModule.y = param1;
      }
      
      public function get destX() : int
      {
         if(this._isDisposed)
         {
            return 0;
         }
         return this._currentMoveModule.destX;
      }
      
      public function get destY() : int
      {
         if(this._isDisposed)
         {
            return 0;
         }
         return this._currentMoveModule.destY;
      }
      
      public function get nextX() : int
      {
         if(this._isDisposed)
         {
            return 0;
         }
         return this._currentMoveModule.nextX;
      }
      
      public function get nextY() : int
      {
         if(this._isDisposed)
         {
            return 0;
         }
         return this._currentMoveModule.nextY;
      }
      
      public function set walkSpeed(param1:int) : void
      {
         if(this._isDisposed)
         {
            return;
         }
         if(this.syncMessage)
         {
            this._currentMoveModule.walkSpeed = param1;
         }
         this._defaultMoveModule.walkSpeed = param1;
      }
      
      public function get walkSpeed() : int
      {
         if(this._isDisposed)
         {
            return 0;
         }
         return this._currentMoveModule.walkSpeed;
      }
      
      public function set walkSpeedScale(param1:Number) : void
      {
         if(this._isDisposed)
         {
            return;
         }
         if(this.syncMessage)
         {
            this._currentMoveModule.walkSpeedScale = param1;
         }
         this._defaultMoveModule.walkSpeedScale = param1;
      }
      
      public function get walkSpeedScale() : Number
      {
         if(this._isDisposed)
         {
            return 0;
         }
         return this._currentMoveModule.walkSpeedScale;
      }
      
      public function get direction() : int
      {
         if(this._isDisposed)
         {
            return 0;
         }
         return this._currentMoveModule.direction;
      }
      
      public function get isFreelyMove() : Boolean
      {
         if(this._isDisposed)
         {
            return false;
         }
         return this._currentMoveModule.isFreelyMove;
      }
      
      public function set isFreelyMove(param1:Boolean) : void
      {
         if(this._isDisposed)
         {
            return;
         }
         if(this.syncMessage)
         {
            this._currentMoveModule.isFreelyMove = param1;
         }
         this._defaultMoveModule.isFreelyMove = param1;
      }
      
      public function get movability() : Boolean
      {
         if(this._isDisposed)
         {
            return false;
         }
         return this._currentMoveModule.movability;
      }
      
      public function set movability(param1:Boolean) : void
      {
         if(this._isDisposed)
         {
            return;
         }
         if(this.syncMessage)
         {
            this._currentMoveModule.movability = param1;
         }
         this._defaultMoveModule.movability = true;
      }
      
      public function set moveEase(param1:Function) : void
      {
         if(this._isDisposed)
         {
            return;
         }
         if(this.syncMessage)
         {
            this._currentMoveModule.moveEase = param1;
         }
         this._defaultMoveModule.moveEase = param1;
      }
      
      public function isMoving() : Boolean
      {
         if(this._isDisposed)
         {
            return false;
         }
         return this._currentMoveModule.isMoving();
      }
      
      public function jumpTo(param1:int, param2:int) : Object
      {
         if(this._isDisposed)
         {
            return null;
         }
         if(this.syncMessage)
         {
            return this._currentMoveModule.jumpTo(param1,param2);
         }
         return this._defaultMoveModule.jumpTo(param1,param2);
      }
      
      public function moveFreely(param1:int, param2:int) : Object
      {
         if(this._isDisposed)
         {
            return null;
         }
         if(this.syncMessage)
         {
            return this._currentMoveModule.moveFreely(param1,param2);
         }
         return this._defaultMoveModule.moveFreely(param1,param2);
      }
      
      public function moveTo(param1:int, param2:int, param3:int = -1) : Object
      {
         if(this._isDisposed)
         {
            return null;
         }
         if(this.syncMessage)
         {
            return this._currentMoveModule.moveTo(param1,param2,param3);
         }
         return this._defaultMoveModule.moveTo(param1,param2,param3);
      }
      
      public function followTo(param1:int, param2:int, param3:int) : Object
      {
         if(this._isDisposed)
         {
            return null;
         }
         if(this.syncMessage)
         {
            return this._currentMoveModule.followTo(param1,param2,param3);
         }
         return this._defaultMoveModule.followTo(param1,param2,param3);
      }
      
      public function setStrategy(param1:IMovingStrategy) : void
      {
         if(this._isDisposed)
         {
            return;
         }
         if(this.syncMessage)
         {
            this._currentMoveModule.setStrategy(param1);
         }
         else
         {
            this._defaultMoveModule.setStrategy(param1);
         }
      }
      
      public function stop() : Object
      {
         if(this._isDisposed)
         {
            return null;
         }
         if(this.syncMessage)
         {
            return this._currentMoveModule.stop();
         }
         return this._defaultMoveModule.stop();
      }
      
      public function walkTo(param1:int, param2:int) : Object
      {
         if(this._isDisposed)
         {
            return null;
         }
         if(this.syncMessage)
         {
            return this._currentMoveModule.walkTo(param1,param2);
         }
         return this._defaultMoveModule.walkTo(param1,param2);
      }
      
      public function follow(param1:IMoveTarget, param2:Boolean = false) : void
      {
         if(Boolean(this._followTarget))
         {
            throw new Error("已经跟随");
         }
         this._followTarget = param1;
         this._syncMessage = param2;
         this._followTarget.moveController.addInnerEventHandler(this._innerEventHandler);
         this._currentMoveModule = this._followTarget.moveController;
      }
      
      public function unFollow(param1:IMoveTarget) : void
      {
         if(this._isDisposed)
         {
            return;
         }
         if(this._followTarget.moveController != null)
         {
            this._followTarget.moveController.removeInnerEventHandler(this._innerEventHandler);
         }
         this._followTarget = null;
         this._currentMoveModule = this._defaultMoveModule;
      }
      
      public function addInnerEventHandler(param1:FunCallInfo) : void
      {
         if(this._eventHandlerList.indexOf(param1) != -1)
         {
            return;
         }
         this._eventHandlerList.push(param1);
      }
      
      public function removeInnerEventHandler(param1:FunCallInfo) : void
      {
         var _loc2_:int = this._eventHandlerList.indexOf(param1);
         if(_loc2_ == -1)
         {
            return;
         }
         this._eventHandlerList.splice(_loc2_,1);
      }
      
      private function onEvent(param1:Event) : void
      {
         var _loc2_:FunCallInfo = null;
         this._defaultTarget.dispatchEvent(param1);
         for each(_loc2_ in this._eventHandlerList)
         {
            _loc2_.apply([param1]);
         }
      }
      
      public function dispose() : void
      {
         this._isDisposed = true;
         this._currentMoveModule = null;
         this._defaultMoveModule.dispose();
         this._defaultMoveModule = null;
         this._defaultTarget = null;
         this._followTarget = null;
         this._innerEventHandler = null;
         this._eventHandlerList = null;
      }
   }
}

