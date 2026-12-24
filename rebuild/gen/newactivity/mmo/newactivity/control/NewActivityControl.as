// LATER: decompiled from the live newactivity/newactivityservice.swf (the 2014 copy is lost), written by tools/gen_module.py.
// REVIVAL: patched (tools/data/module-patches.json): the 2014 ConfigReader has no hasFilterActs (a later switch that held activities back while some were filtered): the activities load as they did in 2014.
package mmo.newactivity.control
{
   import com.adobe.utils.StringUtil;
   import mmo.revival.ConfigCompat;
   import flash.system.ApplicationDomain;
   import mmo.common.aoqi.helper.ClickEffectHelper;
   import mmo.common.dialog.NewDialogWithCallback;
   import mmo.common.helper.ActUtil;
   import mmo.config.ConfigReader;
   import mmo.interfaces.newactivity.NewActivityBase;
   import mmo.interfaces.newactivity.NewActivityConfigInfo;
   import mmo.interfaces.newactivity.NewActivityParamsKey;
   import mmo.loader.CompactDomain;
   import mmo.loader.SceneDomain;
   import mmo.loader.domain.ApplicationDomainGetter;
   import mmo.newactivity.control.command.NewActivityLoadSceneActivityCommand;
   import mmo.newactivity.control.command.NewActivityLoadSceneObjectCommand;
   import mmo.newactivity.data.NewActivityData;
   import mmo.newactivity.data.NewActivitySceneObjectInfo;
   import mmo.newactivity.data.NewActivityType;
   import mmo.newactivity.uitl.NewActivityUtil;
   import mmo.newactivity.versionoverview.VersionOverViewMainPanel;
   import mmo.newactivity.xml.NewActivityConfigReader;
   
   public class NewActivityControl
   {
      
      private static var _instance:NewActivityControl;
      
      private var _model:NewActivityData;
      
      private var _worldDomain:ApplicationDomain;
      
      private var _sceneDomain:ApplicationDomain;
      
      private var _activityDomains:Object;
      
      private var _activityFiles:Object;
      
      private var _isInitVersionOverView:Boolean = false;
      
      public function NewActivityControl()
      {
         super();
         this._model = new NewActivityData(this.releaseActivityDomain);
         this._worldDomain = ApplicationDomainGetter.getTempDomain();
         this._activityDomains = {};
         this._activityFiles = {};
      }
      
      public static function get instance() : NewActivityControl
      {
         if(_instance == null)
         {
            _instance = new NewActivityControl();
         }
         return _instance;
      }
      
      public function get model() : NewActivityData
      {
         return this._model;
      }
      
      public function get worldDomain() : ApplicationDomain
      {
         return this._worldDomain;
      }
      
      public function get sceneDomain() : ApplicationDomain
      {
         return this._sceneDomain;
      }
      
      public function checkHaveSceneEtKey(param1:String) : Boolean
      {
         var _loc2_:NewActivitySceneObjectInfo = NewActivityConfigReader.instance.getSceneObjectInfoByName(param1);
         if(_loc2_ == null)
         {
            return false;
         }
         return true;
      }
      
      public function addArrowByKey(param1:String) : Boolean
      {
         var _loc2_:NewActivitySceneObjectInfo = NewActivityConfigReader.instance.getSceneObjectInfoByName(param1);
         if(_loc2_ == null)
         {
            return false;
         }
         this._model.needArrowSceneObjectInfo = _loc2_;
         NewActivityUtil.loadSceneBySceneName(_loc2_.sceneName);
         if(NewActivityUtil.getCurrentSceneName() == _loc2_.sceneName)
         {
            _loc2_.addArrow();
         }
         return true;
      }
      
      public function loadAndInitNormalActiviy(param1:String, param2:Object = null, param3:Boolean = false) : void
      {
         var downLoadActivity:NewActivityBase;
         var onGetActivity:Function;
         var activityConfigInfo:NewActivityConfigInfo = null;
         var activityName:String = param1;
         var params:Object = param2;
         var silent:Boolean = param3;
         activityConfigInfo = NewActivityConfigReader.instance.getActivityByName(activityName);
         if(activityConfigInfo == null)
         {
            return;
         }
         if(ClickEffectHelper.canHandle(activityConfigInfo.getLink(params)))
         {
            ClickEffectHelper.doAuto(activityConfigInfo.getLink(params));
            return;
         }
         if(NewActivityConfigReader.instance.checkActIsBlocked(activityName))
         {
            NewDialogWithCallback.showFailMessage(NewActivityConfigReader.instance.getBlockDesc(activityName));
            return;
         }
         downLoadActivity = this.getActivity(activityConfigInfo.activityName);
         if(downLoadActivity == null)
         {
            onGetActivity = function(param1:NewActivityBase):void
            {
               addAndOnceInitActivity(param1,activityConfigInfo);
               param1 = getActivity(activityConfigInfo.activityName);
               if(param1 != null)
               {
                  NewActivityUtil.initActivity(activityConfigInfo,param1,params);
                  _model.disposeEligibleSceneActivities();
                  trySendBi(activityConfigInfo.surveyId,params);
               }
            };
            this.downLoadNormalActivity(activityConfigInfo,onGetActivity,silent);
         }
         else
         {
            NewActivityUtil.initActivity(activityConfigInfo,downLoadActivity,params);
            this._model.disposeEligibleSceneActivities();
            this.trySendBi(activityConfigInfo.surveyId,params);
         }
      }
      
      public function loadTabActiviyToContainer(param1:String, param2:*, param3:Object = null, param4:CompactDomain = null, param5:Boolean = false) : void
      {
         var downLoadActivity:NewActivityBase;
         var onGetActivity:Function;
         var activityConfigInfo:NewActivityConfigInfo = null;
         var activityName:String = param1;
         var container:* = param2;
         var params:Object = param3;
         var domain:CompactDomain = param4;
         var silent:Boolean = param5;
         activityConfigInfo = NewActivityConfigReader.instance.getActivityByName(activityName);
         if(activityConfigInfo == null)
         {
            return;
         }
         if(ClickEffectHelper.canHandle(activityConfigInfo.getLink(params)))
         {
            ClickEffectHelper.doAuto(activityConfigInfo.getLink(params));
            return;
         }
         downLoadActivity = this.getActivity(activityConfigInfo.activityName);
         if(downLoadActivity == null)
         {
            onGetActivity = function(param1:NewActivityBase):void
            {
               addAndOnceInitActivity(param1,activityConfigInfo);
               param1 = getActivity(activityConfigInfo.activityName);
               if(param1 != null)
               {
                  param1.addActivityToContainer(container,params,domain);
                  _model.disposeEligibleSceneActivities();
                  trySendBi(activityConfigInfo.surveyId,params);
               }
            };
            this.downLoadNormalActivity(activityConfigInfo,onGetActivity,silent);
         }
         else
         {
            downLoadActivity.addActivityToContainer(container,params,domain);
            this._model.disposeEligibleSceneActivities();
            this.trySendBi(activityConfigInfo.surveyId,params);
         }
      }
      
      private function trySendBi(param1:int, param2:Object = null) : void
      {
         if(ActUtil.interactHelper.isVeryTired())
         {
            return;
         }
         if(param1 <= 0 || !(param2 is String) || String(param2).indexOf(NewActivityParamsKey.SHOW_MAIN_PANEL) < 0)
         {
            return;
         }
         ActUtil.setBi(param1);
      }
      
      public function getActivity(param1:String) : NewActivityBase
      {
         var _loc2_:NewActivityBase = this._model.checkHasAcitiyInScene(param1);
         if(_loc2_ != null)
         {
            return _loc2_;
         }
         return this._model.checkHasActivityInWorld(param1);
      }
      
      public function addAndOnceInitActivity(param1:NewActivityBase, param2:NewActivityConfigInfo) : void
      {
         if(param2.type == NewActivityType.World_Activity)
         {
            this._model.addAndOnceInitActivityInWorld(param1,param2.activityName);
         }
         else
         {
            this._model.addAndOnceInitActivyInScene(param1,param2.activityName,param2.life);
         }
      }
      
      public function onEnterScene() : void
      {
         this.initSceneDomain();
         this.excuteEnterSceneCommand();
      }
      
      public function onLeaveScene() : void
      {
         this._model.onDisposeScene();
         this.disposeSceneDomain();
      }
      
      public function sceneDomainRelease() : void
      {
         if(this._model)
         {
            this._model.sceneDomainRelease();
         }
      }
      
      private function initSceneDomain() : void
      {
         this._sceneDomain = ApplicationDomainGetter.getTempDomain();
      }
      
      private function disposeSceneDomain() : void
      {
         this._sceneDomain = null;
      }
      
      private function getActivityDomain(param1:NewActivityConfigInfo) : ApplicationDomain
      {
         if(param1.type == NewActivityType.World_Activity || param1.life == NewActivityConfigInfo.LifeWorld)
         {
            return this._worldDomain;
         }
         if(this._activityDomains[param1.activityName] == null)
         {
            this._activityDomains[param1.activityName] = ApplicationDomainGetter.getTempDomain();
            this._activityFiles[param1.activityName] = param1.file;
         }
         return this._activityDomains[param1.activityName];
      }
      
      private function releaseActivityDomain(param1:String) : void
      {
         var _loc2_:String = this._activityFiles[param1];
         delete this._activityDomains[param1];
         delete this._activityFiles[param1];
         if(!StringUtil.isNullOrEmpty(_loc2_))
         {
            SceneDomain.instance.releaseActivityDomains(_loc2_);
         }
      }
      
      public function disposeEligibleSceneActivities() : void
      {
         this._model.disposeEligibleSceneActivities();
      }
      
      private function excuteEnterSceneCommand() : void
      {
         var _loc1_:Object = {"control":this};
         new NewActivityLoadSceneActivityCommand().execute(_loc1_);
         new NewActivityLoadSceneObjectCommand().execute(_loc1_);
         this.initActivityOverView();
         if(ConfigCompat.hasFilterActs())
         {
            this.openLoginDefaultActs();
         }
      }
      
      private function openLoginDefaultActs() : void
      {
         ConfigReader.instance.loginDefaultFilterActs.forEach(function(param1:String, param2:int, param3:*):*
         {
            loadAndInitNormalActiviy(param1,NewActivityParamsKey.SHOW_MAIN_PANEL);
         });
      }
      
      private function initActivityOverView() : void
      {
         if(Boolean(ConfigReader.instance.debug) && !this._isInitVersionOverView)
         {
            this._isInitVersionOverView = true;
            new VersionOverViewMainPanel().show(ApplicationDomain.currentDomain);
         }
      }
      
      private function downLoadNormalActivity(param1:NewActivityConfigInfo, param2:Function, param3:Boolean = false) : void
      {
         var domain:ApplicationDomain = null;
         var config:NewActivityConfigInfo = param1;
         var callback:Function = param2;
         var silent:Boolean = param3;
         domain = this.getActivityDomain(config);
         var onLoaded:Function = function(param1:NewActivityBase):void
         {
            if(domain != _worldDomain && _activityDomains[config.activityName] != domain)
            {
               return;
            }
            callback(param1);
         };
         if(!silent)
         {
            NewActivityUtil.downloadResWithLock(config.file,config.cls,domain,onLoaded);
         }
         else
         {
            NewActivityUtil.downloadResWithOutLock(config.file,config.cls,domain,onLoaded);
         }
      }
      
      public function downLoadSceneActivity(param1:NewActivityConfigInfo, param2:Function) : void
      {
         this.downLoadNormalActivity(param1,param2,true);
      }
      
      public function downLoadWorldActivity(param1:String, param2:String, param3:Function) : void
      {
         NewActivityUtil.downloadResWithOutLock(param1,param2,this._worldDomain,param3);
      }
   }
}

