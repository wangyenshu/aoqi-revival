// LATER: decompiled from the live play.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.play.player.talkable.command
{
   import mmo.util.command.ISceneCommand;
   import mmo.util.command.SceneMacroCommand;
   
   public class SayingCommand extends SceneMacroCommand implements ISceneCommand
   {
      
      public function SayingCommand()
      {
         super();
      }
      
      override protected function initializeMacroCommand() : void
      {
         addSubCommand(DownloadCommand);
         addSubCommand(ShowUpCommand);
         addSubCommand(TimerCommand);
         addSubCommand(TurnOffCommand);
         super.initializeMacroCommand();
      }
   }
}

