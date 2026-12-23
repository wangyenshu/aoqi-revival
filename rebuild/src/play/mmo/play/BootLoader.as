// REBUILT: the boot of the game after the login, as the live play.swf's BootLoader does it (the
// 2014 one is lost): the socket client, the files of <play> (config.swf?140929) behind the full-screen
// loading picture, then the services of <service> one by one, <concurrentservice> together and
// <sceneInitService>, then the first scene.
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

   public class BootLoader
   {
      /** How long a service may take to be ready; the page may set another (aoqiRevivalBootWait). */
      public static var WAIT_MS:int = 6000;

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
         setTimeout(go, 10000);
         try
         {
            SocketClient.instance.sendXtMessage("MaterialExtension", "3_11", {});
            SocketClient.instance.getTime();
            SocketClient.instance.getStartInfo("revival");
         }
         catch(e2:Error)
         {
            log("getInfo: " + e2.message);
            go();
         }
      }

      private function loadFiles() : void
      {
         var list:Array = [].concat(ConfigReader.instance.playFiles);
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
         this.run("sceneInitService", ConfigReader.instance.sceneInitServices, this.afterAll);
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

      private static const NEEDS:Object = {"TaskService": ["CommonHud"]};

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
         this.hookPage();
         try
         {
            // The 2014 first room (config.swf?140929 <defaultRoom>); the live loadDefaultScene's
            // newbie and battle-power checks are of later years.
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
            // For the automated runs (server/test/e2e/hud2014.mjs): closes the panels open in the
            // app layer, so that the next button can be tried.
            ExternalInterface.addCallback("aoqiRevivalClosePanels", function():int
            {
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
         }
         catch(e6:Error)
         {
            log("the page's callbacks: " + e6.message);
         }
      }
   }
}
