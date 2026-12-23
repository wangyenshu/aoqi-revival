// LATER: decompiled from the live play.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.play.scene.command.loadfb
{
   import mmo.framework.comm.SocketClient;
   import mmo.framework.comm.SocketClientEvent;
   import mmo.play.scene.SceneInfo;
   import mmo.util.command.ISceneCommand;
   import mmo.util.command.SceneSimpleCommand;
   
   public class JoinFBRoomCommand extends SceneSimpleCommand implements ISceneCommand
   {
      
      private var _content:Object;
      
      private var info:SceneInfo;
      
      private var joined:Boolean = false;
      
      public function JoinFBRoomCommand()
      {
         super();
      }
      
      override public function execute(param1:Object) : void
      {
         this._content = param1;
         this.info = param1["SceneInfo"] as SceneInfo;
         if(SocketClient.instance.activeRoom != null && SocketClient.instance.activeRoom.getName() == this.info.serverRoom)
         {
            this.onSucceed();
            return;
         }
         this.createRoom();
      }
      
      private function createRoom() : void
      {
         SocketClient.instance.addEventListener(SocketClientEvent.cmdCreateAndJoinRoom,this.onJoinRoom);
         SocketClient.instance.createAndJoinRoom(this.info.serverRoom);
      }
      
      private function onJoinRoom(param1:SocketClientEvent) : void
      {
         if(!param1.params.res)
         {
            this.createRoom();
            return;
         }
         SocketClient.instance.removeEventListener(SocketClientEvent.cmdCreateAndJoinRoom,this.onJoinRoom);
         this.onSucceed();
      }
      
      private function onSucceed() : void
      {
         this.joined = true;
         SocketClient.instance.removeEventListener(SocketClientEvent.onJoinRoom,this.onJoinRoom);
         super.succeed(this._content);
      }
   }
}

