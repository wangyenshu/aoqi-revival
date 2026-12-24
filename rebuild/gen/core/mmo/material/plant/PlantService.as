// LATER: decompiled from the live material_materialservice.swf (the 2014 copy is lost), taken by tools/gen_core.py.
// REVIVAL: patched (tools/data/core-patches.json): the 2014 PlantService made the player's farm info only from a 42_1 it no longer asks for at start; the farm module (a later copy) reads getMyFarmInfo() and fills it in, so it is made empty when first asked for.
package mmo.material.plant
{
   import flash.display.DisplayObject;
   import flash.display.Sprite;
   import flash.system.ApplicationDomain;
   import flash.utils.getDefinitionByName;
   import mmo.common.user.UserInfo;
   import mmo.framework.comm.SocketClient;
   import mmo.framework.comm.SocketClientEvent;
   import mmo.interfaces.changeable.IChangeableObject;
   import mmo.interfaces.material.AbstractMaterialService;
   import mmo.interfaces.material.Material;
   import mmo.interfaces.material.MaterialTypes;
   import mmo.interfaces.material.MaterialViewContainer;
   import mmo.interfaces.material.UserMaterial;
   import mmo.interfaces.material.plant.FarmLand;
   import mmo.interfaces.material.plant.FarmLevelUp;
   import mmo.interfaces.material.plant.IPlantService;
   import mmo.interfaces.material.plant.Plant;
   import mmo.interfaces.material.plant.PlantServiceEvent;
   import mmo.interfaces.material.plant.PlantViewTypes;
   import mmo.interfaces.material.plant.UserFarmInfo;
   import mmo.interfaces.material.plant.UserPlant;
   import mmo.material.plant.client.PlantClient;
   
   public class PlantService extends AbstractMaterialService implements IPlantService
   {
      
      private var farmLevelList:Array;
      
      private var farmLevelUpMap:Object;
      
      private var farmLandMap:Object;
      
      private var weatherLevelList:Array;
      
      private var weatherSkillList:Array;
      
      private var userFarmInfo:UserFarmInfo;
      
      private var _updateMap:Object = null;
      
      private var _hasUpdate:Boolean;
      
      public function PlantService()
      {
         super();
      }
      
      override public function init() : void
      {
         this.initPlants();
         this.initMyFarm();
      }
      
      private function initPlants() : void
      {
         var _loc4_:Class = null;
         var _loc1_:String = "mmo.materialdata.PlantData";
         var _loc2_:Class = getDefinitionByName(_loc1_) as Class;
         this.materialsMap = _loc2_["data"];
         this.farmLevelList = _loc2_["levels"];
         this.farmLevelUpMap = _loc2_["levelUps"];
         this.farmLandMap = _loc2_["lands"];
         this.weatherLevelList = _loc2_["weatherLevels"];
         this.weatherSkillList = _loc2_["weatherSkills"];
         this._hasUpdate = false;
         var _loc3_:String = "mmo.materialdata.update.PlantData_Update";
         if(ApplicationDomain.currentDomain.hasDefinition(_loc3_))
         {
            _loc4_ = getDefinitionByName(_loc3_) as Class;
            this._updateMap = _loc4_["data"];
         }
      }
      
      override public function getMaterialById(param1:int) : Material
      {
         if(this._updateMap != null && this._updateMap[param1] != null)
         {
            return this._updateMap[param1];
         }
         return this.materialsMap[param1];
      }
      
      override public function getMaterialsMap() : Object
      {
         if(!this._hasUpdate)
         {
            this.updateMaterialMap();
         }
         return this.materialsMap;
      }
      
      private function updateMaterialMap() : void
      {
         var _loc1_:Plant = null;
         if(this._updateMap == null)
         {
            return;
         }
         for each(_loc1_ in this._updateMap)
         {
            this.materialsMap[_loc1_.id] = _loc1_;
         }
      }
      
      private function initMyFarm() : void
      {
         this.onInited();
      }
      
      private function onGetFarmLevel(param1:SocketClientEvent) : void
      {
         SocketClient.instance.removeEventListener(PlantClient.cmdGetFarmGlobalInfo,this.onGetFarmLevel);
         this.userFarmInfo = new UserFarmInfo(UserInfo.userName);
         this.userFarmInfo.parseData(param1.params.g);
         this.onInited();
      }
      
      public function getMyFarmInfo() : UserFarmInfo
      {
         if(this.userFarmInfo == null)
         {
            this.userFarmInfo = new UserFarmInfo(UserInfo.userName);
         }
         return this.userFarmInfo;
      }
      
      public function harvestPlant(param1:UserPlant) : void
      {
         this.dispatchEvent(new PlantServiceEvent(PlantServiceEvent.ON_HARVEST_PLANT,{"userPlant":param1}));
      }
      
      public function updateFarmExp(param1:int) : Boolean
      {
         var _loc2_:int = int(this.userFarmInfo.level);
         this.userFarmInfo.updateExp(param1);
         var _loc3_:Boolean = this.userFarmInfo.level > _loc2_;
         this.dispatchEvent(new PlantServiceEvent(PlantServiceEvent.ON_FARMEXP_UPDATE,{
            "exp":param1,
            "lu":_loc3_
         }));
         return _loc3_;
      }
      
      public function expandFarmLand(param1:int) : void
      {
         this.userFarmInfo.expandFarmLand(param1);
         this.dispatchEvent(new PlantServiceEvent(PlantServiceEvent.ON_EXPAND_FARMLAND,{"landId":param1}));
      }
      
      override public function get materialType() : int
      {
         return MaterialTypes.PLANT;
      }
      
      override protected function onAddObject(param1:IChangeableObject) : void
      {
         throw new Error("用户的植物不作缓存，无需处理onAddObject");
      }
      
      override public function getNewUserMaterial(param1:int, param2:int, param3:int) : UserMaterial
      {
         throw new Error("用户的植物不作缓存，无需处理getNewUserMaterial");
      }
      
      public function getPlantById(param1:int) : Plant
      {
         return this.getMaterialById(param1) as Plant;
      }
      
      public function getFarmLandByIndex(param1:int) : FarmLand
      {
         return this.farmLandMap[param1];
      }
      
      public function getFarmLevels() : Array
      {
         return this.farmLevelList;
      }
      
      public function getFarmLevelUpByLevel(param1:int) : FarmLevelUp
      {
         return this.farmLevelUpMap[param1];
      }
      
      public function getWeatherLevels() : Array
      {
         return this.weatherLevelList;
      }
      
      public function getWeatherSkills() : Array
      {
         return this.weatherSkillList;
      }
      
      override public function getView(param1:int, param2:int = 0, param3:int = 0, param4:Boolean = true, param5:ApplicationDomain = null) : MaterialViewContainer
      {
         var materialId:int = param1;
         var width:int = param2;
         var height:int = param3;
         var autoLoad:Boolean = param4;
         var domain:ApplicationDomain = param5;
         var onGetView:Function = function(param1:MaterialViewContainer):*
         {
            this.onGetView(materialId,param1);
         };
         var viewCreator:PlantViewCreator = new PlantViewCreator();
         return viewCreator.getView(materialId,onGetView,this,width,height,autoLoad,domain);
      }
      
      override public function getView2D(param1:int, param2:Function, param3:*, param4:ApplicationDomain) : DisplayObject
      {
         var _loc5_:PlantViewCreator = new PlantViewCreator(PlantViewTypes.VIEW);
         return _loc5_.getView2D(param1,param2,param3,param4);
      }
      
      public function getScenePlant(param1:int, param2:Function, param3:*, param4:ApplicationDomain) : DisplayObject
      {
         var _loc5_:PlantViewCreator = new PlantViewCreator(PlantViewTypes.SCENE_VIEW);
         return _loc5_.getView2D(param1,param2,param3,param4);
      }
      
      override public function setView(param1:Sprite, param2:int, param3:ApplicationDomain = null, param4:Object = null) : void
      {
         var _loc5_:PlantViewCreator = new PlantViewCreator();
         _loc5_.setView(param1,param2,null,this,param3);
      }
   }
}

