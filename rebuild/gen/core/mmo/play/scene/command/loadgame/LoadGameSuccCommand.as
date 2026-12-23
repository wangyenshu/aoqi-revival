// LATER: decompiled from the live play.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.play.scene.command.loadgame
{
   import mmo.play.scene.SceneManager;
   import mmo.play.scene.SceneManagerEvent;
   import mmo.util.command.ISceneCommand;
   import mmo.util.command.SceneSimpleCommand;
   
   public class LoadGameSuccCommand extends SceneSimpleCommand implements ISceneCommand
   {
      
      public function LoadGameSuccCommand()
      {
         super();
      }
      
      override public function execute(param1:Object) : void
      {
         SceneManager.getInstance().dispatchEvent(new SceneManagerEvent(SceneManagerEvent.GAME_INITED));
         succeed(param1);
      }
   }
}

