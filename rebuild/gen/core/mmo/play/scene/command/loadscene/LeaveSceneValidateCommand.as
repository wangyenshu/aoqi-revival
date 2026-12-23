// LATER: decompiled from the live play.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.play.scene.command.loadscene
{
   import mmo.common.ProgressFullSprite;
   import mmo.play.scene.SceneBase;
   import mmo.play.scene.SceneCommandStep;
   import mmo.play.scene.SceneInfo;
   import mmo.play.scene.SceneManager;
   import mmo.util.command.SceneSimpleCommand;
   
   public class LeaveSceneValidateCommand extends SceneSimpleCommand
   {
      
      public function LeaveSceneValidateCommand()
      {
         super();
      }
      
      override public function execute(param1:Object) : void
      {
         var scene:SceneBase;
         var targetSceneInfo:SceneInfo;
         var content:Object = param1;
         if(SceneManager.getInstance().loadedSceneInfo == null)
         {
            this.succeed(content);
            return;
         }
         scene = SceneManager.getInstance().loadedSceneInfo.scene;
         if(scene == null)
         {
            this.succeed(content);
            return;
         }
         if(!scene.needValidateLeave)
         {
            this.succeed(content);
            return;
         }
         targetSceneInfo = content["SceneInfo"] as SceneInfo;
         scene.executeCommands(SceneCommandStep.LeaveScene,{"targetScene":targetSceneInfo},function(param1:Boolean):void
         {
            if(param1)
            {
               this.succeed(content);
            }
            else
            {
               ProgressFullSprite.close();
               this.fail(content);
            }
         },this);
      }
   }
}

