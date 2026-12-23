// LATER: decompiled from the live play.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.play.scene.command.loadscene.scenerender
{
   import mmo.loader.CustomLoader;
   import mmo.play.scene.SceneCommandStep;
   import mmo.play.scene.SceneInfo;
   import mmo.play.scene.SceneManager;
   import mmo.play.scene.SceneManagerEvent;
   import mmo.util.command.SceneSimpleCommand;
   
   public class PreRenderCommand extends SceneSimpleCommand
   {
      
      private var content:Object;
      
      public function PreRenderCommand()
      {
         super();
      }
      
      override public function execute(param1:Object) : void
      {
         this.content = param1;
         SceneManager.getInstance().dispatchEvent(new SceneManagerEvent(SceneManagerEvent.SCENE_PRERENDER,{}));
         var _loc2_:SceneInfo = param1["SceneInfo"] as SceneInfo;
         var _loc3_:CustomLoader = param1["Loader"];
         _loc2_.scene.executeCommands(SceneCommandStep.PreRender,{"loadingSprite":_loc3_.loadingSprite},this.onExecutedCommand,this);
      }
      
      private function onExecutedCommand(param1:Boolean) : void
      {
         var _loc2_:SceneInfo = this.content["SceneInfo"] as SceneInfo;
         succeed(this.content);
         this.content = null;
      }
   }
}

