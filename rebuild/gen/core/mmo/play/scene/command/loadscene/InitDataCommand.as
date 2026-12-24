// LATER: decompiled from the live play.swf (the 2014 copy is lost), taken by tools/gen_core.py.
// REVIVAL: patched (tools/data/core-patches.json): the furniture service of the later houses is asked for only in a house or farm (its module is not on the CDN); a scene whose class throws when it is made (it asks for a later service whose module does not load) fails the load, which the page shows, instead of leaving it half way; in a house or farm the furniture service is fetched first (tryGetService) when it is not yet loaded (going to the farm straight from a scene left it unloaded and stopped the load).
package mmo.play.scene.command.loadscene
{
   import flash.display.Sprite;
   import mmo.revival.Trace;
   import mmo.common.InstanceUtil;
   import mmo.common.dialog.NewDialog;
   import mmo.interfaces.ServiceContainer;
   import mmo.interfaces.house.IHouseFurnitureService;
   import mmo.interfaces.scene.ISceneService;
   import mmo.play.scene.SceneBase;
   import mmo.play.scene.SceneInfo;
   import mmo.play.scene.SceneManager;
   import mmo.util.command.ISceneCommand;
   import mmo.util.command.SceneSimpleCommand;
   
   public class InitDataCommand extends SceneSimpleCommand implements ISceneCommand
   {
      
      public function InitDataCommand()
      {
         super();
      }
      
      override public function execute(param1:Object) : void
      {
         var _loc5_:Class = null;
         var _loc2_:SceneInfo = param1["SceneInfo"] as SceneInfo;
         var _loc3_:ISceneService = ServiceContainer.getService(ISceneService);
         if((_loc2_.inFarm || _loc2_.inHouse) && param1["revivalFurniture"] == null)
         {
            var self:InitDataCommand = this;
            ServiceContainer.tryGetService(IHouseFurnitureService,function(s:*, ... rest):void
            {
               param1["revivalFurniture"] = s;
               self.execute(param1);
            });
            return;
         }
         var _loc4_:IHouseFurnitureService = _loc2_.inFarm || _loc2_.inHouse ? param1["revivalFurniture"] as IHouseFurnitureService : null;
         if(_loc2_.inFarm || _loc2_.inHouse)
         {
            _loc5_ = _loc4_.getSceneClass(_loc2_.sceneName,_loc2_.objExtInfo);
         }
         else
         {
            _loc5_ = _loc3_.getSceneClass(_loc2_.sceneName);
         }
         if(_loc5_ == null)
         {
            NewDialog.showFailMessage("场景【" + _loc2_.sceneName + "】,在没有找到相关配置!");
            fail(param1);
            return;
         }
         var _loc6_:SceneBase = null;
         try
         {
            _loc6_ = new _loc5_() as SceneBase;
         }
         catch(e:Error)
         {
            Trace.log("the scene " + _loc2_.sceneName + " could not be made: " + e.message);
            fail(param1);
            return;
         }
         var _loc7_:Sprite = InstanceUtil.getInstance(_loc2_.sceneResCls,_loc2_.applicationDomain);
         _loc6_.setRes(_loc7_);
         _loc2_.scene = _loc6_;
         SceneManager.getInstance().loadedSceneInfo = _loc2_;
         succeed(param1);
      }
   }
}

