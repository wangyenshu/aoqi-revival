// LATER: decompiled from the live play.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.play.player.talkable.command
{
   import flash.display.Sprite;
   import mmo.interfaces.ServiceContainer;
   import mmo.interfaces.face.IFaceService;
   import mmo.util.command.ISceneCommand;
   import mmo.util.command.SceneSimpleCommand;
   
   public class GetFaceCommand extends SceneSimpleCommand implements ISceneCommand
   {
      
      private var _content:Object;
      
      public function GetFaceCommand()
      {
         super();
      }
      
      override public function execute(param1:Object) : void
      {
         this._content = param1;
         var _loc2_:int = int(param1["faceId"]);
         var _loc3_:IFaceService = ServiceContainer.instance.getService(IFaceService) as IFaceService;
         _loc3_.getFace(_loc2_,this.onGetFace,this);
      }
      
      override public function cancel() : void
      {
         this._content = null;
         super.cancel();
      }
      
      private function onGetFace(param1:int, param2:Sprite) : void
      {
         if(this._content == null || int(this._content["faceId"]) != param1)
         {
            return;
         }
         this._content["face"] = param2;
         succeed(this._content);
         this._content = null;
      }
   }
}

