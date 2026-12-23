// LATER: decompiled from the live play.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.play.scene.command.loadgame
{
   import mmo.play.scene.command.loadscene.DownloadSceneCommand;
   import mmo.util.command.ISceneCommand;
   import mmo.util.command.SceneMacroCommand;
   
   public class LoadGameWOJoinRoomCommand extends SceneMacroCommand implements ISceneCommand
   {
      
      public function LoadGameWOJoinRoomCommand()
      {
         super();
      }
      
      override protected function initializeMacroCommand() : void
      {
         addSubCommand(DownloadSceneCommand);
         addSubCommand(InitGameDataCommand);
         addSubCommand(InitGameViewCommand);
         super.initializeMacroCommand();
      }
   }
}

