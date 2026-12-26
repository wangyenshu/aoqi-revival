// REVIVAL: the doors of the 精灵副本 (pet dungeons) in their scenes. The scene files and classes are
// later copies, from after the dungeons were closed: the doors are still drawn, but no click opens
// them. The 2014 configuration still says where each one was (bconfig's guide arrows: the key
// <zone>petfb, its scene and the point the arrow shows): 童年幻境 on 风铃路口, 蓝龙神庙 on 蓝龙湾, 草原迷宫
// on 流星草原, 炽焰溶洞 on 末日山, 闪电遗迹 on 落泪崖, 镜花水月 on 天地一半. Each gets a round place to click
// there (RECONSTRUCTED: its size), which opens the dungeon's panel (IPetFbService.showFBMainPanel)
// as the doors did. play/BootLoader installs it.
//
// The same for the counters of the 道具店 (itemshop, itemshopcopy): the later scene class still has
// their handlers (mmo.scene.itemshop.ItemShop onShoppingClick, onClickBuyPet, onHandBookClick) but no
// longer adds them, so the counter, the 精灵 egg machine and the 材料手册 on the wall took no clicks.
// They open what those handlers opened: the 商城 on its 道具 page and on its 精灵 page, and the 材料
// 手册's 经验 page.
//
// And the 家具店 (furnitureshop): its later scene class still has the 2014 shop's handlers (the two
// furniture catalogs, 优品家具 and 精品家具, at FURNITURE_CATALOG_POS) and its scene file still has
// their icons (mmo.scene.furnitureshop.FurnitureCatalogIcon, VipFurnitureCatalogIcon), but nothing
// puts them in the room any more: they are put back at their places and open the catalogs
// (IBookService.showCatalog: 家具手册-小美优品 and 家具手册-钻石精品), where the furniture is bought.
//
// And 七宝神殿 (seventemple): its script (interactext/seventemple, a later copy of 2019) answers its
// init at once and never puts its map into the scene, so the six doors to the 道 and the door to 飞龙
// 圣殿 took no clicks. The script's own map (mmo.interact.ext.seventemple.Map_res: temple1–6, their
// tips, icon1–6, dragonDoor) is put into the scene as the script would have: each temple opens its
// 道 (goSceneArray: renzhedao, kungfudao, fairydao, superdao, skydao, ghostdao), the dragon door
// 飞龙圣殿; a 道's icon is grey until its guard (8–13 of 王者之路) is beaten (the script greyed those
// after the next guard; the 道 are open in any order in 2014).
package mmo.revival
{
   import flash.display.DisplayObjectContainer;
   import flash.display.InteractiveObject;
   import flash.display.Sprite;
   import flash.events.MouseEvent;
   import mmo.common.utils.tips.TipsManager;
   import mmo.interfaces.ServiceContainer;
   import mmo.interfaces.petfb.IPetFbService;
   import mmo.interfaces.rmbshoppingmall.IRmbShoppingMallPanel;
   import mmo.interfaces.materialhandbook.IMaterialHandbookService;
   import mmo.interfaces.catalog.IBookService;
   import flash.utils.getDefinitionByName;
   import flash.system.ApplicationDomain;
   import flash.display.DisplayObject;
   import mmo.play.scene.SceneManager;
   import mmo.play.scene.SceneManagerEvent;
   import mmo.loader.scheduler.ResScheduler;
   import mmo.interfaces.kingroad.IKingRoadService;
   import flash.filters.ColorMatrixFilter;

   public class SceneDoors2014
   {
      // scene → [the dungeon's name in the panel, x, y (the 2014 arrow's point), its tip]
      private static const DOORS:Object = {
         "windbellcrossing": ["fbchildhood", 458, 100, "童年幻境副本"],
         "bluedragonbay": ["fbbluedragonbay", 730, 270, "蓝龙神庙副本"],
         "fallingstargrass": ["fbgrassmaze", 151, 137, "草原迷宫副本"],
         "doomsdaymountain": ["chiyanrongdong", 227, 375, "炽焰溶洞副本"],
         "cryingcliff": ["shandianyiji", 529, 184, "闪电遗迹副本"],
         "halfheavenandearth": ["jinghuashuiyue", 166, 271, "镜花水月副本"]
      };

      private static const RADIUS:int = 55;

      private static var installed:Boolean = false;

      public function SceneDoors2014()
      {
         super();
      }

      public static function install() : void
      {
         if(installed)
         {
            return;
         }
         installed = true;
         SceneManager.getInstance().addEventListener(SceneManagerEvent.SCENE_INITED, onScene);
      }

      private static function onScene(e:SceneManagerEvent) : void
      {
         try
         {
            var name:String = SceneManager.getInstance().loadedSceneInfo.sceneName;
            if(name == "itemshop" || name == "itemshopcopy")
            {
               shopCounters();
               return;
            }
            if(name == "furnitureshop")
            {
               furnitureCatalogs();
               return;
            }
            if(name == "seventemple")
            {
               sevenTemple();
               return;
            }
            var door:Array = DOORS[name] as Array;
            if(door == null)
            {
               return;
            }
            var scene:Object = SceneManager.getInstance().loadedSceneInfo.scene;
            var layer:DisplayObjectContainer = scene == null ? null : scene.foreGround as DisplayObjectContainer;
            if(layer == null || layer.getChildByName("revivalFbDoor") != null)
            {
               return;
            }
            var spot:Sprite = new Sprite();
            spot.name = "revivalFbDoor";
            spot.graphics.beginFill(0xFFFFFF, 0);
            spot.graphics.drawCircle(0, 0, RADIUS);
            spot.graphics.endFill();
            spot.x = door[1];
            spot.y = door[2];
            spot.buttonMode = true;
            spot.useHandCursor = true;
            var fb:String = door[0];
            spot.addEventListener(MouseEvent.CLICK, function(ev:MouseEvent):void
            {
               ev.stopImmediatePropagation();
               ServiceContainer.tryGetService(IPetFbService, function(s:IPetFbService, p:Object):void
               {
                  s.showFBMainPanel(fb);
               });
            });
            layer.addChild(spot);
            TipsManager.getInstance().addTips(spot, door[3]);
            Trace.log("the door of " + door[3] + " on " + name);
         }
         catch(err:Error)
         {
            Trace.log("the dungeon door of " + name + ": " + err.message);
         }
      }

      /** [the icon's class in the scene file, the catalog (CatalogNames), its tip, x, y] (FurnitureShop's
       *  FURNITURE_CATALOG_POS and tips). */
      private static const FURNITURE_CATALOGS:Array = [
         ["mmo.scene.furnitureshop.FurnitureCatalogIcon", "120520", "优品家具", 543.9, 174.25],
         ["mmo.scene.furnitureshop.VipFurnitureCatalogIcon", "120521", "精品家具", 656.5, 174.25]
      ];

      private static function furnitureCatalogs() : void
      {
         var scene:Object = SceneManager.getInstance().loadedSceneInfo.scene;
         var layer:DisplayObjectContainer = scene.foreGround as DisplayObjectContainer;
         if(layer == null || layer.getChildByName("revivalCatalog0") != null)
         {
            return;
         }
         for(var i:int = 0; i < FURNITURE_CATALOGS.length; i++)
         {
            var c:Array = FURNITURE_CATALOGS[i] as Array;
            var icon:InteractiveObject = null;
            try
            {
               // the class is the scene file's: in the domain the scene's pictures were loaded into
               var dom:ApplicationDomain = null;
               try
               {
                  dom = SceneManager.getInstance().loadedSceneInfo.applicationDomain;
               }
               catch(e1:Error)
               {
               }
               var cls:Class = (dom != null && dom.hasDefinition(String(c[0])) ? dom.getDefinition(String(c[0])) : getDefinitionByName(String(c[0]))) as Class;
               icon = new cls() as InteractiveObject;
            }
            catch(e:Error)
            {
               Trace.log("家具店: no " + c[0]);
               continue;
            }
            icon.name = "revivalCatalog" + i;
            icon.x = Number(c[3]);
            icon.y = Number(c[4]);
            var book:String = String(c[1]);
            icon.addEventListener(MouseEvent.CLICK, catalogOpener(book));
            layer.addChild(icon);
            TipsManager.getInstance().addTips(icon, String(c[2]));
         }
         Trace.log("家具店: the catalogs");
      }

      private static function catalogOpener(book:String) : Function
      {
         return function(ev:MouseEvent):void
         {
            ev.stopImmediatePropagation();
            ServiceContainer.tryGetService(IBookService, function(b:IBookService, p:Object):void
            {
               b.showCatalog(book);
            });
         };
      }

      /** MallPanel's pages (rebuild/src/mall2014): 推荐, 礼包, 服装, 精灵, 道具. */
      private static const MALL_PETS:int = 3;
      private static const MALL_ITEMS:int = 4;

      private static const DAO_SCENES:Array = ["renzhedao", "kungfudao", "fairydao", "superdao", "skydao", "ghostdao"];
      private static const DAO_NAMES:Array = ["忍者道", "功夫道", "精灵道", "超级道", "天空道", "幽冥道"];

      private static function sevenTemple() : void
      {
         var scene:Object = SceneManager.getInstance().loadedSceneInfo.scene;
         var bg:DisplayObjectContainer = scene == null ? null : scene.backGround as DisplayObjectContainer;
         if(bg == null || bg.getChildByName("revivalSevenTemple") != null)
         {
            return;
         }
         ResScheduler.getResource("interactext/seventemple/seventemple", function(map:Sprite):void
         {
            if(map == null || SceneManager.getInstance().loadedSceneInfo.sceneName != "seventemple")
            {
               return;
            }
            map.name = "revivalSevenTemple";
            bg.addChild(map);
            for(var i:int = 1; i <= 6; i++)
            {
               var temple:Sprite = map.getChildByName("temple" + i) as Sprite;
               if(temple != null)
               {
                  TipsManager.getInstance().addTips(temple, DAO_NAMES[i - 1]);
                  temple.buttonMode = true;
                  temple.addEventListener(MouseEvent.CLICK, goDao(DAO_SCENES[i - 1]));
               }
               var tips:Sprite = map.getChildByName("templeTips" + i) as Sprite;
               if(tips != null)
               {
                  tips.mouseEnabled = false;
                  tips.mouseChildren = false;
               }
            }
            var door:Sprite = map.getChildByName("dragonDoor") as Sprite;
            if(door != null)
            {
               door.buttonMode = true;
               door.mouseChildren = false;
               TipsManager.getInstance().addTips(door, "飞龙圣殿");
               door.addEventListener(MouseEvent.CLICK, goDao("dragonsquare"));
            }
            ServiceContainer.tryGetService(IKingRoadService, function(k:IKingRoadService, p:Object):void
            {
               var grey:Function = function(... rest):void
               {
                  for(var j:int = 1; j <= 6; j++)
                  {
                     var icon:DisplayObject = map.getChildByName("icon" + j);
                     if(icon != null)
                     {
                        icon.filters = k.isChallenge(7 + j) ? [] : [new ColorMatrixFilter([0.3086, 0.6094, 0.082, 0, 0, 0.3086, 0.6094, 0.082, 0, 0, 0.3086, 0.6094, 0.082, 0, 0, 0, 0, 0, 1, 0])];
                     }
                  }
               };
               grey();
            });
            Trace.log("七宝神殿: the six doors to the 道 and the door to 飞龙圣殿");
         }, "mmo.interact.ext.seventemple.Map_res");
      }

      private static function goDao(scene:String) : Function
      {
         return function(e:MouseEvent):void
         {
            e.stopImmediatePropagation();
            SceneManager.getInstance().loadScene(scene);
         };
      }

      private static function shopCounters() : void
      {
         var scene:Object = SceneManager.getInstance().loadedSceneInfo.scene;
         var wire:Function = function(layerName:String, button:String, act:Function):void
         {
            var layer:DisplayObjectContainer = scene[layerName] as DisplayObjectContainer;
            var b:InteractiveObject = layer == null ? null : layer.getChildByName(button) as InteractiveObject;
            if(b == null || b.hasEventListener(MouseEvent.CLICK))
            {
               return;
            }
            b.addEventListener(MouseEvent.CLICK, function(ev:MouseEvent):void
            {
               ev.stopImmediatePropagation();
               act();
            });
            Trace.log("道具店: " + button);
         };
         var mall:Function = function(page:int):Function
         {
            return function():void
            {
               ServiceContainer.tryGetService(IRmbShoppingMallPanel, function(m:IRmbShoppingMallPanel, p:Object):void
               {
                  m.showRmbShoppingMallPanel(page);
               });
            };
         };
         wire("backGround", "btnShopping", mall(MALL_ITEMS));
         wire("foreGround", "btnBuyPet", mall(MALL_PETS));
         wire("backGround", "materialhandbook", function():void
         {
            ServiceContainer.tryGetService(IMaterialHandbookService, function(h:IMaterialHandbookService, p:Object):void
            {
               h.show(0);
            });
         });
      }
   }
}
