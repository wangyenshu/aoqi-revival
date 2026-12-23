// LATER: decompiled from the live map/map_service.swf (the 2014 copy is lost), written by tools/gen_module.py.
package mmo.map.panel
{
   import flash.display.DisplayObject;
   import flash.display.Sprite;
   import flash.system.ApplicationDomain;
   import mmo.common.DisplayUtil;
   import mmo.common.ProgressFullSprite;
   import mmo.common.dialog.NewDialog;
   import mmo.common.loader.LoadResUtil;
   import mmo.common.utils.panel.modaldialog.ModalDialogManager;
   import mmo.interfaces.IShowPanel;
   import mmo.interfaces.ServiceContainer;
   import mmo.interfaces.club.IClubService;
   import mmo.interfaces.duelfield.IDuelField;
   import mmo.interfaces.interacthelper.IInteractHelper;
   import mmo.interfaces.petmarket.IPetMarketService;
   import mmo.interfaces.petpark.IPetParkService;
   import mmo.interfaces.scene.SceneNames;
   import mmo.interfaces.survey.ISurvey;
   import mmo.interfaces.team.ITeamService;
   import mmo.interfaces.userdata.IUserDataService;
   import mmo.loader.domain.ApplicationDomainGetter;
   import mmo.map.config.MapServiceConfig;
   import mmo.map.config.TileStaticsItem;
   import mmo.play.dialog.InteractUtil;
   import mmo.play.scene.SceneManager;
   
   public class MapServiceUtil
   {
      
      private static var _resDomain:ApplicationDomain;
      
      public function MapServiceUtil()
      {
         super();
      }
      
      public static function getInstance(param1:String) : *
      {
         var _loc2_:* = null;
         if(_resDomain.hasDefinition(param1))
         {
            _loc2_ = new (_resDomain.getDefinition(param1))();
         }
         return _loc2_;
      }
      
      public static function get resDomain() : ApplicationDomain
      {
         if(_resDomain == null)
         {
            _resDomain = ApplicationDomainGetter.getTempDomain();
         }
         return _resDomain;
      }
      
      public static function set resDomain(param1:ApplicationDomain) : void
      {
         _resDomain = param1;
      }
      
      public static function releaseDomain() : void
      {
         _resDomain = null;
      }
      
      public static function onDuelField() : void
      {
         ProgressFullSprite.show(false);
         ServiceContainer.instance.tryGetService(IDuelField,function(param1:IDuelField, param2:Object):*
         {
            ProgressFullSprite.close();
            param1.showMainPanel();
         });
      }
      
      public static function onPetParkService() : void
      {
         var _loc1_:IPetParkService = ServiceContainer.getService(IPetParkService) as IPetParkService;
         _loc1_.enterPetPark();
      }
      
      public static function onArcheology() : void
      {
         ProgressFullSprite.show(false);
         ServiceContainer.tryGetService("Archeology",function(param1:IShowPanel, param2:Object):*
         {
            ProgressFullSprite.close();
            param1.showPanel();
         });
      }
      
      public static function onGodFighterArea() : void
      {
         ProgressFullSprite.show(false);
         ServiceContainer.tryGetService("GodFighterArea",function(param1:IShowPanel, param2:Object):*
         {
            ProgressFullSprite.close();
            param1.showPanel();
         });
      }
      
      public static function onPetMarketService() : void
      {
         ProgressFullSprite.show(false);
         ServiceContainer.tryGetService(IPetMarketService,function(param1:IPetMarketService, param2:Object):*
         {
            ProgressFullSprite.close();
            param1.enter();
         });
      }
      
      public static function onClubService() : void
      {
         ProgressFullSprite.show(false);
         ServiceContainer.instance.tryGetService(IClubService,function(param1:IClubService, param2:Object):*
         {
            ProgressFullSprite.close();
            param1.enterClub();
         });
      }
      
      public static function addStatisticsByKey(param1:String) : void
      {
         var _loc4_:Array = null;
         var _loc5_:int = 0;
         var _loc2_:ISurvey = ServiceContainer.getService(ISurvey) as ISurvey;
         var _loc3_:TileStaticsItem = MapServiceConfig.STATISTICS_CONFIG.getValue(param1);
         if(_loc3_ != null)
         {
            _loc4_ = _loc3_.statIds;
            for each(_loc5_ in _loc4_)
            {
               _loc2_.sendStatisticsInTwoMin(_loc5_);
            }
         }
      }
      
      public static function showHeroIslandAdPanel() : void
      {
         var _loc1_:IInteractHelper = ServiceContainer.getService(IInteractHelper);
         _loc1_.addGuideArrowByKey("heroisaland",true);
      }
      
      public static function checkBattlePower(param1:String) : Boolean
      {
         var _loc2_:IUserDataService = ServiceContainer.getService(IUserDataService);
         var _loc3_:String = param1.charAt(param1.length - 1);
         var _loc4_:int = int(param1.substring(0,param1.length - 1));
         switch(_loc3_)
         {
            case "+":
               return _loc2_.getHistoryMaxBattlePower() >= _loc4_;
            case "-":
               return _loc2_.getHistoryMaxBattlePower() < _loc4_;
            default:
               return false;
         }
      }
      
      public static function jumpScene(param1:String) : void
      {
         var _loc2_:ITeamService = null;
         var _loc3_:ITeamService = null;
         ModalDialogManager.getInstance().clearAll();
         if(param1 == "farm")
         {
            InteractUtil.enterUserFarm();
         }
         else if(param1 == "home")
         {
            InteractUtil.loadUserHouse();
         }
         else if(param1 == "fairy" || param1 == "hero")
         {
            MapServiceUtil.showHeroIslandAdPanel();
         }
         else if(param1 == "petmarket")
         {
            _loc2_ = ServiceContainer.instance.getService(ITeamService);
            if(_loc2_.getMyTeam() != null)
            {
               NewDialog.showFailMessage("组队状态下不允许进入宠物市场！");
               return;
            }
            MapServiceUtil.onPetMarketService();
         }
         else if(param1 == "petparkscene")
         {
            MapServiceUtil.onPetParkService();
         }
         else if(param1 == "archeology" || param1 == SceneNames.NEW_ARCHAEOLOGY)
         {
            _loc3_ = ServiceContainer.instance.getService(ITeamService);
            if(_loc3_.getMyTeam() != null)
            {
               NewDialog.showFailMessage("组队状态下不允许进入考古场！");
               return;
            }
            MapServiceUtil.onArcheology();
         }
         else if(param1 == "wangzhebattle")
         {
            MapServiceUtil.onGodFighterArea();
         }
         else if(param1 == "duel")
         {
            MapServiceUtil.onDuelField();
         }
         else if(param1 == "cookservice")
         {
            InteractUtil.getService("btnGetService_CookService_showMainPanel");
         }
         else
         {
            SceneManager.getInstance().loadScene(param1);
         }
      }
      
      public static function loadSceneIcon(param1:String, param2:int, param3:int) : Sprite
      {
         var container:Sprite = null;
         var icon:Sprite = null;
         var clsName:String = null;
         var typeName:String = param1;
         var width:int = param2;
         var height:int = param3;
         container = new Sprite();
         clsName = MapServiceConfig.SCENE_ICON_CLS + typeName;
         if(_resDomain.hasDefinition(clsName))
         {
            icon = getInstance(clsName);
            container.addChild(icon);
            DisplayUtil.scaleDisplay(icon,width,height);
         }
         else
         {
            LoadResUtil.getResInDomian(MapServiceConfig.SCENE_ICON_URL + typeName,clsName,function(param1:DisplayObject):void
            {
               icon = getInstance(clsName);
               container.addChild(icon);
               DisplayUtil.scaleDisplay(icon,width,height);
            },_resDomain,false);
         }
         return container;
      }
   }
}

