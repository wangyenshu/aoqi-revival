// LATER: decompiled from the live play.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.play.scene.command.loadgame
{
   import mmo.loader.CustomLoader;
   import mmo.loader.layer.LayerManager;
   import mmo.play.scene.GameInfo;
   import mmo.util.command.ISceneCommand;
   import mmo.util.command.SceneSimpleCommand;
   
   public class InitGameViewCommand extends SceneSimpleCommand implements ISceneCommand
   {
      
      public function InitGameViewCommand()
      {
         super();
      }
      
      override public function execute(param1:Object) : void
      {
         var _loc2_:GameInfo = param1["GameInfo"] as GameInfo;
         LayerManager.switchLayer(LayerManager.FIGHTING_LAYER);
         LayerManager.getFightingScene().addChild(_loc2_.game);
         var _loc3_:CustomLoader = param1["Loader"] as CustomLoader;
         _loc3_.close();
         succeed(param1);
      }
   }
}

