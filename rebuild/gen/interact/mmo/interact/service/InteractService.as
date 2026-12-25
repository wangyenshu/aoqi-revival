// LATER: decompiled from the live interact/interactservice.swf (the 2014 copy is lost), written by tools/gen_module.py.
// REVIVAL: patched (tools/data/module-patches.json): the 2014 ConfigReader has no hasFilterActs (a later switch that held the scene scripts back while activities were filtered): the scripts load as they did in 2014; the live BootLoader's row check is ConfigCompat's (play.swf is not on a module's build path); a scene script whose file is lost, or that stops on an error, is left out instead of holding the scene back; a scene script that does not say it is ready within 8 seconds (one waiting for what the lost 2014 server sent) is left out too, instead of the 60-second timeout's 进入奥奇传说超时 dialog; a script of the login's list that is an activity (NewActivityBase) is told so (revivalFirstExt), so that it does not open its panel at once; a script that is an activity (extends NewActivityBase) and no IInteract is handed to the service through mmo.revival.ActivityInteract (the 2014 base was an IInteract; the live base is not, and later copies declare their own init on it). A script of the login's list that stops for want of a scene (a later copy that puts its object into the scene, where there is none yet at login) is started again with the first scene. A script left out (not ready in 8 seconds, or its init threw) is taken off the list the scene waits for at once, even while other scripts are still queued (it stayed on it, and the scene's ALL_INTERACT_INITED never came), and it is disposed with the scene's others when the scene is left (its listeners and timers piled up with every scene). A script of the scene before whose file came after the player had left it is dropped (it stopped the new scene's scripts with Error #1009).
package mmo.interact.service
{
   import com.adobe.utils.StringUtil;
   import flash.utils.setTimeout;
   import mmo.revival.ConfigCompat;
   import flash.events.EventDispatcher;
   import flash.events.IOErrorEvent;
   import flash.events.ProgressEvent;
   import flash.system.ApplicationDomain;
   import flash.utils.getDefinitionByName;
   import flash.utils.getQualifiedClassName;
   import mmo.revival.ActivityInteract;
   import mmo.common.DateUtil;
   import mmo.common.InstanceUtil;
   import mmo.common.ProgressFullSprite;
   import mmo.common.eventdispatcher.CommonEvent;
   import mmo.common.eventdispatcher.CommonEventDispatcher;
   import mmo.config.ConfigReader;
   import mmo.interact.manager.CommonHandleExtInfo;
   import mmo.interact.manager.InitInteractCommand;
   import mmo.interact.manager.InteractExtInfo;
   import mmo.interfaces.InitServiceEvent;
   import mmo.interfaces.interact.ICacheableInteract;
   import mmo.interfaces.interact.ICommonEventHandler;
   import mmo.interfaces.interact.IInteract;
   import mmo.interfaces.interact.IInteractService;
   import mmo.interfaces.interact.InteractEvent;
   import mmo.loader.common.datastructures.HashMap;
   import mmo.loader.loadingsprite.ILoadingSprite;
   import mmo.loader.scheduler.ResPriority;
   import mmo.loader.scheduler.ResScheduler;
   import mmo.play.scene.SceneCommandStep;
   import mmo.play.scene.SceneInfo;
   import mmo.play.scene.SceneManager;
   import mmo.play.scene.SceneManagerEvent;
   import mmo.play.util.TimeOutKey;
   import mmo.play.util.TimeOutMonitor;
   
   public class InteractService extends EventDispatcher implements IInteractService
   {
      
      private var _sceneExtConfig:Array = [];
      
      private var _firstExtConfig:Array = [];
      
      private var _curSceneExts:Array = [];
      
      private var _isFirstEnterScene:Boolean = true;
      
      private var _cls2CacheData:HashMap = new HashMap(false);
      
      private var _cls2iExtInfo:HashMap = new HashMap();
      
      private var _loadingSprite:ILoadingSprite;
      
      private var _extLength:int;
      
      private var _waitDownloadQuene:Array = [];

      // REVIVAL: the scene scripts left out (not ready in 8 s, or their init threw): disposed with the
      // scene's others when it is left, so that their listeners and timers do not pile up.
      private var _leftOutExts:Array = [];
      
      private var _waitInitQuene:Array = [];
      
      private var _initingInteract:IInteract;
      
      private var _commonEventHandle:HashMap = new HashMap();
      
      private var _totalLenth:int;
      
      private var _currentLen:int;
      
      private var _time:Number;
      
      public function InteractService()
      {
         super();
      }
      
      public function init() : void
      {
         this.initListener();
         this.initConfig();
      }
      
      public function hasLoadSceneExt() : Boolean
      {
         return this._waitDownloadQuene == null || this._waitDownloadQuene.length == this._curSceneExts.length;
      }
      
      public function isFirstEnterScene() : Boolean
      {
         return this._isFirstEnterScene;
      }
      
      private function initConfig() : void
      {
         var _loc1_:Class = getDefinitionByName("mmo.config.DocClass") as Class;
         var _loc2_:XML = new XML(_loc1_["iconfig"]);
         this.parseFirstExtConfig(_loc2_.f.ie);
         this.parseSceneExtConfig(_loc2_.s);
         this.parseCommonEventExtConfig(_loc2_.ce.ie);
         this.dispatchEvent(new InitServiceEvent(InitServiceEvent.onInited,null));
      }
      
      private function parseFirstExtConfig(param1:XMLList) : void
      {
         this._firstExtConfig = this.buildExtConfig(param1);
      }
      
      private function parseSceneExtConfig(param1:XMLList) : void
      {
         var _loc2_:XML = null;
         var _loc3_:String = null;
         var _loc4_:Array = null;
         for each(_loc2_ in param1)
         {
            _loc3_ = _loc2_.@nm;
            _loc4_ = this.buildExtConfig(_loc2_.ie);
            this._sceneExtConfig[_loc3_] = _loc4_;
         }
      }
      
      private function parseCommonEventExtConfig(param1:XMLList) : void
      {
         var _loc2_:XML = null;
         var _loc3_:String = null;
         var _loc4_:CommonHandleExtInfo = null;
         var _loc5_:int = 0;
         for each(_loc2_ in param1)
         {
            if(ConfigCompat.checkXmlIsShow(_loc2_))
            {
               _loc3_ = _loc2_.@on;
               if(Boolean(StringUtil.isNullOrEmpty(_loc3_)) || _loc3_ == "true")
               {
                  _loc4_ = new CommonHandleExtInfo(_loc2_);
                  _loc5_ = 0;
                  while(_loc5_ < _loc4_.evts.length)
                  {
                     this._commonEventHandle.add(_loc4_.evts[_loc5_],_loc4_);
                     this.addCommonEventListener(_loc4_.evts[_loc5_]);
                     _loc5_++;
                  }
               }
            }
         }
      }
      
      private function addCommonEventListener(param1:String) : void
      {
         CommonEventDispatcher.instance.addEventListener(param1,this.onCommonEvent);
      }
      
      private function onCommonEvent(param1:CommonEvent) : void
      {
         var _loc2_:CommonHandleExtInfo = null;
         if(this._commonEventHandle.containsKey(param1.type))
         {
            _loc2_ = this._commonEventHandle.getValue(param1.type);
            this.loadCommonEvent(_loc2_,param1);
         }
      }
      
      private function loadCommonEvent(param1:CommonHandleExtInfo, param2:CommonEvent) : void
      {
         var domain:ApplicationDomain;
         var onGetCommonRes:Function = null;
         var tmpInteract:ICommonEventHandler = null;
         var extInfo:CommonHandleExtInfo = param1;
         var evt:CommonEvent = param2;
         onGetCommonRes = function(param1:ICommonEventHandler):void
         {
            ProgressFullSprite.close();
            var _loc2_:InteractEvent = new InteractEvent(evt.type,evt.params);
            param1.onCommonEvent(_loc2_);
         };
         ProgressFullSprite.show();
         domain = new ApplicationDomain(ApplicationDomain.currentDomain);
         this._cls2iExtInfo.add(extInfo.cls,extInfo);
         if(ApplicationDomain.currentDomain.hasDefinition(extInfo.cls))
         {
            tmpInteract = InstanceUtil.getInstance(extInfo.cls,ApplicationDomain.currentDomain) as ICommonEventHandler;
            onGetCommonRes(tmpInteract);
         }
         ResScheduler.getResource(extInfo.file,onGetCommonRes,extInfo.cls,this.onInteractResError,this.onLoadingInteractRes,ResPriority.HIGHEST,false,domain);
      }
      
      private function buildExtConfig(param1:XMLList) : Array
      {
         var _loc3_:XML = null;
         var _loc4_:String = null;
         var _loc5_:InteractExtInfo = null;
         var _loc2_:Array = [];
         for each(_loc3_ in param1)
         {
            if(ConfigCompat.checkXmlIsShow(_loc3_))
            {
               _loc4_ = _loc3_.@on;
               if(Boolean(StringUtil.isNullOrEmpty(_loc4_)) || _loc4_ == "true")
               {
                  _loc5_ = new InteractExtInfo(_loc3_);
                  _loc2_.push(_loc5_);
               }
            }
         }
         return _loc2_;
      }
      
      public function initInteract(param1:ILoadingSprite) : void
      {
         this._cls2iExtInfo.clear();
         var _loc2_:String = SceneManager.getInstance().loadedSceneInfo.sceneName;
         var _loc3_:Array = this._sceneExtConfig[_loc2_];
         if(this._isFirstEnterScene)
         {
            this._isFirstEnterScene = false;
            if(_loc3_ != null && _loc3_.length != 0)
            {
               _loc3_ = _loc3_.concat(this._firstExtConfig);
            }
            else
            {
               _loc3_ = this._firstExtConfig;
            }
         }
         this._extLength = _loc3_.length;
         this._waitDownloadQuene = _loc3_.concat();
         this._curSceneExts = [];
         if(!ConfigCompat.hasFilterActs())
         {
            this.startDownLoad();
         }
      }
      
      private function startDownLoad() : void
      {
         var _loc1_:InteractExtInfo = null;
         var _loc2_:ApplicationDomain = null;
         var _loc3_:IInteract = null;
         for each(_loc1_ in this._waitDownloadQuene)
         {
            _loc2_ = new ApplicationDomain(ApplicationDomain.currentDomain);
            this._cls2iExtInfo.add(_loc1_.cls,_loc1_);
            if(ApplicationDomain.currentDomain.hasDefinition(_loc1_.cls))
            {
               _loc3_ = ActivityInteract.wrap(InstanceUtil.getInstance(_loc1_.cls,ApplicationDomain.currentDomain));
               this.onGetInteractRes(_loc3_);
            }
            else
            {
               ResScheduler.getResource(_loc1_.file,this.onGetInteractRes,_loc1_.cls,this.onInteractResError,this.onLoadingInteractRes,ResPriority.HIGHEST,false,_loc2_);
            }
         }
      }
      
      private function loadAndInitFirstExt() : void
      {
         var ie:InteractExtInfo = null;
         var onGetFirstExtError:Function = null;
         var domain:ApplicationDomain = null;
         onGetFirstExtError = function(param1:IOErrorEvent):void
         {
            throw new Error("全局interact下载报错" + param1.toString());
         };
         var sceneExts:Array = this._firstExtConfig;
         this._totalLenth = sceneExts.length;
         this._currentLen = 0;
         this._time = DateUtil.getServerTimeInMS();
         for each(ie in sceneExts)
         {
            domain = new ApplicationDomain(ApplicationDomain.currentDomain);
            this._cls2iExtInfo.add(ie.cls,ie);
            ResScheduler.getResource(ie.file,this.onGetFirstExt,ie.cls,onGetFirstExtError,null,ResPriority.NORMAL,false,domain);
         }
      }
      
      private function onGetFirstExt(script:*) : void
      {
         var param1:IInteract = ActivityInteract.wrap(script);
         if(param1 != null)
         {
            param1.init();
         }
         ++this._currentLen;
         if(this._currentLen >= this._totalLenth)
         {
            this.dispatchEvent(new InteractEvent(InteractEvent.All_FIRST_SCENE_EXT_INITED));
         }
      }
      
      private function onGetInteractRes(script:*) : void
      {
         var param1:IInteract = ActivityInteract.wrap(script);
         if(param1 == null)
         {
            return;
         }
         // REVIVAL: a script of the scene before, whose file came after the player had left it, is
         // not this scene's (its class is not in this scene's list): dropped. It stopped
         // initNextInteract (Error #1009) and held this scene's own scripts back.
         if(this._cls2iExtInfo.getValue(getQualifiedClassName(param1 is ActivityInteract ? ActivityInteract(param1).activity : param1).replace("::",".")) == null)
         {
            trace("scene script " + getQualifiedClassName(script) + ": of the scene before; dropped");
            return;
         }
         this._waitInitQuene.push(param1);
         if(this._initingInteract == null)
         {
            this.initNextInteract();
         }
      }
      
      // REVIVAL: a scene script still not ready after 8 seconds is left out (the scene goes on).
      private function watchInit(script:Object, file:String) : void
      {
         var self:InteractService = this;
         flash.utils.setTimeout(function():void
         {
            if(self._initingInteract !== script || script == null)
            {
               return;
            }
            trace("scene script " + file + ": not ready in 8 s; left out");
            self._initingInteract.removeEventListener(InteractEvent.INITED,self.onInteractInited);
            self._leftOutExts.push(self._initingInteract);
            self._initingInteract = null;
            // out of the count first, or the scene's last check (all the scripts in) never matches
            self.forget(file);
            if(self._waitInitQuene.length > 0)
            {
               self.initNextInteract();
            }
            else
            {
               self.checkAllInited();
            }
         },8000);
      }

      private function onInteractResError(param1:IOErrorEvent) : void
      {
         // REVIVAL: a scene script whose file is lost is left out (it threw, and the scene's load
         // waited for it for ever): the others go on.
         this.leaveOut(param1.text);
      }

      private function leaveOut(file:String) : void
      {
         this.forget(file);
         this.checkAllInited();
      }

      /** Takes a script left out off the list the scene waits for. */
      private function forget(file:String) : void
      {
         var i:int = 0;
         while(this._waitDownloadQuene != null && i < this._waitDownloadQuene.length)
         {
            if(InteractExtInfo(this._waitDownloadQuene[i]).file == file)
            {
               this._waitDownloadQuene.splice(i,1);
               break;
            }
            i++;
         }
      }

      private function checkAllInited() : void
      {
         if(this._initingInteract == null && this._waitInitQuene.length == 0 && this._waitDownloadQuene != null && this._waitDownloadQuene.length == this._curSceneExts.length)
         {
            this.onAllInteractInited();
         }
      }
      
      private function onLoadingInteractRes(param1:ProgressEvent) : void
      {
      }
      
      private function initNextInteract() : void
      {
         this._initingInteract = this._waitInitQuene.shift();
         var _loc1_:String = getQualifiedClassName(this._initingInteract is ActivityInteract ? ActivityInteract(this._initingInteract).activity : this._initingInteract).replace("::",".");
         var _loc2_:InteractExtInfo = this._cls2iExtInfo.getValue(_loc1_);
         var _loc3_:String = _loc2_.params;
         var _loc4_:Object = this._cls2CacheData.getValue(_loc1_);
         var _loc5_:int = this._firstExtConfig.indexOf(_loc2_);
         var _loc6_:String = SceneManager.getInstance().loadedSceneInfo.sceneName;
         var _loc7_:Array = this._sceneExtConfig[_loc6_];
         this.watchInit(this._initingInteract,_loc2_.file);
         if(_loc5_ >= 0 && "revivalFirstExt" in Object(this._initingInteract))
         {
            Object(this._initingInteract)["revivalFirstExt"] = true;
         }
         // REVIVAL: a scene script that stops on an error (what it needs of the lost 2014 client or
         // server) is left out; the others go on. One that said it was ready before it stopped is
         // already in, and the service has gone on (INITED ran).
         var failed:IInteract = this._initingInteract;
         try
         {
            if(StringUtil.isNullOrEmpty(_loc3_))
            {
               if(_loc4_ == null)
               {
                  failed.addEventListener(InteractEvent.INITED,this.onInteractInited);
                  failed.init();
                  return;
               }
               ICacheableInteract(failed).initFromAO(_loc4_);
            }
            else
            {
               ICacheableInteract(failed).initFromAoWithParams(_loc4_,_loc3_);
            }
         }
         catch(e:Error)
         {
            failed.removeEventListener(InteractEvent.INITED,this.onInteractInited);
            if(_loc5_ >= 0 && this._initingInteract === failed && SceneManager.getInstance().loadedSceneInfo.scene == null)
            {
               // A script of the login's list (a later copy where the 2014 one is lost) that puts
               // its object into the scene: there is no scene yet at login, so it is started again
               // with the first scene, and counted in now.
               trace("scene script " + _loc2_.file + ": started again with the first scene (" + e.message + ")");
               this.startWithScene(failed,_loc2_.file);
               this.onInteractInited(null);
               return;
            }
            trace("scene script " + _loc2_.file + ": " + e.message);
            // thrown again on its own, for the player's log to show where it stopped
            flash.utils.setTimeout(function():void { throw e; },1);
            if(this._initingInteract !== failed)
            {
               return;
            }
            this._leftOutExts.push(failed);
            this._initingInteract = null;
            this.forget(_loc2_.file);
            if(this._waitInitQuene.length > 0)
            {
               this.initNextInteract();
            }
            else
            {
               this.checkAllInited();
            }
            return;
         }
         this.onInteractInited(null);
      }
      
      // REVIVAL: a login script that stopped for want of a scene, started again with the first one.
      private function startWithScene(script:IInteract, file:String) : void
      {
         var again:Function = function(ev:SceneManagerEvent):void
         {
            SceneManager.getInstance().removeEventListener(SceneManagerEvent.SCENE_INITED,again);
            try
            {
               script.init();
            }
            catch(e2:Error)
            {
               trace("scene script " + file + ": " + e2.message);
               flash.utils.setTimeout(function():void { throw e2; },1);
            }
         };
         SceneManager.getInstance().addEventListener(SceneManagerEvent.SCENE_INITED,again);
      }

      private function onInteractInited(param1:InteractEvent) : void
      {
         this._initingInteract.removeEventListener(InteractEvent.INITED,this.onInteractInited);
         this._curSceneExts.push(this._initingInteract);
         this._initingInteract = null;
         TimeOutMonitor.instance.removeItem(TimeOutKey.InitInteract_FirstExt);
         TimeOutMonitor.instance.removeItem(TimeOutKey.InitInteract_SceneExt);
         if(this._waitInitQuene.length > 0)
         {
            this.initNextInteract();
         }
         else if(this._waitDownloadQuene.length == this._curSceneExts.length)
         {
            this.onAllInteractInited();
         }
      }
      
      private function onAllInteractInited() : void
      {
         this._waitDownloadQuene = null;
         this._loadingSprite = null;
         this.dispatchEvent(new InteractEvent(InteractEvent.ALL_INTERACT_INITED,null));
      }
      
      private function initListener() : void
      {
         SceneManager.getInstance().addEventListener(SceneManagerEvent.SCENE_PRERENDER,this.onScenePreRender);
         SceneManager.getInstance().addEventListener(SceneManagerEvent.UNLOAD_SCENE,this.onSceneUnload);
      }
      
      private function onScenePreRender(param1:SceneManagerEvent) : void
      {
         var _loc2_:SceneInfo = SceneManager.getInstance().loadedSceneInfo;
         var _loc3_:Array = this._sceneExtConfig[_loc2_.sceneName];
         if(_loc3_ != null && _loc3_.length != 0 || this._isFirstEnterScene && this._firstExtConfig != null && this._firstExtConfig.length != 0)
         {
            _loc2_.scene.addCommand(InitInteractCommand,SceneCommandStep.Render);
         }
      }
      
      private function onSceneUnload(param1:SceneManagerEvent) : *
      {
         this.clearInteracts();
      }
      
      private function clearInteracts() : *
      {
         var _loc1_:IInteract = null;
         var _loc2_:Object = null;
         var _loc3_:String = null;
         for each(_loc1_ in this._curSceneExts)
         {
            if(_loc1_ is ICacheableInteract)
            {
               _loc2_ = ICacheableInteract(_loc1_).toAO();
               if(_loc2_ != null)
               {
                  if(_loc2_.cls == null)
                  {
                     _loc3_ = getQualifiedClassName(_loc1_).replace("::",".");
                  }
                  else
                  {
                     _loc3_ = _loc2_.cls;
                  }
                  this._cls2CacheData.add(_loc3_,_loc2_);
               }
            }
            _loc1_.dispose();
         }
         this._curSceneExts = [];
         for each(_loc1_ in this._leftOutExts)
         {
            try
            {
               _loc1_.dispose();
            }
            catch(e:Error)
            {
            }
         }
         this._leftOutExts = [];
      }
   }
}

