// LATER: decompiled from the live play.swf (the 2014 copy is lost), taken by tools/gen_core.py.
// REVIVAL: patched (tools/data/core-patches.json): the game service (game/gameservice, a later module: the later copies of the mini-games keep their code in it) is fetched first (tryGetService) when it is not loaded yet; getService does not fetch, and the game's load stopped; its init (which makes its list of games) is called once it is fetched (it had not run, and the game's container was null).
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
         if(param1["revivalGameService"] == null)
         {
            var self:InitGameDataCommand = this;
            ServiceContainer.tryGetService(IGameService,function(s:*, ... rest):void
            {
               // its init (the game list GameConfig) had not run when the container handed it over
               if(s != null)
               {
                  try
                  {
                     s.init();
                  }
                  catch(e:Error)
                  {
                  }
               }
               param1["revivalGameService"] = s == null ? false : s;
               self.execute(param1);
            });
            return;
         }
         var _loc5_:IGameService = param1["revivalGameService"] as IGameService;
         var _loc6_:Sprite = _loc5_ == null ? null : _loc5_.getGameContainer(_loc3_.sceneName);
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

