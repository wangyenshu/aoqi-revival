// LATER: decompiled from the live play.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.play.scene.command.loadscene
{
   import mmo.common.utils.panel.floatpanel.FloatPanelManager;
   import mmo.common.utils.panel.modaldialog.ModalDialogManager;
   import mmo.util.command.ISceneCommand;
   import mmo.util.command.SceneSimpleCommand;
   
   public class ClearSceneCommand extends SceneSimpleCommand implements ISceneCommand
   {
      
      public function ClearSceneCommand()
      {
         super();
      }
      
      override public function execute(param1:Object) : void
      {
         ModalDialogManager.getInstance().clearAll();
         FloatPanelManager.getInstance().clearAll();
         succeed(param1);
      }
   }
}

