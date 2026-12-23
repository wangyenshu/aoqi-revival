// LATER: decompiled from the live play.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.play.scene.command.loadscene
{
   import mmo.util.command.ISceneCommand;
   import mmo.util.command.SceneMacroCommand;
   
   public class LoadSceneCommand extends SceneMacroCommand implements ISceneCommand
   {
      
      public function LoadSceneCommand()
      {
         super();
      }
      
      override protected function initializeMacroCommand() : void
      {
         addSubCommand(LeaveSceneValidateCommand);
         addSubCommand(ClearSceneCommand);
         addParallelSubCommand([JoinRoomCommand,DownloadSceneCommand]);
         addSubCommand(DisposeSceneCommand);
         addSubCommand(InitDataCommand);
         addSubCommand(LogRoomCommand);
         addSubCommand(InitViewCommand);
         addSubCommand(LoadSceneSuccCommand);
         super.initializeMacroCommand();
      }
   }
}

