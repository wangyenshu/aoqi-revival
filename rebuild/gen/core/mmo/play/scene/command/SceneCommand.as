// LATER: decompiled from the live play.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.play.scene.command
{
   import mmo.util.command.ISceneCommand;
   import mmo.util.command.SceneMacroCommand;
   
   public class SceneCommand extends SceneMacroCommand implements ISceneCommand
   {
      
      public function SceneCommand()
      {
         super();
      }
      
      public function addCommand(param1:*) : void
      {
         addSubCommand(param1);
      }
   }
}

