// LATER: decompiled from the live play.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.play.scene.command.loadscene
{
   import mmo.play.scene.command.loadscene.scenerender.PreRenderCommand;
   import mmo.play.scene.command.loadscene.scenerender.RenderCommand;
   import mmo.util.command.SceneMacroCommand;
   
   public class InitViewCommand extends SceneMacroCommand
   {
      
      public function InitViewCommand()
      {
         super();
      }
      
      override protected function initializeMacroCommand() : void
      {
         this.addSubCommand(PreRenderCommand);
         this.addSubCommand(RenderCommand);
      }
   }
}

