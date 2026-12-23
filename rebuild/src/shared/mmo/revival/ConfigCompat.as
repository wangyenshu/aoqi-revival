// REVIVAL: what the live scene engine asks the live loader's ConfigReader that the 2014 one does
// not have (tools/data/core-patches.json points the calls here).
package mmo.revival
{
   import flash.utils.getDefinitionByName;
   import flash.utils.getQualifiedClassName;
   import mmo.config.ConfigReader;
   import mmo.interfaces.ServiceContainer;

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
            var maps:Object = ConfigReader.instance.getsceneMaps();
            var comment:RegExp = /<!--([\s\S]*?)-->/g;
            var c:Object;
            while((c = comment.exec(section)) != null)
            {
               var rowRe:RegExp = /<r\s[^>]*>/g;
               var r:Object;
               while((r = rowRe.exec(String(c[1]))) != null)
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
                  maps[at.nm] = {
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
                     "movies":{},
                     "revivalSwitchedOff":true
                  };
                  added++;
               }
            }
         }
         catch(e:Error)
         {
            Trace.log("the switched-off scenes: " + e.message);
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
      public static function loginDefaultScene() : String
      {
         return "square";
      }
   }
}
