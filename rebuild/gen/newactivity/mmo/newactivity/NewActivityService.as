// LATER: decompiled from the live newactivity/newactivityservice.swf (the 2014 copy is lost), written by tools/gen_module.py.
// REVIVAL: patched (tools/data/module-patches.json): the later scene of 黄金海岸 starts the activity swimmingpool when its bath house or water is clicked; the 2014 configuration has no such activity (it said 该活动已下线) and runs the pool as the scene's own script (interactext/swimmingpool), which answers the same click: such an activity is left to the scene's script.
package mmo.newactivity
{
   import com.adobe.utils.StringUtil;
   import com.fairygui.GComponent;
   import com.fairygui.GObject;
   import flash.events.Event;
   import flash.events.EventDispatcher;
   import flash.events.IEventDispatcher;
   import flash.utils.Dictionary;
   import flash.utils.getQualifiedClassName;
   import mmo.common.EventBinder;
   import mmo.common.ProgressFullSprite;
   import mmo.common.aoqi.component.tab.AQTabContext;
   import mmo.common.aoqi.core.AQGPanel;
   import mmo.common.aoqi.core.AQPanel;
   import mmo.common.aoqi.helper.BasePanelChecker;
   import mmo.common.utils.panel.PanelEvent;
   import mmo.common.utils.panel.floatpanel.FloatPanelManager;
   import mmo.common.utils.panel.modaldialog.ModalDialogManager;
   import mmo.interfaces.InitServiceEvent;
   import mmo.interfaces.newactivity.INewActivitySceneObjectLoadedHandler;
   import mmo.interfaces.newactivity.INewActivityService;
   import mmo.interfaces.newactivity.NewActivityBase;
   import mmo.interfaces.newactivity.NewActivityConfigInfo;
   import mmo.interfaces.scene.SceneNames;
   import mmo.loader.CompactDomain;
   import mmo.loader.SceneDomain;
   import mmo.newactivity.control.NewActivityControl;
   import mmo.newactivity.data.NewActivitySceneObjectInfo;
   import mmo.newactivity.xml.NewActivityConfigReader;
   import mmo.play.dialog.InteractDialogBase;
   import mmo.play.globalfunctions.isTypeOf;
   import mmo.play.scene.SceneInfo;
   import mmo.play.scene.SceneManager;
   import mmo.play.scene.SceneManagerEvent;
   import mmo.util.emulator.DisplayObjectContainerEmulator;
   
   public class NewActivityService extends EventDispatcher implements INewActivityService
   {
      // REVIVAL: activities the 2014 configuration runs as a scene's own script.
      private static const SCENE_SCRIPT_ACTS:Array = ["swimmingpool"];

      
      private var _loadingActInContainerMap:Dictionary = new Dictionary(true);
      
      public function NewActivityService(param1:IEventDispatcher = null)
      {
         super(param1);
      }
      
      public function checkHaveSceneEtKey(param1:String) : Boolean
      {
         return NewActivityControl.instance.checkHaveSceneEtKey(param1);
      }
      
      public function addArrowByKey(param1:String) : Boolean
      {
         return NewActivityControl.instance.addArrowByKey(param1);
      }
      
      public function loadAndInitNormalActivity(param1:String, param2:Object = null, param3:Boolean = false) : void
      {
         // REVIVAL: an activity that later scene code starts by name and that the 2014
         // configuration runs as the scene's own script (黄金海岸's swimmingpool: the 2014 iconfig's
         // interactext/swimmingpool answers the same click): left to that script, not "offline".
         if(SCENE_SCRIPT_ACTS.indexOf(param1) >= 0 && !this.hasActivityConfig(param1))
         {
            return;
         }
         NewActivityControl.instance.loadAndInitNormalActiviy(param1,param2,param3);
      }
      
      public function setActivityData(param1:String, param2:Object) : void
      {
         NewActivityControl.instance.model.setActivityData(param1,param2);
      }
      
      public function getActivityData(param1:String) : Object
      {
         return NewActivityControl.instance.model.getActivityData(param1);
      }
      
      public function getActivity(param1:String) : NewActivityBase
      {
         return NewActivityControl.instance.getActivity(param1);
      }
      
      public function hasActivityConfig(param1:String) : Boolean
      {
         return this.getActivityConfig(param1) != null;
      }
      
      public function getActivityConfig(param1:String) : NewActivityConfigInfo
      {
         var _loc2_:String = null;
         var _loc3_:String = null;
         var _loc4_:NewActivityConfigInfo = null;
         var _loc5_:Array = null;
         try
         {
            _loc2_ = param1;
            _loc3_ = null;
            if(param1.indexOf("@") != -1)
            {
               _loc5_ = param1.split("@");
               _loc2_ = _loc5_[0];
               _loc3_ = _loc5_[1];
            }
            _loc4_ = NewActivityConfigReader.instance.getActivityByName(_loc2_,false);
            if(_loc4_ == null)
            {
               return null;
            }
            if(_loc3_ != null)
            {
               return _loc4_.version == _loc3_ ? _loc4_ : null;
            }
            return _loc4_;
         }
         catch(e:Error)
         {
         }
         return null;
      }
      
      public function setActOnlineState(param1:String, param2:Boolean) : void
      {
         NewActivityConfigReader.instance.setActOnlineState(param1,param2);
      }
      
      public function addSceneObject(param1:String, param2:INewActivitySceneObjectLoadedHandler = null) : void
      {
         var _loc3_:NewActivitySceneObjectInfo = NewActivityConfigReader.instance.getSceneObjectInfoByName(param1);
         if(_loc3_ != null && _loc3_.isExternalCall())
         {
            _loc3_.enabled = true;
            _loc3_.loadAndAddSceneObject(NewActivityControl.instance.sceneDomain,param2);
         }
      }
      
      public function removeSceneObject(param1:String) : void
      {
         var _loc2_:NewActivitySceneObjectInfo = NewActivityConfigReader.instance.getSceneObjectInfoByName(param1);
         if(_loc2_ != null && _loc2_.isExternalCall())
         {
            _loc2_.enabled = false;
            _loc2_.disposeSceneObject();
         }
      }
      
      private function onSceneRender(param1:SceneManagerEvent) : void
      {
         var _loc2_:SceneInfo = SceneManager.getInstance().loadedSceneInfo;
         if(_loc2_.sceneName == SceneNames.SQUARE_COPY)
         {
            return;
         }
         NewActivityControl.instance.onEnterScene();
         NewActivityConfigReader.instance.flushError();
      }
      
      private function onSceneDispose(param1:SceneManagerEvent) : void
      {
         var _loc2_:SceneInfo = SceneManager.getInstance().loadedSceneInfo;
         if(_loc2_.sceneName == SceneNames.SQUARE_COPY)
         {
            return;
         }
         NewActivityControl.instance.onLeaveScene();
      }
      
      private function sceneDomainRelease() : void
      {
         NewActivityControl.instance.sceneDomainRelease();
      }
      
      private function onWindowAdded(param1:PanelEvent) : void
      {
         SceneDomain.instance.trackPanelClass(getQualifiedClassName(param1.params["window"]),true);
      }
      
      private function onWindowRemoved(param1:PanelEvent) : void
      {
         SceneDomain.instance.trackPanelClass(getQualifiedClassName(param1.params["window"]),false);
      }
      
      public function init() : void
      {
         SceneManager.getInstance().addEventListener(SceneManagerEvent.SCENE_RENDER,this.onSceneRender);
         SceneManager.getInstance().addEventListener(SceneManagerEvent.DISPOSED_SCENE,this.onSceneDispose);
         SceneDomain.regReleaseFun(this.sceneDomainRelease);
         SceneDomain.regPanelClosedFun(this.sceneDomainRelease);
         ModalDialogManager.getInstance().addEventListener(PanelEvent.WINDOW_ADDED,this.onWindowAdded);
         ModalDialogManager.getInstance().addEventListener(PanelEvent.WINDOW_REMOVE,this.onWindowRemoved);
         FloatPanelManager.getInstance().addEventListener(PanelEvent.WINDOW_ADDED,this.onWindowAdded);
         FloatPanelManager.getInstance().addEventListener(PanelEvent.WINDOW_REMOVE,this.onWindowRemoved);
         dispatchEvent(new InitServiceEvent(InitServiceEvent.onInited,{}));
      }
      
      public function sendNotification(param1:String, param2:String, param3:Object = null) : void
      {
         NewActivityControl.instance.model.sendNotification(param1,param2,param3);
      }
      
      private function checkIsContainerDisposed(param1:*) : Boolean
      {
         var _loc3_:AQPanel = null;
         var _loc2_:Boolean = false;
         _loc2_ = param1 is GComponent && Boolean(GComponent(param1).isDisposed);
         if(BasePanelChecker.checkBelongToType(param1,AQPanel))
         {
            _loc3_ = BasePanelChecker.findFirstParentBelongToType(param1,AQPanel);
            _loc2_ = Boolean(_loc3_.isDisposed);
         }
         return _loc2_;
      }
      
      public function loadActInContainer(param1:*, param2:String, param3:Object = null, param4:String = null, param5:Boolean = false) : void
      {
         var binder:EventBinder = null;
         var isContainerOnStage:Boolean = false;
         var onAdd2Stage:Function = null;
         var onTheVeryBeginning:Function = null;
         var context:AQTabContext = null;
         var container:* = param1;
         var actName:String = param2;
         var params:Object = param3;
         var matchPanelClsName:String = param4;
         var silent:Boolean = param5;
         onAdd2Stage = function(param1:Event):void
         {
            if(!silent)
            {
               ProgressFullSprite.show(false,actName);
            }
         };
         onTheVeryBeginning = function(param1:PanelEvent):void
         {
            var _loc5_:DisplayObjectContainerEmulator = null;
            var _loc6_:AQGPanel = null;
            var _loc2_:* = param1.params["window"];
            var _loc3_:String = getQualifiedClassName(_loc2_);
            var _loc4_:Boolean = _loc3_.indexOf(actName) != -1;
            if(!StringUtil.isNullOrEmpty(matchPanelClsName))
            {
               _loc4_ = matchPanelClsName == _loc3_;
            }
            if(_loc4_)
            {
               if(!silent)
               {
                  if(_loadingActInContainerMap[container])
                  {
                     delete _loadingActInContainerMap[container];
                  }
                  ProgressFullSprite.close(actName);
               }
               param1.params["needChangeContainer"] = true;
               binder.unBindAll();
               _loc5_ = new DisplayObjectContainerEmulator(container);
               if(BasePanelChecker.checkBelongToType(container,AQGPanel))
               {
                  if(_loc2_ is AQGPanel)
                  {
                     _loc2_.scaleX = _loc2_.scaleY = 1;
                  }
                  else if(_loc2_ is AQPanel || _loc2_ is InteractDialogBase)
                  {
                     _loc6_ = BasePanelChecker.findFirstParentBelongToType(container,AQGPanel);
                     _loc2_.scaleX = 1 / _loc6_.scaleX;
                     _loc2_.scaleY = 1 / _loc6_.scaleY;
                  }
               }
               _loc5_.addChild(_loc2_);
            }
         };
         if(this.checkIsContainerDisposed(container))
         {
            return;
         }
         if(!silent)
         {
            if(this._loadingActInContainerMap[container])
            {
               return;
            }
            this._loadingActInContainerMap[container] = 1;
         }
         binder = new EventBinder(container);
         if(container is GComponent)
         {
            isContainerOnStage = GComponent(container).displayObject.stage != null;
         }
         else
         {
            if(GObject.cast(container) != null)
            {
               throw new Error("loadActInContainer:container(" + GObject.cast(container).name + ") 原本是GComponent,必须传入原始的GComponent类型！");
            }
            isContainerOnStage = container.stage != null;
         }
         if(!isContainerOnStage)
         {
            binder.bind(container,Event.ADDED_TO_STAGE,onAdd2Stage);
         }
         else
         {
            onAdd2Stage(null);
         }
         if(silent && params != null && params.hasOwnProperty("context"))
         {
            if(isTypeOf(params["context"],AQTabContext))
            {
               context = params["context"];
               if(context.exists("__setActLoadingBreakFunc"))
               {
                  context.call("__setActLoadingBreakFunc",function():*
                  {
                     binder.unBindAll();
                  });
               }
            }
         }
         binder.bind(ModalDialogManager.getInstance(),PanelEvent.ADD_THE_VERY_BEGINNING,onTheVeryBeginning);
         this.loadAndInitNormalActivity(actName,params,silent);
      }
      
      public function loadTabActiviyToContainer(param1:*, param2:String, param3:Object = null, param4:CompactDomain = null, param5:Boolean = false) : void
      {
         NewActivityControl.instance.loadTabActiviyToContainer(param2,param1,param3,param4,param5);
      }
      
      public function getCurrentVersion() : String
      {
         return NewActivityConfigReader.instance.getCurrentVersion();
      }
      
      public function checkActivityIsBlocked(param1:String) : Boolean
      {
         return NewActivityConfigReader.instance.checkActIsBlocked(param1);
      }
      
      public function getBlockedActivityDesc(param1:String) : String
      {
         return NewActivityConfigReader.instance.getBlockDesc(param1);
      }
   }
}

