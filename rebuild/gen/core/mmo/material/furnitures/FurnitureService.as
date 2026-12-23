// LATER: decompiled from the live material_materialservice.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.material.furnitures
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
   import mmo.interfaces.material.furniture.Furniture;
   import mmo.interfaces.material.furniture.FurnitureKitInfo;
   import mmo.interfaces.material.furniture.IFurnitureService;
   import mmo.interfaces.material.furniture.UserFurniture;
   
   public class FurnitureService extends AbstractMaterialService implements IFurnitureService
   {
      
      private var kitMap:Object;
      
      public function FurnitureService()
      {
         super();
      }
      
      override public function init() : void
      {
         this.initFurnitures();
         this.initMyFurnitures();
      }
      
      private function initFurnitures() : void
      {
         var _loc1_:String = "mmo.materialdata.FurnitureData";
         var _loc2_:Class = getDefinitionByName(_loc1_) as Class;
         this.materialsMap = _loc2_["data"];
         var _loc3_:String = "mmo.materialdata.FurnitureKitData";
         var _loc4_:Class = getDefinitionByName(_loc3_) as Class;
         this.kitMap = _loc4_["data"];
      }
      
      private function initMyFurnitures() : void
      {
         var _loc3_:Object = null;
         var _loc4_:int = 0;
         var _loc5_:int = 0;
         var _loc6_:int = 0;
         var _loc7_:Material = null;
         var _loc8_:UserFurniture = null;
         var _loc1_:IGetMaterialDataService = ServiceContainer.getService(IGetMaterialDataService) as IGetMaterialDataService;
         var _loc2_:Array = _loc1_.getMaterialData(MaterialTypes.FURNITURE) as Array;
         for each(_loc3_ in _loc2_)
         {
            _loc4_ = int(_loc3_.id);
            if(_loc4_ != 108)
            {
               _loc5_ = int(_loc3_.tn);
               _loc6_ = int(_loc3_.un);
               _loc7_ = this.getMaterialById(_loc4_);
               if(_loc7_ == null)
               {
                  throw new Error("没有家具： " + _loc4_);
               }
               _loc8_ = new UserFurniture(_loc7_,_loc5_,_loc6_);
               this.addMyMaterial(_loc8_);
            }
         }
         this.onInited();
      }
      
      override public function get materialType() : int
      {
         return MaterialTypes.FURNITURE;
      }
      
      override public function getNewUserMaterial(param1:int, param2:int, param3:int) : UserMaterial
      {
         var _loc4_:Material = this.getMaterialById(param1);
         if(_loc4_ == null)
         {
            throw new Error("invalidate material id:" + param1);
         }
         return new UserFurniture(_loc4_,param2,param3);
      }
      
      public function getFurnitureById(param1:int) : Furniture
      {
         return this.getMaterialById(param1) as Furniture;
      }
      
      public function getMyFurnitureById(param1:int) : UserFurniture
      {
         return this.getMyMaterialById(param1) as UserFurniture;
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
         var viewCreator:FurnitureViewCreator = new FurnitureViewCreator();
         return viewCreator.getView(materialId,onGetView,this,width,height,autoLoad,domain);
      }
      
      public function getAllKits() : Vector.<FurnitureKitInfo>
      {
         var _loc2_:FurnitureKitInfo = null;
         var _loc1_:Vector.<FurnitureKitInfo> = new Vector.<FurnitureKitInfo>();
         for each(_loc2_ in this.kitMap)
         {
            _loc1_.push(_loc2_);
         }
         return _loc1_;
      }
      
      public function getFurnitureKitById(param1:int) : FurnitureKitInfo
      {
         return this.kitMap[param1];
      }
      
      public function getViewInHouse(param1:int, param2:Function, param3:int = 0) : void
      {
         var id:int = param1;
         var onGetView:Function = param2;
         var angle:int = param3;
         var viewCreator:FurnitureViewCreator = new FurnitureViewCreator();
         var onGet:Function = function(param1:Sprite):*
         {
            var _loc2_:Array = parse(param1);
            var _loc3_:Sprite = _loc2_[angle];
            _loc3_.x = 0;
            _loc3_.y = 0;
            onGetView.apply(null,[id,_loc3_]);
         };
         viewCreator.getViewInScene(id,onGet);
      }
      
      private function parse(param1:Sprite) : Array
      {
         var _loc7_:DisplayObject = null;
         var _loc2_:Array = [];
         var _loc3_:int = 0;
         while(_loc3_ < param1.numChildren)
         {
            _loc2_.push(param1.getChildAt(_loc3_));
            _loc3_++;
         }
         _loc2_.sortOn(["y","x"],[Array.NUMERIC,Array.NUMERIC]);
         var _loc4_:Array = [];
         var _loc5_:* = _loc2_.length / 2;
         var _loc6_:int = 0;
         while(_loc6_ < _loc5_)
         {
            _loc7_ = _loc2_[_loc6_ * 2] as DisplayObject;
            _loc4_.push(_loc7_);
            _loc6_++;
         }
         return _loc4_;
      }
      
      override public function setView(param1:Sprite, param2:int, param3:ApplicationDomain = null, param4:Object = null) : void
      {
         var _loc5_:FurnitureViewCreator = new FurnitureViewCreator();
         _loc5_.setView(param1,param2,null,this,param3);
      }
   }
}

