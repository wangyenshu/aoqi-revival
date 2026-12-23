// LATER: decompiled from the live play.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.play.scene.command.loadscene
{
   import mmo.play.scene.Disposer;
   import mmo.play.scene.SceneBase;
   import mmo.play.scene.SceneManager;
   import mmo.play.scene.SceneManagerEvent;
   import mmo.util.command.ISceneCommand;
   import mmo.util.command.SceneSimpleCommand;
   
   public class DisposeSceneCommand extends SceneSimpleCommand implements ISceneCommand
   {
      
      public function DisposeSceneCommand()
      {
         super();
      }
      
      override public function execute(param1:Object) : void
      {
         var _loc2_:SceneBase = null;
         if(SceneManager.getInstance().loadedSceneInfo != null)
         {
            if(SceneManager.getInstance().loadedSceneInfo["scene"] != null)
            {
               _loc2_ = SceneManager.getInstance().loadedSceneInfo["scene"] as SceneBase;
               SceneManager.getInstance().dispatchEvent(new SceneManagerEvent(SceneManagerEvent.UNLOAD_SCENE));
               _loc2_.handleDispose();
               Disposer.instance.dispose(_loc2_.backGround);
               Disposer.instance.dispose(_loc2_.container);
               Disposer.instance.dispose(_loc2_.foreGround);
               Disposer.instance.dispose(_loc2_.topGround);
               Disposer.instance.dispose(_loc2_.res);
               SceneManager.getInstance().loadedSceneInfo.dispose();
               SceneManager.getInstance().dispatchEvent(new SceneManagerEvent(SceneManagerEvent.DISPOSED_SCENE));
            }
         }
         succeed(param1);
      }
   }
}

