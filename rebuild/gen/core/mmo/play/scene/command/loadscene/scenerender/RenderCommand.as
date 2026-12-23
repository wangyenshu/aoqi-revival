// LATER: decompiled from the live play.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.play.scene.command.loadscene.scenerender
{
   import mmo.common.ProgressFullSprite;
   import mmo.loader.CustomLoader;
   import mmo.loader.layer.LayerManager;
   import mmo.play.scene.SceneCommandStep;
   import mmo.play.scene.SceneInfo;
   import mmo.play.scene.SceneManager;
   import mmo.play.scene.SceneManagerEvent;
   import mmo.util.command.SceneSimpleCommand;
   
   public class RenderCommand extends SceneSimpleCommand
   {
      
      private var content:Object;
      
      public function RenderCommand()
      {
         super();
      }
      
      override public function execute(param1:Object) : void
      {
         this.content = param1;
         var _loc2_:SceneInfo = param1["SceneInfo"] as SceneInfo;
         LayerManager.getBaseScene().addChild(_loc2_.scene.backGround);
         LayerManager.getBaseScene().addChild(_loc2_.scene.container);
         LayerManager.getBaseScene().addChild(_loc2_.scene.foreGround);
         LayerManager.getBaseScene().addChild(_loc2_.scene.topGround);
         LayerManager.switchLayer(LayerManager.BASE_LAYER);
         _loc2_.scene.handleJoinRoom();
         var _loc3_:CustomLoader = param1["Loader"];
         _loc2_.scene.executeCommands(SceneCommandStep.Render,{"loadingSprite":_loc3_.loadingSprite},this.onExecutedCommand,this);
         _loc2_.scene.executeSceneCommand();
      }
      
      private function onExecutedCommand(param1:Boolean) : void
      {
         var _loc2_:CustomLoader = this.content["Loader"] as CustomLoader;
         _loc2_.close();
         ProgressFullSprite.close();
         SceneManager.getInstance().dispatchEvent(new SceneManagerEvent(SceneManagerEvent.SCENE_RENDER,{}));
         succeed(this.content);
         this.content = null;
      }
   }
}

