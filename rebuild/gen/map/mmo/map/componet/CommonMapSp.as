// LATER: decompiled from the live map/map_service.swf (the 2014 copy is lost), written by tools/gen_module.py.
// REVIVAL: patched (tools/data/module-patches.json): the live world map has places of later years; the 2014 configuration does not know them, so they are hidden (the live map threw); its bar of common places (later) gives way to the bar of the world map of January 2013, the nearest surviving picture of it (mmo.revival.MapPlaces2014).
package mmo.map.componet
{
   import flash.display.InteractiveObject;
   import mmo.revival.MapPlaces2014;
   import flash.display.MovieClip;
   import flash.display.Sprite;
   import flash.events.MouseEvent;
   import flash.geom.Point;
   import mmo.common.DisplayUtil;
   import mmo.common.eventdispatcher.CommonEvent;
   import mmo.common.eventdispatcher.CommonEventDispatcher;
   import mmo.common.utils.tips.TipsManager;
   import mmo.config.ConfigReader;
   import mmo.interfaces.ServiceContainer;
   import mmo.interfaces.scene.SceneNames;
   import mmo.interfaces.userdata.IUserDataService;
   import mmo.loader.error.HttpCollectClientLogService;
   import mmo.map.config.MapServiceConfig;
   import mmo.map.panel.MapServiceUtil;
   import mmo.map.tips.TipsResourceReader;
   import mmo.play.scene.SceneManager;
   
   public class CommonMapSp extends Sprite
   {
      
      private static const WEEKLY_SCENE_ICON_CLS:String = "mmo.map.WeekySceneIcon_Res";
      
      private static const NEW_USER_SCENE_ICON_CLS:String = "mmo.map.NewUserSceneIcon_Res";
      
      private static const COLLECT_BIG_DATA_SCENE:Array = [SceneNames.HERO_PALACE,SceneNames.HOSPITAL,SceneNames.BUSINESS,SceneNames.SQUARE,SceneNames.VIP_SQUARE,SceneNames.AO_QI_PRACTICE_ROOM,SceneNames.XINGSHEN];
      
      private static const ArrayWeeklyIconPoints:Array = [new Point(487.45,459.45),new Point(392.45,463.8),new Point(580.45,461.55)];
      
      private static const ArrayWeeklyIconScales:Array = [1.2,0.9,0.9];
      
      private var _res:Sprite;
      
      private var _newUserSceneIcon:MovieClip;
      
      private var _tx:MovieClip;
      
      private var _icons:Vector.<MovieClip> = new Vector.<MovieClip>();
      
      private var _hotIconGroupSp:HotIconGroupSp;
      
      private var _userDataService:IUserDataService = ServiceContainer.getService(IUserDataService);
      
      public function CommonMapSp()
      {
         super();
         this._res = MapServiceUtil.getInstance(MapServiceConfig.COMMON_ICONS_CLS);
         this.init();
         this.addChild(this._res);
         MapPlaces2014.bar2013(this,this._res,MapServiceUtil.jumpScene);
         this.showTouXiang();
      }
      
      public function onAdd2Stage() : void
      {
         this.showTouXiang();
         this._hotIconGroupSp.onAdd2Stage();
      }
      
      public function onRemoveFromStage() : void
      {
         DisplayUtil.stopAndRemove(this._tx);
         this._hotIconGroupSp.onRemoveFromStage();
      }
      
      private function init() : void
      {
         this._tx = MapServiceUtil.getInstance(MapServiceConfig.TOU_XIANG);
         this._tx.mouseEnabled = false;
         this.addHotIconsSp();
         this.addWeeklyIcon();
         this.initCommonMap();
         this.initCommomMapListener();
      }
      
      private function addHotIconsSp() : void
      {
         var _loc1_:Sprite = this._res["hotIconContainer"];
         if(this._hotIconGroupSp == null)
         {
            this._hotIconGroupSp = new HotIconGroupSp("common");
            _loc1_.addChild(this._hotIconGroupSp);
         }
      }
      
      private function addWeeklyIcon() : void
      {
         var _loc3_:Object = null;
         var _loc4_:MovieClip = null;
         if(!this.isReachTargetPower())
         {
            return;
         }
         var _loc1_:Array = TipsResourceReader.instance.weeklySceneData;
         if(_loc1_ == null)
         {
            _loc1_ = [];
         }
         var _loc2_:int = int(_loc1_.length);
         _loc2_ = Math.min(_loc2_,ArrayWeeklyIconPoints.length);
         var _loc5_:int = 0;
         while(_loc5_ < _loc2_)
         {
            _loc3_ = _loc1_[_loc5_];
            _loc4_ = MapServiceUtil.getInstance(WEEKLY_SCENE_ICON_CLS);
            new WeeklySceneIcon(_loc4_,_loc3_["name"],_loc3_["desc"],ArrayWeeklyIconPoints[_loc5_],70);
            _loc4_.scaleX = _loc4_.scaleY = ArrayWeeklyIconScales[_loc5_];
            this._res.addChild(_loc4_);
            _loc5_++;
         }
      }
      
      private function isReachTargetPower() : Boolean
      {
         var _loc1_:int = int(this._userDataService.getHistoryMaxBattlePower());
         return _loc1_ >= 0;
      }
      
      private function initCommonMap() : void
      {
         var _loc2_:MovieClip = null;
         var _loc1_:int = 0;
         while(_loc1_ < this._res.numChildren)
         {
            _loc2_ = this._res.getChildAt(_loc1_) as MovieClip;
            if(null != _loc2_)
            {
               if(_loc2_ != null && _loc2_.name.indexOf(MapServiceConfig.BUTTON_NAME_PREFIX) != -1)
               {
                  _loc2_.mouseChildren = false;
                  _loc2_.buttonMode = true;
                  this._icons.push(_loc2_);
               }
            }
            _loc1_++;
         }
      }
      
      private function initCommomMapListener() : void
      {
         var _loc2_:MovieClip = null;
         var _loc3_:int = 0;
         var _loc4_:String = null;
         var _loc5_:String = null;
         var _loc1_:Array = [];
         for each(_loc2_ in this._icons)
         {
            _loc1_.push(_loc2_);
            _loc3_ = int(this._userDataService.getHistoryMaxBattlePower());
            _loc4_ = _loc2_.name.split("_")[1];
            _loc2_.addEventListener(MouseEvent.CLICK,this.onButtonClick);
            _loc2_.addEventListener(MouseEvent.ROLL_OVER,this.onRollOverFun);
            _loc2_.addEventListener(MouseEvent.ROLL_OUT,this.onRollOutFun);
            _loc5_ = ConfigReader.instance.getSceneDescription(_loc4_);
            if(_loc5_ == null)
            {
               _loc2_.visible = false;
               continue;
            }
            TipsManager.getInstance().addTips(_loc2_,_loc5_);
         }
         CommonEventDispatcher.instance.dispatchEvent(new CommonEvent("KEI_Event_onMapShow",{"placeIcons":_loc1_}));
      }
      
      private function onButtonClick(param1:MouseEvent) : void
      {
         var _loc4_:String = null;
         var _loc2_:String = (param1.currentTarget as InteractiveObject).name;
         var _loc3_:String = _loc2_.split("_")[1];
         if(COLLECT_BIG_DATA_SCENE.indexOf(_loc3_) != -1)
         {
            _loc4_ = ConfigReader.instance.getSceneDescription(_loc3_);
            HttpCollectClientLogService.collectBigData(27,_loc4_);
         }
         if(_loc2_.indexOf(MapServiceConfig.weeklyhotscene) != -1)
         {
            MapServiceUtil.addStatisticsByKey("weeklyhotscene");
         }
         else
         {
            MapServiceUtil.addStatisticsByKey(_loc2_);
         }
         MapServiceUtil.jumpScene(_loc3_);
      }
      
      private function onRollOverFun(param1:MouseEvent) : void
      {
         var _loc2_:MovieClip = param1.target as MovieClip;
         _loc2_.gotoAndPlay(2);
         this.showTouXiang();
      }
      
      private function onRollOutFun(param1:MouseEvent) : void
      {
         var _loc2_:MovieClip = param1.currentTarget as MovieClip;
         _loc2_.gotoAndPlay(7);
         this.showTouXiang();
      }
      
      private function showTouXiang() : void
      {
         var _loc3_:MovieClip = null;
         var _loc4_:String = null;
         var _loc1_:String = SceneManager.getInstance().loadedSceneInfo.sceneName;
         _loc1_.toLocaleLowerCase();
         var _loc2_:String = ConfigReader.instance.getMapScene(_loc1_);
         for each(_loc3_ in this._icons)
         {
            _loc4_ = _loc3_.name.split("_")[1];
            if(_loc2_ == _loc4_)
            {
               _loc3_.addChild(this._tx);
            }
         }
         MapPlaces2014.markHere(this._tx,_loc2_ || _loc1_);
      }
   }
}

