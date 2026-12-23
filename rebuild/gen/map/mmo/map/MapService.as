// LATER: decompiled from the live map/map_service.swf (the 2014 copy is lost), written by tools/gen_module.py.
package mmo.map
{
   import flash.display.Sprite;
   import flash.events.EventDispatcher;
   import flash.system.ApplicationDomain;
   import mmo.common.dialog.NewDialog;
   import mmo.interfaces.ServiceContainer;
   import mmo.interfaces.map.IMapService;
   import mmo.interfaces.survey.ISurvey;
   import mmo.loader.CustomLoader;
   import mmo.loader.CustomLoaderEvent;
   import mmo.loader.LoadingSpriteType;
   import mmo.loader.scheduler.ResPriority;
   import mmo.map.gamma.GammaManager;
   import mmo.map.panel.MapServiceUtil;
   
   public class MapService extends EventDispatcher implements IMapService
   {
      
      private static const MAP_RES_URL:String = "map/map_resource";
      
      private static const MAP_RES_CLS:String = "mmo.map.MapResource";
      
      private static const COMMON_ICON_URL:String = "map/common_icon";
      
      private static const AREA_MODULE_URL:String = "map/area_module";
      
      private static const SEARCH_GROUP_URL:String = "map/search_group";
      
      private static const TIP_RES_URL:String = "map/tip_resource";
      
      private static const HOT_ICON:String = "map/hot_icon";
      
      private static const WEELYSCENE_ICON:String = "map/weelyscene_icon";
      
      private var _map:MapBase;
      
      private var _resDomain:ApplicationDomain;
      
      public function MapService()
      {
         super();
      }
      
      public function init() : void
      {
         GammaManager.instance.init();
      }
      
      public function show() : void
      {
         this.addStatic();
         if(this._map != null && this._map.isShown)
         {
            return;
         }
         var _loc1_:Array = [];
         var _loc2_:CustomLoader = new CustomLoader(ResPriority.NORMAL,true,MapServiceUtil.resDomain);
         _loc1_.push(MAP_RES_URL);
         _loc1_.push(COMMON_ICON_URL);
         _loc1_.push(AREA_MODULE_URL);
         _loc1_.push(SEARCH_GROUP_URL);
         _loc1_.push(TIP_RES_URL);
         _loc1_.push(HOT_ICON);
         _loc1_.push(WEELYSCENE_ICON);
         _loc2_.addEventListener(CustomLoaderEvent.onLoadCompleted,this.onLoadComplete);
         _loc2_.addEventListener(CustomLoaderEvent.onError,this.onLoadError);
         _loc2_.load(_loc1_,LoadingSpriteType.FULL_SCREEN);
      }
      
      private function addStatic() : void
      {
         var _loc1_:ISurvey = ServiceContainer.getService(ISurvey) as ISurvey;
         _loc1_.sendStatisticsInTwoMin(20099);
      }
      
      public function close() : void
      {
         if(this._map != null)
         {
            MapServiceUtil.releaseDomain();
            this._map.close();
            this._map = null;
         }
      }
      
      private function onLoadComplete(param1:CustomLoaderEvent) : void
      {
         var _loc2_:Sprite = null;
         CustomLoader(param1.currentTarget).removeEventListener(CustomLoaderEvent.onLoadCompleted,this.onLoadComplete);
         CustomLoader(param1.currentTarget).removeEventListener(CustomLoaderEvent.onError,this.onLoadError);
         if(this._map == null)
         {
            _loc2_ = MapServiceUtil.getInstance(MAP_RES_CLS);
            this._map = new MapBase(_loc2_);
         }
         this._map.show();
      }
      
      private function onLoadError(param1:CustomLoaderEvent) : void
      {
         CustomLoader(param1.currentTarget).removeEventListener(CustomLoaderEvent.onLoadCompleted,this.onLoadComplete);
         CustomLoader(param1.currentTarget).removeEventListener(CustomLoaderEvent.onError,this.onLoadError);
         NewDialog.showFailMessage("打开地图失败！");
      }
   }
}

