// LATER: decompiled from the live newactivity/newactivityservice.swf (the 2014 copy is lost), written by tools/gen_module.py.
package mmo.newactivity.data
{
   import mmo.common.helper.ActUtil;
   import mmo.interfaces.newactivity.NewActivityBase;
   import mmo.interfaces.newactivity.NewActivityConfigInfo;
   import mmo.loader.SceneDomain;
   import mmo.newactivity.xml.NewActivityConfigReader;
   
   public class NewActivityData
   {
      
      private var _activityDataMap:Object;
      
      private var _worldActivityMap:Object;
      
      private var _sceneActivityMap:Object;
      
      private var _sceneActivityConfigs:Object;
      
      private var _sceneObjectList:Array;
      
      private var _needArrowSceneObjectInfo:NewActivitySceneObjectInfo;
      
      private var _arraySceneActNames:Array;
      
      private var _releaseActivityDomainCallBack:Function;
      
      private var _isEvicting:Boolean = false;
      
      private const MinDisposableActivityCount:int = 15;
      
      private const DisposeBatchCount:int = 8;
      
      public function NewActivityData(param1:Function = null)
      {
         super();
         this._releaseActivityDomainCallBack = param1;
         this._activityDataMap = {};
         this._worldActivityMap = {};
         this._sceneActivityMap = {};
         this._sceneActivityConfigs = {};
         this._arraySceneActNames = [];
      }
      
      public function get needArrowSceneObjectInfo() : NewActivitySceneObjectInfo
      {
         return this._needArrowSceneObjectInfo;
      }
      
      public function set needArrowSceneObjectInfo(param1:NewActivitySceneObjectInfo) : void
      {
         this._needArrowSceneObjectInfo = param1;
      }
      
      public function setActivityData(param1:String, param2:Object) : void
      {
         if(NewActivityConfigReader.instance.getActivityByName(param1) == null)
         {
            return;
         }
         if(param2 == null)
         {
            throw new Error("传入object为null!");
         }
         this._activityDataMap[param1] = param2;
      }
      
      public function getActivityData(param1:String) : Object
      {
         if(NewActivityConfigReader.instance.getActivityByName(param1) == null)
         {
            return null;
         }
         return this._activityDataMap[param1];
      }
      
      public function getCurrentSceneObjectList(param1:String) : Array
      {
         this._sceneObjectList = NewActivityConfigReader.instance.getSceneObjectListBySceneName(param1);
         return this._sceneObjectList;
      }
      
      public function addAndOnceInitActivyInScene(param1:NewActivityBase, param2:String, param3:String = "default") : void
      {
         if(param1 == null)
         {
            throw new Error(param2 + "活动下载不成功！");
         }
         if(param3 == NewActivityConfigInfo.LifeWorld)
         {
            this._worldActivityMap[param2] = param1;
            param1.initWhenDownLoaded(param2);
         }
         else
         {
            this._sceneActivityMap[param2] = param1;
            this._sceneActivityConfigs[param2] = this.getActivityConfigInfo(param2);
            param1.initWhenDownLoaded(param2);
            this.touchSceneActivity(param2);
         }
         param1.setActivityConfigInfo(this.getActivityConfigInfo(param2));
      }
      
      public function addAndOnceInitActivityInWorld(param1:NewActivityBase, param2:String) : void
      {
         if(param1 == null)
         {
            throw new Error(param2 + "活动下载不成功！");
         }
         if(this._worldActivityMap[param2] != null)
         {
            return;
         }
         this._worldActivityMap[param2] = param1;
         param1.initWhenDownLoaded(param2);
         param1.setActivityConfigInfo(this.getActivityConfigInfo(param2));
      }
      
      private function touchSceneActivity(param1:String) : void
      {
         var _loc2_:int = this._arraySceneActNames.indexOf(param1);
         if(_loc2_ >= 0)
         {
            this._arraySceneActNames.splice(_loc2_,1);
         }
         this._arraySceneActNames.push(param1);
      }
      
      public function disposeEligibleSceneActivities() : void
      {
         var eligible:Array;
         var activityName:String = null;
         var config:NewActivityConfigInfo = null;
         var i:int = 0;
         if(this._isEvicting)
         {
            return;
         }
         eligible = [];
         for each(activityName in this._arraySceneActNames)
         {
            if(this._sceneActivityMap[activityName] != null)
            {
               config = this._sceneActivityConfigs[activityName];
               if(config != null && !SceneDomain.instance.hasShowingForActivity(config.file,config.cls))
               {
                  eligible.push(activityName);
               }
            }
         }
         if(eligible.length < this.MinDisposableActivityCount)
         {
            return;
         }
         this._isEvicting = true;
         try
         {
            i = 0;
            while(i < this.DisposeBatchCount)
            {
               this.disposeSceneActivity(eligible[i]);
               i++;
            }
         }
         finally
         {
            this._isEvicting = false;
         }
      }
      
      private function disposeSceneActivity(param1:String) : void
      {
         var index:int = 0;
         var activityName:String = param1;
         var activity:NewActivityBase = this._sceneActivityMap[activityName];
         if(activity == null)
         {
            return;
         }
         try
         {
            activity.disposeActivity();
         }
         finally
         {
            delete this._sceneActivityMap[activityName];
            delete this._sceneActivityConfigs[activityName];
            delete this._activityDataMap[activityName];
            index = this._arraySceneActNames.indexOf(activityName);
            if(index >= 0)
            {
               this._arraySceneActNames.splice(index,1);
            }
            ActUtil.applyCallback(this._releaseActivityDomainCallBack,[activityName]);
         }
      }
      
      private function getActivityConfigInfo(param1:String) : NewActivityConfigInfo
      {
         return NewActivityConfigReader.instance.getActivityByName(param1);
      }
      
      public function checkHasAcitiyInScene(param1:String, param2:String = "default") : NewActivityBase
      {
         var _loc3_:NewActivityBase = null;
         if(param2 == NewActivityConfigInfo.LifeWorld)
         {
            return this._worldActivityMap[param1];
         }
         _loc3_ = this._sceneActivityMap[param1];
         if(_loc3_ != null)
         {
            this.touchSceneActivity(param1);
         }
         return _loc3_;
      }
      
      public function checkHasActivityInWorld(param1:String) : NewActivityBase
      {
         return this._worldActivityMap[param1];
      }
      
      public function sceneDomainRelease() : void
      {
         this.disposeEligibleSceneActivities();
      }
      
      public function onDisposeScene() : void
      {
         var _loc1_:NewActivityBase = null;
         var _loc2_:NewActivityBase = null;
         var _loc3_:NewActivitySceneObjectInfo = null;
         for each(_loc1_ in this._sceneActivityMap)
         {
            if(_loc1_ != null)
            {
               this.disposeSceneActivity(_loc1_.getActivityName());
            }
            _loc1_ = null;
         }
         for each(_loc2_ in this._worldActivityMap)
         {
            _loc2_.disposeActivity();
         }
         if(this._sceneObjectList != null)
         {
            for each(_loc3_ in this._sceneObjectList)
            {
               _loc3_.disposeSceneObject();
            }
         }
         this._sceneActivityMap = {};
         this._arraySceneActNames = [];
      }
      
      public function sendNotification(param1:String, param2:String, param3:Object = null) : void
      {
         var _loc4_:NewActivityBase = null;
         _loc4_ = this._worldActivityMap[param1];
         if(_loc4_ != null)
         {
            _loc4_.onReceivedNotification(param2,param3);
         }
         _loc4_ = this._sceneActivityMap[param1];
         if(_loc4_ != null)
         {
            _loc4_.onReceivedNotification(param2,param3);
         }
      }
   }
}

