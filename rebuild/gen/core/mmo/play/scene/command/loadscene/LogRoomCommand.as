// LATER: decompiled from the live play.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.play.scene.command.loadscene
{
   import mmo.play.scene.SceneInfo;
   import mmo.play.scene.SceneManager;
   import mmo.util.command.ISceneCommand;
   import mmo.util.command.SceneSimpleCommand;
   
   public class LogRoomCommand extends SceneSimpleCommand implements ISceneCommand
   {
      
      private var scenes:Array = ["cubemansion","sewermaze1","sewermaze2","sewermaze3","archeology"];
      
      public function LogRoomCommand()
      {
         super();
      }
      
      override public function execute(param1:Object) : void
      {
         var _loc2_:SceneInfo = SceneManager.getInstance().loadedSceneInfo;
         if(_loc2_ != null && !_loc2_.isFB && this.scenes.indexOf(_loc2_.sceneName) == -1)
         {
            SceneManager.getInstance().pushPreviousRoomName(_loc2_.sceneName);
         }
         succeed(param1);
      }
   }
}

