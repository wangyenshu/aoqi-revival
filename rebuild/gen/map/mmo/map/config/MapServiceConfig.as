// LATER: decompiled from the live map/map_service.swf (the 2014 copy is lost), written by tools/gen_module.py.
package mmo.map.config
{
   import mmo.common.DateUtil;
   import mmo.loader.common.datastructures.HashMap;
   
   public class MapServiceConfig
   {
      
      private static const MultiMapOnlineDate:Number = DateUtil.parse("20251128",true).getTime();
      
      public static const SHOW_SERACH_PET_NUM:int = 5;
      
      public static const SHOW_SEARCH_PLACE_NUM:int = 12;
      
      public static const MAX_WEEKLY_SCENE_NUM:int = 6;
      
      public static const SCENE_ICON_URL:String = "map/sceneicons/icon_";
      
      public static const SCENE_ICON_CLS:String = "mmo.map.tips.IconType_";
      
      public static const AREA_CLS_PREFIX:String = "mmo.map.Area_";
      
      public static const BUTTON_NAME_PREFIX:String = "scene_";
      
      public static const TIPS_CLS_PREFIX:String = "mmo.map.tips.T";
      
      public static const TOU_XIANG:String = "mmo.map.TouXiang";
      
      public static const COMMON_ICONS_CLS:String = "mmo.map.CommonIcons_Res";
      
      public static const SEARCH_GROUP_CLS:String = "mmo.map.SearchGroup_Res";
      
      public static const AREA_MODULE_CLS:String = "mmo.map.AreaModule_Res";
      
      public static const AREA_RES_URL:String = "map/area/area_resource_";
      
      public static const AREA_NAME_PREFIX:String = "area_";
      
      public static const AREA_TX__AFTERFIX:String = "_TX";
      
      public static var weeklyhotscene:String = "scene_#name#_weekly";
      
      public static var isShowAreaName:Boolean = true;
      
      public static const STATISTICS_CONFIG:HashMap = new HashMap();
      
      STATISTICS_CONFIG.add("petsearch",new TileStaticsItem("petsearch",[30178],"奥奇宣传点统计表-点击大地图找精灵按钮"));
      STATISTICS_CONFIG.add("scenesearch",new TileStaticsItem("scenesearch",[30179],"奥奇宣传点统计表-点击大地图找地方按钮"));
      STATISTICS_CONFIG.add("btnhowtofind",new TileStaticsItem("btnhowtofind",[30180],"奥奇宣传点统计表-点击大地图右下问号按钮"));
      STATISTICS_CONFIG.add("weeklyhotscene",new TileStaticsItem("weeklyhotscene",[30181],"奥奇宣传点统计表-点击大地图活动场景位置"));
      STATISTICS_CONFIG.add("scene_academy",new TileStaticsItem("scene_academy",[30182],"奥奇宣传点统计表-点击大地图奥奇学院"));
      STATISTICS_CONFIG.add("scene_aoqipracticeroom",new TileStaticsItem("scene_aoqipracticeroom",[30183],"奥奇宣传点统计表-点击大地图奥奇试炼场"));
      STATISTICS_CONFIG.add("area_park",new TileStaticsItem("area_park",[30184],"奥奇宣传点统计表-点击大地图奥奇乐园"));
      STATISTICS_CONFIG.add("scene_square",new TileStaticsItem("scene_square",[30185],"奥奇宣传点统计表-点击大地图奥奇广场"));
      STATISTICS_CONFIG.add("scene_vipsquare",new TileStaticsItem("scene_vipsquare",[30186],"奥奇宣传点统计表-点击大地图VIP殿堂"));
      STATISTICS_CONFIG.add("scene_hospital",new TileStaticsItem("scene_hospital",[30187],"奥奇宣传点统计表-点击大地图精灵医院"));
      STATISTICS_CONFIG.add("scene_business",new TileStaticsItem("scene_business",[30188],"奥奇宣传点统计表-点击大地图商业街"));
      STATISTICS_CONFIG.add("scene_trainingcamp",new TileStaticsItem("scene_trainingcamp",[30189],"奥奇宣传点统计表-点击大地图新手场景"));
      STATISTICS_CONFIG.add("scene_xingshen",new TileStaticsItem("scene_xingshen",[30190],"奥奇宣传点统计表-点击大地图星神馆"));
      STATISTICS_CONFIG.add("area_callmaster",new TileStaticsItem("area_callmaster",[30191],"奥奇宣传点统计表-点击大地图召唤师大陆"));
      STATISTICS_CONFIG.add("scene_zhaohuanshengdi",new TileStaticsItem("scene_zhaohuanshengdi",[24578],"奥奇宣传点统计表-点击大地图召唤圣地"));
      STATISTICS_CONFIG.add("scene_stargodspace",new TileStaticsItem("scene_stargodspace",[30194],"奥奇宣传点统计表-点击大地图星神界"));
      STATISTICS_CONFIG.add("area_dragoncity",new TileStaticsItem("area_dragoncity",[30197],"奥奇宣传点统计表-点击大地图万里龙城"));
      STATISTICS_CONFIG.add("area_sacredheaven",new TileStaticsItem("area_sacredheaven",[30199],"奥奇宣传点统计表-点击大地图奇迹之地"));
      STATISTICS_CONFIG.add("scene_bazaar",new TileStaticsItem("scene_bazaar",[30200,30216],"奥奇宣传点统计表-点击大地图妙妙集市;伢牙乐20150529统计-点击进入物件所在的场景"));
      STATISTICS_CONFIG.add("area_cliff",new TileStaticsItem("area_cliff",[30202],"奥奇宣传点统计表-点击大地图雷霆大陆"));
      STATISTICS_CONFIG.add("area_arena",new TileStaticsItem("area_arena",[30203],"奥奇宣传点统计表-点击大地图竞技空间"));
      STATISTICS_CONFIG.add("area_islands",new TileStaticsItem("area_islands",[30205],"奥奇宣传点统计表-点击大地图宝石群岛"));
      STATISTICS_CONFIG.add("area_icefirecity",new TileStaticsItem("area_icefirecity",[30204],"奥奇宣传点统计表-点击大地图冰火迷城（冰火之山+无尽沙漠合并新片区）"));
      STATISTICS_CONFIG.add("area_forest",new TileStaticsItem("area_forest",[30198],"奥奇宣传点统计表-点击大地图清涧森林（青青草原+密林湖畔）"));
      STATISTICS_CONFIG.add("area_holyarea",new TileStaticsItem("area_holyarea",[30193],"奥奇宣传点统计表-点击大地图灵界圣域（隐世灵界+心之圣域）"));
      
      public function MapServiceConfig()
      {
         super();
      }
      
      public static function isMultiMapOnline() : Boolean
      {
         return DateUtil.getServerTimeInMS() >= MultiMapOnlineDate;
      }
   }
}

