// REBUILT: the boot of the game after the login, as the live play.swf's BootLoader does it (the
// 2014 one is lost): the socket client, the files of <play> (config.swf?140929) behind the full-screen
// loading picture, then the services of <service> one by one and <concurrentservice> together, then
// the first scene; the services of <sceneInitService> start when the first scene is about to be shown
// (SceneManagerEvent.SCENE_PRERENDER), as the game's SceneInit service (baseservice/sceneinit, one of
// <concurrentservice>) starts them: they read the scene they are in as they start (FamilyHegemony …).
// REVIVAL: a service that does not say it is ready within WAIT_MS is passed over (its module or the
// server's answers are not rebuilt yet), one the table lacks or whose init() throws at once, and each
// step is told to the page (aoqiRevivalLog).
package mmo.play
{
   import flash.events.Event;
   import flash.external.ExternalInterface;
   import flash.geom.Point;
   import flash.utils.getQualifiedClassName;
   import flash.utils.getDefinitionByName;
   import flash.utils.getTimer;
   import flash.utils.clearTimeout;
   import flash.utils.setTimeout;
   import mmo.config.ConfigReader;
   import mmo.framework.comm.Commands;
   import mmo.framework.comm.SocketClient;
   import mmo.framework.comm.SocketClientEvent;
   import mmo.common.DateUtil;
   import mmo.common.GlobalVariable;
   import mmo.common.sound.SoundManager;
   import mmo.loader.LoaderContainer;
   import mmo.interfaces.IDownloadInitService;
   import mmo.interfaces.IInitService;
   import mmo.interfaces.InitServiceEvent;
   import mmo.interfaces.ServiceContainer;
   import mmo.loader.CustomLoader;
   import mmo.loader.CustomLoaderEvent;
   import mmo.loader.LoadingSpriteType;
   import mmo.loader.scheduler.ResPriority;
   import mmo.loader.layer.LayerManager;
   import mmo.play.scene.SceneManager;
   import mmo.play.scene.SceneManagerEvent;
   import mmo.revival.ConfigCompat;
   import mmo.revival.MagicSpring2014;
   import mmo.revival.SceneDoors2014;
   import mmo.revival.WildPetClicks2014;
   import mmo.revival.BattleItems2014;
   import mmo.revival.FormationLevels2014;
   import mmo.interfaces.task.ITaskService;
   import mmo.common.utils.panel.modaldialog.ModalDialogManager;
   import mmo.pet.petdictionarydata.PetDictionaryDataContentsUpdate;
   import mmo.pet.petdictionarydata.PetRecommendRedStarConfig;

   public class BootLoader
   {
      /** How long a service may take to be ready; the page may set another (aoqiRevivalBootWait). */
      public static var WAIT_MS:int = 6000;

      /** How long a service's module may take to download and be made. */
      public static var LOAD_MS:int = 30000;

      /** The page's ?verbose=1: each service's start is logged too. */
      public static var VERBOSE:Boolean = false;

      private var files:CustomLoader;
      private var skipped:Array = [];
      private var phase:String;

      public function BootLoader()
      {
         super();
      }

      // The battle service, for the page's sandbox: "ok" once it is asked, or why not.
      private static function revivalBattle(run:Function) : String
      {
         try
         {
            ServiceContainer.instance.tryGetService("BattleService", function(svc:*, p:Object):void
            {
               try
               {
                  run(svc);
               }
               catch(e:Error)
               {
                  log("battle: " + e.message);
               }
            });
            return "ok";
         }
         catch(e2:Error)
         {
            return e2.message;
         }
         return "";
      }
      
      /** Whether a configuration row is on now (the live BootLoader's checks, which later services
       * call by this class's name): see ConfigCompat.checkXmlIsShow. */
      public static function checkXmlIsShow(x:XML) : Boolean
      {
         return ConfigCompat.checkXmlIsShow(x);
      }

      public static function checkObjIsShow(o:Object) : Boolean
      {
         return ConfigCompat.checkObjIsShow(o);
      }

      public static function log(msg:String) : void
      {
         trace("[boot] " + msg);
         try
         {
            if(ExternalInterface.available)
            {
               ExternalInterface.call("aoqiRevivalLog", msg);
            }
         }
         catch(e:Error)
         {
         }
      }

      public function start() : void
      {
         try
         {
            if(ExternalInterface.available)
            {
               VERBOSE = ExternalInterface.call("aoqiRevivalVerbose") === true;
               var w:* = ExternalInterface.call("aoqiRevivalBootWait");
               if(w != null && int(w) > 0)
               {
                  WAIT_MS = int(w);
               }
            }
         }
         catch(e0:Error)
         {
         }
         try
         {
            SocketClient.instance.init();
         }
         catch(e:Error)
         {
            log("SocketClient.init: " + e.message);
         }
         this.getInfo();
      }

      /** As the live boot: the server's time (DateUtil) and the start info, then the files. */
      private function getInfo() : void
      {
         var self:BootLoader = this;
         var left:int = 2;
         var went:Boolean = false;
         var go:Function = function():void
         {
            if(went)
            {
               return;
            }
            went = true;
            self.loadFiles();
         };
         var one:Function = function():void
         {
            if(--left <= 0)
            {
               go();
            }
         };
         SocketClient.instance.addEventListener(Commands.getTime, function(e:SocketClientEvent):void
         {
            SocketClient.instance.removeEventListener(Commands.getTime, arguments.callee);
            try
            {
               DateUtil.init(e.params.t, LoaderContainer.instance.stage);
            }
            catch(err:Error)
            {
               log("DateUtil.init: " + err.message);
            }
            one();
         });
         SocketClient.instance.addEventListener(SocketClientEvent.getStartInfo, function(e:SocketClientEvent):void
         {
            SocketClient.instance.removeEventListener(SocketClientEvent.getStartInfo, arguments.callee);
            one();
         });
         // The answers the services wait for as they start (the player's things, VIP standing,
         // 精灵, formations, friends, quests, titles, buffs, eggs, 奇奇, gathering, rides …): the
         // live boot's PreGetServerInfo asks for the rows of the live configuration's
         // <serverInfo> before the services start and keeps each answer in GlobalVariable, where
         // each service takes it when it starts (or waits for it to come). The 2014 configuration
         // has no <serverInfo>; its rows are PRE_FETCH. A service whose answer was never asked
         // for waited until the boot passed it over (UserBuffService, PetHatch, TitleService …).
         for each(var pre:Array in PRE_FETCH)
         {
            SocketClient.instance.addEventListener(pre[1], function(e:SocketClientEvent):void
            {
               var c:String = String(e.params["_cmd"]);
               SocketClient.instance.removeEventListener(c, arguments.callee);
               GlobalVariable.instance.setVar(c, e);
            });
         }
         setTimeout(go, 10000);
         try
         {
            for each(var ask:Array in PRE_FETCH)
            {
               SocketClient.instance.sendXtMessage(ask[0], ask[1], {});
            }
            SocketClient.instance.getTime();
            SocketClient.instance.getStartInfo("revival");
         }
         catch(e2:Error)
         {
            log("getInfo: " + e2.message);
            go();
         }
      }

      /** The live configuration's <serverInfo> (extension, command; the service that waits for
       *  it): what the live boot asks for before the services start. */
      private static const PRE_FETCH:Array = [
         ["PJXExtension", "2_39_0"],          // RentPetService (a stand-in here)
         ["BuddyExtension", "25_2_1"],        // RentPetService
         ["MaterialExtension", "3_1_1"],      // the battle items
         ["MaterialExtension", "3_11"],       // the player's things (GetMaterialDataService)
         ["TaskExtension", "6_0"],            // quests (TaskService)
         ["PJXExtension", "2_1_10"],          // 精灵 (PetDataService)
         ["TitleExtension", "11_1"],          // titles (TitleService)
         ["VipExtension", "21_1"],            // VIP standing (VipService)
         ["BuddyExtension", "25_3"],          // friends
         ["PJXExtension", "2_2_10"],          // formations (FormationService)
         ["PJXExtension", "2_0_1"],           // the move state (PlayerMoveStateService)
         ["UserDisplayExtension", "17_9"],    // the best battle power (UserDataService)
         ["UserBuffExtension", "76_A"],       // buffs (UserBuffService)
         ["PJXExtension", "2_1_K"],           // eggs hatching (PetHatch)
         ["VipExtension", "21_0_A"],          // VIP charges (VipGiftService)
         ["ActivityExtension", "37_177_1"],   // RobotAssistService
         ["QiQiExtension", "27_1"],           // the player's 奇奇 (RobotDataService)
         ["NpcBuddyExtension", "30_1"],       // the NPC friends (NpcBuddy)
         ["NpcBuddyExtension", "30_1_1"],
         ["MaterialExtension", "3_4_0"],      // gathering (GatherService)
         ["RideExtension", "129_0"],          // ride cards (RideServiceV2)
         ["TransfigurationExtension", "60_A"], // Transfiguration
         ["AchievementExtension", "117_1"],   // AchievementService
         ["AoQiLabelExtension", "111_2"],     // labels (PrettyImpressService)
         ["MaterialExtension", "3_5_1"]       // nickname cards (NickNameCardService)
      ];

      // REVIVAL: pictures the lost 2014 library/common held (the waiting and loading movies, the
      // chat bubbles, the tips frame, the member icon), in resource libraries of 2014 that the 2014
      // configuration does not load (later client code asks for these classes by name).
      private static const COMMON_RES:Array = [
         "library_res/common_res_progress", "library_res/common_res_tips",
         "library_res/common_res_bubble", "library_res/common_res_membericon",
         // the game's constants of later years (mmo.gameconst: RedPointConfig …), a later copy:
         // later modules the 2014 boot starts name them (the 钻石任务 of dailytask/dailytaskservice)
         "library/gameconst"
      ];

      private function loadFiles() : void
      {
         var list:Array = [].concat(ConfigReader.instance.playFiles).concat(COMMON_RES);
         log("loading " + list.length + " play files");
         // Not in order (the live boot's CustomLoader(NORMAL, false)): the scheduler loads several at
         // once. One after another, each file waited for the one before it to be made (about 0.65 s
         // a file: 50 s for the 76).
         this.files = new CustomLoader(ResPriority.NORMAL, true, null, false);
         this.files.addEventListener(CustomLoaderEvent.onLoadCompleted, this.onFiles);
         this.files.addEventListener(CustomLoaderEvent.onError, this.onFileError);
         this.files.load(list, LoadingSpriteType.fullScreen, false, "进入奥奇传说中，请稍等……");
      }

      private function onFileError(e:CustomLoaderEvent) : void
      {
         log("file failed: " + e.file);
      }

      private function onFiles(e:CustomLoaderEvent) : void
      {
         this.files.removeEventListener(CustomLoaderEvent.onLoadCompleted, this.onFiles);
         log("play files loaded");
         this.run("service", ConfigReader.instance.services, this.afterServices);
      }

      private function afterServices() : void
      {
         this.run("concurrentservice", ConfigReader.instance.concurrentServices, this.afterConcurrent, true);
      }

      private function afterConcurrent() : void
      {
         var self:BootLoader = this;
         var onFirst:Function = function(e:SceneManagerEvent):void
         {
            SceneManager.getInstance().removeEventListener(SceneManagerEvent.SCENE_PRERENDER, onFirst);
            // As the game's SceneInit service (baseservice/sceneinit of 2014, SceneInitService) gets
            // them when the first scene is about to be shown: all at once, and nothing waits for
            // them (some never say they are ready: DragonSoulService's init is empty). Their init()
            // is called (the later copies of some of them do their work there).
            self.run("sceneInitService", ConfigReader.instance.sceneInitServices, function():void
            {
            }, true, false);
         };
         SceneManager.getInstance().addEventListener(SceneManagerEvent.SCENE_PRERENDER, onFirst);
         this.afterAll();
      }

      /** Starts the services of one list, then next(): <service> one after another (each may
       *  need the ones before it, as in the live boot), <concurrentservice> and
       *  <sceneInitService> all at once (`parallel`; the live boot starts its
       *  <concurrentservice> together and waits for them all). */
      private function run(phase:String, ids:Array, next:Function, parallel:Boolean = false, wait:Boolean = true) : void
      {
         var self:BootLoader = this;
         var list:Array = [].concat(ids || []);
         var count:int = list.length;
         var started:int = 0;
         var t0:int = getTimer();
         this.phase = phase;
         log(phase + ": " + count + " services" + (parallel ? ", started together" : ""));
         var over:Function = function():void
         {
            log(phase + " done in " + (getTimer() - t0) + " ms");
            next();
         };
         if(count == 0)
         {
            over();
            return;
         }
         if(parallel)
         {
            var left:int = count;
            var one:Function = function():void
            {
               self.progress(count - (--left), count);
               if(left == 0)
               {
                  over();
               }
            };
            for each(var pid:String in list)
            {
               this.startOne(phase, pid, one, wait && NO_WAIT.indexOf(pid) == -1);
            }
            return;
         }
         var step:Function = function():void
         {
            if(list.length == 0)
            {
               over();
               return;
            }
            self.progress(++started, count);
            self.startOne(phase, String(list.shift()), step, wait);
         };
         step();
      }

      private function progress(n:int, of:int) : void
      {
         try
         {
            if(this.files != null && this.files.loadingSprite != null)
            {
               this.files.loadingSprite.setSchedule(n, of);
            }
         }
         catch(e:Error)
         {
         }
      }

      /** Gets one service (downloading its module), starts it and calls then() once it says it is
       *  ready, or at once when it cannot be: not in the table (tryGetService would never call
       *  back), no service, its init() threw; or after WAIT_MS when it never says so (a module
       *  that does not load, an answer of the server that does not come). A service of
       *  IDownloadInitService was started by the container already (its builder calls init() and
       *  waits for onInited before it hands the service over): it is not started twice. Without
       *  `wait` nothing waits for the service once it is started. */
      private function startOne(phase:String, id:String, then:Function, wait:Boolean = true) : void
      {
         var self:BootLoader = this;
         var finished:Boolean = false;
         var timer:uint = 0;
         var svc:IInitService = null;
         var t0:int = getTimer();
         var onReady:Function = null;
         var end:Function = function(why:String = null):void
         {
            if(finished)
            {
               return;
            }
            finished = true;
            clearTimeout(timer);
            if(svc != null)
            {
               svc.removeEventListener(InitServiceEvent.onInited, onReady);
            }
            if(why != null)
            {
               self.skip(phase, id, why);
            }
            else if(VERBOSE)
            {
               log(phase + " " + id + " ready in " + (getTimer() - t0) + " ms");
            }
            then();
         };
         onReady = function(e:Event):void
         {
            end();
         };
         if(!ServiceContainer.instance.hasService(id))
         {
            end("not in the service table (a 2014 service the later code no longer has)");
            return;
         }
         var begin:Function = function():void
         {
            if(VERBOSE)
            {
               log(phase + " " + id + " starting");
            }
            // the module's download and making first (all the <concurrentservice> modules load
            // at once, one after another in the loader: the wait for being ready starts after)
            timer = setTimeout(function():void
            {
               end("its module did not come in " + LOAD_MS + " ms");
            }, LOAD_MS);
            try
            {
               ServiceContainer.instance.tryGetService(id, function(s:*, p:Object):void
               {
                  var got:IInitService = s as IInitService;
                  if(!finished)
                  {
                     clearTimeout(timer);
                     timer = setTimeout(function():void
                     {
                        end("not ready in " + WAIT_MS + " ms");
                     }, WAIT_MS);
                  }
                  if(finished)
                  {
                     // Passed over already (its module came late): it is started all the same.
                     log(id + " came late; started");
                     if(got != null && !(got is IDownloadInitService) && !ServiceContainer.wasStartedOnGet(got))
                     {
                        try
                        {
                           got.init();
                        }
                        catch(e4:Error)
                        {
                           log(id + ".init threw: " + e4.message);
                        }
                     }
                     return;
                  }
                  if(got == null)
                  {
                     end("no init service");
                     return;
                  }
                  if(got is IDownloadInitService)
                  {
                     end();
                     return;
                  }
                  // started by the container already (asked for after the boot: initOnGet, which
                  // waited for it to say it was ready): not started a second time
                  if(ServiceContainer.wasStartedOnGet(got))
                  {
                     end();
                     return;
                  }
                  svc = got;
                  got.addEventListener(InitServiceEvent.onInited, onReady);
                  try
                  {
                     got.init();
                  }
                  catch(e3:Error)
                  {
                     end("init threw: " + e3.message);
                     return;
                  }
                  if(!wait)
                  {
                     // started; nothing waits for it to say it is ready
                     end();
                  }

               });
            }
            catch(e2:Error)
            {
               end("getService: " + e2.message);
            }
         };
         // REVIVAL: a service whose 2014 code asks for another one while it starts (the task
         // service asks for the activity HUD) gets that one's module first (NEEDS).
         this.preload((NEEDS[id] as Array) || [], begin);
      }

      // The battle screen, the 精灵 park and the arena ask the pet dictionary's service (a later
      // one: the 2014 dictionary was the <play> file pet/petdictionarydata.swf) with getService,
      // which does not download a module: it is loaded before them.
      // Stand-ins of later classes the later modules look up by name (getDefinitionByName): kept in
      // play.swf by naming them here.
      private static const STAND_INS:Array = [PetDictionaryDataContentsUpdate, PetRecommendRedStarConfig];

      // <concurrentservice> services that are started and not waited for: they miss WAIT_MS in
      // nearly every boot (their modules ask the server for data the boot does not need, or never
      // say they are ready), and the phase waited the full WAIT_MS for them before the first scene.
      private static const NO_WAIT:Array = ["WildPetService", "NpcService", "RobotIconService", "TalkService", "TreasurePetFollowService", "FamilyTaskService", "FurnitureService", "ShootService"];

      private static const NEEDS:Object = {
         "TaskService": ["CommonHud"],
         "PetDataService": ["PetDictionaryDataService"],
         "BattleService": ["PetDictionaryDataService"],
         "ArenaService": ["PetDictionaryDataService"],
         "PetParkService": ["PetDictionaryDataService"]
      };

      private function preload(ids:Array, then:Function) : void
      {
         if(ids.length == 0)
         {
            then();
            return;
         }
         var self:BootLoader = this;
         try
         {
            ServiceContainer.instance.tryGetService(String(ids[0]), function(s:*, p:Object):void
            {
               self.preload(ids.slice(1), then);
            });
         }
         catch(e:Error)
         {
            log("preload " + ids[0] + ": " + e.message);
            this.preload(ids.slice(1), then);
         }
      }

      private function skip(phase:String, id:String, why:String) : void
      {
         this.skipped.push(id);
         log(phase + " " + id + " passed over: " + why);
      }

      private function afterAll() : void
      {
         log("boot done; passed over " + this.skipped.length + ": " + this.skipped.join(","));
         // from now on a service first asked for is started on that use, as the live loader does
         ServiceContainer.initOnGet = true;
         try
         {
            this.files.close();
         }
         catch(e:Error)
         {
         }
         // The live scene manager asks the scene service (a module of later years) for the class of
         // each scene: it is downloaded before the first scene.
         var self:BootLoader = this;
         try
         {
            ServiceContainer.instance.tryGetService("SceneService", function(s:*, p:Object):void
            {
               var scenes:IInitService = s as IInitService;
               // the container starts it (initOnGet is on) and calls back once it is ready
               if(scenes == null || ServiceContainer.wasStartedOnGet(scenes))
               {
                  self.firstScene();
                  return;
               }
               var went:Boolean = false;
               var go:Function = function(ev:* = null):void
               {
                  if(!went)
                  {
                     went = true;
                     self.firstScene();
                  }
               };
               scenes.addEventListener(InitServiceEvent.onInited, go);
               setTimeout(function():void
               {
                  if(!went)
                  {
                     log("SceneService not ready in " + WAIT_MS + " ms; the first scene all the same");
                     go();
                  }
               }, WAIT_MS);
               scenes.init();
            });
         }
         catch(e:Error)
         {
            log("SceneService: " + e.message);
            this.firstScene();
         }
      }

      private function firstScene() : void
      {
         log("scenes the 2014 configuration had switched off, opened again: " + ConfigCompat.addSwitchedOffScenes());
         log("the 精灵手册's frame: " + ConfigCompat.fixCatalogs());
         log("scenes of October 2014 to December 2015 added: " + ConfigCompat.addScenes2015());
         log("scenes given the town's music (none, misspelt or lost in the 2014 configuration): " + ConfigCompat.fixSceneMusic());
         try
         {
            if(ExternalInterface.available && ExternalInterface.call("aoqiRevivalMusicOn") === false)
            {
               SoundManager.instance.switchMusic(true);
            }
         }
         catch(e8:Error)
         {
         }
         this.hookPage();
         // The doors of the 精灵副本 in their scenes (the later scene classes no longer open them).
         SceneDoors2014.install();
         WildPetClicks2014.install();
            BattleItems2014.install();
         FormationLevels2014.install();
         // The 魔术之泉's button of the 精灵医院's copy (the newbie quest's) over its spring.
         MagicSpring2014.install();
         try
         {
            // The 2014 first room (config.swf?140929 <defaultRoom>); the live loadDefaultScene's
            // newbie and battle-power checks are of later years.
            // … and a player still on the newbie quests starts where they are (the 2014 scene
            // manager's loadDefaultScene: quest 0 in the 宠物中心's copy, quest 1 by its step).
            var newbie:String = ConfigCompat.newbieScene();
            if(newbie != "")
            {
               SceneManager.getInstance().loadTempScene(newbie, newbie);
               log("loading the newbie quest's scene: " + newbie);
               return;
            }
            SceneManager.getInstance().loadScene(ConfigCompat.loginDefaultScene());
            log("loading the first scene: " + ConfigCompat.loginDefaultScene());
         }
         catch(e2:Error)
         {
            log("loadDefaultScene: " + e2.message);
         }
      }
         /** REVIVAL: the page's buttons (web/boot.js): go to any scene of the 2014 configuration and open
       *  the world map, since the control bar that had the map button is not rebuilt yet. The page is
       *  told when a scene opens or fails. */
      private function hookPage() : void
      {
         if(!ExternalInterface.available)
         {
            return;
         }
         var sm:SceneManager = SceneManager.getInstance();
         sm.addEventListener(SceneManagerEvent.SCENE_CONSTRUCTED, function(e:Event):void
         {
            var name:String = sm.loadedSceneInfo != null ? sm.loadedSceneInfo.sceneName : "";
            try
            {
               ExternalInterface.call("aoqiRevivalSceneOpen", name);
            }
            catch(e1:Error)
            {
            }
         });
         sm.addEventListener(SceneManagerEvent.LOAD_SCENE_FAIL, function(e:Event):void
         {
            try
            {
               ExternalInterface.call("aoqiRevivalSceneFail", "");
            }
            catch(e2:Error)
            {
            }
         });
         try
         {
            ExternalInterface.addCallback("aoqiRevivalGoto", function(name:String):String
            {
               try
               {
                  if(sm.isLoading)
                  {
                     sm.revivalEndStuckLoad();
                  }
                  // A mini-game's row (swf game/…: 打砖块, 晨火魔球对决 …) is no scene: it opens as its
                  // machine in the scenes opens it (the scene manager's loadGame), without the
                  // daily play-time check.
                  var swf:String = ConfigReader.instance.getSceneSwf(name);
                  if(swf != null && swf.indexOf("game/") == 0)
                  {
                     sm.loadGame(name, true, false);
                     return "game";
                  }
                  sm.loadScene(name);
                  return "ok";
               }
               catch(e3:Error)
               {
                  return e3.message;
               }
               return "";
            });
            // The page's 跳过引导: ends the newbie quest's step going on (taskext/task0, task1 of
            // this game: the 2012 quest, REBUILT) for a player who wants to go on without doing it:
            // its pointers and panels are taken away and the step finished (the quest goes on to its
            // next step; the server gives 小爆 for a first 精灵 not chosen).
            ExternalInterface.addCallback("aoqiRevivalSkipGuide", function():String
            {
               var removed:int = 0;
               try
               {
                  var st:* = LayerManager.stage;
                  for(var i:int = st.numChildren - 1; i >= 0; i--)
                  {
                     var cn:String = getQualifiedClassName(st.getChildAt(i));
                     if(cn.indexOf("mmo.task1::") == 0 || cn.indexOf("mmo.task0::") == 0 || cn.indexOf("mmo.revival.newbie2012::") == 0)
                     {
                        var mc:* = st.getChildAt(i);
                        try
                        {
                           mc.stop();
                        }
                        catch(e10:Error)
                        {
                        }
                        st.removeChildAt(i);
                        removed++;
                     }
                  }
                  ModalDialogManager.getInstance().clearAll();
                  var tasks:ITaskService = ServiceContainer.getService(ITaskService) as ITaskService;
                  for each(var id:int in [0, 1])
                  {
                     if(tasks.isUserTaskDoing(id))
                     {
                        var key:String = id + "_" + tasks.getUserTask(id).curStepId;
                        tasks.finishTask(key);
                        return "finished " + key + ", " + removed + " guide pieces taken away";
                     }
                  }
               }
               catch(e9:Error)
               {
                  return e9.message;
               }
               return "no newbie quest is going on";
            });
            // For the automated runs (server/test/e2e/hud2014.mjs): closes the panels open in the
            // app layer and the modal dialogs, so that the next button can be tried.
            ExternalInterface.addCallback("aoqiRevivalClosePanels", function():int
            {
               // The later panels (FairyGUI, AQGPanel) are modal dialogs of the top layer.
               try
               {
                  ModalDialogManager.getInstance().clearAll();
               }
               catch(e8:Error)
               {
               }
               var app:* = LayerManager.getBaseApp();
               var n:int = app.numChildren;
               while(app.numChildren > 0)
               {
                  app.removeChildAt(app.numChildren - 1);
               }
               return n;
            });
            // For checking pictures (server/test/e2e): what is drawn at a stage point, top first
            // (each: its path of names and classes from the stage down to it).
            ExternalInterface.addCallback("aoqiRevivalWhatIsAt", function(x:Number, y:Number):Array
            {
               var out:Array = [];
               try
               {
                  var st:* = LayerManager.getBaseApp().stage;
                  var list:Array = st.getObjectsUnderPoint(new Point(x, y));
                  for(var i:int = list.length - 1; i >= 0 && out.length < 12; i--)
                  {
                     var o:* = list[i];
                     var path:Array = [];
                     while(o != null && o != st && path.length < 9)
                     {
                        path.unshift((o.name || "") + ":" + getQualifiedClassName(o).split("::").pop());
                        o = o.parent;
                     }
                     out.push(path.join(" / "));
                  }
               }
               catch(e6:Error)
               {
                  out.push("error: " + e6.message);
               }
               return out;
            });
            // Every display object whose bounds hold the point, buttons and objects that take no
            // mouse included (getObjectsUnderPoint leaves SimpleButtons out): for finding what drew
            // something on the screen.
            // Every display object whose class name holds the text, with its path (and the mouse
            // flags of its containers) and bounds.
            ExternalInterface.addCallback("aoqiRevivalFindAll", function(text:String):Array
            {
               var found:Array = [];
               var st3:* = LayerManager.getBaseApp().stage;
               var walk2:Function = function(o:*, path:String, depth:int):void
               {
                  if(found.length >= 30 || depth > 16 || o == null)
                  {
                     return;
                  }
                  var cls:String = getQualifiedClassName(o).split("::").pop();
                  var name:String = path + "/" + (o.name || "") + ":" + cls + ("mouseEnabled" in o && !o.mouseEnabled ? "(-m)" : "") + ("mouseChildren" in o && !o.mouseChildren ? "(-c)" : "") + (o.visible ? "" : "(hidden)");
                  if(cls.indexOf(text) >= 0)
                  {
                     try
                     {
                        var b:* = o.getBounds(st3);
                        found.push(name + " [" + int(b.x) + "," + int(b.y) + " " + int(b.width) + "x" + int(b.height) + "]");
                     }
                     catch(e7:Error)
                     {
                        found.push(name);
                     }
                  }
                  if("numChildren" in o && "getChildAt" in o)
                  {
                     for(var i7:int = 0; i7 < o.numChildren; i7++)
                     {
                        walk2(o.getChildAt(i7), name, depth + 1);
                     }
                  }
               };
               walk2(st3, "", 0);
               return found;
            });
            // Debug: the wild 精灵 of the scene: each one's class, place, whether the player can walk
            // there (the scene's walk grid: CatchPetStrategy walks to it only then), whether it is
            // shown, and the height of its picture (only its shadow: about 20).
            ExternalInterface.addCallback("aoqiRevivalWildCheck", function():Array
            {
               var out:Array = [];
               var sc:* = SceneManager.getInstance().loadedSceneInfo.scene;
               var walk3:Function = function(o:*, depth:int):void
               {
                  if(o == null || depth > 12)
                  {
                     return;
                  }
                  var cls:String = getQualifiedClassName(o).split("::").pop();
                  if(cls == "WildPetAvatar")
                  {
                     var h:int = -1;
                     try
                     {
                        h = int(o.getBounds(o).height);
                     }
                     catch(e8:Error)
                     {
                     }
                     var ok:* = "?";
                     try
                     {
                        ok = sc.arridable(o.x, o.y);
                     }
                     catch(e9:Error)
                     {
                     }
                     out.push(String(o.name) + " " + int(o.x) + "," + int(o.y) + " walk=" + ok + " shown=" + o.visible + " h=" + h);
                     return;
                  }
                  if("numChildren" in o && "getChildAt" in o)
                  {
                     for(var i8:int = 0; i8 < o.numChildren; i8++)
                     {
                        walk3(o.getChildAt(i8), depth + 1);
                     }
                  }
               };
               walk3(LayerManager.getBaseApp().stage, 0);
               return out;
            });
            ExternalInterface.addCallback("aoqiRevivalDumpAt", function(x:Number, y:Number):Array
            {
               var found:Array = [];
               var st2:* = LayerManager.getBaseApp().stage;
               var walk:Function = function(o:*, path:String, depth:int):void
               {
                  if(found.length >= 40 || depth > 14 || o == null || !o.visible)
                  {
                     return;
                  }
                  var name:String = path + "/" + (o.name || "") + ":" + getQualifiedClassName(o).split("::").pop() + ("mouseEnabled" in o && !o.mouseEnabled ? "(-m)" : "") + ("mouseChildren" in o && !o.mouseChildren ? "(-c)" : "");
                  try
                  {
                     var b:* = o.getBounds(st2);
                     if(b.contains(x, y) && b.width < 400 && b.height < 300)
                     {
                        found.push(name + " [" + int(b.x) + "," + int(b.y) + " " + int(b.width) + "x" + int(b.height) + "]");
                     }
                  }
                  catch(e9:Error)
                  {
                  }
                  if("numChildren" in o && "getChildAt" in o)
                  {
                     for(var i9:int = 0; i9 < o.numChildren; i9++)
                     {
                        walk(o.getChildAt(i9), name, depth + 1);
                     }
                  }
               };
               try
               {
                  walk(st2, "", 0);
               }
               catch(e8:Error)
               {
                  found.push("error: " + e8.message);
               }
               return found;
            });
            // The page's 音乐 button: the scenes' music on or off (SoundManager keeps it per player).
            ExternalInterface.addCallback("aoqiRevivalMusic", function(on:Boolean):Boolean
            {
               try
               {
                  SoundManager.instance.switchMusic(!on);
               }
               catch(e7:Error)
               {
                  log("music: " + e7.message);
               }
               return on;
            });
            ExternalInterface.addCallback("aoqiRevivalOpenMap", function():String
            {
               try
               {
                  ServiceContainer.instance.tryGetService("MapService", function(svc:*, p:Object):void
                  {
                     try
                     {
                        svc.show();
                     }
                     catch(e5:Error)
                     {
                        log("MapService.show: " + e5.message);
                     }
                  });
                  return "ok";
               }
               catch(e4:Error)
               {
                  return e4.message;
               }
               return "";
            });
            // The page's battle sandbox (boot.js): a fight of two teams of 精灵, each an Array of
            // {id, lvl} (null: the player's own team), asked of the server as a custom fight
            // (BattleService.customFight, PJXExtension 2_3_99) and played by the battle module.
            ExternalInterface.addCallback("aoqiRevivalCustomFight", function(ta:*, tb:*):String
            {
               return revivalBattle(function(svc:*):void
               {
                  if(svc.isFighting())
                  {
                     log("battle: already fighting");
                     return;
                  }
                  svc.customFight(ta, tb);
               });
            });
            // … and a wild 精灵 of the 2014 configuration (scene number, fight number: wpconfig).
            ExternalInterface.addCallback("aoqiRevivalWildFight", function(sid:int, cmid:int):String
            {
               return revivalBattle(function(svc:*):void
               {
                  svc.addEventListener("on_fight_with_wildpet", function(ev:*):void
                  {
                     svc.removeEventListener("on_fight_with_wildpet", arguments.callee);
                     if(ev.params && ev.params.res)
                     {
                        svc.playBattleResult(ev.params.br);
                     }
                  });
                  svc.fightWithWildPet(cmid, sid);
               });
            });
         }
         catch(e6:Error)
         {
            log("the page's callbacks: " + e6.message);
         }
         try
         {
            // Debug: read a value by a dotted path from a class, e.g.
            // aoqiRevivalProbe("mmo.framework.domain.ServiceContainer", "getService(mmo.interfaces.anticheat.IAntiCheatService)")
            // or ("mmo.scene.PlayerManager", "getInstance().myPlayer.strategy"). A step "x()" calls x with no
            // arguments; "x(a.b.C)" calls x with the class a.b.C; the answer is the value's class and text.
            // Debug: log the target of every mouse click (with its path) to the page log.
            var clickTracer:Function = function(ev:*):void
            {
               var t:* = ev.target;
               var p:String = "";
               while(t != null && p.length < 400)
               {
                  p = (t.name || "") + ":" + getQualifiedClassName(t).split("::").pop() + (p ? " / " + p : "");
                  t = t.parent;
               }
               log("click (" + ev.type + ") at " + int(ev.stageX) + "," + int(ev.stageY) + ": " + p);
            };
            ExternalInterface.addCallback("aoqiRevivalTraceClicks", function(on:Boolean):Boolean
            {
               var st4:* = LayerManager.getBaseApp().stage;
               for each(var tn:String in ["click", "mouseDown", "mouseUp", "rollOver", "rollOut"])
               {
                  st4.removeEventListener(tn, clickTracer, true);
                  if(on)
                  {
                     st4.addEventListener(tn, clickTracer, true, 1000);
                  }
               }
               return on;
            });
            ExternalInterface.addCallback("aoqiRevivalProbe", function(cls:String, path:String):String
            {
               try
               {
                  var o:* = getDefinitionByName(cls);
                  var steps:Array = path ? path.split(/\.(?![^(]*\))/) : [];
                  for each(var st:String in steps)
                  {
                     if(o == null)
                     {
                        return "null before " + st;
                     }
                     var m:Array = st.match(/^(\w+)\((.*)\)$/);
                     if(m)
                     {
                        var args:Array = m[2] ? [m[2].indexOf(".") >= 0 ? getDefinitionByName(m[2]) : m[2]] : [];
                        o = (o[m[1]] as Function).apply(o, args);
                     }
                     else
                     {
                        o = o[st];
                     }
                  }
                  return (o == null ? "null" : getQualifiedClassName(o)) + " " + String(o).substr(0, 300);
               }
               catch(pe:Error)
               {
                  return "error: " + pe.message;
               }
               return "";
            });
         }
         catch(e7:Error)
         {
         }
      }
   }
}
