// LATER: decompiled from the live library_socketclient.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.framework.comm
{
   import flash.events.Event;
   
   public class SocketClientEvent extends Event
   {
      
      public static const onInitCompleted:* = "onInitCompleted";
      
      public static const onCustomCommand:* = "onCustomCommand";
      
      public static const onUserVariablesUpdate:String = "onUserVariablesUpdate";
      
      public static const onRoomVariablesUpdate:String = "onRoomVariablesUpdate";
      
      public static const onAdminMessage:String = "onAdminMessage";
      
      public static const onExtensionResponse:String = "onExtensionResponse";
      
      public static const onConnectionLost:String = "onConnectionLost";
      
      public static const onRoomListUpdate:String = "onRoomListUpdate";
      
      public static const onJoinRoom:String = "onJoinRoom";
      
      public static const onUserEnterRoom:String = "onUserEnterRoom";
      
      public static const onUserLeaveRoom:String = "onUserLeaveRoom";
      
      public static const onRoomAdded:String = "onRoomAdded";
      
      public static const onCreateRoomError:String = "onCreateRoomError";
      
      public static const onJoinRoomError:String = "onJoinRoomError";
      
      public static const onUserCountChange:String = "onUserCountChange";
      
      public static const onUserAvatarChange:String = "onUserAvatarChange";
      
      public static const onMovingStateChanged:String = "onMovingStateChanged";
      
      public static const onPublicMessage:String = "onPublicMessage";
      
      public static const onInitUserPosition:String = "onInitUserPosition";
      
      public static const onUserJump:String = "onUserJump";
      
      public static const onUserMove:String = "onUserMove";
      
      public static const onGetOfflineMsg:String = "onGetOfflineMsg";
      
      public static const onEmote:String = "onEmote";
      
      public static const onAction:String = "onAction";
      
      public static const onAddFeedback:* = "onAddFeedback";
      
      public static const onSumbitSurvey:* = "onSumbitSurvey";
      
      public static const getStartInfo:* = "getStartInfo";
      
      public static const getOfflineMsg:* = "getOfflineMsg";
      
      public static const onMyMove:* = "onMyMove";
      
      public static const onMyAction:* = "onMyAction";
      
      public static const onSysMsg:* = "onSysMsg";
      
      public static const onNewDialog:String = "onNewDialog";
      
      public static const cmdCreateAndJoinRoom:* = "creatJoinRoom";
      
      public var params:Object;
      
      public function SocketClientEvent(param1:String, param2:Object)
      {
         super(param1);
         this.params = param2;
      }
      
      override public function clone() : Event
      {
         return new SocketClientEvent(this.type,this.params);
      }
      
      override public function toString() : String
      {
         return formatToString("SocketClientEvent","type","bubbles","cancelable","eventPhase","params");
      }
   }
}

