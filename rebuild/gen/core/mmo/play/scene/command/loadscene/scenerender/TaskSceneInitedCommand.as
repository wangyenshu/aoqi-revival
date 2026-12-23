// LATER: decompiled from the live play.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.play.scene.command.loadscene.scenerender
{
   import mmo.play.scene.SceneCommandStep;
   import mmo.play.scene.SceneInfo;
   import mmo.play.scene.SceneManager;
   import mmo.play.scene.SceneManagerEvent;
   import mmo.util.command.SceneSimpleCommand;
   
   public class TaskSceneInitedCommand extends SceneSimpleCommand
   {
      
      private var content:Object;
      
      public function TaskSceneInitedCommand()
      {
         super();
      }
      
      override public function execute(param1:Object) : void
      {
         this.content = param1;
         var _loc2_:SceneInfo = param1["SceneInfo"] as SceneInfo;
         _loc2_.scene.executeCommands(SceneCommandStep.TaskSceneInited,{},this.onExecutedCommand,this);
      }
      
      private function onExecutedCommand(param1:Boolean) : void
      {
         var _loc2_:SceneInfo = this.content["SceneInfo"] as SceneInfo;
         SceneManager.getInstance().dispatchEvent(new SceneManagerEvent(SceneManagerEvent.TASK_SCENE_INITED,{}));
         succeed(this.content);
         this.content = null;
      }
   }
}

