// LATER: decompiled from the live library_common.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.common.utils.tips.commands
{
   import mmo.util.command.ISceneCommand;
   import mmo.util.command.SceneMacroCommand;
   
   public class ShowLoadFileTipsCommand extends SceneMacroCommand implements ISceneCommand
   {
      
      public function ShowLoadFileTipsCommand()
      {
         super();
      }
      
      override protected function initializeMacroCommand() : void
      {
         addSubCommand(DelayCommand);
         addSubCommand(LoadFileTipsCommand);
         addSubCommand(PopUpTipsCommand);
         super.initializeMacroCommand();
      }
   }
}

