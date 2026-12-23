// LATER: decompiled from the live play.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.play.scene.command.loadgame
{
   import mmo.util.command.ISceneCommand;
   import mmo.util.command.SceneMacroCommand;
   
   public class UnloadGameWOJoinRoomCommand extends SceneMacroCommand implements ISceneCommand
   {
      
      public function UnloadGameWOJoinRoomCommand()
      {
         super();
      }
      
      override protected function initializeMacroCommand() : void
      {
         addSubCommand(DisposeGameCommand);
         super.initializeMacroCommand();
      }
   }
}

