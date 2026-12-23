// LATER: decompiled from the live library_socketclient.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.framework.comm
{
   import flash.events.EventDispatcher;
   import flash.utils.ByteArray;
   import mmo.ServerClient;
   import mmo.common.ProgressFullSprite;
   import mmo.common.words.BadWordsFilter;
   import mmo.config.ConfigReader;
   import mmo.framework.comm.data.PositionChangeType;
   import mmo.framework.comm.data.UserPoint;
   import mmo.loader.error.HttpCollectClientLogService;
   import mmo.socketserver.SSEvent;
   import mmo.socketserver.SocketServerClient;
   import mmo.socketserver.data.Room;
   import mmo.socketserver.data.User;
   
   public class SocketClient extends EventDispatcher
   {
      
      private static var _instance:SocketClient;
      
      private var _socketServerClient:SocketServerClient;
      
      private var cmdHandlers:Array;
      
      private var haveSetInitedPoint:Boolean = false;
      
      public function SocketClient()
      {
         super();
         this.initCommands();
      }
      
      public static function get instance() : SocketClient
      {
         if(_instance == null)
         {
            _instance = new SocketClient();
         }
         return _instance;
      }
      
      public function get isGuest() : Boolean
      {
         return this.myUserId < -1;
      }
      
      private function get socketClient() : SocketServerClient
      {
         return this._socketServerClient;
      }
      
      public function get isConnected() : Boolean
      {
         return this.socketClient.isConnected;
      }
      
      public function get myUserId() : int
      {
         return this.socketClient.myUserId;
      }
      
      public function get myUserName() : String
      {
         return this.socketClient.myUserName;
      }
      
      public function get firstLogin() : Boolean
      {
         return ServerClient.instance.lastLoginTime < 0;
      }
      
      public function get lastLoginTime() : Number
      {
         return ServerClient.instance.lastLoginTime;
      }
      
      public function get currentUser() : User
      {
         return this.activeRoom.getUser(this.myUserId);
      }
      
      public function get activeRoomId() : int
      {
         return this.socketClient.activeRoomId;
      }
      
      public function get activeRoom() : Room
      {
         return this.socketClient.getActiveRoom();
      }
      
      public function get zone() : String
      {
         return ServerClient.instance.zone;
      }
      
      private function initCommands() : void
      {
         this.cmdHandlers = [];
         this.cmdHandlers[Commands.customCommand] = this.handleCustomCommand;
         this.cmdHandlers[Commands.cmdPubMsg] = this.handlePublicMsssage;
         this.cmdHandlers[Commands.cmdPhrase] = this.handlePhrase;
         this.cmdHandlers[Commands.cmdEmote] = this.handleEmote;
         this.cmdHandlers[Commands.cmdAction] = this.handleAction;
         this.cmdHandlers[Commands.addFeedback] = this.handleAddFeedback;
         this.cmdHandlers[Commands.submitSurvey] = this.handleSubmitSurvey;
         this.cmdHandlers[Commands.cmdSysMsg] = this.handleSysMsg;
         this.cmdHandlers["ConnectTest"] = this.handleConnectTest;
      }
      
      private function initSocket() : void
      {
         this.socketClient.addEventListener(SSEvent.onConnectionLost,this.onConnectionLost);
         this.socketClient.addEventListener(SSEvent.onAdminMessage,this.onAdminMessage);
         this.socketClient.addEventListener(SSEvent.onPublicMessage,this.onPublicMessage);
         this.socketClient.addEventListener(SSEvent.onRoomListUpdate,this.onRoomListUpdate);
         this.socketClient.addEventListener(SSEvent.onJoinRoom,this.onJoinRoom);
         this.socketClient.addEventListener(SSEvent.onJoinRoomError,this.onJoinRoomError);
         this.socketClient.addEventListener(SSEvent.onUserEnterRoom,this.onUserEnterRoom);
         this.socketClient.addEventListener(SSEvent.onUserLeaveRoom,this.onUserLeaveRoom);
         this.socketClient.addEventListener(SSEvent.onCreateRoomError,this.onCreateRoomError);
         this.socketClient.addEventListener(SSEvent.onRoomVariablesUpdate,this.onRoomVariablesUpdate);
         this.socketClient.addEventListener(SSEvent.onObjectReceived,this.onObjectReceived);
         this.socketClient.addEventListener(SSEvent.onUserVariablesUpdate,this.onUserVariablesUpdate);
         this.socketClient.addEventListener(SSEvent.onExtensionResponse,this.onExtensionResponse);
      }
      
      private function disposeSocket() : void
      {
         this.socketClient.removeEventListener(SSEvent.onConnectionLost,this.onConnectionLost);
         this.socketClient.removeEventListener(SSEvent.onAdminMessage,this.onAdminMessage);
         this.socketClient.removeEventListener(SSEvent.onPublicMessage,this.onPublicMessage);
         this.socketClient.removeEventListener(SSEvent.onRoomListUpdate,this.onRoomListUpdate);
         this.socketClient.removeEventListener(SSEvent.onJoinRoom,this.onJoinRoom);
         this.socketClient.removeEventListener(SSEvent.onJoinRoomError,this.onJoinRoomError);
         this.socketClient.removeEventListener(SSEvent.onUserEnterRoom,this.onUserEnterRoom);
         this.socketClient.removeEventListener(SSEvent.onUserLeaveRoom,this.onUserLeaveRoom);
         this.socketClient.removeEventListener(SSEvent.onCreateRoomError,this.onCreateRoomError);
         this.socketClient.removeEventListener(SSEvent.onRoomVariablesUpdate,this.onRoomVariablesUpdate);
         this.socketClient.removeEventListener(SSEvent.onObjectReceived,this.onObjectReceived);
         this.socketClient.removeEventListener(SSEvent.onUserVariablesUpdate,this.onUserVariablesUpdate);
         this.socketClient.removeEventListener(SSEvent.onExtensionResponse,this.onExtensionResponse);
      }
      
      public function init() : void
      {
         this.resetSocket();
         this.dispatchEvent(new SocketClientEvent(SocketClientEvent.onInitCompleted,null));
      }
      
      public function resetSocket() : void
      {
         var _loc1_:Boolean = false;
         if(this._socketServerClient != null)
         {
            _loc1_ = true;
            this.disposeSocket();
         }
         this._socketServerClient = ServerClient.instance.socketServerClient;
         this.initSocket();
      }
      
      private function onConnectionLost(param1:SSEvent) : void
      {
         var _loc2_:SocketClientEvent = new SocketClientEvent(SocketClientEvent.onConnectionLost,param1.params);
         this.dispatchEvent(_loc2_);
      }
      
      private function onAdminMessage(param1:SSEvent) : void
      {
         var _loc2_:SocketClientEvent = new SocketClientEvent(SocketClientEvent.onAdminMessage,param1.params);
         this.dispatchEvent(_loc2_);
      }
      
      public function hit() : void
      {
         this.socketClient.hit();
      }
      
      private function onPublicMessage(param1:SSEvent) : void
      {
         var _loc2_:String = param1.params.message;
         var _loc3_:int = _loc2_.indexOf("]");
         var _loc4_:String = _loc2_.substring(0,_loc3_ + 1);
         var _loc5_:String = _loc2_.substr(_loc3_ + 1);
         var _loc6_:Function = this.cmdHandlers[_loc4_];
         _loc6_.apply(this,[param1,_loc5_]);
      }
      
      private function onObjectReceived(param1:SSEvent) : void
      {
         var _loc2_:* = param1.params.obj.cmd;
         var _loc3_:Function = this.cmdHandlers[_loc2_];
         _loc3_.apply(this,[param1]);
      }
      
      private function onUserVariablesUpdate(param1:SSEvent) : void
      {
         if(Boolean(param1.params.changedVars["pt"]))
         {
            this.handleUserPosition(param1);
         }
         if(Boolean(param1.params.changedVars["avatar"]))
         {
            this.handleAvatarChange(param1);
         }
         if(Boolean(param1.params.changedVars["ms"]))
         {
            this.handleMovingState(param1);
         }
         this.dispatchEvent(new SocketClientEvent(SocketClientEvent.onUserVariablesUpdate,param1.params));
      }
      
      private function onRoomVariablesUpdate(param1:SSEvent) : void
      {
         var _loc2_:Array = param1.params.changedVars;
         this.dispatchEvent(new SocketClientEvent(SocketClientEvent.onRoomVariablesUpdate,param1.params));
      }
      
      private function onExtensionResponse(param1:SSEvent) : void
      {
         var _loc5_:SocketClientEvent = null;
         var _loc2_:Object = param1.params.dataObj;
         var _loc3_:String = _loc2_._cmd;
         var _loc4_:Function = this.cmdHandlers[_loc3_];
         if(_loc4_ != null)
         {
            _loc4_.apply(this,[param1]);
         }
         else
         {
            _loc5_ = new SocketClientEvent(_loc3_,_loc2_);
            this.dispatchEvent(_loc5_);
         }
      }
      
      public function sendCustomCommand(param1:String, param2:Object = null, param3:int = -1) : void
      {
         if(param2 == null)
         {
            param2 = {};
         }
         param2.customCmd = param1;
         param2.cmd = Commands.customCommand;
         this.socketClient.sendObject(param2,param3);
      }
      
      private function handleCustomCommand(param1:SSEvent) : void
      {
         var _loc2_:SocketClientEvent = new SocketClientEvent(SocketClientEvent.onCustomCommand,param1.params);
         this.dispatchEvent(_loc2_);
      }
      
      public function sendXtMessage(param1:String, param2:String, param3:*, param4:String = "xml", param5:int = -1) : void
      {
         var _loc6_:int = 0;
         if(ExtMap.getExtMap()[param1] == undefined)
         {
            _loc6_ = ExtMap.getExtIdFromCmd(param2);
         }
         else
         {
            _loc6_ = int(ExtMap.getExtMap()[param1]);
         }
         this.socketClient.sendXtMessage(_loc6_,param2,param3,param4,param5);
      }
      
      public function sendXtMsg(param1:int, param2:String, param3:*) : void
      {
         this.socketClient.sendXtMessage(param1,param2,param3);
      }
      
      public function sendXtMessageByte(param1:int, param2:ByteArray, param3:int = -1) : void
      {
         this.socketClient.sendXtMessageByte(param1,param2,param3);
      }
      
      public function sendXtMsgAndCallBack(param1:*, param2:String, param3:Function = null, param4:* = null) : void
      {
         if(param3 != null)
         {
            this.addCallBackAndWait(param2,param3);
         }
         if(param1 is int)
         {
            this.sendXtMsg(param1,param2,param4);
         }
         else if(param1 is String)
         {
            this.sendXtMessage(param1,param2,param4);
         }
      }
      
      private function addCallBackAndWait(param1:String, param2:Function) : *
      {
         var onMsgBack:Function = null;
         var cmd:String = param1;
         var onCallBackFun:Function = param2;
         onMsgBack = function(param1:SocketClientEvent):void
         {
            param1.stopImmediatePropagation();
            ProgressFullSprite.close();
            SocketClient.instance.removeEventListener(cmd,onMsgBack);
            onCallBackFun.apply(null,[param1]);
         };
         ProgressFullSprite.show();
         SocketClient.instance.addEventListener(cmd,onMsgBack);
      }
      
      private function handleAvatarChange(param1:SSEvent) : void
      {
         var _loc2_:User = param1.params.user;
         var _loc3_:Object = param1.params;
         _loc3_.avatar = _loc2_.getVariable("avatar");
         var _loc4_:SocketClientEvent = new SocketClientEvent(SocketClientEvent.onUserAvatarChange,_loc3_);
         this.dispatchEvent(_loc4_);
      }
      
      private function handleMovingState(param1:SSEvent) : void
      {
         var _loc2_:User = param1.params.user;
         var _loc3_:Object = param1.params;
         _loc3_.ms = _loc2_.getVariable("ms");
         var _loc4_:SocketClientEvent = new SocketClientEvent(SocketClientEvent.onMovingStateChanged,_loc3_);
         this.dispatchEvent(_loc4_);
      }
      
      public function sendPublicMessage(param1:String, param2:int = -1) : void
      {
         var _loc3_:* = Commands.cmdPubMsg + param1;
         this.socketClient.sendPublicMessage(_loc3_,param2);
      }
      
      private function handlePublicMsssage(param1:SSEvent, param2:String) : *
      {
         var _loc3_:Object = param1.params;
         if(BadWordsFilter.checkWord(param2))
         {
            _loc3_.message = param2;
         }
         else
         {
            _loc3_.message = "";
         }
         var _loc4_:SocketClientEvent = new SocketClientEvent(SocketClientEvent.onPublicMessage,param1.params);
         this.dispatchEvent(_loc4_);
      }
      
      public function joinRoom(param1:*, param2:String = "", param3:Boolean = false, param4:Boolean = false, param5:Boolean = false, param6:int = -1) : void
      {
         this.socketClient.joinRoom(param1,param2,param3,param4,param5,param6);
      }
      
      public function spectatorjoinRoom(param1:*) : void
      {
         this.socketClient.joinRoom(param1,"",true);
      }
      
      public function leaveRoom(param1:int) : void
      {
         if(!this.socketClient.isConnected)
         {
            return;
         }
         this.clearAction();
         this.clearUserPoint();
         this.socketClient.leaveRoom(param1);
      }
      
      private function onRoomListUpdate(param1:SSEvent) : void
      {
         var _loc2_:SocketClientEvent = new SocketClientEvent(SocketClientEvent.onRoomListUpdate,param1.params);
         this.dispatchEvent(_loc2_);
      }
      
      private function onJoinRoom(param1:SSEvent) : void
      {
         this.haveSetInitedPoint = false;
         var _loc2_:SocketClientEvent = new SocketClientEvent(SocketClientEvent.onJoinRoom,param1.params);
         this.dispatchEvent(_loc2_);
      }
      
      private function onJoinRoomError(param1:SSEvent) : void
      {
         var _loc2_:SocketClientEvent = new SocketClientEvent(SocketClientEvent.onJoinRoomError,param1.params);
         this.dispatchEvent(_loc2_);
      }
      
      private function onUserEnterRoom(param1:SSEvent) : void
      {
         var _loc2_:SocketClientEvent = new SocketClientEvent(SocketClientEvent.onUserEnterRoom,param1.params);
         this.dispatchEvent(_loc2_);
      }
      
      private function onUserLeaveRoom(param1:SSEvent) : void
      {
         var _loc2_:SocketClientEvent = new SocketClientEvent(SocketClientEvent.onUserLeaveRoom,param1.params);
         this.dispatchEvent(_loc2_);
      }
      
      private function onUserCountChange(param1:SSEvent) : void
      {
         var _loc2_:SocketClientEvent = new SocketClientEvent(SocketClientEvent.onUserCountChange,param1.params);
         this.dispatchEvent(_loc2_);
      }
      
      private function onRoomAdded(param1:SSEvent) : void
      {
         var _loc2_:SocketClientEvent = new SocketClientEvent(SocketClientEvent.onRoomAdded,param1.params);
         this.dispatchEvent(_loc2_);
      }
      
      private function onCreateRoomError(param1:SSEvent) : void
      {
         var _loc2_:SocketClientEvent = new SocketClientEvent(SocketClientEvent.onCreateRoomError,param1.params);
         this.dispatchEvent(_loc2_);
      }
      
      public function setUserInitLocation(param1:int, param2:int) : void
      {
         this.haveSetInitedPoint = true;
         this.setUserPoint(param1,param2,PositionChangeType.InitPoint);
      }
      
      public function jump(param1:int, param2:int) : void
      {
         this.setUserPoint(param1,param2,PositionChangeType.JumpPoint);
      }
      
      public function move(param1:int, param2:int, param3:int) : void
      {
         if(!this.setUserPoint(param1,param2,PositionChangeType.MovePoint,param3))
         {
            return;
         }
         if(this.currentUser.getVariable("action") != null)
         {
            this.clearAction();
         }
         this.dispatchEvent(new SocketClientEvent(SocketClientEvent.onMyMove,null));
      }
      
      private function setUserPoint(param1:int, param2:int, param3:int = 1, param4:int = 0) : Boolean
      {
         if(!this.haveSetInitedPoint || this.activeRoom == null)
         {
            return false;
         }
         var _loc5_:UserPoint = new UserPoint(param1,param2,param3,param4,this.activeRoom.getName(),this.myUserName);
         var _loc6_:Object = {"pt":_loc5_.toString()};
         this.socketClient.setUserVariables(_loc6_);
         return true;
      }
      
      private function clearUserPoint() : void
      {
         var _loc1_:Object = {
            "ipt":null,
            "x":null,
            "y":null
         };
         this.socketClient.setUserVariables(_loc1_);
      }
      
      private function handleUserPosition(param1:SSEvent) : void
      {
         var _loc2_:User = param1.params.user;
         var _loc3_:Object = param1.params;
         var _loc4_:UserPoint = UserPoint.getUserPoint(_loc2_);
         _loc3_.point = _loc4_;
         var _loc5_:SocketClientEvent = null;
         switch(_loc4_.pointType)
         {
            case PositionChangeType.InitPoint:
               _loc5_ = new SocketClientEvent(SocketClientEvent.onInitUserPosition,_loc3_);
               break;
            case PositionChangeType.MovePoint:
               _loc5_ = new SocketClientEvent(SocketClientEvent.onUserMove,_loc3_);
               break;
            case PositionChangeType.JumpPoint:
               _loc5_ = new SocketClientEvent(SocketClientEvent.onUserJump,_loc3_);
         }
         this.dispatchEvent(_loc5_);
      }
      
      public function sendPhrase(param1:String) : void
      {
         var _loc2_:String = Commands.cmdPhrase + param1;
         this.socketClient.sendPublicMessage(_loc2_);
      }
      
      private function handlePhrase(param1:SSEvent, param2:String) : void
      {
         var _loc3_:Object = param1.params;
         _loc3_.message = param2;
         var _loc4_:SocketClientEvent = new SocketClientEvent(SocketClientEvent.onPublicMessage,_loc3_);
         this.dispatchEvent(_loc4_);
      }
      
      public function sendEmote(param1:String) : *
      {
         var _loc2_:String = Commands.cmdEmote + param1;
         this.socketClient.sendPublicMessage(_loc2_);
      }
      
      private function handleEmote(param1:SSEvent, param2:String) : void
      {
         var _loc3_:Object = param1.params;
         _loc3_.face = param2;
         var _loc4_:SocketClientEvent = new SocketClientEvent(SocketClientEvent.onEmote,_loc3_);
         this.dispatchEvent(_loc4_);
      }
      
      public function sendAction(param1:String) : void
      {
         var _loc2_:String = Commands.cmdAction + param1;
         this.socketClient.sendPublicMessage(_loc2_);
         var _loc3_:Object = {};
         _loc3_.action = param1;
         if(param1.indexOf("throw") == 0)
         {
            _loc3_.action = "ddz";
         }
         this.socketClient.setUserVariables(_loc3_);
         this.dispatchEvent(new SocketClientEvent(SocketClientEvent.onMyAction,_loc3_));
      }
      
      private function clearAction() : void
      {
         var _loc1_:Object = {"action":null};
         this.socketClient.setUserVariables(_loc1_);
      }
      
      private function handleAction(param1:SSEvent, param2:String) : void
      {
         var _loc3_:Object = param1.params;
         _loc3_.action = param2;
         var _loc4_:SocketClientEvent = new SocketClientEvent(SocketClientEvent.onAction,_loc3_);
         this.dispatchEvent(_loc4_);
      }
      
      public function setUserVariables(param1:Object, param2:int = -1, param3:Boolean = false) : void
      {
         var _loc6_:String = null;
         var _loc7_:* = undefined;
         var _loc8_:SSEvent = null;
         var _loc4_:Object = {};
         var _loc5_:User = this.currentUser;
         _loc4_.user = _loc5_;
         _loc4_.changedVars = new Array();
         if(param3)
         {
            for(_loc6_ in param1)
            {
               _loc7_ = param1[_loc6_];
               if(param1[_loc6_] != _loc5_.getVariable(_loc6_))
               {
                  _loc4_.changedVars.push(param1[_loc6_]);
                  _loc4_.changedVars[_loc6_] = true;
               }
            }
         }
         this.socketClient.setUserVariables(param1,param2);
         if(param3)
         {
            _loc8_ = new SSEvent(SSEvent.onUserVariablesUpdate,_loc4_);
            this.socketClient.dispatchEvent(_loc8_);
         }
      }
      
      private function handleSysMsg(param1:SSEvent) : void
      {
         this.dispatchEvent(new SocketClientEvent(SocketClientEvent.onSysMsg,param1.params.dataObj));
      }
      
      public function addFeedback(param1:String, param2:String) : void
      {
         var _loc3_:Object = {};
         _loc3_.content = param1;
         _loc3_.where = param2;
         this.sendXtMessage("SurveyExtension",Commands.addFeedback,_loc3_);
      }
      
      private function handleAddFeedback(param1:SSEvent) : void
      {
         this.dispatchEvent(new SocketClientEvent(SocketClientEvent.onAddFeedback,param1.params));
      }
      
      public function submitSurvey(param1:Array, param2:String) : void
      {
         var _loc3_:Object = {};
         _loc3_.answers = param1;
         _loc3_.surveyName = param2;
         this.sendXtMessage("SurveyExtension",Commands.submitSurvey,_loc3_);
      }
      
      private function handleSubmitSurvey(param1:SSEvent) : void
      {
         this.dispatchEvent(new SocketClientEvent(SocketClientEvent.onSumbitSurvey,param1.params));
      }
      
      public function getStartInfo(param1:String) : void
      {
         if(this.isGuest)
         {
            return;
         }
         var _loc2_:Object = {
            "firstLogin":this.firstLogin,
            "lastLoginTime":this.lastLoginTime,
            "pi":HttpCollectClientLogService.platformId,
            "di":param1
         };
         this.sendXtMessage("UserExtension",Commands.getStartInfo,_loc2_);
      }
      
      public function getOfflineMsg() : void
      {
         if(this.isGuest)
         {
            return;
         }
         var _loc1_:Object = {
            "firstLogin":this.firstLogin,
            "lastLoginTime":this.lastLoginTime
         };
         this.sendXtMessage("UserExtension",Commands.cmdgetOfflineMsg,_loc1_);
      }
      
      public function delOfflineMsg(param1:String) : void
      {
         if(this.isGuest)
         {
            return;
         }
         this.sendXtMessage("UserExtension",Commands.cmddelOfflineMsg,{"ids":param1});
      }
      
      public function isIdle() : Boolean
      {
         return this.socketClient.isIdle(ConfigReader.instance.idleTime);
      }
      
      public function getTime() : void
      {
         this.sendXtMessage("UserExtension",Commands.getTime,{});
      }
      
      public function getOnlineState(param1:String) : void
      {
         var _loc2_:Object = {"un":param1};
         this.sendXtMessage("UserExtension",Commands.getOnlineState,_loc2_);
      }
      
      public function createAndJoinRoom(param1:String) : void
      {
         this.sendXtMessage("UserExtension",SocketClientEvent.cmdCreateAndJoinRoom,{"r":param1});
      }
      
      private function handleConnectTest(param1:SSEvent) : void
      {
         this.sendXtMessage("ConnectTestExtension","ConnectTest",{});
      }
   }
}

