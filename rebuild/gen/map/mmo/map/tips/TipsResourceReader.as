// LATER: decompiled from the live map/map_service.swf (the 2014 copy is lost), written by tools/gen_module.py.
// REVIVAL: patched (tools/data/module-patches.json): the 2014 configuration library has no tipsresource (every tip of the map was an empty panel and no area knew its places): the tips and areas of 2012–2015 (mmo.revival.MapTips2015, tools/gen_maptips2015.py).
package mmo.map.tips
{
   import com.adobe.utils.StringUtil;
   import mmo.revival.MapTips2015;
   import flash.utils.getDefinitionByName;
   import mmo.loader.common.datastructures.HashMap;
   import mmo.map.areamap.ScenesInArea;
   import mmo.map.config.HotIconUnitInfo;
   import mmo.map.config.TipsSceneInfo;
   import mmo.map.config.TipsTittleInfo;
   import mmo.map.config.TipsTxtUnitInfo;
   
   public class TipsResourceReader
   {
      
      private static var _instance:TipsResourceReader;
      
      private var _tipsResourceXml:XML;
      
      private var _tipsResourceMap:HashMap;
      
      private var _areaScenesConfig:HashMap;
      
      private var _hotIconsConfig:HashMap;
      
      private var _hotWeeklyScenes:Array = [];
      
      private var _newWeeklyScenes:Array = [];
      
      private var _WeeklySceneData:Array = [];
      
      public function TipsResourceReader()
      {
         super();
         var _loc1_:Class = getDefinitionByName("mmo.config.DocClass") as Class;
         this._tipsResourceXml = new XML(MapTips2015.TEXT);
         this._tipsResourceMap = new HashMap(true);
         this._areaScenesConfig = new HashMap(true);
         this._hotIconsConfig = new HashMap(true);
         this.parseTip();
         this.parseArea();
         this.parseHotIcon();
         this.parseWeeklyScene();
         this.parseHotWeeklyScene();
         this.parseNewWeeklyScene();
      }
      
      public static function get instance() : TipsResourceReader
      {
         if(_instance == null)
         {
            _instance = new TipsResourceReader();
         }
         return _instance;
      }
      
      public function get newWeeklyScenes() : Array
      {
         return this._newWeeklyScenes;
      }
      
      public function get hotWeeklyScenes() : Array
      {
         return this._hotWeeklyScenes;
      }
      
      private function parseHotWeeklyScene() : void
      {
         var _loc2_:XML = null;
         var _loc1_:XMLList = this._tipsResourceXml.weeklyhotscenes;
         for each(_loc2_ in _loc1_)
         {
            this._hotWeeklyScenes = this.handleScenes(_loc2_);
         }
      }
      
      private function parseNewWeeklyScene() : void
      {
         var _loc2_:XML = null;
         var _loc1_:XMLList = this._tipsResourceXml.weeklynewscenes;
         for each(_loc2_ in _loc1_)
         {
            this._newWeeklyScenes = this.handleScenes(_loc2_);
         }
      }
      
      public function getTipResourceInfo(param1:String) : TipsSceneInfo
      {
         return this._tipsResourceMap.getValue(param1);
      }
      
      public function getScenesInArea(param1:String) : ScenesInArea
      {
         return this._areaScenesConfig.getValue(param1);
      }
      
      private function parseTip() : void
      {
         var _loc2_:XML = null;
         var _loc3_:TipsSceneInfo = null;
         var _loc4_:Vector.<TipsTittleInfo> = null;
         var _loc5_:String = null;
         var _loc1_:XMLList = this._tipsResourceXml.tip;
         for each(_loc2_ in _loc1_)
         {
            _loc4_ = this.handleTittles(_loc2_);
            _loc5_ = _loc2_.@name;
            _loc3_ = new TipsSceneInfo(_loc5_,_loc2_.@desc,_loc4_);
            this._tipsResourceMap.add(_loc5_,_loc3_);
         }
      }
      
      private function parseArea() : void
      {
         var _loc2_:XML = null;
         var _loc3_:Array = null;
         var _loc4_:Array = null;
         var _loc5_:ScenesInArea = null;
         var _loc6_:String = null;
         var _loc1_:XMLList = this._tipsResourceXml.area;
         for each(_loc2_ in _loc1_)
         {
            _loc3_ = this.handleScenes(_loc2_);
            _loc4_ = this.handleScenesPointData(_loc2_);
            _loc5_ = new ScenesInArea(_loc2_.@name,_loc2_.@desc,_loc3_,_loc4_);
            _loc6_ = _loc2_.@name;
            this._areaScenesConfig.add(_loc6_,_loc5_);
         }
      }
      
      private function parseHotIcon() : void
      {
         var _loc2_:XML = null;
         var _loc3_:HotIconUnitInfo = null;
         var _loc4_:String = null;
         var _loc5_:String = null;
         var _loc1_:XMLList = this._tipsResourceXml.hoticons.icon;
         for each(_loc2_ in _loc1_)
         {
            _loc3_ = new HotIconUnitInfo(_loc2_.@key,_loc2_.@handler,_loc2_.@tipContent,_loc2_.@appearCondition,_loc2_.@showPetIconRaceId,_loc2_.@x,_loc2_.@y,_loc2_.@container);
            _loc4_ = _loc2_.@key;
            _loc5_ = _loc2_.@showPetIconRaceId + "";
            if(_loc2_.@mapId != null)
            {
               _loc3_.setMapFrame(int(_loc2_.@mapId));
            }
            this._hotIconsConfig.add(_loc5_,_loc3_);
         }
      }
      
      private function parseWeeklyScene() : void
      {
         var _loc1_:Object = null;
         var _loc3_:XML = null;
         this._WeeklySceneData = [];
         var _loc2_:XMLList = this._tipsResourceXml.weeklyscene.scene;
         for each(_loc3_ in _loc2_)
         {
            _loc1_ = {};
            _loc1_["name"] = _loc3_.@name;
            _loc1_["desc"] = _loc3_.@desc;
            this._WeeklySceneData.push(_loc1_);
         }
      }
      
      private function handleScenes(param1:XML) : Array
      {
         var _loc4_:XML = null;
         var _loc5_:String = null;
         var _loc2_:XMLList = param1.scene;
         var _loc3_:Array = [];
         for each(_loc4_ in _loc2_)
         {
            _loc5_ = _loc4_.@name;
            _loc3_.push(_loc5_);
         }
         return _loc3_;
      }
      
      private function handleScenesPointData(param1:XML) : Array
      {
         var _loc4_:Object = null;
         var _loc5_:XML = null;
         var _loc6_:String = null;
         var _loc7_:String = null;
         var _loc2_:XMLList = param1.scene;
         var _loc3_:Array = [];
         for each(_loc5_ in _loc2_)
         {
            _loc6_ = _loc5_.@name;
            _loc7_ = _loc5_.@point;
            if(!StringUtil.isNullOrEmpty(_loc7_))
            {
               _loc4_ = {};
               _loc4_["name"] = _loc6_;
               _loc4_["point"] = _loc7_;
               _loc4_["desc"] = _loc5_.@desc;
               _loc3_.push(_loc4_);
            }
         }
         return _loc3_;
      }
      
      private function handleTittles(param1:XML) : Vector.<TipsTittleInfo>
      {
         var _loc4_:XML = null;
         var _loc5_:TipsTittleInfo = null;
         var _loc6_:Vector.<TipsTxtUnitInfo> = null;
         var _loc2_:Vector.<TipsTittleInfo> = new Vector.<TipsTittleInfo>();
         var _loc3_:XMLList = param1.tittle;
         for each(_loc4_ in _loc3_)
         {
            _loc6_ = this.handlTxts(_loc4_);
            _loc5_ = new TipsTittleInfo(_loc4_.@name,_loc4_.@iconType,_loc6_);
            _loc2_.push(_loc5_);
         }
         return _loc2_;
      }
      
      private function handlTxts(param1:XML) : Vector.<TipsTxtUnitInfo>
      {
         var _loc4_:XML = null;
         var _loc5_:TipsTxtUnitInfo = null;
         var _loc2_:Vector.<TipsTxtUnitInfo> = new Vector.<TipsTxtUnitInfo>();
         var _loc3_:XMLList = param1.txt;
         for each(_loc4_ in _loc3_)
         {
            _loc5_ = new TipsTxtUnitInfo(_loc4_.@content,_loc4_.@fillColor,_loc4_.@size);
            _loc2_.push(_loc5_);
         }
         return _loc2_;
      }
      
      public function get weeklySceneData() : Array
      {
         return this._WeeklySceneData;
      }
      
      public function get hotIconsConfig() : HashMap
      {
         return this._hotIconsConfig;
      }
   }
}

