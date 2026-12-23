// LATER: decompiled from the live play.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.play.scene.command.loadscene
{
   import mmo.common.dialog.NewDialog;
   import mmo.common.user.UserInfo;
   import mmo.framework.comm.SocketClient;
   import mmo.framework.comm.SocketClientEvent;
   import mmo.loader.CustomLoader;
   import mmo.loader.error.HttpCollectClientLogService;
   import mmo.play.scene.SceneInfo;
   import mmo.play.scene.SceneManager;
   import mmo.util.command.ISceneCommand;
   import mmo.util.command.SceneSimpleCommand;
   
   public class JoinRoomCommand extends SceneSimpleCommand implements ISceneCommand
   {
      
      private var _content:Object;
      
      public function JoinRoomCommand()
      {
         super();
      }
      
      override public function execute(param1:Object) : void
      {
         this._content = param1;
         var _loc2_:SceneInfo = param1["SceneInfo"] as SceneInfo;
         if(_loc2_.leaveSceneNeedValidate == false)
         {
            this._content["Room"] = _loc2_.serverRoom;
            succeed(this._content);
            this._content = null;
         }
         else
         {
            this.setEventListener(true);
            SocketClient.instance.joinRoom(_loc2_.serverRoom);
         }
      }
      
      private function setEventListener(param1:Boolean) : void
      {
         if(param1 == true)
         {
            SocketClient.instance.addEventListener(SocketClientEvent.onJoinRoom,this.onJoinRoom);
            SocketClient.instance.addEventListener(SocketClientEvent.onJoinRoomError,this.onJoinError);
         }
         else
         {
            SocketClient.instance.removeEventListener(SocketClientEvent.onJoinRoom,this.onJoinRoom);
            SocketClient.instance.removeEventListener(SocketClientEvent.onJoinRoomError,this.onJoinError);
         }
      }
      
      private function onJoinRoom(param1:SocketClientEvent) : void
      {
         var _loc2_:SceneInfo = this._content["SceneInfo"] as SceneInfo;
         if(param1.params.room.getName() != _loc2_.serverRoom)
         {
            return;
         }
         this.setEventListener(false);
         this._content["Room"] = param1.params.room;
         succeed(this._content);
         this._content = null;
      }
      
      private function onJoinError(param1:SocketClientEvent) : void
      {
         var _loc2_:SceneInfo = this._content["SceneInfo"] as SceneInfo;
         this.setEventListener(false);
         fail(this._content);
         var _loc3_:CustomLoader = this._content["Loader"] as CustomLoader;
         if(_loc3_ != null)
         {
            _loc3_.close();
         }
         if(SceneManager.getInstance().loadedSceneInfo == null)
         {
            SceneManager.getInstance().loadDefaultScene();
         }
         else
         {
            NewDialog.showFailMessage("你要去的地方人太多了，请稍后再试");
         }
         HttpCollectClientLogService.collectRoomEnterFail(_loc2_.serverRoom,UserInfo.zoneIndex,UserInfo.serverIP,UserInfo.port);
         this._content = null;
      }
   }
}

