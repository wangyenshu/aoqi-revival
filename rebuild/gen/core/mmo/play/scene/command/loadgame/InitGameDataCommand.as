// LATER: decompiled from the live play.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.play.scene.command.loadgame
{
   import flash.display.Sprite;
   import mmo.interfaces.ServiceContainer;
   import mmo.interfaces.game.IGameService;
   import mmo.play.scene.DocGameBase;
   import mmo.play.scene.GameInfo;
   import mmo.play.scene.SceneInfo;
   import mmo.play.scene.SceneManager;
   import mmo.util.command.ISceneCommand;
   import mmo.util.command.SceneSimpleCommand;
   
   public class InitGameDataCommand extends SceneSimpleCommand implements ISceneCommand
   {
      
      public function InitGameDataCommand()
      {
         super();
      }
      
      override public function execute(param1:Object) : void
      {
         var _loc2_:Object = param1["LoaderContent"];
         var _loc3_:SceneInfo = param1["SceneInfo"] as SceneInfo;
         var _loc4_:GameInfo = param1["GameInfo"] as GameInfo;
         var _loc5_:IGameService = ServiceContainer.getService(IGameService);
         var _loc6_:Sprite = _loc5_.getGameContainer(_loc3_.sceneName);
         if(_loc6_ == null)
         {
            _loc4_.game = (_loc2_ as DocGameBase).game;
         }
         else
         {
            _loc4_.game = _loc6_;
         }
         if(_loc4_.joinRoom == true)
         {
            SceneManager.getInstance().loadedSceneInfo = _loc3_;
         }
         SceneManager.getInstance().loadedGameInfo = _loc4_;
         succeed(param1);
      }
   }
}

