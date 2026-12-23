// LATER: decompiled from the live play.swf (the 2014 copy is lost), taken by tools/gen_core.py.
// REVIVAL: patched (tools/data/core-patches.json): the 2014 ConfigReader has no getSceneOffline, getSceneResClass, setHistoryScene, loginDefault; the steps of a scene load are told to the page (mmo.revival.Trace); a load that stopped half way can be ended (the page's travel bar); the live check whether an activity of later years (dreamislanddestroying) forbids a scene is skipped (it shut the 2014 islands).
package mmo.play.scene
{
   import com.adobe.utils.StringUtil;
   import mmo.revival.Trace;
   import mmo.revival.ConfigCompat;
   import flash.events.Event;
   import flash.events.EventDispatcher;
   import flash.events.IEventDispatcher;
   import mmo.common.DateUtil;
   import mmo.common.ProgressFullSprite;
   import mmo.common.dialog.NewDialog;
   import mmo.common.dialog.NewDialogWithCallback;
   import mmo.common.user.PromoteInfo;
   import mmo.common.utils.dt.GodMode;
   import mmo.config.ConfigReader;
   import mmo.framework.comm.SocketClient;
   import mmo.interfaces.ServiceContainer;
   import mmo.interfaces.antiaddiction.IAntiAddiction;
   import mmo.interfaces.farm.IFarmService;
   import mmo.interfaces.newactivity.INewActivityService;
   import mmo.interfaces.petpark.IPetParkService;
   import mmo.interfaces.promotenewbie.IPromoteNewbieService;
   import mmo.interfaces.scene.SceneNames;
   import mmo.interfaces.task.ITaskService;
   import mmo.interfaces.task.data.UserTask;
   import mmo.interfaces.team.ITeamService;
   import mmo.interfaces.userdata.IUserDataService;
   import mmo.interfaces.vip.IVipService;
   import mmo.loader.layer.LayerEvent;
   import mmo.loader.layer.LayerManager;
   import mmo.play.globalfunctions.forSvc;
   import mmo.play.player.PlayerManager;
   import mmo.play.scene.command.loadfb.LoadFBCommand;
   import mmo.play.scene.command.loadgame.LoadGameCommand;
   import mmo.play.scene.command.loadgame.LoadGameWOJoinRoomCommand;
   import mmo.play.scene.command.loadgame.UnloadGameCommand;
   import mmo.play.scene.command.loadgame.UnloadGameWOJoinRoomCommand;
   import mmo.play.scene.command.loadscene.LoadSceneCommand;
   import mmo.util.command.ISceneCommand;
   import mmo.util.command.SceneCommandEvent;
   
   public class SceneManager implements IEventDispatcher
   {
      
      private static var _instance:*;
      
      private var _currentSceneInfo:SceneInfo;
      
      private var _currentGameInfo:GameInfo;
      
      private var _previousRoomNameList:Vector.<String>;
      
      private var _loadingCommand:ISceneCommand;
      
      private var _eventDispatcher:EventDispatcher;
      
      private var _isSuspend:Boolean = false;
      
      private var _suspendObjectList:Array = [];
      
      private var _onceLoaded:Boolean = false;
      
      public function SceneManager()
      {
         super();
         if(_instance != null)
         {
            return;
         }
         this._eventDispatcher = new EventDispatcher();
         this._previousRoomNameList = new Vector.<String>();
         LayerManager.instance.addEventListener(LayerEvent.HIDE,this.onLayerHide);
         LayerManager.instance.addEventListener(LayerEvent.SHOW,this.onLayerShow);
      }
      
      public static function getInstance() : SceneManager
      {
         if(_instance == null)
         {
            _instance = new SceneManager();
         }
         return _instance;
      }
      
      public function get isLoading() : Boolean
      {
         return this._loadingCommand != null ? true : false;
      }

      /** REVIVAL: a scene load that stopped half way (a step that threw) keeps the manager busy, and no
       *  scene opens after it; the page's travel bar ends it as failed before going elsewhere. */
      public function revivalEndStuckLoad() : Boolean
      {
         if(this._loadingCommand == null)
         {
            return false;
         }
         Trace.step(this._loadingCommand, "ended the stuck");
         var stuck:ISceneCommand = this._loadingCommand;
         try
         {
            stuck.cancel();
         }
         catch(e:Error)
         {
         }
         if(this._loadingCommand == stuck)
         {
            stuck.dispatchEvent(new SceneCommandEvent(SceneCommandEvent.FAILED,stuck));
         }
         this._loadingCommand = null;
         return true;
      }
      
      public function get loadedSceneInfo() : SceneInfo
      {
         return this._currentSceneInfo;
      }
      
      public function set loadedSceneInfo(param1:SceneInfo) : void
      {
         this._currentSceneInfo = param1;
         this._isSuspend = false;
      }
      
      public function get loadedGameInfo() : GameInfo
      {
         return this._currentGameInfo;
      }
      
      public function set loadedGameInfo(param1:GameInfo) : void
      {
         this._currentGameInfo = param1;
      }
      
      public function getPreviousRoomName() : Vector.<String>
      {
         return this._previousRoomNameList;
      }
      
      public function getLastRoomName() : String
      {
         if(this._previousRoomNameList.length == 0)
         {
            return "";
         }
         return this._previousRoomNameList[this._previousRoomNameList.length - 1];
      }
      
      public function pushPreviousRoomName(param1:String) : void
      {
         this._previousRoomNameList.push(param1);
         if(this._previousRoomNameList.length > 5)
         {
            this._previousRoomNameList.shift();
         }
      }
      
      public function get isSuspend() : Boolean
      {
         return this._isSuspend;
      }
      
      public function loadScene(param1:String, param2:String = "default", param3:Boolean = false, param4:Boolean = false) : void
      {
         var self:SceneManager = null;
         var callback:Function = null;
         var sceneName:String = param1;
         var locationName:String = param2;
         var forceLoad:Boolean = param3;
         var isEt:Boolean = param4;
         Trace.log("asked for " + sceneName);
         var doLoadScene:Function = function():void
         {
            var roomName:String;
            var info:SceneInfo;
            var params:Object;
            var loadFail:Function = null;
            var suffix:String = null;
            var pps:IPetParkService = null;
            var vipService:IVipService = null;
            loadFail = function(param1:Object):void
            {
               dispatchEvent(new SceneManagerEvent(SceneManagerEvent.LOAD_SCENE_FAIL));
            };
            if(ConfigReader.instance.getSceneSwf(sceneName) == null)
            {
               suffix = ConfigReader.instance.debug ? " \"" + sceneName + "\"" : "";
               Trace.log("not in the configuration: " + sceneName);
               NewDialogWithCallback.showFailMessage("没有该场景哦!" + suffix,function():void
               {
                  loadDefaultScene();
               });
               return;
            }
            if(sceneName == "farm")
            {
               ServiceContainer.tryGetService(IFarmService,function(param1:IFarmService, param2:Object):void
               {
                  param1.enterFarm();
               });
               return;
            }
            if(sceneName == "petparkscene")
            {
               pps = ServiceContainer.getService(IPetParkService);
               pps.enterPetPark();
               return;
            }
            if(ConfigReader.instance.isVipSceneRoom(sceneName))
            {
               vipService = ServiceContainer.getService(IVipService) as IVipService;
               if(vipService.myVipLevel <= 0)
               {
                  NewDialog.showFailMessage("你还没开通VIP哦！");
                  return;
               }
            }
            roomName = ConfigReader.instance.getSceneRoom(sceneName);
            if(SocketClient.instance.activeRoom != null && SocketClient.instance.activeRoom.getName() == roomName && !forceLoad)
            {
               Trace.log("already in " + sceneName);
               SceneManager.getInstance().dispatchEvent(new SceneManagerEvent(SceneManagerEvent.ALREADY_IN_SCENE));
               return;
            }
            if(forceLoad)
            {
               self.loadedSceneInfo.scene.needValidateLeave = false;
            }
            if(ConfigCompat.getSceneOffline(sceneName))
            {
               NewDialogWithCallback.showFailMessage("该场景已下线!",function():void
               {
                  loadDefaultScene();
               });
               return;
            }
            info = new SceneInfo();
            info.leaveSceneNeedValidate = !forceLoad;
            info.sceneName = sceneName;
            info.serverRoom = roomName;
            info.sceneId = ConfigReader.instance.getSceneId(sceneName);
            info.sceneSwf = ConfigReader.instance.getSceneSwf(sceneName);
            info.sceneResCls = ConfigCompat.getSceneResClass(sceneName);
            info.locationName = locationName;
            ConfigCompat.setHistoryScene(sceneName);
            params = {
               "SceneInfo":info,
               "isEt":isEt
            };
            Trace.log("load " + sceneName + " in room " + roomName);
            executeCommand(LoadSceneCommand,params,null,loadFail);
         };
         self = this;
         if(!this._onceLoaded)
         {
            this._onceLoaded = true;
            doLoadScene();
            return;
         }
         callback = function(param1:Boolean):*
         {
            if(!param1)
            {
               doLoadScene();
            }
         };
         forSvc(INewActivityService,function(param1:INewActivityService):*
         {
            if(false && param1.hasActivityConfig("dreamislanddestroying"))
            {
               param1.loadAndInitNormalActivity("dreamislanddestroying",{
                  "action":"checkIsForbiddenScene",
                  "sceneName":sceneName,
                  "callback":callback
               });
            }
            else
            {
               doLoadScene();
            }
         });
      }
      
      public function loadDefaultScene() : void
      {
         var userDataService:IUserDataService;
         var sceneName:String;
         var sceneMaps:Object;
         var promoteNewbieService:IPromoteNewbieService = null;
         var taskService:ITaskService = null;
         var sceneTaskObj:Object = null;
         var task:UserTask = null;
         var defaultScene:Object = null;
         var random:int = 0;
         var sum:int = 0;
         var name:String = null;
         var o:Object = null;
         if(PromoteInfo.isUsed)
         {
            promoteNewbieService = ServiceContainer.getService(IPromoteNewbieService);
            if(!promoteNewbieService.isFinished())
            {
               promoteNewbieService.loadScene();
               return;
            }
         }
         else
         {
            taskService = ServiceContainer.getService(ITaskService) as ITaskService;
            if(taskService.isUserTaskDoing(0))
            {
               this.loadTempScene(SceneNames.PET_CENTER_COPY,SceneNames.PET_CENTER_COPY);
               return;
            }
            sceneTaskObj = {
               "1_1":SceneNames.PET_CENTER_COPY,
               "1_2":SceneNames.FORMATION_CENTER_COPY,
               "1_3":SceneNames.FORMATION_CENTER_COPY,
               "1_4":SceneNames.HOSPITAL,
               "1_5":SceneNames.HOSPITAL,
               "1_6":SceneNames.PET_CENTER_COPY,
               "1_7":SceneNames.PET_CENTER_COPY,
               "1_8":SceneNames.PET_CENTER_COPY,
               "1_9":SceneNames.FORMATION_CENTER_COPY,
               "1_10":SceneNames.FORMATION_CENTER_COPY,
               "1_11":SceneNames.FORMATION_CENTER_COPY
            };
            if(DateUtil.getServerTimeInMS() >= new Date("2017/12/29").time)
            {
               sceneTaskObj = {
                  "1_1":SceneNames.PET_CENTER_COPY,
                  "1_2":SceneNames.PET_CENTER_COPY,
                  "1_3":SceneNames.PET_CENTER_COPY,
                  "1_4":SceneNames.PET_CENTER_COPY,
                  "1_5":SceneNames.PET_CENTER_COPY,
                  "1_6":SceneNames.PET_CENTER_COPY
               };
            }
            if(taskService.isUserTaskDoing(1))
            {
               task = taskService.getUserTask(1);
               this.loadTempScene(sceneTaskObj[task.taskStepKey],sceneTaskObj[task.taskStepKey]);
               return;
            }
         }
         userDataService = ServiceContainer.getService(IUserDataService);
         if(userDataService.getHistoryMaxBattlePower() < 230000)
         {
            this.loadScene(SceneNames.Chu_Xing_Zhi_Di);
            return;
         }
         sceneName = ConfigCompat.loginDefaultScene();
         if(StringUtil.isNullOrEmpty(sceneName))
         {
            if(GodMode.isThat(GodMode.STATE_MASK_RANDOM_SCENE))
            {
               sceneName = SceneNames.SQUARE;
            }
            else
            {
               defaultScene = ConfigReader.instance.defaultScenes;
               random = Math.floor(Math.random() * 100);
               sum = 0;
               for(name in defaultScene)
               {
                  sceneName = name;
                  o = defaultScene[name];
                  sum += parseInt(o.rate);
                  if(sum > random)
                  {
                     break;
                  }
               }
            }
         }
         sceneMaps = ConfigReader.instance.getsceneMaps();
         if(sceneMaps[sceneName] != null)
         {
            this.loadScene(sceneName);
         }
         else
         {
            NewDialogWithCallback.showFailMessage("没有" + sceneName + "这个场景哦",function():void
            {
               loadScene(SceneNames.SQUARE);
            });
         }
      }
      
      public function loadPreviousScene(param1:String = "default", param2:Boolean = false) : void
      {
         if(this._previousRoomNameList.length <= 0)
         {
            return;
         }
         var _loc3_:String = this._previousRoomNameList[this._previousRoomNameList.length - 1];
         this.loadScene(_loc3_,param1,param2);
      }
      
      public function loadFB(param1:String, param2:String, param3:String = "", param4:String = "", param5:* = "default") : void
      {
         if(param3 == null || param3 == "")
         {
            param3 = ConfigReader.instance.getSceneDescription(param1);
         }
         if(param4 == null || param4 == "")
         {
            param4 = SocketClient.instance.myUserName;
         }
         var _loc6_:FBSceneInfo = new FBSceneInfo();
         _loc6_.sceneName = param1;
         _loc6_.serverRoom = param1 + "_" + param2 + "_" + param4 + "_fb";
         _loc6_.sceneId = ConfigReader.instance.getSceneId(param1);
         _loc6_.sceneSwf = ConfigReader.instance.getSceneSwf(param1);
         _loc6_.sceneResCls = ConfigCompat.getSceneResClass(param1);
         _loc6_.locationName = param5;
         _loc6_.sceneDesc = param3;
         _loc6_.isFB = true;
         _loc6_.fbName = param2;
         _loc6_.teamKey = param4;
         this.executeCommand(LoadFBCommand,{"SceneInfo":_loc6_});
      }
      
      public function loadTempScene(param1:String, param2:String, param3:String = "", param4:String = "", param5:* = "default") : void
      {
         if(param3 == null || param3 == "")
         {
            param3 = ConfigReader.instance.getSceneDescription(param1);
         }
         if(param4 == null || param4 == "")
         {
            param4 = SocketClient.instance.myUserName;
         }
         var _loc6_:FBSceneInfo = new FBSceneInfo();
         _loc6_.sceneName = param1;
         _loc6_.serverRoom = param1 + "_" + param2 + "_" + param4 + "_temp";
         _loc6_.sceneId = ConfigReader.instance.getSceneId(param1);
         _loc6_.sceneSwf = ConfigReader.instance.getSceneSwf(param1);
         _loc6_.sceneResCls = ConfigCompat.getSceneResClass(param1);
         _loc6_.locationName = param5;
         _loc6_.sceneDesc = param3;
         _loc6_.isFB = true;
         _loc6_.canRenew = true;
         _loc6_.fbName = param2;
         _loc6_.teamKey = param4;
         this.executeCommand(LoadFBCommand,{"SceneInfo":_loc6_});
      }
      
      public function loadGame(param1:String, param2:Boolean = true, param3:Boolean = true) : void
      {
         var _loc5_:IAntiAddiction = null;
         var _loc4_:ITeamService = ServiceContainer.getService(ITeamService);
         if(_loc4_.getMyTeam() != null)
         {
            NewDialog.showFailMessage("不能组队玩小游戏哦！");
            return;
         }
         if(param3)
         {
            _loc5_ = ServiceContainer.getService(IAntiAddiction);
            if(_loc5_.getAvailableTime() <= 0)
            {
               NewDialog.showFailMessage("主人，你今天太累啦，不能再玩小游戏了喔！");
            }
            else
            {
               this._tryLoadGame(param1,param2);
            }
         }
         else
         {
            this._tryLoadGame(param1,param2);
         }
      }
      
      private function _tryLoadGame(param1:String, param2:Boolean = true) : void
      {
         this._loadGame(param1,param2);
      }
      
      private function _loadGame(param1:String, param2:Boolean = true) : void
      {
         var _loc3_:SceneInfo = new SceneInfo();
         _loc3_.sceneName = param1;
         _loc3_.serverRoom = ConfigReader.instance.getSceneRoom(param1);
         _loc3_.sceneSwf = ConfigReader.instance.getSceneSwf(param1);
         var _loc4_:GameInfo = new GameInfo();
         _loc4_.joinRoom = param2;
         var _loc5_:Object = {};
         _loc5_["SceneInfo"] = _loc3_;
         _loc5_["GameInfo"] = _loc4_;
         if(param2)
         {
            this.executeCommand(LoadGameCommand,_loc5_);
         }
         else
         {
            this.executeCommand(LoadGameWOJoinRoomCommand,_loc5_);
         }
      }
      
      public function unloadGame() : void
      {
         if(this.loadedGameInfo == null)
         {
            return;
         }
         if(!this.loadedGameInfo.joinRoom)
         {
            this.executeCommand(UnloadGameWOJoinRoomCommand,{},this.onUnloadGameSucc);
         }
         else
         {
            this.executeCommand(UnloadGameCommand,{},this.onUnloadGameSucc);
         }
      }
      
      public function executeCommand(param1:Class, param2:Object, param3:Function = null, param4:Function = null) : *
      {
         var command:ISceneCommand;
         var context:SceneManager;
         var succFunc:Function = null;
         var failFunc:Function = null;
         var commandClassRef:Class = param1;
         var content:Object = param2;
         var succCallback:Function = param3;
         var failCallback:Function = param4;
         if(this._loadingCommand != null)
         {
            Trace.step(this._loadingCommand, "busy with");
            return;
         }
         content.cancel = false;
         this.dispatchEvent(new SceneManagerEvent(SceneManagerEvent.ON_LOADING_SCENE,content));
         if(content.cancel == true)
         {
            ProgressFullSprite.close();
            return;
         }
         command = new commandClassRef();
         this._loadingCommand = command;
         context = this;
         succFunc = function(param1:SceneCommandEvent):void
         {
            _loadingCommand.removeEventListener(SceneCommandEvent.SUCCEED,succFunc);
            _loadingCommand.removeEventListener(SceneCommandEvent.FAILED,failFunc);
            _loadingCommand = null;
            if(succCallback != null)
            {
               succCallback.apply(null,[param1.params]);
            }
            ProgressFullSprite.close();
            Disposer.instance.tryDisposeResources();
            dispatchEvent(new SceneManagerEvent(SceneManagerEvent.SCENE_CONSTRUCTED));
         };
         failFunc = function(param1:SceneCommandEvent):void
         {
            _loadingCommand.removeEventListener(SceneCommandEvent.SUCCEED,succFunc);
            _loadingCommand.removeEventListener(SceneCommandEvent.FAILED,failFunc);
            _loadingCommand = null;
            if(failCallback != null)
            {
               failCallback.apply(null,[param1.params]);
            }
            ProgressFullSprite.close();
            Disposer.instance.tryDisposeResources();
         };
         this._loadingCommand.addEventListener(SceneCommandEvent.SUCCEED,succFunc);
         this._loadingCommand.addEventListener(SceneCommandEvent.FAILED,failFunc);
         ProgressFullSprite.show(false);
         command.execute(content);
      }
      
      public function addEventListener(param1:String, param2:Function, param3:Boolean = false, param4:int = 0, param5:Boolean = false) : void
      {
         this._eventDispatcher.addEventListener(param1,param2,param3,param4,param5);
      }
      
      public function removeEventListener(param1:String, param2:Function, param3:Boolean = false) : void
      {
         this._eventDispatcher.removeEventListener(param1,param2,param3);
      }
      
      public function dispatchEvent(param1:Event) : Boolean
      {
         return this._eventDispatcher.dispatchEvent(param1);
      }
      
      public function hasEventListener(param1:String) : Boolean
      {
         return this._eventDispatcher.hasEventListener(param1);
      }
      
      public function willTrigger(param1:String) : Boolean
      {
         return this._eventDispatcher.willTrigger(param1);
      }
      
      private function onLayerHide(param1:LayerEvent) : void
      {
         if(param1.layerName == LayerManager.BASE_LAYER)
         {
            this.suspend();
         }
      }
      
      private function onLayerShow(param1:LayerEvent) : void
      {
         if(param1.layerName == LayerManager.BASE_LAYER)
         {
            this.resume();
         }
      }
      
      private function suspend() : void
      {
         var _loc1_:ISuspendObject = null;
         if(this._isSuspend)
         {
            return;
         }
         if(this.loadedSceneInfo == null)
         {
            return;
         }
         this._isSuspend = true;
         if(this.loadedSceneInfo.scene != null)
         {
            this.loadedSceneInfo.scene.depthManager.suspend();
            this._isSuspend = this._isSuspend && this.loadedSceneInfo.scene.needSuspend;
         }
         for each(_loc1_ in this._suspendObjectList)
         {
            _loc1_.suspend();
         }
         if(PlayerManager.getInstance().myPlayer != null)
         {
            PlayerManager.getInstance().myPlayer.stop();
         }
         this.dispatchEvent(new SceneManagerEvent(SceneManagerEvent.SUSPEND_STATE_CHANGED));
      }
      
      private function resume() : void
      {
         var _loc1_:ISuspendObject = null;
         if(!this._isSuspend)
         {
            return;
         }
         if(this.loadedSceneInfo == null)
         {
            return;
         }
         if(this.loadedSceneInfo.scene != null)
         {
            this.loadedSceneInfo.scene.depthManager.resume();
         }
         for each(_loc1_ in this._suspendObjectList)
         {
            _loc1_.resume();
         }
         this._isSuspend = false;
         this.dispatchEvent(new SceneManagerEvent(SceneManagerEvent.SUSPEND_STATE_CHANGED));
      }
      
      private function onUnloadGameSucc(param1:Object) : void
      {
         var content:Object = param1;
         if(this.loadedSceneInfo == null)
         {
            SceneManager.getInstance().addEventListener(SceneManagerEvent.SCENE_RENDER,function onDispatchAfterSceneInit():*
            {
               SceneManager.getInstance().removeEventListener(SceneManagerEvent.SCENE_RENDER,onDispatchAfterSceneInit);
               dispatchUnloadGameSucc();
            });
            this.loadPreviousScene();
            return;
         }
         this.dispatchUnloadGameSucc();
      }
      
      private function dispatchUnloadGameSucc() : void
      {
         this.dispatchEvent(new SceneManagerEvent(SceneManagerEvent.UNLOAD_GAME_SUCC));
      }
   }
}

