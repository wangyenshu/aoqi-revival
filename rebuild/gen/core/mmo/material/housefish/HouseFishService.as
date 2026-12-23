// LATER: decompiled from the live material_materialservice.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.material.housefish
{
   import flash.display.DisplayObject;
   import flash.display.Sprite;
   import flash.system.ApplicationDomain;
   import flash.utils.getDefinitionByName;
   import mmo.interfaces.changeable.IChangeableObject;
   import mmo.interfaces.material.AbstractMaterialService;
   import mmo.interfaces.material.MaterialTypes;
   import mmo.interfaces.material.MaterialViewContainer;
   import mmo.interfaces.material.UserMaterial;
   import mmo.interfaces.material.housefish.CapacityPrice;
   import mmo.interfaces.material.housefish.HouseFish;
   import mmo.interfaces.material.housefish.IHouseFishService;
   
   public class HouseFishService extends AbstractMaterialService implements IHouseFishService
   {
      
      private var fishManLevelList:Array;
      
      private var fishPrices:Object;
      
      public function HouseFishService()
      {
         super();
      }
      
      override public function init() : void
      {
         this.initPlants();
      }
      
      private function initPlants() : void
      {
         var _loc1_:String = "mmo.materialdata.HouseFishData";
         var _loc2_:Class = getDefinitionByName(_loc1_) as Class;
         this.materialsMap = _loc2_["data"];
         this.fishManLevelList = _loc2_["levels"];
         this.fishPrices = _loc2_["prices"];
         this.onInited();
      }
      
      override public function get materialType() : int
      {
         return MaterialTypes.HOUSE_FISH;
      }
      
      override protected function onAddObject(param1:IChangeableObject) : void
      {
         throw new Error("用户的养鱼不作缓存，无需处理onAddObject");
      }
      
      override public function getNewUserMaterial(param1:int, param2:int, param3:int) : UserMaterial
      {
         throw new Error("用户的养鱼不作缓存，无需处理getNewUserMaterial");
      }
      
      public function getFishById(param1:int) : HouseFish
      {
         return this.getMaterialById(param1) as HouseFish;
      }
      
      public function getCapacityPrice(param1:int, param2:int) : CapacityPrice
      {
         var _loc3_:String = param1 + "_" + param2;
         return this.fishPrices[_loc3_];
      }
      
      public function getFishManLevels() : Array
      {
         return this.fishManLevelList;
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
         var viewCreator:HouseFishViewCreator = new HouseFishViewCreator();
         return viewCreator.getView(materialId,onGetView,this,width,height,autoLoad,domain);
      }
      
      override public function getView2D(param1:int, param2:Function, param3:*, param4:ApplicationDomain) : DisplayObject
      {
         var _loc5_:HouseFishViewCreator = new HouseFishViewCreator("view");
         return _loc5_.getView2D(param1,param2,param3,param4);
      }
      
      public function getSceneFish(param1:int, param2:Function, param3:*, param4:ApplicationDomain) : DisplayObject
      {
         var _loc5_:HouseFishViewCreator = new HouseFishViewCreator("scene");
         return _loc5_.getView2D(param1,param2,param3,param4);
      }
      
      override public function setView(param1:Sprite, param2:int, param3:ApplicationDomain = null, param4:Object = null) : void
      {
         var _loc5_:HouseFishViewCreator = new HouseFishViewCreator();
         _loc5_.setView(param1,param2,null,this,param3);
      }
   }
}

