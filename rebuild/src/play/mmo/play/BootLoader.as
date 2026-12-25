// REBUILT: the boot of the game after the login, as the live play.swf's BootLoader does it (the
// 2014 one is lost): the socket client, the files of <play> (config.swf?140929) behind the full-screen
// loading picture, then the services of <service> one by one and <concurrentservice> together, then
// the first scene; the services of <sceneInitService> start when the first scene is about to be shown
// (SceneManagerEvent.SCENE_PRERENDER), as the game's SceneInit service (baseservice/sceneinit, one of
// <concurrentservice>) starts them: they read the scene they are in as they start (FamilyHegemony …).
// REVIVAL: a service that does not say it is ready within WAIT_MS is passed over (its module or the
// server's answers are not rebuilt yet), and each step is told to the page (aoqiRevivalLog).
package mmo.play
{
   import flash.events.Event;
   import flash.external.ExternalInterface;
   import flash.geom.Point;
   import flash.utils.getQualifiedClassName;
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
   import mmo.interfaces.task.ITaskService;
   import mmo.common.utils.panel.modaldialog.ModalDialogManager;
   import mmo.pet.petdictionarydata.PetDictionaryDataContentsUpdate;
   import mmo.pet.petdictionarydata.PetRecommendRedStarConfig;

   public class BootLoader
   {
      /** How long a service may take to be ready; the page may set another (aoqiRevivalBootWait). */
      public static var WAIT_MS:int = 6000;

      /** The page's ?verbose=1: each service's start is logged too. */
      public static var VERBOSE:Boolean = false;

      private var files:CustomLoader;
      private var queue:Array;
      private var total:int;
      private var done:int;
      private var timer:uint;
      private var current:IInitService;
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
         // The player's things (MaterialExtension 3_11): the live GetMaterialDataService takes them
         // from GlobalVariable when they came before it starts (the live boot's PreGetServerInfo asks
         // for them; the 2014 configuration has no <serverInfo>, so the boot asks here).
         SocketClient.instance.addEventListener("3_11", function(e:SocketClientEvent):void
         {
            SocketClient.instance.removeEventListener("3_11", arguments.callee);
            GlobalVariable.instance.setVar("3_11", e);
         });
         // … the player's VIP standing (VipExtension 21_1: the battle screen asks the VIP service
         // whether the player is a VIP), 精灵 (PJXExtension 2_1_10, the pet service's bag) and
         // formations (2_2_10, the 战术 service's), friends (BuddyExtension 25_3), quests
         // (TaskExtension 6_0, the quest service's) and the NPC friends (NpcBuddyExtension 30_1,
         // 30_1_1: NpcBuddy, one of <service>, makes its data of them and has no request of its own):
         // the live services wait for them there (the live configuration's <serverInfo>, which
         // the live boot's PreGetServerInfo asks for).
         for each(var pre:String in ["21_1", "2_1_10", "2_2_10", "25_3", "6_0", "30_1", "30_1_1"])
         {
            SocketClient.instance.addEventListener(pre, function(e:SocketClientEvent):void
            {
               var c:String = String(e.params["_cmd"]);
               SocketClient.instance.removeEventListener(c, arguments.callee);
               GlobalVariable.instance.setVar(c, e);
            });
         }
         setTimeout(go, 10000);
         try
         {
            SocketClient.instance.sendXtMessage("MaterialExtension", "3_11", {});
            SocketClient.instance.sendXtMessage("VipExtension", "21_1", {});
            SocketClient.instance.sendXtMessage("PJXExtension", "2_1_10", {});
            SocketClient.instance.sendXtMessage("PJXExtension", "2_2_10", {});
            SocketClient.instance.sendXtMessage("BuddyExtension", "25_3", {});
            SocketClient.instance.sendXtMessage("TaskExtension", "6_0", {});
            SocketClient.instance.sendXtMessage("NpcBuddyExtension", "30_1", {});
            SocketClient.instance.sendXtMessage("NpcBuddyExtension", "30_1_1", {});
            SocketClient.instance.getTime();
            SocketClient.instance.getStartInfo("revival");
         }
         catch(e2:Error)
         {
            log("getInfo: " + e2.message);
            go();
         }
      }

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
         this.files = new CustomLoader(ResPriority.NORMAL, true, null, true);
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
         this.run("concurrentservice", ConfigReader.instance.concurrentServices, this.afterConcurrent);
      }

      private function afterConcurrent() : void
      {
         var self:BootLoader = this;
         var onFirst:Function = function(e:SceneManagerEvent):void
         {
            SceneManager.getInstance().removeEventListener(SceneManagerEvent.SCENE_PRERENDER, onFirst);
            self.run("sceneInitService", ConfigReader.instance.sceneInitServices, function():void
            {
               log("sceneInitService done");
            });
         };
         SceneManager.getInstance().addEventListener(SceneManagerEvent.SCENE_PRERENDER, onFirst);
         this.afterAll();
      }

      /** Init the services of one list one after another, then next(). */
      private function run(phase:String, ids:Array, next:Function) : void
      {
         this.phase = phase;
         this.queue = [].concat(ids || []);
         this.total = this.queue.length;
         this.done = 0;
         log(phase + ": " + this.total + " services");
         this.nextService(next);
      }

      private function nextService(next:Function) : void
      {
         var id:String;
         var svc:IInitService;
         while(this.queue.length > 0)
         {
            id = String(this.queue.shift());
            this.done++;
            try
            {
               if(this.files != null && this.files.loadingSprite != null)
               {
                  this.files.loadingSprite.setSchedule(this.done, this.total);
               }
            }
            catch(e1:Error)
            {
            }
            this.current = null;
            var self:BootLoader = this;
            var waiting:Boolean = true;
            var finish:Function = function(ev:Event = null):void
            {
               if(!waiting)
               {
                  return;
               }
               waiting = false;
               clearTimeout(self.timer);
               if(self.current != null)
               {
                  self.current.removeEventListener(InitServiceEvent.onInited, finish);
               }
               if(ev == null)
               {
                  self.skip(id, "not ready in " + WAIT_MS + " ms");
               }
               self.nextService(next);
            };
            // tryGetService: a service whose module is not loaded yet is downloaded first (the
            // modules of <concurrentservice> and <sceneInitService> are not among the <play> files).
            var sid:String = id;
            var start:Function = function():void
            {
            if(VERBOSE)
            {
               log(self.phase + " " + sid + " starting");
            }
            self.timer = setTimeout(finish, WAIT_MS);
            try
            {
               ServiceContainer.instance.tryGetService(sid, function(s:*, p:Object):void
               {
                  svc = s as IInitService;
                  if(!waiting)
                  {
                     // Passed over already (its module came late): it is started all the same.
                     log(sid + " came late; started");
                     if(svc != null)
                     {
                        try
                        {
                           svc.init();
                        }
                        catch(e4:Error)
                        {
                           log(sid + ".init threw: " + e4.message);
                        }
                     }
                     return;
                  }
                  if(svc == null)
                  {
                     self.skip(sid, "no init service");
                     waiting = false;
                     clearTimeout(self.timer);
                     self.nextService(next);
                     return;
                  }
                  self.current = svc;
                  svc.addEventListener(InitServiceEvent.onInited, finish);
                  try
                  {
                     svc.init();
                  }
                  catch(e3:Error)
                  {
                     log(sid + ".init threw: " + e3.message);
                  }
               });
            }
            catch(e2:Error)
            {
               waiting = false;
               clearTimeout(self.timer);
               self.skip(sid, "getService: " + e2.message);
               self.nextService(next);
            }
            };
            // REVIVAL: a service whose 2014 code asks for another one while it starts (the task
            // service asks for the activity HUD) gets that one's module first (NEEDS).
            this.preload((NEEDS[sid] as Array) || [], start);
            return;
         }
         log(this.phase + " done");
         next();
      }

      // The battle screen, the 精灵 park and the arena ask the pet dictionary's service (a later
      // one: the 2014 dictionary was the <play> file pet/petdictionarydata.swf) with getService,
      // which does not download a module: it is loaded before them.
      // Stand-ins of later classes the later modules look up by name (getDefinitionByName): kept in
      // play.swf by naming them here.
      private static const STAND_INS:Array = [PetDictionaryDataContentsUpdate, PetRecommendRedStarConfig];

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

      private function skip(id:String, why:String) : void
      {
         this.skipped.push(id);
         log(this.phase + " " + id + " passed over: " + why);
      }

      private function afterAll() : void
      {
         log("boot done; passed over " + this.skipped.length + ": " + this.skipped.join(","));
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
               if(scenes == null)
               {
                  self.firstScene();
                  return;
               }
               scenes.addEventListener(InitServiceEvent.onInited, function(ev:Event):void
               {
                  self.firstScene();
               });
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
      }
   }
}
