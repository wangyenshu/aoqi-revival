// LATER: decompiled from the live newactivity/newactivityservice.swf (the 2014 copy is lost), written by tools/gen_module.py.
// REVIVAL: patched (tools/data/module-patches.json): the 2014 ConfigReader has no hasFilterActs (a later switch that held activities back while some were filtered): the activities load as they did in 2014.
package mmo.newactivity.control.command
{
   import mmo.common.utils.dt.GodMode;
   import mmo.revival.ConfigCompat;
   import mmo.config.ConfigReader;
   import mmo.interfaces.newactivity.NewActivityBase;
   import mmo.interfaces.newactivity.NewActivityConfigInfo;
   import mmo.newactivity.control.NewActivityControl;
   import mmo.newactivity.uitl.NewActivityUtil;
   import mmo.newactivity.xml.NewActivityConfigReader;
   import mmo.play.scene.SceneManager;
   import mmo.util.command.ISceneCommand;
   import mmo.util.command.SceneSimpleCommand;
   
   public class NewActivityLoadSceneActivityCommand extends SceneSimpleCommand implements ISceneCommand
   {
      
      private var _control:NewActivityControl;
      
      private var _isSceneDispose:Boolean = false;
      
      public function NewActivityLoadSceneActivityCommand()
      {
         super();
      }
      
      override public function execute(param1:Object) : void
      {
         param1 = param1;
         this._control = param1["control"];
         if(GodMode.isThat(GodMode.STATE_MASK_WORLD_ACTIVITY))
         {
            return;
         }
         this.downLoadWorldActivity();
         this.downLoadSceneActivity();
      }
      
      private function downLoadWorldActivity() : void
      {
         var _loc2_:NewActivityConfigInfo = null;
         var _loc1_:Array = NewActivityConfigReader.instance.getAllWorldAcivityList();
         for each(_loc2_ in _loc1_)
         {
            if(!(ConfigCompat.hasFilterActs() && ConfigReader.instance.loginDefaultFilterActs.indexOf(_loc2_.activityName) == -1))
            {
               this.loadAndInitWorldActivity(_loc2_);
            }
         }
      }
      
      private function loadAndInitWorldActivity(param1:NewActivityConfigInfo) : void
      {
         var onGetActivity:Function;
         var activityConfigInfo:NewActivityConfigInfo = param1;
         var downLoadActivity:NewActivityBase = this._control.model.checkHasActivityInWorld(activityConfigInfo.activityName);
         if(downLoadActivity == null)
         {
            onGetActivity = function(param1:NewActivityBase):void
            {
               initWorldActivity(true,param1,activityConfigInfo);
            };
            this._control.downLoadWorldActivity(activityConfigInfo.file,activityConfigInfo.cls,onGetActivity);
         }
         else
         {
            this.initWorldActivity(false,downLoadActivity,activityConfigInfo);
         }
      }
      
      private function initWorldActivity(param1:Boolean, param2:NewActivityBase, param3:NewActivityConfigInfo) : void
      {
         if(param1)
         {
            this._control.model.addAndOnceInitActivityInWorld(param2,param3.activityName);
         }
         NewActivityUtil.initActivity(param3,param2);
      }
      
      private function downLoadSceneActivity() : void
      {
         var _loc3_:NewActivityConfigInfo = null;
         var _loc1_:String = this.getCurrentSceneName();
         var _loc2_:Array = NewActivityConfigReader.instance.getAcitivyListBySceneName(_loc1_);
         for each(_loc3_ in _loc2_)
         {
            if(this._isSceneDispose)
            {
               return;
            }
            if(!(ConfigCompat.hasFilterActs() && ConfigReader.instance.loginDefaultFilterActs.indexOf(_loc3_.activityName) == -1))
            {
               this.loadAndInitSceneActiviy(_loc3_);
            }
         }
      }
      
      private function loadAndInitSceneActiviy(param1:NewActivityConfigInfo) : void
      {
         var onGetActivity:Function;
         var activityConfigInfo:NewActivityConfigInfo = param1;
         var downLoadActivy:NewActivityBase = this._control.model.checkHasAcitiyInScene(activityConfigInfo.activityName,activityConfigInfo.life);
         if(downLoadActivy == null)
         {
            onGetActivity = function(param1:NewActivityBase):void
            {
               initSceneActivity(true,param1,activityConfigInfo);
            };
            this._control.downLoadSceneActivity(activityConfigInfo,onGetActivity);
         }
         else
         {
            this.initSceneActivity(false,downLoadActivy,activityConfigInfo);
         }
      }
      
      private function initSceneActivity(param1:Boolean, param2:NewActivityBase, param3:NewActivityConfigInfo) : void
      {
         if(this.checkCanInitActivity(param3.sceneName))
         {
            if(param1)
            {
               this._control.addAndOnceInitActivity(param2,param3);
            }
            NewActivityUtil.initActivity(param3,param2);
            this._control.disposeEligibleSceneActivities();
         }
         else
         {
            this._isSceneDispose = true;
         }
      }
      
      private function checkCanInitActivity(param1:String) : Boolean
      {
         var _loc2_:String = this.getCurrentSceneName();
         if(_loc2_ == null || _loc2_ != param1)
         {
            return false;
         }
         return true;
      }
      
      private function getCurrentSceneName() : String
      {
         return SceneManager.getInstance().loadedSceneInfo.sceneName;
      }
   }
}

