// LATER: decompiled from the live play.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.play.player.sceneplayer
{
   import flash.display.Sprite;
   import flash.events.IEventDispatcher;
   import flash.geom.Point;
   import mmo.interfaces.IDispose;
   import mmo.play.player.movable.IMoveController;
   import mmo.play.player.movable.IMoveTarget;
   import mmo.play.player.movable.MovableEvent;
   import mmo.play.player.movable.MoveController;
   import mmo.play.player.movable.strategy.IMovingStrategy;
   import mmo.play.player.sceneplayer.observer.IPlayerObserver;
   import mmo.play.player.sceneplayer.observer.UserCardObserver;
   
   public class PlayerBase extends Sprite implements IMoveTarget, IEventDispatcher
   {
      
      private var _userName:String;
      
      private var _observers:Object;
      
      private var _isDisposed:Boolean = false;
      
      private var _isReady:Boolean = false;
      
      private var _propeties:Object = {};
      
      private var _avatarOffset:Point = new Point();
      
      private var _moveController:IMoveController;
      
      public function PlayerBase(param1:String)
      {
         super();
         this._userName = param1;
         this.name = param1;
         this._observers = {};
         this._moveController = new MoveController(this);
      }
      
      final public function getName() : String
      {
         return this._userName;
      }
      
      public function get moveController() : IMoveController
      {
         return this._moveController;
      }
      
      public function get isReady() : Boolean
      {
         return this._isReady;
      }
      
      public function set isReady(param1:Boolean) : void
      {
         this._isReady = param1;
         if(this._isReady)
         {
         }
      }
      
      public function setCanShowUserCard(param1:Boolean) : void
      {
         if(param1)
         {
            if(this.getObserver(UserCardObserver.NAME) == null)
            {
               this.registerObserver(new UserCardObserver());
            }
         }
         else
         {
            this.removeObserver(UserCardObserver.NAME);
         }
      }
      
      public function getProperty(param1:String) : Object
      {
         return this._propeties[param1];
      }
      
      public function setProperty(param1:String, param2:Object) : void
      {
         this._propeties[param1] = param2;
      }
      
      public function delProperty(param1:String) : void
      {
         delete this._propeties[param1];
      }
      
      public function registerObserver(param1:IPlayerObserver) : void
      {
         var _loc2_:String = null;
         this._observers[param1.getName()] = param1;
         for each(_loc2_ in param1.getEventList())
         {
            this.addListener(_loc2_,param1.onPlayerEvent,false,param1.getPriority(),true);
         }
      }
      
      public function removeObserver(param1:String) : void
      {
         var _loc3_:String = null;
         var _loc2_:IPlayerObserver = this.getObserver(param1);
         if(_loc2_ == null)
         {
            return;
         }
         for each(_loc3_ in _loc2_.getEventList())
         {
            this.removeListener(_loc3_,_loc2_.onPlayerEvent);
         }
         _loc2_.dispose();
         delete this._observers[param1];
      }
      
      override public function set visible(param1:Boolean) : void
      {
         var _loc2_:MovableEvent = new MovableEvent(MovableEvent.ON_VISIBLE_CHANGING,{
            "orgValue":super.visible,
            "newValue":param1
         });
         this.dispatchEvent(_loc2_);
         if(_loc2_.canceled)
         {
            return;
         }
         var _loc3_:MovableEvent = new MovableEvent(MovableEvent.ON_VISIBLE_CHANGED,{
            "orgValue":super.visible,
            "newValue":param1
         });
         super.visible = param1;
         this.dispatchEvent(_loc3_);
      }
      
      public function setBodyVisible(param1:Boolean) : void
      {
         super.visible = param1;
      }
      
      final public function getObserver(param1:String) : IPlayerObserver
      {
         if(this._observers[param1] == null || this._observers[param1] == undefined)
         {
            return null;
         }
         return this._observers[param1];
      }
      
      final public function set avatarOffset(param1:Point) : void
      {
         this._avatarOffset = param1;
      }
      
      final public function get avatarOffset() : Point
      {
         return this._avatarOffset;
      }
      
      final public function get currentX() : int
      {
         return this.targetSymbol.x + this._avatarOffset.x;
      }
      
      final public function get currentY() : int
      {
         return this.targetSymbol.y + this._avatarOffset.y;
      }
      
      public function get targetSymbol() : Sprite
      {
         return this;
      }
      
      override public function get x() : Number
      {
         if(this._isDisposed)
         {
            return super.x;
         }
         return this._moveController.x;
      }
      
      override public function set x(param1:Number) : void
      {
         if(this._isDisposed || !this.movability)
         {
            return;
         }
         this._moveController.x = param1;
         super.x = param1;
      }
      
      override public function get y() : Number
      {
         if(this._moveController == null)
         {
            return super.y;
         }
         return this._moveController.y;
      }
      
      override public function set y(param1:Number) : void
      {
         if(this._isDisposed || !this.movability)
         {
            return;
         }
         this._moveController.y = param1;
         super.y = param1;
      }
      
      public function get destX() : int
      {
         if(this._isDisposed)
         {
            return -1;
         }
         return this._moveController.destX;
      }
      
      public function get destY() : int
      {
         if(this._isDisposed)
         {
            return -1;
         }
         return this._moveController.destY;
      }
      
      public function get nextX() : int
      {
         if(this._isDisposed)
         {
            return -1;
         }
         return this._moveController.nextX;
      }
      
      public function get nextY() : int
      {
         if(this._isDisposed)
         {
            return -1;
         }
         return this._moveController.nextY;
      }
      
      public function set walkSpeed(param1:int) : void
      {
         if(this._isDisposed)
         {
            return;
         }
         this._moveController.walkSpeed = param1;
      }
      
      public function get walkSpeed() : int
      {
         if(this._isDisposed)
         {
            return 0;
         }
         return this._moveController.walkSpeed;
      }
      
      public function set walkSpeedScale(param1:Number) : void
      {
         if(this._isDisposed)
         {
            return;
         }
         this._moveController.walkSpeedScale = param1;
      }
      
      public function get walkSpeedScale() : Number
      {
         if(this._isDisposed)
         {
            return 1;
         }
         return this._moveController.walkSpeedScale;
      }
      
      public function get direction() : int
      {
         if(this._isDisposed)
         {
            return -1;
         }
         return this._moveController.direction;
      }
      
      public function get isFreelyMove() : Boolean
      {
         if(this._isDisposed)
         {
            return false;
         }
         return this._moveController.isFreelyMove;
      }
      
      public function set isFreelyMove(param1:Boolean) : void
      {
         if(this._isDisposed)
         {
            return;
         }
         this._moveController.isFreelyMove = param1;
      }
      
      public function get movability() : Boolean
      {
         if(this._isDisposed)
         {
            return false;
         }
         return this._moveController.movability;
      }
      
      public function set movability(param1:Boolean) : void
      {
         if(this._isDisposed)
         {
            return;
         }
         this._moveController.movability = true;
      }
      
      public function set moveEase(param1:Function) : void
      {
         if(this._isDisposed)
         {
            return;
         }
         this._moveController.moveEase = param1;
      }
      
      public function isMoving() : Boolean
      {
         if(this._isDisposed)
         {
            return false;
         }
         return this._moveController.isMoving();
      }
      
      public function jumpTo(param1:int, param2:int) : Object
      {
         if(this._isDisposed)
         {
            return null;
         }
         return this._moveController.jumpTo(param1,param2);
      }
      
      public function moveFreely(param1:int, param2:int) : Object
      {
         if(this._isDisposed)
         {
            return null;
         }
         return this._moveController.moveFreely(param1,param2);
      }
      
      public function moveTo(param1:int, param2:int, param3:int = -1) : Object
      {
         if(this._isDisposed)
         {
            return null;
         }
         return this._moveController.moveTo(param1,param2,param3);
      }
      
      public function followTo(param1:int, param2:int, param3:int) : Object
      {
         if(this._isDisposed)
         {
            return null;
         }
         return this._moveController.followTo(param1,param2,param3);
      }
      
      public function setStrategy(param1:IMovingStrategy) : void
      {
         if(this._isDisposed)
         {
            return;
         }
         this._moveController.setStrategy(param1);
      }
      
      public function stop() : Object
      {
         if(this._isDisposed)
         {
            return null;
         }
         return this._moveController.stop();
      }
      
      public function walkTo(param1:int, param2:int) : Object
      {
         if(this._isDisposed)
         {
            return null;
         }
         return this._moveController.walkTo(param1,param2);
      }
      
      public function get isDisposed() : Boolean
      {
         return this._isDisposed;
      }
      
      protected function addListener(param1:String, param2:Function, param3:Boolean = false, param4:int = 0, param5:Boolean = false) : void
      {
         addEventListener(param1,param2,param3,param4,param5);
      }
      
      protected function removeListener(param1:String, param2:Function, param3:Boolean = false) : void
      {
         removeEventListener(param1,param2,param3);
      }
      
      public function dispose() : void
      {
         var _loc1_:Object = null;
         var _loc2_:IPlayerObserver = null;
         this._isDisposed = true;
         if(this._observers != null)
         {
            for each(_loc2_ in this._observers)
            {
               this.removeObserver(_loc2_.getName());
            }
            this._observers = null;
         }
         for each(_loc1_ in this._propeties)
         {
            if(_loc1_ is IDispose)
            {
               IDispose(_loc1_).dispose();
            }
         }
         this._propeties = null;
         if(this._moveController != null)
         {
            this._moveController.dispose();
            this._moveController = null;
         }
      }
   }
}

