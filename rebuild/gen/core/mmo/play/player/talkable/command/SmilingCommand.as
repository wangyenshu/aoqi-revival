// LATER: decompiled from the live play.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.play.player.talkable.command
{
   import mmo.util.command.ISceneCommand;
   import mmo.util.command.SceneMacroCommand;
   
   public class SmilingCommand extends SceneMacroCommand implements ISceneCommand
   {
      
      public function SmilingCommand()
      {
         super();
      }
      
      override protected function initializeMacroCommand() : void
      {
         addParallelSubCommand([DownloadCommand,GetFaceCommand]);
         addSubCommand(ShowFaceCommand);
         addSubCommand(TimerCommand);
         addSubCommand(TurnOffCommand);
         super.initializeMacroCommand();
      }
   }
}

