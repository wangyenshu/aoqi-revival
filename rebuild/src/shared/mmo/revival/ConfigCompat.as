// REVIVAL: what the live scene engine asks the live loader's ConfigReader that the 2014 one does
// not have (tools/data/core-patches.json points the calls here).
package mmo.revival
{
   import flash.utils.getDefinitionByName;
   import flash.utils.getQualifiedClassName;
   import mmo.config.ConfigReader;
   import mmo.common.DateUtil;
   import mmo.region.RegionInfo;
   import mmo.interfaces.ServiceContainer;
   import mmo.interfaces.task.ITaskService;

   public class ConfigCompat
   {
      /**
       * The scenes the 2014 configuration had switched off: rows of its <roomMap> inside
       * <!-- -->, which the 2014 ConfigReader never sees (E4X drops comments). They are read from
       * the configuration's own text (config/config.swf?140929, mmo.config.DocClass__configXmlClass)
       * and added as the 2014 ConfigReader adds a row (getConfigRooms), so that every scene of
       * 2012–2014 the configuration still names can be opened. Returns how many were added.
       */
      public static function addSwitchedOffScenes() : int
      {
         var added:int = 0;
         try
         {
            var cls:Class = getDefinitionByName("mmo.config.DocClass__configXmlClass") as Class;
            var text:String = String(new cls());
            var from:int = text.indexOf("<roomMap");
            var to:int = text.indexOf("</roomMap>");
            if(from < 0 || to < from)
            {
               return 0;
            }
            var section:String = text.substring(from, to);
            var comment:RegExp = /<!--([\s\S]*?)-->/g;
            var c:Object;
            while((c = comment.exec(section)) != null)
            {
               added += addRows(String(c[1]), "revivalSwitchedOff");
            }
         }
         catch(e:Error)
         {
            Trace.log("the switched-off scenes: " + e.message);
         }
         return added;
      }

      /**
       * The 精灵手册 (catalog 120627): of its pages, only the cover (petcatalog1) and the last
       * (petcatalog9, of 2014) still carry their own book, close button and page turns; the others
       * survive as the later handbook's pages, made for its frame (catalog/petcatalog/
       * petcatalogcontainer: PetCatalogContainer). Without it a player who turned the first page
       * could not close the book nor turn on. The frame is given to the catalog, the cover and the
       * last page shown without it as before (the catalog's cc, cf and hc, as the later
       * configuration has them). Returns whether the catalog was found.
       */
      public static function fixCatalogs() : Boolean
      {
         try
         {
            var c:Object = ConfigReader.instance.getCatalog("120627");
            if(c == null)
            {
               return false;
            }
            c.containerClass = "mmo.catalog.petcatalog.PetCatalogContainer";
            c.containerFile = "catalog/petcatalog/petcatalogcontainer";
            c.hasCover = 1;
            return true;
         }
         catch(e:Error)
         {
            Trace.log("the 精灵手册's frame: " + e.message);
         }
         return false;
      }

      /**
       * The scenes of October 2014 to December 2015, which the configuration of September 2014 does
       * not have yet: the rows of the live configuration's <roomMap> numbered after its own, up to
       * 圣诞乐园 2015 (mmo.revival.Scenes2015, tools/gen_scenes2015.py), added the same way. Their
       * scenes' code is in the scene service (scene/sceneservice, a later copy). Returns how many.
       */
      public static function addScenes2015() : int
      {
         try
         {
            return addRows(Scenes2015.ROWS, "revival2015");
         }
         catch(e:Error)
         {
            Trace.log("the scenes of 2015: " + e.message);
         }
         return 0;
      }

      /** Adds the <r> rows of `xml` that the configuration lacks, as the 2014 ConfigReader adds a
       *  row (getConfigRooms), each marked with `mark`. */
      private static function addRows(xml:String, mark:String) : int
      {
         var added:int = 0;
         var maps:Object = ConfigReader.instance.getsceneMaps();
         var rowRe:RegExp = /<r\s[^>]*>/g;
         var r:Object;
         while((r = rowRe.exec(xml)) != null)
         {
            var at:Object = {};
            var attrRe:RegExp = /(\w+)\s*=\s*"([^"]*)"/g;
            var m:Object;
            while((m = attrRe.exec(String(r[0]))) != null)
            {
               at[m[1]] = m[2];
            }
            if(!at.nm || !at.swf || maps[at.nm] != null)
            {
               continue;
            }
            var row:Object = {
               "swf":at.swf,
               "room":at.rm || at.nm,
               "id":int(at.id),
               "owner":at.owner || "",
               "isGame":at.game == "1",
               "desc":at.desc || at.nm,
               "mu":at.mu || "",
               "loadingSprite":at.ls || "",
               "mapscene":at.ms || "",
               "width":int(at.width),
               "height":int(at.height),
               "mf":at.mf || "",
               "mcls":at.mcls || "",
               "sfh":Number(at.sfh),
               "sfv":Number(at.sfv),
               "isvip":at.isvip == "1",
               "es":at.es != "false",
               "movies":{}
            };
            if(at.rescls)
            {
               // the live rows name their pictures' class (getSceneResClass)
               row["rescls"] = at.rescls;
            }
            row[mark] = true;
            maps[at.nm] = row;
            added++;
         }
         return added;
      }

      /** The 2014 configuration has no scene that is switched off. */
      // REVIVAL: every scene plays music. The 2014 configuration gives each row its piece (mu;
      // most rows the town's music/ms_home); four rows have none, one spells the folder "mussic",
      // and music/ms_zuma is lost: those get music/ms_home, as most scenes of 2014. Answers how
      // many rows it changed.
      public static function fixSceneMusic() : int
      {
         var n:int = 0;
         try
         {
            var maps:Object = ConfigReader.instance.getsceneMaps();
            for(var name:String in maps)
            {
               var m:Object = maps[name];
               var mu:String = m["mu"] == null ? "" : String(m["mu"]);
               if(mu.indexOf("mussic/") == 0)
               {
                  mu = "music/" + mu.substr(7);
               }
               if(mu == "" || mu == "music/ms_zuma")
               {
                  mu = "music/ms_home";
               }
               if(mu != m["mu"])
               {
                  m["mu"] = mu;
                  n++;
               }
            }
         }
         catch(e:Error)
         {
         }
         return n;
      }

      /** The later ConfigReader.hasFilterActs (activities and scene scripts held back while a
       * filter of activities loads): the 2014 configuration has no such filter, so false. */
      public static function hasFilterActs() : Boolean
      {
         var c:Object = ConfigReader.instance;
         return "hasFilterActs" in c ? Boolean(c["hasFilterActs"]) : false;
      }

      /**
       * Whether a configuration row is on now (the live BootLoader's checkXmlIsShow, which the later
       * scene script, activity and task services call; mmo.play.BootLoader names it too): its startTime and endTime against the
       * server's clock, its region (the mainland's). REBUILT: the 2014 BootLoader is lost; the
       * live one's checks of zones, Taiwan times and page parameters are left out (none of them
       * applies to the single-player revival).
       */
      /**
       * Scene scripts whose scene parts the surviving scene file no longer has: 宝石山挖矿
       * (interactext/digstone) works the mine of 宝石山's picture of 2012–2014 (its digArea,
       * btnAd and btnBuyItem); the only copy of the scene is its picture of December 2014, where
       * 宝石探险 (the jewel game) took the mine's place. Left out instead of stopping on them.
       */
      private static const NO_SCENE_FOR:Array = ["interactext/digstone"];

      /**
       * Scene objects of the 2014 configuration (newactivitysceneobjectconfig: the row's name and its
       * scene) left out at the player's request: 兑钻送海神波塞冬 (exchange4angel, shown as 兑钻送火神
       * 普罗米修斯 after its turn) on 奥奇广场 and VIP广场, and 1钻经验步步高 (onediamondexp) on 奥奇广场.
       */
      private static const LEFT_OUT_OBJECTS:Array = ["square/exchange4angel", "vipsquare/exchange4angel", "square/onediamondexp"];

      /**
       * Scene scripts left out at the player's request (iconfig rows by their file): 修炼兑换
       * (interactext/xiulianexchange, its figure on 奥奇广场) and 战斗力狂飙仪
       * (interactext/powerupengine, its sign on 奥奇广场). Each puts its figure on 奥奇广场 only.
       */
      private static const LEFT_OUT_SCRIPTS:Array = ["interactext/xiulianexchange/xiulianexchange", "interactext/powerupengine/powerupengine"];

      public static function checkXmlIsShow(x:XML) : Boolean
      {
         if(x == null)
         {
            return true;
         }
         if(x.@file != undefined && (NO_SCENE_FOR.indexOf(String(x.@file)) >= 0 || LEFT_OUT_SCRIPTS.indexOf(String(x.@file)) >= 0))
         {
            return false;
         }
         try
         {
            if(String(x.localName()) == "s" && x.parent() != null && x.parent().@name != undefined && LEFT_OUT_OBJECTS.indexOf(String(x.parent().@name) + "/" + String(x.@name)) >= 0)
            {
               return false;
            }
         }
         catch(e:Error)
         {
         }
         return checkObjIsShow({
            "startTime":String(x.@startTime),
            "endTime":String(x.@endTime),
            "region":(x.@region == undefined ? undefined : String(x.@region))
         });
      }

      /** The same for a row read into an object. */
      public static function checkObjIsShow(o:Object) : Boolean
      {
         if(o == null)
         {
            return true;
         }
         var now:Number = DateUtil.getServerTimeInMS();
         if(o["startTime"] && String(o["startTime"]) != "" && now < DateUtil.parseDate(String(o["startTime"]), true).getTime())
         {
            return false;
         }
         if(o["endTime"] && String(o["endTime"]) != "" && now > DateUtil.parseDate(String(o["endTime"]), true).getTime())
         {
            return false;
         }
         if(o["region"] != undefined && String(o["region"]).split(",").indexOf(RegionInfo.region) == -1)
         {
            return false;
         }
         return true;
      }

      public static function getSceneOffline(name:String) : Boolean
      {
         return false;
      }

      /** The class of a scene's resources: the 2014 scene entries name none (the live ones have rescls). */
      public static function getSceneResClass(name:String) : String
      {
         var m:Object = ConfigReader.instance.getsceneMaps()[name];
         if(m != null && m["rescls"] != null)
         {
            return String(m["rescls"]);
         }
         // The scene SWFs export their pictures as <scene class>_Res (scene/square.swf:
         // mmo.scene.square.Square_Res); the scene class is the scene service's.
         try
         {
            var cls:Class = ServiceContainer.instance.getService("SceneService").getSceneClass(name) as Class;
            if(cls != null)
            {
               return getQualifiedClassName(cls).replace("::", ".") + "_Res";
            }
         }
         catch(e:Error)
         {
         }
         return "mmo.scene." + name + "." + name.charAt(0).toUpperCase() + name.substr(1) + "_Res";
      }

      /** The places of the world map's "recent" list (the live loader's ConfigReader keeps them). */
      public static const SHOW_RECENT_PLACES_NUM:int = 6;

      public static var historyScenes:Array = [];

      public static function setHistoryScene(name:String) : void
      {
         if(ConfigReader.instance.getsceneMaps()[name] == null || historyScenes.indexOf(name) != -1)
         {
            return;
         }
         historyScenes.unshift(name);
         if(historyScenes.length > SHOW_RECENT_PLACES_NUM)
         {
            historyScenes.splice(SHOW_RECENT_PLACES_NUM, historyScenes.length - SHOW_RECENT_PLACES_NUM);
         }
      }

      /** The first room after the login: the 2014 configuration's <defaultRoom> for a player of
       *  level 1–30 (config.swf?140929: square, 31–60 heropalace, 61–100 guoqing2014). */
      /** The scene a player on the newbie quests starts in, or "" (the 2014 SceneManager
       *  .loadDefaultScene). The newbie quests are those of 2012 (this game's taskext/task0, task1):
       *  quest 0 in the 精灵中心's copy; quest 1 by its step, in the copies of the scenes its script
       *  runs in (tools/gen_taskdefines2014.py). */
      public static function newbieScene() : String
      {
         try
         {
            var tasks:ITaskService = ServiceContainer.getService(ITaskService) as ITaskService;
            if(tasks == null)
            {
               return "";
            }
            if(tasks.isUserTaskDoing(0))
            {
               return "petcentercopy";
            }
            if(tasks.isUserTaskDoing(1))
            {
               var scenes:Array = ["", "itemshopcopy", "petcentercopy", "formationcentercopy", "formationcentercopy",
                  "hospitalcopy", "hospitalcopy", "hospitalcopy"];
               var step:int = tasks.getUserTask(1).curStepId;
               return step >= 1 && step < scenes.length ? String(scenes[step]) : "petcentercopy";
            }
         }
         catch(e:Error)
         {
         }
         return "";
      }

      public static function loginDefaultScene() : String
      {
         return "square";
      }
   }
}
