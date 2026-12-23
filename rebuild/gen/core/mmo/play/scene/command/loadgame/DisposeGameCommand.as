// LATER: decompiled from the live play.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.play.scene.command.loadgame
{
   import mmo.common.utils.panel.floatpanel.FloatPanelManager;
   import mmo.common.utils.panel.modaldialog.ModalDialogManager;
   import mmo.loader.layer.HangUpLevel;
   import mmo.loader.layer.LayerManager;
   import mmo.play.scene.SceneManager;
   import mmo.play.scene.SceneManagerEvent;
   import mmo.util.command.ISceneCommand;
   import mmo.util.command.SceneMacroCommand;
   
   public class DisposeGameCommand extends SceneMacroCommand implements ISceneCommand
   {
      
      public function DisposeGameCommand()
      {
         super();
         if(SceneManager.getInstance().loadedGameInfo.joinRoom)
         {
            SceneManager.getInstance().loadedSceneInfo = null;
         }
         SceneManager.getInstance().loadedGameInfo = null;
         LayerManager.switchLayer(LayerManager.BASE_LAYER,HangUpLevel.DESTROY);
         SceneManager.getInstance().dispatchEvent(new SceneManagerEvent(SceneManagerEvent.UNLOAD_GAME));
         ModalDialogManager.getInstance().clearAll();
         FloatPanelManager.getInstance().clearAll();
      }
   }
}

