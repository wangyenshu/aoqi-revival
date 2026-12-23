// LATER: decompiled from the live play.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.play.scene.command.loadfb
{
   import mmo.play.scene.command.loadscene.ClearSceneCommand;
   import mmo.play.scene.command.loadscene.DisposeSceneCommand;
   import mmo.play.scene.command.loadscene.InitDataCommand;
   import mmo.play.scene.command.loadscene.InitViewCommand;
   import mmo.play.scene.command.loadscene.LeaveSceneValidateCommand;
   import mmo.play.scene.command.loadscene.LoadSceneSuccCommand;
   import mmo.util.command.ISceneCommand;
   import mmo.util.command.SceneMacroCommand;
   
   public class LoadFBCommand extends SceneMacroCommand implements ISceneCommand
   {
      
      public function LoadFBCommand()
      {
         super();
      }
      
      override protected function initializeMacroCommand() : void
      {
         addSubCommand(LeaveSceneValidateCommand);
         addSubCommand(ClearSceneCommand);
         addParallelSubCommand([JoinFBRoomCommand,DownloadFBCommand]);
         addSubCommand(DisposeSceneCommand);
         addSubCommand(InitDataCommand);
         addSubCommand(InitViewCommand);
         addSubCommand(LoadSceneSuccCommand);
         super.initializeMacroCommand();
      }
   }
}

