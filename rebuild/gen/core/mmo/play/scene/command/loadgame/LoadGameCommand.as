// LATER: decompiled from the live play.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.play.scene.command.loadgame
{
   import mmo.play.scene.command.loadscene.ClearSceneCommand;
   import mmo.play.scene.command.loadscene.DisposeSceneCommand;
   import mmo.play.scene.command.loadscene.DownloadSceneCommand;
   import mmo.util.command.ISceneCommand;
   import mmo.util.command.SceneMacroCommand;
   
   public class LoadGameCommand extends SceneMacroCommand implements ISceneCommand
   {
      
      public function LoadGameCommand()
      {
         super();
      }
      
      override protected function initializeMacroCommand() : void
      {
         addSubCommand(ClearSceneCommand);
         addParallelSubCommand([JoinGameRoomCommand,DownloadSceneCommand]);
         addSubCommand(DisposeSceneCommand);
         addSubCommand(InitGameDataCommand);
         addSubCommand(InitGameViewCommand);
         addSubCommand(LoadGameSuccCommand);
         super.initializeMacroCommand();
      }
   }
}

