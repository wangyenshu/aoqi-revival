// LATER: decompiled from the live library_interfaces.swf (the 2014 copy is lost), taken by tools/gen_core.py.
// REVIVAL: patched (tools/data/core-patches.json): the scene scripts of 2014 that extend it (interactext/kingsword, wuyuetian, twopetback …, listed in the 2014 iconfig) are loaded by the scene script service as IInteract: the 2014 base was one (init starts the activity and tells that it has, dispose ends it); the live base no longer is. A script of the login's list (<f>) is not opened at once (revivalFirstExt): their later copies open their panels when started (the purchase promotions of 2016 would all pop up at every login).
package mmo.interfaces.newactivity
{
   import com.adobe.utils.StringUtil;
   import mmo.interfaces.interact.InteractEvent;
   import mmo.interfaces.interact.IInteract;
   import flash.events.EventDispatcher;
   import flash.events.IEventDispatcher;
   import mmo.interfaces.ServiceContainer;
   import mmo.interfaces.survey.ISurvey;
   import mmo.loader.CompactDomain;
   
   public class NewActivityBase extends EventDispatcher implements INewActivity, IInteract
   {
      /** Set by the scene script service for a script of the login's list: it is not opened at once. */
      public var revivalFirstExt:Boolean = false;

      public function init() : void
      {
         if(!this.revivalFirstExt)
         {
            this.initActivity();
         }
         this.dispatchEvent(new InteractEvent(InteractEvent.INITED,null));
      }

      public function dispose() : void
      {
         this.disposeActivity();
      }

      
      private var _actConfigInfo:NewActivityConfigInfo;
      
      private var _activityName:String;
      
      private var _surveyId:int;
      
      public function NewActivityBase(param1:IEventDispatcher = null)
      {
         super(param1);
         this._activityName = "";
      }
      
      public function initWhenDownLoaded(param1:String) : void
      {
         this._activityName = param1;
      }
      
      final public function setActivityConfigInfo(param1:NewActivityConfigInfo) : void
      {
         if(StringUtil.isNullOrEmpty(this._activityName))
         {
            this._activityName = param1.activityName;
         }
         this._surveyId = param1.surveyId;
         this._actConfigInfo = param1;
      }
      
      public function getActivityName() : String
      {
         return this._activityName;
      }
      
      public function initActivity(param1:Object = null) : void
      {
         throw new Error("这个函数必须被重写：initActivity:" + this._activityName);
      }
      
      public function disposeActivity(param1:Object = null) : void
      {
         throw new Error("这个函数必须被重写：disposeActivity:" + this._activityName);
      }
      
      public function addActivityToContainer(param1:*, param2:Object = null, param3:CompactDomain = null) : void
      {
      }
      
      public function setActivityData(param1:Object) : void
      {
         var _loc2_:INewActivityService = ServiceContainer.getService(INewActivityService);
         _loc2_.setActivityData(this._activityName,param1);
      }
      
      public function getActivityData() : Object
      {
         var _loc1_:INewActivityService = ServiceContainer.getService(INewActivityService);
         return _loc1_.getActivityData(this._activityName);
      }
      
      public function onReceivedNotification(param1:String, param2:Object = null) : void
      {
      }
      
      final protected function sendThisActSurvey(param1:Boolean = false) : void
      {
         var _loc2_:ISurvey = null;
         if(param1 && this._surveyId > 0)
         {
            _loc2_ = ServiceContainer.getService(ISurvey);
            _loc2_.sendStatisticsInTwoMin(this._surveyId);
         }
      }
      
      final protected function isLifeWold() : Boolean
      {
         return this._actConfigInfo.life == NewActivityConfigInfo.LifeWorld || this._actConfigInfo.type == "world";
      }
   }
}

