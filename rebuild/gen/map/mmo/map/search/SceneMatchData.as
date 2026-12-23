// LATER: decompiled from the live map/map_service.swf (the 2014 copy is lost), written by tools/gen_module.py.
// REVIVAL: patched (tools/data/module-patches.json): the namespace the decompiler lost; the pet dictionary (a later service whose data library the 2014 client lacks) is left out, so the map's pet search lists none.
package mmo.map.search
{
   import com.adobe.utils.StringUtil;
   import mmo.region.translator_internal;
   import mmo.common.HanziToPinyinUtil;
   import mmo.config.ConfigReader;
   import mmo.interfaces.ServiceContainer;
   import mmo.interfaces.pet.data.IPetDictionaryDataService;
   import mmo.interfaces.pet.data.PetDictionaryDataItem;
   import mmo.interfaces.scene.SceneNames;
   import mmo.loader.common.datastructures.HashMap;
   import mmo.region.Translator;
   
   public class SceneMatchData
   {
      
      private static var _instance:SceneMatchData;
      
      public var MOST_ACTIVE_SCENE:HashMap = new HashMap();
      
      private var _sceneMaps:Array;
      
      private var _totalPats:Array;
      
      private var _dicticonartService:IPetDictionaryDataService;
      
      private const ACTIVE_SCENES:Array = [SceneNames.HOSPITAL,SceneNames.SQUARE,SceneNames.VIP_SQUARE,SceneNames.BUSINESS];
      
      public function SceneMatchData()
      {
         super();
         this.initMostActiveSceneMap();
         this.initSceneMap();
         try
         {
            this._dicticonartService = ServiceContainer.getService(IPetDictionaryDataService) as IPetDictionaryDataService;
         }
         catch(e:Error)
         {
            this._dicticonartService = null;
         }
         this._totalPats = this.getTotalPets();
      }
      
      public static function get instance() : SceneMatchData
      {
         if(_instance == null)
         {
            _instance = new SceneMatchData();
         }
         return _instance;
      }
      
      public function getSceneName(param1:String) : String
      {
         var _loc2_:Object = null;
         var _loc3_:String = null;
         var _loc4_:String = null;
         for each(_loc2_ in this._sceneMaps)
         {
            _loc3_ = _loc2_.desc;
            _loc4_ = _loc2_.name;
            if(param1 == _loc4_)
            {
               return _loc3_;
            }
         }
         return _loc3_;
      }
      
      private function initSceneMap() : void
      {
         var _loc2_:String = null;
         var _loc3_:Object = null;
         var _loc4_:String = null;
         var _loc5_:String = null;
         var _loc6_:String = null;
         var _loc7_:Boolean = false;
         var _loc8_:Boolean = false;
         var _loc9_:int = 0;
         var _loc10_:int = 0;
         var _loc11_:Object = null;
         var _loc12_:Object = null;
         var _loc1_:Object = ConfigReader.instance.getsceneMaps();
         this._sceneMaps = [];
         for(_loc2_ in _loc1_)
         {
            _loc3_ = _loc1_[_loc2_];
            _loc4_ = _loc3_.desc;
            _loc5_ = Translator.translator_internal::simplized(_loc4_);
            _loc6_ = HanziToPinyinUtil.toPinyin(_loc5_);
            _loc7_ = Boolean(_loc3_.es);
            _loc8_ = Boolean(_loc3_.offline);
            _loc9_ = int(_loc3_.id);
            if(!(!_loc7_ || _loc8_))
            {
               _loc10_ = 0;
               _loc11_ = this.MOST_ACTIVE_SCENE.getValue(_loc2_);
               if(_loc11_ != null)
               {
                  _loc10_ = int(_loc11_.prior);
               }
               else
               {
                  _loc10_ = _loc3_.pr == null ? 0 : int(_loc3_.pr);
               }
               _loc6_ = _loc6_ + " " + HanziToPinyinUtil.convertString(_loc5_);
               _loc12_ = {
                  "name":_loc2_,
                  "desc":_loc4_,
                  "mw":_loc6_,
                  "prior":_loc10_,
                  "id":_loc9_
               };
               this._sceneMaps.push(_loc12_);
            }
         }
         this._sceneMaps.sortOn(["prior","id"],[Array.DESCENDING | Array.NUMERIC,Array.DESCENDING | Array.NUMERIC]);
      }
      
      public function setHighPriorScene(param1:String) : void
      {
         var _loc2_:Object = null;
         var _loc3_:String = null;
         for each(_loc2_ in this._sceneMaps)
         {
            _loc3_ = _loc2_.name;
            if(_loc3_ == param1)
            {
               _loc2_.prior += 10;
               this._sceneMaps.sortOn(["prior","id"],[Array.DESCENDING | Array.NUMERIC,Array.DESCENDING | Array.NUMERIC]);
               break;
            }
         }
      }
      
      private function initMostActiveSceneMap() : void
      {
         var _loc2_:String = null;
         var _loc3_:int = 0;
         var _loc4_:Object = null;
         var _loc5_:int = 0;
         var _loc6_:int = 0;
         var _loc7_:int = 0;
         var _loc8_:String = null;
         var _loc1_:int = 0;
         for(_loc2_ in ConfigReader.instance.defaultScenes)
         {
            _loc4_ = ConfigReader.instance.defaultScenes[_loc2_];
            _loc5_ = int(_loc4_.low);
            _loc6_ = int(_loc4_.high);
            _loc7_ = _loc6_ - _loc5_ + 1;
            _loc7_ = _loc7_ * 10;
            this.MOST_ACTIVE_SCENE.add(_loc2_,{"prior":_loc7_});
            _loc1_++;
         }
         _loc3_ = 0;
         while(_loc3_ < this.ACTIVE_SCENES.length)
         {
            if(_loc1_ > 4)
            {
               break;
            }
            _loc8_ = this.ACTIVE_SCENES[_loc3_];
            if(this.MOST_ACTIVE_SCENE.getValue(_loc8_) == null)
            {
               this.MOST_ACTIVE_SCENE.add(_loc8_,{"prior":100});
               _loc1_++;
            }
            _loc3_++;
         }
      }
      
      public function findSceneObjConfig(param1:String) : Object
      {
         var _loc2_:Object = null;
         var _loc3_:String = null;
         for each(_loc2_ in this._sceneMaps)
         {
            _loc3_ = _loc2_.name;
            if(_loc3_ == param1)
            {
               return _loc2_;
            }
         }
         return null;
      }
      
      public function getSceneMaps() : Array
      {
         return this._sceneMaps;
      }
      
      public function getSceneNamesByWords(param1:String) : Array
      {
         var _loc3_:Object = null;
         var _loc4_:String = null;
         var _loc5_:String = null;
         var _loc6_:String = null;
         var _loc7_:Object = null;
         var _loc2_:Array = [];
         if(StringUtil.isNullOrEmpty(param1))
         {
            return _loc2_;
         }
         param1 = param1.replace(/\s/g,"");
         for each(_loc3_ in this._sceneMaps)
         {
            _loc4_ = _loc3_.desc;
            _loc5_ = _loc3_.name;
            _loc6_ = _loc3_.mw;
            _loc6_ = _loc6_.replace(/\s/g,"");
            if(_loc4_.indexOf(param1) >= 0 || _loc6_.indexOf(param1) >= 0)
            {
               _loc7_ = {
                  "name":_loc5_,
                  "desc":_loc4_,
                  "mw":_loc6_
               };
               _loc2_.push(_loc7_);
            }
         }
         return _loc2_;
      }
      
      public function getTotalPets() : Array
      {
         var _loc3_:String = null;
         var _loc4_:PetDictionaryDataItem = null;
         var _loc1_:Array = [];
         var _loc2_:Object = this._dicticonartService != null ? this._dicticonartService.getAllDatas() : {};
         for(_loc3_ in _loc2_)
         {
            _loc4_ = _loc2_[_loc3_];
            if(_loc4_.canSeeinBook)
            {
               _loc1_.push(_loc4_);
            }
         }
         _loc1_.sortOn(["dictionaryId"],Array.NUMERIC | Array.DESCENDING);
         return _loc1_;
      }
      
      public function getPetMatchInfoByWords(param1:String) : Array
      {
         var _loc3_:PetDictionaryDataItem = null;
         var _loc4_:String = null;
         var _loc5_:String = null;
         var _loc2_:Array = [];
         if(StringUtil.isNullOrEmpty(param1))
         {
            return _loc2_;
         }
         param1 = param1.replace(/\s/g,"");
         param1 = param1.toLocaleLowerCase();
         for each(_loc3_ in this._totalPats)
         {
            _loc4_ = _loc3_.matchWords.replace(/\s/g,"");
            _loc5_ = _loc3_.orgName.toLocaleLowerCase();
            if(_loc3_.dictionaryId.toString() == param1 || _loc5_.indexOf(param1) != -1 || _loc4_.indexOf(param1) != -1)
            {
               _loc2_.push(_loc3_);
            }
         }
         return _loc2_;
      }
   }
}

