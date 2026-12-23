// LATER: decompiled from the live play.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.play.ride
{
   import flash.display.Bitmap;
   import flash.display.DisplayObject;
   import flash.display.Sprite;
   import mmo.common.DisplayUtil;
   import mmo.interfaces.avatar.ActionInfo;
   import mmo.interfaces.avatar.ridepet.RidePetActionInfo;
   import mmo.interfaces.callback.FunCallInfo;
   import mmo.interfaces.material.clothes.AvatarInfo;
   import mmo.play.player.PlayerManager;
   import mmo.play.player.dressily.DressilyEvent;
   import mmo.play.player.dressily.action.ActionCodeHelper;
   import mmo.play.player.dressily.mstate.IMovingState;
   import mmo.play.player.dressily.mstate.MovingStateFactory;
   import mmo.play.player.movable.IMoveController;
   import mmo.play.player.movable.MoveController;
   import mmo.play.player.movable.strategy.IMovingStrategy;
   import mmo.play.player.sceneplayer.Player;
   import mmo.play.player.sceneplayer.ScenePlayer;
   import mmo.play.player.sceneplayer.observer.ActionObserver;
   import mmo.play.player.sceneplayer.observer.IPlayerObserver;
   import mmo.play.ride.cache.RidePetResource;
   import mmo.play.ride.display.IRidePet;
   
   public class RidePet extends Sprite implements IRidePet
   {
      
      private var _petResource:RidePetResource;
      
      private var _maxSeats:int;
      
      private var _observers:Object = {};
      
      private var _movingState:IMovingState;
      
      private var _moveController:IMoveController;
      
      private var _actionViewMap:Object = {};
      
      private var _currentAction:String = "ddzr";
      
      private var _currentActionInfo:RidePetActionInfo;
      
      private var _avatarSprite:Sprite;
      
      private var _currentActionView:RidePetActionView;
      
      private var _playerList:Vector.<Player>;
      
      private var _playerCount:int;
      
      private var _playerAvatarSpriteIndexMap:Object = {};
      
      private var _isDisposed:Boolean = false;
      
      private var _owner:Player;
      
      private var _ownerNickNameBitmap:Bitmap;
      
      private var _nickNameBitmap:Bitmap;
      
      private var _selectedSymbolContainer:Bitmap;
      
      public function RidePet(param1:RidePetResource)
      {
         super();
         this._petResource = param1;
         this._petResource.addUseCount();
         this._maxSeats = 1;
         this._playerList = new Vector.<Player>(this._maxSeats);
         this._moveController = new MoveController(this);
         this._avatarSprite = new Sprite();
         this.addChild(this._avatarSprite);
         RidePetManager.instance.addRidePet(this);
         this.registerObserver(new ActionObserver(this));
         this.setMovingState(MovingStateFactory.RIDE,false);
      }
      
      public function get moveController() : IMoveController
      {
         return this._moveController;
      }
      
      public function action(param1:String) : void
      {
         if(this._currentAction == param1)
         {
            return;
         }
         this._currentAction = param1;
         this.doAction(param1);
      }
      
      public function get avatarSprite() : DisplayObject
      {
         return this._avatarSprite;
      }
      
      public function currentAction() : String
      {
         return this._currentAction;
      }
      
      public function getAvatar() : AvatarInfo
      {
         throw new Error("坐骑不支持设置avatar，请通过ridePetId设置");
      }
      
      public function setAvatar(param1:Object) : void
      {
         throw new Error("坐骑不支持设置avatar，请通过ridePetId设置");
      }
      
      public function getMovingState() : IMovingState
      {
         return this._movingState;
      }
      
      public function setMovingState(param1:IMovingState, param2:Boolean = true) : void
      {
         this._movingState = param1;
         if(param2)
         {
            this.doAction(this.defaultAction());
         }
      }
      
      public function get top() : Number
      {
         return 0;
      }
      
      public function setSmoothing() : void
      {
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
         for each(_loc3_ in _loc2_.getEventList())
         {
            this.removeListener(_loc3_,_loc2_.onPlayerEvent);
         }
         _loc2_.dispose();
         delete this._observers[param1];
      }
      
      final public function getObserver(param1:String) : IPlayerObserver
      {
         if(this._observers[param1] == null || this._observers[param1] == undefined)
         {
            return null;
         }
         return this._observers[param1];
      }
      
      protected function addListener(param1:String, param2:Function, param3:Boolean = false, param4:int = 0, param5:Boolean = false) : void
      {
         addEventListener(param1,param2,param3,param4,param5);
      }
      
      protected function removeListener(param1:String, param2:Function, param3:Boolean = false) : void
      {
         removeEventListener(param1,param2,param3);
      }
      
      public function addPlayer(param1:Player) : void
      {
         if(this._playerCount == this._maxSeats)
         {
            throw new Error("已经坐满！");
         }
         var _loc2_:int = 0;
         while(_loc2_ < this._playerList.length)
         {
            if(this._playerList[_loc2_] == null)
            {
               this._playerList[_loc2_] = param1;
               ++this._playerCount;
               break;
            }
            _loc2_++;
         }
         var _loc3_:int = param1.getChildIndex(param1.avatarSprite);
         this._playerAvatarSpriteIndexMap[param1.getName()] = _loc3_;
         if(this._playerCount == 1)
         {
            this._owner = param1;
            this.syncOwnerInfo();
            this._owner.dressily.addEventListener(DressilyEvent.ACTION_BEGIN,this.onActionBegin);
         }
         else
         {
            this.setActionPlayers();
         }
      }
      
      private function onActionBegin(param1:DressilyEvent) : void
      {
         var _loc2_:String = param1.params.action;
         if(_loc2_.indexOf("s") != -1)
         {
            this.action(param1.params.action);
         }
      }
      
      public function removePlayer(param1:Player) : void
      {
         var _loc2_:int = this._playerList.indexOf(param1);
         if(_loc2_ == -1)
         {
            return;
         }
         this._playerList[_loc2_] = null;
         --this._playerCount;
         _loc2_ = int(this._playerAvatarSpriteIndexMap[param1.getName()]);
         param1.addChildAt(param1.avatarSprite,_loc2_);
         this._playerAvatarSpriteIndexMap.remove(param1);
         this.setActionPlayers();
      }
      
      private function setActionPlayers() : void
      {
         if(Boolean(this._currentActionView))
         {
            this._currentActionView.setPlayers(this._playerList);
         }
      }
      
      private function doAction(param1:String, param2:FunCallInfo = null) : void
      {
         this._currentAction = param1;
         if(param1.indexOf("e") != -1)
         {
            param1 = (PlayerManager.getInstance().myPlayer as ScenePlayer).currentAction();
            param1 = param1.substr(0,3) + "r";
         }
         this._currentActionInfo = this._petResource.skinInfo.getActionInfo(param1);
         if(this._currentActionInfo == null)
         {
            return;
         }
         var _loc3_:RidePetActionView = this._actionViewMap[this._currentActionInfo.resourceKey];
         if(_loc3_ == null)
         {
            _loc3_ = new RidePetActionView(this._petResource.getActionResource(this._currentActionInfo.resourceKey));
            this._actionViewMap[this._currentActionInfo.resourceKey] = _loc3_;
         }
         if(Boolean(this._currentActionView) && this._currentActionView.parent != null)
         {
            this._avatarSprite.removeChild(this._currentActionView);
         }
         this._currentActionView = _loc3_;
         this._avatarSprite.addChild(this._currentActionView);
         this.setActionPlayers();
         this._currentActionView.play(this._currentAction,this._currentActionInfo.flipH,param2);
      }
      
      private function syncOwnerInfo() : void
      {
         var _loc1_:String = this._owner.currentAction();
         _loc1_ = _loc1_.substr(0,3);
         _loc1_ = this._movingState.decorateAction(_loc1_);
         this.doAction(_loc1_);
         this._ownerNickNameBitmap = Bitmap(this._owner.nameSprite);
         this._nickNameBitmap = new Bitmap();
         this._nickNameBitmap.name = "nickNameBitmap";
         this._nickNameBitmap.bitmapData = this._ownerNickNameBitmap.bitmapData;
         this._nickNameBitmap.x = -this._nickNameBitmap.width / 2;
         if(this._owner.flipV)
         {
            this._nickNameBitmap.y = 20 + this._nickNameBitmap.height;
            this._nickNameBitmap.scaleY = -1;
         }
         else
         {
            this._nickNameBitmap.y = 10;
         }
         this.addChild(this._nickNameBitmap);
      }
      
      public function update() : void
      {
         if(this._currentActionView == null)
         {
            return;
         }
         this._currentActionView.update();
         if(this._nickNameBitmap.bitmapData != this._ownerNickNameBitmap.bitmapData)
         {
            this._nickNameBitmap.bitmapData = this._ownerNickNameBitmap.bitmapData;
            this._nickNameBitmap.x = -this._nickNameBitmap.width / 2;
         }
         this.tryDoStandRandomAction();
      }
      
      private function defaultAction() : String
      {
         var _loc1_:String = this._currentAction;
         if(_loc1_ == "dance")
         {
            return _loc1_;
         }
         if(_loc1_ == null || _loc1_.length < 3)
         {
            _loc1_ = "ddz";
         }
         else
         {
            _loc1_ = _loc1_.substr(0,3);
         }
         return this._movingState.decorateAction(_loc1_);
      }
      
      private function tryDoStandRandomAction() : void
      {
         if(!ActionCodeHelper.isStanding(this._currentAction))
         {
            return;
         }
         if(!this._petResource.skinInfo.haveStateRandomAction)
         {
            return;
         }
         var _loc1_:String = this._petResource.skinInfo.getStandRandomAction(this._currentActionInfo.flipH);
         if(_loc1_ != null)
         {
            this.doAction(_loc1_,new FunCallInfo(this.onStandRandomActionPlayed));
         }
      }
      
      private function onStandRandomActionPlayed() : void
      {
         if(this._currentActionInfo.flipH)
         {
            this.doAction(ActionInfo.rdzr);
         }
         else
         {
            this.doAction(ActionInfo.ldzr);
         }
      }
      
      final public function addSelfSymbol() : void
      {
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
         return this._moveController.destX;
      }
      
      public function get destY() : int
      {
         return this._moveController.destY;
      }
      
      public function get nextX() : int
      {
         return this._moveController.nextX;
      }
      
      public function get nextY() : int
      {
         return this._moveController.nextY;
      }
      
      public function set walkSpeed(param1:int) : void
      {
         this._moveController.walkSpeed = param1;
      }
      
      public function get walkSpeed() : int
      {
         return this._moveController.walkSpeed;
      }
      
      public function set walkSpeedScale(param1:Number) : void
      {
         this._moveController.walkSpeedScale = param1;
      }
      
      public function get walkSpeedScale() : Number
      {
         return this._moveController.walkSpeedScale;
      }
      
      public function get direction() : int
      {
         return this._moveController.direction;
      }
      
      public function get isFreelyMove() : Boolean
      {
         return this._moveController.isFreelyMove;
      }
      
      public function set isFreelyMove(param1:Boolean) : void
      {
         this._moveController.isFreelyMove = param1;
      }
      
      public function get movability() : Boolean
      {
         return this._moveController.movability;
      }
      
      public function set movability(param1:Boolean) : void
      {
         this._moveController.movability = true;
      }
      
      public function set moveEase(param1:Function) : void
      {
         this._moveController.moveEase = param1;
      }
      
      public function isMoving() : Boolean
      {
         return this._moveController.isMoving();
      }
      
      public function jumpTo(param1:int, param2:int) : Object
      {
         return this._moveController.jumpTo(param1,param2);
      }
      
      public function moveFreely(param1:int, param2:int) : Object
      {
         return this._moveController.moveFreely(param1,param2);
      }
      
      public function moveTo(param1:int, param2:int, param3:int = -1) : Object
      {
         return this._moveController.moveTo(param1,param2,param3);
      }
      
      public function followTo(param1:int, param2:int, param3:int) : Object
      {
         return this._moveController.followTo(param1,param2,param3);
      }
      
      public function setStrategy(param1:IMovingStrategy) : void
      {
         this._moveController.setStrategy(param1);
      }
      
      public function stop() : Object
      {
         return this._moveController.stop();
      }
      
      public function walkTo(param1:int, param2:int) : Object
      {
         return this._moveController.walkTo(param1,param2);
      }
      
      public function dispose() : void
      {
         var _loc1_:Player = null;
         var _loc2_:RidePetActionView = null;
         var _loc3_:int = 0;
         this._isDisposed = true;
         RidePetManager.instance.removieRidePet(this);
         this._owner.dressily.removeEventListener(DressilyEvent.ACTION_BEGIN,this.onActionBegin);
         this._petResource.decUseCount();
         this._petResource = null;
         this._movingState = null;
         this._moveController.dispose();
         this._moveController = null;
         for each(_loc1_ in this._playerList)
         {
            if(_loc1_ != null)
            {
               _loc3_ = int(this._playerAvatarSpriteIndexMap[_loc1_.getName()]);
               _loc1_.addChildAt(_loc1_.avatarSprite,_loc3_);
               _loc1_.flipH = false;
            }
         }
         this._playerList = null;
         this._playerAvatarSpriteIndexMap = null;
         this._currentActionInfo = null;
         this._currentActionView = null;
         for each(_loc2_ in this._actionViewMap)
         {
            _loc2_.dispose();
         }
         this._actionViewMap = null;
         this._nickNameBitmap = null;
         this._owner = null;
         this._ownerNickNameBitmap = null;
         this._selectedSymbolContainer = null;
         DisplayUtil.stopAndRemove(this);
      }
   }
}

