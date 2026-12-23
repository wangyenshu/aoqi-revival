// LATER: decompiled from the live material_materialservice.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.material.fish
{
   import flash.display.DisplayObject;
   import flash.display.Sprite;
   import flash.system.ApplicationDomain;
   import flash.utils.getDefinitionByName;
   import mmo.interfaces.ServiceContainer;
   import mmo.interfaces.material.AbstractMaterialService;
   import mmo.interfaces.material.IGetMaterialDataService;
   import mmo.interfaces.material.Material;
   import mmo.interfaces.material.MaterialTypes;
   import mmo.interfaces.material.MaterialViewContainer;
   import mmo.interfaces.material.UserMaterial;
   import mmo.interfaces.material.fish.Fish;
   import mmo.interfaces.material.fish.FishCombination;
   import mmo.interfaces.material.fish.IFishService;
   import mmo.interfaces.material.fish.UserFish;
   
   public class FishService extends AbstractMaterialService implements IFishService
   {
      
      private var _combinationMap:Object;
      
      public function FishService()
      {
         super();
      }
      
      override public function init() : void
      {
         this.initFish();
         this.initMyFish();
      }
      
      private function initFish() : void
      {
         var _loc1_:String = "mmo.materialdata.FishData";
         var _loc2_:Class = getDefinitionByName(_loc1_) as Class;
         this.materialsMap = _loc2_["data"];
         this._combinationMap = _loc2_["combination"];
      }
      
      private function initMyFish() : void
      {
         var _loc3_:Object = null;
         var _loc4_:int = 0;
         var _loc5_:int = 0;
         var _loc6_:Material = null;
         var _loc7_:UserFish = null;
         var _loc1_:IGetMaterialDataService = ServiceContainer.getService(IGetMaterialDataService);
         var _loc2_:Array = _loc1_.getMaterialData(MaterialTypes.FISH) as Array;
         for each(_loc3_ in _loc2_)
         {
            _loc4_ = int(_loc3_.i);
            _loc5_ = int(_loc3_.n);
            _loc6_ = this.getMaterialById(_loc4_);
            if(_loc6_ == null)
            {
               throw new Error("找不到Fish:" + _loc4_ + "的定义");
            }
            _loc7_ = new UserFish(_loc6_,_loc5_,0);
            this.addMyMaterial(_loc7_);
         }
         this.onInited();
      }
      
      public function getFishById(param1:int) : Fish
      {
         return this.getMaterialById(param1) as Fish;
      }
      
      public function getMyFishById(param1:int) : UserFish
      {
         return this.getMyMaterialById(param1) as UserFish;
      }
      
      public function getMyFish() : Array
      {
         return this.getMyMaterials();
      }
      
      public function getFishCombination(param1:int) : FishCombination
      {
         return this._combinationMap[param1] as FishCombination;
      }
      
      public function getFishCombinationQuantity(param1:int) : int
      {
         var _loc5_:UserFish = null;
         var _loc6_:int = 0;
         var _loc2_:FishCombination = this.getFishCombination(param1);
         var _loc3_:Array = _loc2_.fishIdList;
         var _loc4_:int = 0;
         for each(_loc6_ in _loc3_)
         {
            _loc5_ = this.getMyFishById(_loc6_);
            if(_loc5_ != null)
            {
               _loc4_ += _loc5_.quantity;
            }
         }
         return _loc4_;
      }
      
      override public function get materialType() : int
      {
         return MaterialTypes.FISH;
      }
      
      override public function getNewUserMaterial(param1:int, param2:int, param3:int) : UserMaterial
      {
         var _loc4_:Material = this.getMaterialById(param1);
         if(_loc4_ == null)
         {
            throw new Error("invalidate material id:" + param1);
         }
         return new UserFish(_loc4_,param2,param3);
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
         var viewCreator:FishViewCreator = new FishViewCreator();
         return viewCreator.getView(materialId,onGetView,this,width,height,autoLoad,domain);
      }
      
      override public function getView2D(param1:int, param2:Function, param3:*, param4:ApplicationDomain) : DisplayObject
      {
         var _loc5_:FishViewCreator = new FishViewCreator();
         return _loc5_.getView2D(param1,param2,param3,param4);
      }
      
      override public function setView(param1:Sprite, param2:int, param3:ApplicationDomain = null, param4:Object = null) : void
      {
         var _loc5_:FishViewCreator = new FishViewCreator();
         _loc5_.setView(param1,param2,null,this,param3);
      }
   }
}

