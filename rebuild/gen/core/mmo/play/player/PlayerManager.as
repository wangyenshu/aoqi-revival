// LATER: decompiled from the live play.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.play.player
{
   import flash.display.Bitmap;
   import flash.display.BitmapData;
   import flash.events.Event;
   import flash.events.EventDispatcher;
   import flash.events.IEventDispatcher;
   import flash.geom.Matrix;
   import flash.geom.Point;
   import mmo.common.shareobject.LocalStore;
   import mmo.common.user.UserInfo;
   import mmo.framework.comm.SocketClient;
   import mmo.framework.comm.SocketClientEvent;
   import mmo.framework.comm.data.UserPoint;
   import mmo.interfaces.ServiceContainer;
   import mmo.interfaces.team.ITeamService;
   import mmo.interfaces.team.TeamInfo;
   import mmo.interfaces.team.TeamMemberInfo;
   import mmo.play.player.dressily.IDressily;
   import mmo.play.player.movable.IMovable;
   import mmo.play.player.sceneplayer.PlayerBase;
   import mmo.play.scene.SceneBase;
   import mmo.play.scene.helper.player.IPlayerGenerator;
   import mmo.socketserver.data.User;
   import mmo.util.quadtree.QuadTree;
   
   public class PlayerManager implements IEventDispatcher
   {
      
      private static var _instance:PlayerManager;
      
      private static const PLAYER_BORN_RANGE:int = 32;
      
      public static const PlayeresVisibleKey:String = "playeresVisibleKey";
      
      private var _currentScene:SceneBase;
      
      private var _playerGenerator:IPlayerGenerator;
      
      private var _myPlayer:PlayerBase;
      
      private var _playerList:Object;
      
      private var _avatarController:PlayerAvaterController;
      
      private var _movementController:PlayerMovementController;
      
      private var _eventDispatcher:EventDispatcher;
      
      private var _quadTree:QuadTree;
      
      private var _isListening:Boolean;
      
      public function PlayerManager()
      {
         super();
         if(_instance != null)
         {
            return;
         }
         this._eventDispatcher = new EventDispatcher();
         this._avatarController = new PlayerAvaterController();
         this._movementController = new PlayerMovementController();
         this._playerList = {};
         this._isListening = true;
      }
      
      public static function getInstance() : PlayerManager
      {
         if(_instance == null)
         {
            _instance = new PlayerManager();
         }
         return _instance;
      }
      
      public function getPlayerBitmap() : Bitmap
      {
         var _loc1_:BitmapData = new BitmapData(this.myPlayer.width * 1.3,this.myPlayer.height + 50,true,0);
         _loc1_.draw(this.myPlayer,new Matrix(1,0,0,1,this.myPlayer.width / 2,this.myPlayer.height));
         return new Bitmap(_loc1_);
      }
      
      public function get movementController() : PlayerMovementController
      {
         return this._movementController;
      }
      
      public function get myPlayer() : PlayerBase
      {
         return this._myPlayer;
      }
      
      public function get playerList() : Object
      {
         return this._playerList;
      }
      
      public function getUserByName(param1:String) : PlayerBase
      {
         return this._playerList[param1];
      }
      
      public function get playeresVisible() : Boolean
      {
         var _loc1_:String = LocalStore.getValue(PlayeresVisibleKey,UserInfo.userName) as String;
         if(_loc1_ == "1" || _loc1_ == null)
         {
            return true;
         }
         return false;
      }
      
      public function set playeresVisible(param1:Boolean) : void
      {
         var _loc2_:String = LocalStore.getValue(PlayeresVisibleKey,UserInfo.userName) as String;
         if((_loc2_ == "1" || _loc2_ == null) && param1)
         {
            return;
         }
         if(_loc2_ == "0" && !param1)
         {
            return;
         }
         LocalStore.setValue(PlayeresVisibleKey,param1 ? "1" : "0",UserInfo.userName);
         if(param1)
         {
            this.showPlayers();
         }
         else
         {
            this.hidePlayers();
         }
      }
      
      public function setPlayersVisibleWithNum(param1:int) : void
      {
         var _loc5_:String = null;
         var _loc6_:User = null;
         var _loc7_:PlayerBase = null;
         var _loc8_:ITeamService = null;
         var _loc9_:TeamInfo = null;
         var _loc10_:String = null;
         var _loc11_:User = null;
         LocalStore.setValue(PlayeresVisibleKey,param1.toString(),UserInfo.userName);
         var _loc2_:Array = SocketClient.instance.activeRoom.getUserList();
         var _loc3_:int = this.getOtherPlayerNum();
         var _loc4_:int = Math.abs(_loc3_ - param1);
         if(_loc4_ == 0)
         {
            return;
         }
         if(_loc3_ > param1)
         {
            for(_loc5_ in this.playerList)
            {
               _loc6_ = SocketClient.instance.activeRoom.getUser(_loc5_);
               _loc7_ = this.playerList[_loc5_] as PlayerBase;
               _loc8_ = ServiceContainer.getService(ITeamService);
               _loc9_ = _loc8_.getMyTeam();
               if(_loc7_ != null && _loc6_ != null && _loc6_.getId() != UserInfo.userId && (_loc9_ == null || _loc9_.members[_loc6_.getName()] == null))
               {
                  this.deletePlayer(_loc7_);
                  _loc4_--;
               }
               if(_loc4_ == 0)
               {
                  return;
               }
            }
         }
         else
         {
            for(_loc10_ in _loc2_)
            {
               _loc11_ = _loc2_[_loc10_] as User;
               _loc8_ = ServiceContainer.getService(ITeamService);
               _loc9_ = _loc8_.getMyTeam();
               if(!(_loc11_ == null || _loc11_.getId() == UserInfo.userId || _loc9_ != null && _loc9_.members[_loc11_.getName()] != null))
               {
                  if(this._playerList[_loc11_.getName()] == null)
                  {
                     this.generatePlayer(_loc11_);
                     _loc4_--;
                     if(_loc4_ == 0)
                     {
                        return;
                     }
                  }
               }
            }
         }
      }
      
      public function initPlayers(param1:SceneBase, param2:Point) : void
      {
         this._currentScene = param1;
         this._playerGenerator = this._currentScene.getPlayerGenerator();
         this._playerList = {};
         this._initPlayers(param2);
         this.setSocketEventListener(true);
      }
      
      private function hidePlayers() : void
      {
         var _loc1_:String = null;
         var _loc2_:User = null;
         var _loc3_:PlayerBase = null;
         var _loc4_:ITeamService = null;
         var _loc5_:TeamInfo = null;
         for(_loc1_ in this.playerList)
         {
            _loc2_ = SocketClient.instance.activeRoom.getUser(_loc1_);
            _loc3_ = this.playerList[_loc1_] as PlayerBase;
            _loc4_ = ServiceContainer.getService(ITeamService);
            _loc5_ = _loc4_.getMyTeam();
            if(_loc3_ != null && _loc2_ != null && _loc2_.getId() != UserInfo.userId && (_loc5_ == null || _loc5_.members[_loc2_.getName()] == null))
            {
               this.deletePlayer(_loc3_);
            }
         }
      }
      
      public function hideTeammate() : void
      {
         var _loc1_:ITeamService = null;
         var _loc2_:TeamMemberInfo = null;
         var _loc3_:User = null;
         var _loc4_:PlayerBase = null;
         if(!this.playeresVisible)
         {
            _loc1_ = ServiceContainer.getService(ITeamService);
            if(_loc1_.getMyTeam() == null)
            {
               return;
            }
            for each(_loc2_ in _loc1_.getMyTeam().members)
            {
               _loc3_ = SocketClient.instance.activeRoom.getUser(_loc2_.userName);
               _loc4_ = this.playerList[_loc2_.userName] as PlayerBase;
               if(_loc4_ != null && _loc3_.getId() != UserInfo.userId)
               {
                  this.deletePlayer(_loc4_);
               }
            }
         }
         this.dispatchEvent(new PlayerManagerEvent(PlayerManagerEvent.HIDE_TEAMMATE,null));
      }
      
      public function showTeammate() : void
      {
         var _loc1_:ITeamService = null;
         var _loc2_:TeamMemberInfo = null;
         var _loc3_:User = null;
         var _loc4_:PlayerBase = null;
         if(!this.playeresVisible)
         {
            _loc1_ = ServiceContainer.getService(ITeamService);
            if(_loc1_.getMyTeam() == null)
            {
               return;
            }
            for each(_loc2_ in _loc1_.getMyTeam().members)
            {
               _loc3_ = SocketClient.instance.activeRoom.getUser(_loc2_.userName);
               _loc4_ = this.playerList[_loc2_.userName] as PlayerBase;
               if(_loc3_ != null && _loc3_.getId() != UserInfo.userId && _loc4_ == null)
               {
                  this.generatePlayer(_loc3_);
               }
            }
         }
         this.dispatchEvent(new PlayerManagerEvent(PlayerManagerEvent.SHOW_TEAMMATE,null));
      }
      
      private function showPlayers() : void
      {
         var _loc2_:String = null;
         var _loc3_:User = null;
         var _loc4_:ITeamService = null;
         var _loc5_:TeamInfo = null;
         var _loc1_:Array = SocketClient.instance.activeRoom.getUserList();
         for(_loc2_ in _loc1_)
         {
            _loc3_ = _loc1_[_loc2_] as User;
            _loc4_ = ServiceContainer.getService(ITeamService);
            _loc5_ = _loc4_.getMyTeam();
            if(!(_loc3_ == null || _loc3_.getId() == UserInfo.userId || _loc5_ != null && _loc5_.members[_loc3_.getName()] != null))
            {
               if(this._playerList[_loc3_.getName()] == null)
               {
                  this.generatePlayer(_loc3_);
               }
            }
         }
      }
      
      private function _initPlayers(param1:Point) : void
      {
         var _loc5_:String = null;
         var _loc6_:User = null;
         var _loc7_:ITeamService = null;
         var _loc8_:TeamInfo = null;
         var _loc9_:Boolean = false;
         SocketClient.instance.setUserInitLocation(param1.x,param1.y);
         this._myPlayer = this._playerGenerator.generatePlayer(SocketClient.instance.myUserName,SocketClient.instance.currentUser,param1.x,param1.y);
         this.registerPlayer(SocketClient.instance.currentUser,this._myPlayer);
         var _loc2_:Array = SocketClient.instance.activeRoom.getUserList();
         var _loc3_:int = this.getOtherPlayerNum();
         var _loc4_:Object = LocalStore.getValue(PlayeresVisibleKey,UserInfo.userName);
         for(_loc5_ in _loc2_)
         {
            _loc6_ = _loc2_[_loc5_] as User;
            _loc7_ = ServiceContainer.getService(ITeamService);
            _loc8_ = _loc7_.getMyTeam();
            _loc9_ = _loc8_ != null && _loc8_.members[_loc6_.getName()] != null;
            if(!(_loc6_.getId() == SocketClient.instance.myUserId || !this.playeresVisible && !_loc9_ && parseInt(String(_loc4_)) <= _loc3_))
            {
               this.generatePlayer(_loc6_);
               _loc3_++;
            }
         }
      }
      
      private function registerPlayer(param1:User, param2:PlayerBase) : void
      {
         var _loc3_:String = param1.getName();
         this._playerList[_loc3_] = param2;
         if(param2 is IDressily)
         {
            this._avatarController.registerDressily(_loc3_,param2 as IDressily);
         }
         if(param2 is IMovable)
         {
            this._movementController.registerMovable(_loc3_,param2 as IMovable);
         }
         param2.isReady = true;
         this.dispatchEvent(new PlayerManagerEvent(PlayerManagerEvent.ENTER_ROOM,_loc3_,param2));
      }
      
      private function getOtherPlayerNum() : int
      {
         var _loc4_:String = null;
         var _loc5_:Boolean = false;
         var _loc1_:ITeamService = ServiceContainer.getService(ITeamService);
         var _loc2_:TeamInfo = _loc1_.getMyTeam();
         var _loc3_:int = 0;
         for(_loc4_ in this._playerList)
         {
            _loc5_ = _loc2_ != null && _loc2_.members[_loc4_] != null;
            if(!(_loc4_ == SocketClient.instance.myUserName || _loc5_))
            {
               _loc3_++;
            }
         }
         return _loc3_;
      }
      
      public function clearPlayers() : void
      {
         var _loc1_:String = null;
         var _loc2_:PlayerBase = null;
         if(this._myPlayer == null)
         {
            return;
         }
         this.setSocketEventListener(false);
         this.dispatchEvent(new PlayerManagerEvent(PlayerManagerEvent.LEAVE_ROOM,this.myPlayer.getName(),this.myPlayer));
         this._avatarController.clear();
         this._movementController.clear();
         this._myPlayer = null;
         for(_loc1_ in this.playerList)
         {
            _loc2_ = this.playerList[_loc1_] as PlayerBase;
            if(_loc2_ != null)
            {
               _loc2_.dispose();
            }
            delete this.playerList[_loc1_];
         }
         this._playerList = {};
         this._currentScene = null;
         this._playerGenerator = null;
      }
      
      public function activate() : void
      {
         if(!this._isListening)
         {
            this._isListening = true;
            this.setSocketEventListener(this._isListening);
         }
      }
      
      public function deactivate() : void
      {
         if(this._isListening)
         {
            this._isListening = false;
            this.setSocketEventListener(this._isListening);
         }
      }
      
      public function addEventListener(param1:String, param2:Function, param3:Boolean = false, param4:int = 0, param5:Boolean = false) : void
      {
         this._eventDispatcher.addEventListener(param1,param2,param3,param4,param5);
      }
      
      public function removeEventListener(param1:String, param2:Function, param3:Boolean = false) : void
      {
         this._eventDispatcher.removeEventListener(param1,param2,param3);
      }
      
      public function dispatchEvent(param1:Event) : Boolean
      {
         return this._eventDispatcher.dispatchEvent(param1);
      }
      
      public function hasEventListener(param1:String) : Boolean
      {
         return this._eventDispatcher.hasEventListener(param1);
      }
      
      public function willTrigger(param1:String) : Boolean
      {
         return this._eventDispatcher.willTrigger(param1);
      }
      
      private function setSocketEventListener(param1:Boolean) : void
      {
         if(param1)
         {
            SocketClient.instance.addEventListener(SocketClientEvent.onInitUserPosition,this.onInitUserPosition);
            SocketClient.instance.addEventListener(SocketClientEvent.onUserLeaveRoom,this.onUserLeaveRoom);
            SocketClient.instance.addEventListener(SocketClientEvent.onCustomCommand,this.onCustomCommand);
         }
         else
         {
            SocketClient.instance.removeEventListener(SocketClientEvent.onInitUserPosition,this.onInitUserPosition);
            SocketClient.instance.removeEventListener(SocketClientEvent.onUserLeaveRoom,this.onUserLeaveRoom);
            SocketClient.instance.removeEventListener(SocketClientEvent.onCustomCommand,this.onCustomCommand);
         }
      }
      
      private function onInitUserPosition(param1:SocketClientEvent) : void
      {
         var _loc2_:User = param1.params.user as User;
         var _loc3_:ITeamService = ServiceContainer.getService(ITeamService);
         var _loc4_:TeamInfo = _loc3_.getMyTeam();
         var _loc5_:int = this.getOtherPlayerNum();
         var _loc6_:Object = LocalStore.getValue(PlayeresVisibleKey,UserInfo.userName);
         var _loc7_:Boolean = _loc4_ != null && _loc4_.members[_loc2_.getName()] != null;
         if(_loc2_.getId() == SocketClient.instance.myUserId || !this.playeresVisible && !_loc7_ && parseInt(String(_loc6_)) <= _loc5_)
         {
            return;
         }
         this.generatePlayer(_loc2_);
      }
      
      private function generatePlayer(param1:User) : void
      {
         var _loc2_:UserPoint = UserPoint.getUserPoint(param1);
         if(_loc2_ == null)
         {
            return;
         }
         if(_loc2_.activeRoom != SocketClient.instance.activeRoom.getName())
         {
            return;
         }
         var _loc3_:PlayerBase = this._playerGenerator.generatePlayer(param1.getName(),param1,_loc2_.x,_loc2_.y);
         this.registerPlayer(param1,_loc3_);
      }
      
      private function onUserLeaveRoom(param1:SocketClientEvent) : void
      {
         var _loc2_:* = param1.params.userName;
         var _loc3_:PlayerBase = this._playerList[_loc2_] as PlayerBase;
         if(_loc3_ == null)
         {
            return;
         }
         this.deletePlayer(_loc3_);
      }
      
      private function deletePlayer(param1:PlayerBase) : void
      {
         this.dispatchEvent(new PlayerManagerEvent(PlayerManagerEvent.LEAVE_ROOM,param1.getName(),param1));
         this._avatarController.removeDressily(param1.getName());
         this._movementController.removeMovable(param1.getName());
         param1.dispose();
         delete this._playerList[param1.getName()];
      }
      
      private function onCustomCommand(param1:SocketClientEvent) : void
      {
         var _loc2_:User = param1.params.sender as User;
         var _loc3_:PlayerBase = this._playerList[_loc2_.getName()] as PlayerBase;
         var _loc4_:Object = param1.params.obj;
         _loc4_.player = _loc3_;
         this._currentScene.onCustomCommand(_loc4_);
      }
   }
}

